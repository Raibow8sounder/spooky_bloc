import 'package:equatable/equatable.dart';
import 'package:audioplayers/audioplayers.dart';

abstract class PlayerEvents extends Equatable {
  const PlayerEvents();
  @override
  List<Object?> get props => [];
}

class LoadingEvent extends PlayerEvents {
  final int index;
  const LoadingEvent({required this.index});
  @override
  List<Object?> get props => [index];
}

class PlayingEvent extends PlayerEvents {}
class PlayingPauseEvent extends PlayerEvents {}
class NextEvent extends PlayerEvents {}
class PreviousEvent extends PlayerEvents {}

class SeekEvent extends PlayerEvents {
  final Duration position;
  const SeekEvent({required this.position});
  @override
  List<Object?> get props => [position];
}


class PlayerStateUpdated extends PlayerEvents {
  final PlayerState playerState; // de audioplayers
  const PlayerStateUpdated(this.playerState);
  @override
  List<Object?> get props => [playerState];
}
class PositionUpdated extends PlayerEvents {
  final Duration position;
  const PositionUpdated(this.position);
  @override
  List<Object?> get props => [position];
}
class DurationUpdated extends PlayerEvents {
  final Duration duration;
  const DurationUpdated(this.duration);
  @override
  List<Object?> get props => [duration];
}


class SetRateEvent extends PlayerEvents {
  final double rate; // 0.5 .. 2.0
  const SetRateEvent(this.rate);
  @override
  List<Object?> get props => [rate];
}

class SetVolumeEvent extends PlayerEvents {
  final double volume; // 0.0 .. 1.0
  const SetVolumeEvent(this.volume);
  @override
  List<Object?> get props => [volume];
}
