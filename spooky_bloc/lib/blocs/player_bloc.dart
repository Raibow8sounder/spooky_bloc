import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/states/player_states.dart';

class PlayerBloc extends Bloc<PlayerEvents, PlayState> {
  final AudioPlayer audioPlayer;
  final List<AudioItem> canciones;

  StreamSubscription<PlayerState>? _estadoSub;
  StreamSubscription<Duration>? _posicionSub;
  StreamSubscription<Duration>? _duracionSub;
  StreamSubscription<void>? _completeSub;

  PlayerBloc({
    required this.audioPlayer,
    required this.canciones,
  }) : super(IniState()) {
    on<LoadingEvent>(_onLoading);
    on<PlayingEvent>(_onPlay);
    on<PlayingPauseEvent>(_onPlayPause);
    on<NextEvent>(_onNext);
    on<PreviousEvent>(_onPrevious);
    on<SeekEvent>(_onSeek);

    on<SetRateEvent>(_onSetRate);
    on<SetVolumeEvent>(_onSetVolume);

    on<PlayerStateUpdated>(_onPlayerStateUpdated);
    on<PositionUpdated>(_onPositionUpdated);
    on<DurationUpdated>(_onDurationUpdated);

    _setupStreams();
  }

  String _normalizeAsset(String p) => p.startsWith('assets/') ? p.substring(7) : p;

  Future<void> _onLoading(LoadingEvent event, Emitter<PlayState> emit) async {
    try {
      emit(LoadingState());
      await audioPlayer.stop();

      double rate = 1.0, volume = 1.0;
      if (state is PlayingState) {
        rate = (state as PlayingState).rate;
        volume = (state as PlayingState).volume;
      }

      final rawPath = canciones[event.index].assetPath;
      final normPath = _normalizeAsset(rawPath);        

      bool loaded = false;
      try {
        await audioPlayer.setSourceAsset(rawPath);
        loaded = true;
      } catch (_) {}

      if (!loaded) {
        await audioPlayer.setSource(AssetSource(normPath));
        loaded = true;
      }

      await audioPlayer.setPlaybackRate(rate);
      await audioPlayer.setVolume(volume);

      emit(PlayingState(
        currentIndex: event.index,
        duration: Duration.zero,
        position: Duration.zero,
        isPlaying: false,
        rate: rate,
        volume: volume,
      ));

      add(PlayingEvent());

      unawaited(_refreshDurationOnce());
    } catch (e) {
      debugPrint('Loading error: $e');
      emit(const ErrorState(error: 'Error: Audio no cargado'));
    }
  }

  Future<void> _refreshDurationOnce() async {
    try {
      final d = await audioPlayer.getDuration();
      if (d != null && state is PlayingState) {
        final s = state as PlayingState;
        if (d != s.duration) {
          emit(s.copy(duration: d));
        }
      }
    } catch (_) {}
  }

  Future<void> _onPlay(PlayingEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    try {
      await audioPlayer.resume();
      final s = state as PlayingState;

      final d = await audioPlayer.getDuration();
      if (d != null && d != s.duration) {
        emit(s.copy(isPlaying: true, duration: d));
      } else {
        emit(s.copy(isPlaying: true));
      }
    } catch (e) {
      debugPrint('Play error: $e');
      emit(const ErrorState(error: 'Error: Audio no se pudo reproducir'));
    }
  }

  Future<void> _onPlayPause(PlayingPauseEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    try {
      final s = state as PlayingState;
      if (s.isPlaying) {
        await audioPlayer.pause();
        emit(s.copy(isPlaying: false));
      } else {
        await audioPlayer.resume();
        final d = await audioPlayer.getDuration();
        if (d != null && d != s.duration) {
          emit(s.copy(isPlaying: true, duration: d));
        } else {
          emit(s.copy(isPlaying: true));
        }
      }
    } catch (e) {
      debugPrint('Play/Pause error: $e');
      emit(const ErrorState(error: 'Error: No se pudo pausar/reanudar'));
    }
  }

  Future<void> _onNext(NextEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    final s = state as PlayingState;
    final nextIndex = (s.currentIndex + 1) % canciones.length;
    add(LoadingEvent(index: nextIndex));
  }

  Future<void> _onPrevious(PreviousEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    final s = state as PlayingState;
    final prevIndex = (s.currentIndex - 1) < 0 ? canciones.length - 1 : s.currentIndex - 1;
    add(LoadingEvent(index: prevIndex));
  }

  Future<void> _onSeek(SeekEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    try {
      await audioPlayer.seek(event.position);
      final s = state as PlayingState;
      emit(s.copy(position: event.position));
    } catch (e) {
      debugPrint('Seek error: $e');
    }
  }

  Future<void> _onSetRate(SetRateEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    try {
      final rate = (event.rate.clamp(0.5, 2.0) as double);
      await audioPlayer.setPlaybackRate(rate);
      final s = state as PlayingState;
      emit(s.copy(rate: rate));
    } catch (e) {
      debugPrint('SetRate error: $e');
    }
  }

  Future<void> _onSetVolume(SetVolumeEvent event, Emitter<PlayState> emit) async {
    if (state is! PlayingState) return;
    try {
      final volume = (event.volume.clamp(0.0, 1.0) as double);
      await audioPlayer.setVolume(volume);
      final s = state as PlayingState;
      emit(s.copy(volume: volume));
    } catch (e) {
      debugPrint('SetVolume error: $e');
    }
  }

  void _setupStreams() {
    _estadoSub = audioPlayer.onPlayerStateChanged.listen((ps) {
      add(PlayerStateUpdated(ps));
    });
    _posicionSub = audioPlayer.onPositionChanged.listen((pos) {
      add(PositionUpdated(pos));
    });
    _duracionSub = audioPlayer.onDurationChanged.listen((dur) {
      if (dur != Duration.zero) add(DurationUpdated(dur));
    });
    _completeSub = audioPlayer.onPlayerComplete.listen((_) {
      add(NextEvent());
    });
  }

  void _onPlayerStateUpdated(PlayerStateUpdated event, Emitter<PlayState> emit) {
    if (state is! PlayingState) return;
    final s = state as PlayingState;
    final isPlaying = event.playerState == PlayerState.playing;
    emit(s.copy(isPlaying: isPlaying));
  }

  void _onPositionUpdated(PositionUpdated event, Emitter<PlayState> emit) {
    if (state is! PlayingState) return;
    final s = state as PlayingState;
    emit(s.copy(position: event.position));
  }

  void _onDurationUpdated(DurationUpdated event, Emitter<PlayState> emit) {
    if (state is! PlayingState) return;
    final s = state as PlayingState;
    emit(s.copy(duration: event.duration));
  }

  @override
  Future<void> close() async {
    await _estadoSub?.cancel();
    await _posicionSub?.cancel();
    await _duracionSub?.cancel();
    await _completeSub?.cancel();
    return super.close();
  }
}