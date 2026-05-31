import 'dart:io';
import 'package:flutter/material.dart';
import 'package:reel_app/core/models/reel_model.dart';
import 'package:reel_app/core/services/video_cache_service.dart';
import 'package:video_player/video_player.dart';
import 'reel_overlay_ui.dart';

class ReelItem extends StatefulWidget {
  final ReelModel reel;
  final bool isActive;
  final VoidCallback onLike;

  const ReelItem({
    super.key,
    required this.reel,
    required this.isActive,
    required this.onLike,
  });

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isMuted = false;
  bool _showPlayPauseIcon = false; 

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final cachedPath =
          await VideoCacheService().getCachedVideoPath(widget.reel.videoUrl);

      _controller = VideoPlayerController.file(File(cachedPath));
      await _controller!.initialize();
      _controller!.setLooping(true);

      if (widget.isActive) {
        _controller!.play();
      }

      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl));
      await _controller!.initialize();
      _controller!.setLooping(true);
      if (widget.isActive) _controller!.play();
      if (mounted) setState(() => _isInitialized = true);
    }
  }

  @override
  void didUpdateWidget(ReelItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller == null || !_isInitialized) return;

    if (widget.isActive && !oldWidget.isActive) {
      _controller!.play();
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller!.pause();
    }
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _controller?.setVolume(_isMuted ? 0.0 : 1.0);
  }

  // ✅ Fixed: GestureDetector is now outermost — no overlapping widgets block it
  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
      // Show icon flash
      _showPlayPauseIcon = true;
    });

    // Hide icon after 800ms
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showPlayPauseIcon = false);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Video layer ──
        GestureDetector(
          onTap: _togglePlayPause,
          behavior: HitTestBehavior.opaque,
          child: _isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(color: Colors.white)),
        ),

        // ── Gradient overlay ──
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ),

        // ── UI Overlay ──
        ReelOverlayUI(
          reel: widget.reel,
          onLike: widget.onLike,
          onMute: _toggleMute,
          isMuted: _isMuted,
        ),

        // ── Play/Pause icon flash feedback ──
          if (_showPlayPauseIcon)
            Center(
              child: AnimatedOpacity(
                opacity: _showPlayPauseIcon ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _controller!.value.isPlaying
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),
            ),

        // ── Mute icon flash ──
        if (!_isInitialized)
          const Center(child: CircularProgressIndicator(color: Colors.white)),
      ],
    );
  }
}