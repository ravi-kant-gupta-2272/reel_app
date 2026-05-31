import 'package:flutter/material.dart';
import 'package:reel_app/core/models/reel_model.dart';


class ReelOverlayUI extends StatefulWidget {
  final ReelModel reel;
  final VoidCallback onLike;
  final VoidCallback onMute;
  final bool isMuted;

  const ReelOverlayUI({
    super.key,
    required this.reel,
    required this.onLike,
    required this.onMute,
    required this.isMuted,
  });

  @override
  State<ReelOverlayUI> createState() => _ReelOverlayUIState();
}

class _ReelOverlayUIState extends State<ReelOverlayUI> {
  bool _liked = false;

  void _handleLike() {
    if (_liked) return;
    setState(() => _liked = true);
    widget.onLike();
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Bottom-left: username + caption + song ──
        Positioned(
          left: 16,
          bottom: 80,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.reel.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.reel.caption,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              // const SizedBox(height: 8),
              // Row(
              //   children: [
              //     const Icon(Icons.music_note, color: Colors.white, size: 14),
              //     const SizedBox(width: 4),
              //     Text(
              //       widget.reel.songName,
              //       style:
              //           const TextStyle(color: Colors.white70, fontSize: 13),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),

        // ── Right sidebar: avatar + actions ──
        Positioned(
          right: 12,
          bottom: 80,
          child: Column(
            children: [
              // Avatar
              // CircleAvatar(
              //   radius: 24,
              //   backgroundImage: widget.reel.avatarUrl.isNotEmpty
              //       ? CachedNetworkImageProvider(widget.reel.avatarUrl)
              //       : null,
              //   backgroundColor: Colors.grey,
              //   child: widget.reel.avatarUrl.isEmpty
              //       ? const Icon(Icons.person, color: Colors.white)
              //       : null,
              // ),
              // const SizedBox(height: 20),

              // Like button
              _ActionButton(
                icon: _liked ? Icons.favorite : Icons.favorite_border,
                label: _formatCount(widget.reel.likes + (_liked ? 1 : 0)),
                color: _liked ? Colors.red : Colors.white,
                onTap: _handleLike,
              ),
              const SizedBox(height: 16),

              // Comment button
              _ActionButton(
                icon: Icons.comment_outlined,
                label: 'Comment',
                color: Colors.white,
                onTap: () {},
              ),
              const SizedBox(height: 16),

              // Share button
              _ActionButton(
                icon: Icons.share_outlined,
                label: 'Share',
                color: Colors.white,
                onTap: () {},
              ),
              const SizedBox(height: 16),

              // Mute button
              _ActionButton(
                icon: widget.isMuted ? Icons.volume_off : Icons.volume_up,
                label: widget.isMuted ? 'Unmute' : 'Mute',
                color: Colors.white,
                onTap: widget.onMute,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}