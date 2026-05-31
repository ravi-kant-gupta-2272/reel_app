import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reel_app/presentation/bloc/reels/reels_bloc.dart';
import 'package:reel_app/presentation/bloc/reels/reels_event.dart';
import 'package:reel_app/presentation/bloc/reels/reels_state.dart';
import 'package:reel_app/presentation/widgets/reel_item.dart';


class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<ReelsBloc>().add(const FetchInitialReels());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<ReelsBloc, ReelsState>(
        builder: (context, state) {

          // Initial loading
          if (state.status == ReelsStatus.loading && state.reels.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          // Error with no data
          if (state.status == ReelsStatus.failure && state.reels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage ?? 'Something went wrong',
                    style: const TextStyle(color: Colors.white),
                  ),
                  TextButton(
                    onPressed: () =>
                        context.read<ReelsBloc>().add(const FetchInitialReels()),
                    child: const Text('Retry',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          if (state.reels.isEmpty) {
            return const Center(
              child: Text('No reels found',
                  style: TextStyle(color: Colors.white)),
            );
          }

          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: state.reels.length + (state.hasMore ? 1 : 0),
            onPageChanged: (index) =>
                context.read<ReelsBloc>().add(ChangeReelIndex(index)),
            itemBuilder: (context, index) {
              if (index >= state.reels.length) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              final reel = state.reels[index];
              return ReelItem(
                key: ValueKey(reel.id),
                reel: reel,
                isActive: state.currentIndex == index,
                onLike: () =>
                    context.read<ReelsBloc>().add(ToggleLike(reel.id)),
              );
            },
          );
        },
      ),
    );
  }
}