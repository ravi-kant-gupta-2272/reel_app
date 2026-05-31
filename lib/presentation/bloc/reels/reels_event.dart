import 'package:equatable/equatable.dart';

abstract class ReelsEvent extends Equatable {
  const ReelsEvent();

  @override
  List<Object?> get props => [];
}

class FetchInitialReels extends ReelsEvent {
  const FetchInitialReels();
}

class FetchMoreReels extends ReelsEvent {
  const FetchMoreReels();
}

class ChangeReelIndex extends ReelsEvent {
  final int index;
  const ChangeReelIndex(this.index);

  @override
  List<Object?> get props => [index];
}

class ToggleLike extends ReelsEvent {
  final String reelId;
  const ToggleLike(this.reelId);

  @override
  List<Object?> get props => [reelId];
}