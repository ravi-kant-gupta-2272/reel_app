import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reel_app/core/models/reel_model.dart';
import 'package:reel_app/core/services/firestore_service.dart';
import 'package:reel_app/core/services/video_cache_service.dart';

import 'reels_event.dart';
import 'reels_state.dart';

class ReelsBloc extends Bloc<ReelsEvent, ReelsState> {
  final FirestoreService _firestoreService = FirestoreService();
  final VideoCacheService _cacheService = VideoCacheService();

  DocumentSnapshot? _lastDocument;

  ReelsBloc() : super(const ReelsState()) {
    on<FetchInitialReels>(_onFetchInitial);
    on<FetchMoreReels>(_onFetchMore);
    on<ChangeReelIndex>(_onChangeIndex);
    on<ToggleLike>(_onToggleLike);
  }

  Future<void> _onFetchInitial(
    FetchInitialReels event,
    Emitter<ReelsState> emit,
  ) async {
    emit(state.copyWith(status: ReelsStatus.loading));
    try {
      _lastDocument = null;
      final reels = await _firestoreService.fetchReels();
      _preloadAhead(reels, 0);
      emit(state.copyWith(
        status: ReelsStatus.success,
        reels: reels,
        hasMore: reels.length == 20,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReelsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onFetchMore(
    FetchMoreReels event,
    Emitter<ReelsState> emit,
  ) async {
    if (!state.hasMore || state.status == ReelsStatus.loading) return;
    emit(state.copyWith(status: ReelsStatus.loading));
    try {
      final more = await _firestoreService.fetchReels(
        lastDocument: _lastDocument,
      );
      final updated = List<ReelModel>.from(state.reels)..addAll(more);
      emit(state.copyWith(
        status: ReelsStatus.success,
        reels: updated,
        hasMore: more.length == 10,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ReelsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onChangeIndex(
    ChangeReelIndex event,
    Emitter<ReelsState> emit,
  ) {
    emit(state.copyWith(currentIndex: event.index));
    _preloadAhead(state.reels, event.index);

    // Load more when near the end
    if (event.index >= state.reels.length - 3 && state.hasMore) {
      add(const FetchMoreReels());
    }
  }

  Future<void> _onToggleLike(
    ToggleLike event,
    Emitter<ReelsState> emit,
  ) async {
    await _firestoreService.likesReel(event.reelId);

    final updatedReels = state.reels.map((reel) {
      if (reel.id == event.reelId) {
        return ReelModel(
          id: reel.id,
          videoUrl: reel.videoUrl,
          username: reel.username,
          caption: reel.caption,
          likes: reel.likes + 1,
          // avatarUrl: reel.avatarUrl,
          // songName: reel.songName,
          // createdAt: reel.createdAt,
        );
      }
      return reel;
    }).toList();

    emit(state.copyWith(reels: updatedReels));
  }

  void _preloadAhead(List<ReelModel> reels, int currentIndex) {
    final end = (currentIndex + 4).clamp(0, reels.length);
    final urls = reels.sublist(currentIndex, end).map((r) => r.videoUrl).toList();
    _cacheService.preloadVideos(urls);
  }
}