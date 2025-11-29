import 'package:equatable/equatable.dart';

abstract class PlayState extends Equatable {
  const PlayState();
  @override
  List<Object> get props => [];
}

class IniState extends PlayState {}

class LoadingState extends PlayState {}

class ErrorState extends PlayState {
  final String error;
  const ErrorState({required this.error});
  @override
  List<Object> get props => [error];
}

class PlayingState extends PlayState {
  final int currentIndex;
  final Duration duration;
  final Duration position;
  final bool isPlaying;

  final double rate;   // 0.5..2.0
  final double volume; // 0.0..1.0

  const PlayingState({
    required this.currentIndex,
    required this.duration,
    required this.position,
    required this.isPlaying,
    this.rate = 1.0,
    this.volume = 1.0,
  });

  @override
  List<Object> get props =>
      [currentIndex, duration, position, isPlaying, rate, volume];

  PlayingState copy({
    int? currentIndex,
    Duration? duration,
    Duration? position,
    bool? isPlaying,
    double? rate,
    double? volume,
  }) {
    return PlayingState(
      currentIndex: currentIndex ?? this.currentIndex,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      isPlaying: isPlaying ?? this.isPlaying,
      rate: rate ?? this.rate,
      volume: volume ?? this.volume,
    );
  }
}
