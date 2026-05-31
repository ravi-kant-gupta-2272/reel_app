import 'package:equatable/equatable.dart';
import 'package:reel_app/core/models/reel_model.dart';

enum ReelsStatus { initial, loading, success, failure }

class ReelsState extends Equatable {
  final List<ReelModel> reels;
  final ReelsStatus status;
  final bool hasMore;
  final int currentIndex;
  final String? errorMessage;

  const ReelsState({
    this.reels = const [],
    this.status = ReelsStatus.initial,
    this.hasMore = true,
    this.currentIndex = 0,
    this.errorMessage,
  });

  ReelsState copyWith({
    List<ReelModel>? reels,
    ReelsStatus? status,
    bool? hasMore,
    int? currentIndex,
    String? errorMessage,
  }) {
    return ReelsState(
      reels: reels ?? this.reels,
      status: status ?? this.status,
      hasMore: hasMore ?? this.hasMore,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [reels, status, hasMore, currentIndex, errorMessage];
}