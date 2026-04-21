import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/radio_program.dart';

enum PlayerStatus {
  idle,
  loading,
  buffering,
  playing,
  paused,
  completed,
  error,
}

/// State of the global radio player.
class RadioPlayerState {
  const RadioPlayerState({
    this.currentProgram,
    this.playlist = const [],
    this.currentIndex = 0,
    this.status = PlayerStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.bufferedPosition = Duration.zero,
    this.playbackSpeed = 1.0,
    this.isLiveMode = false,
    this.errorMessage,
  });

  final RadioProgram? currentProgram;
  final List<RadioProgram> playlist;
  final int currentIndex;
  final PlayerStatus status;
  final Duration position;
  final Duration duration;
  final Duration bufferedPosition;
  final double playbackSpeed;
  final bool isLiveMode;
  final String? errorMessage;

  bool get isPlaying => status == PlayerStatus.playing;
  bool get hasNext => currentIndex < playlist.length - 1;
  bool get hasPrevious => currentIndex > 0;
  bool get isActive => status != PlayerStatus.idle;

  RadioPlayerState copyWith({
    RadioProgram? currentProgram,
    List<RadioProgram>? playlist,
    int? currentIndex,
    PlayerStatus? status,
    Duration? position,
    Duration? duration,
    Duration? bufferedPosition,
    double? playbackSpeed,
    bool? isLiveMode,
    String? errorMessage,
    bool clearError = false,
    bool clearProgram = false,
  }) {
    return RadioPlayerState(
      currentProgram: clearProgram ? null : (currentProgram ?? this.currentProgram),
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      bufferedPosition: bufferedPosition ?? this.bufferedPosition,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isLiveMode: isLiveMode ?? this.isLiveMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Wraps [AudioPlayer] for radio playback with playlist support.
///
/// This is a global singleton — lives for the entire app lifetime.
class AudioPlayerService {
  AudioPlayerService() {
    _listenToPlayerState();
  }

  final AudioPlayer _player = AudioPlayer();
  final _stateController = StreamController<RadioPlayerState>.broadcast();

  RadioPlayerState _state = const RadioPlayerState();

  RadioPlayerState get state => _state;
  Stream<RadioPlayerState> get stateStream => _stateController.stream;

  void _emit(RadioPlayerState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  void _listenToPlayerState() {
    // Player state (playing/paused/etc)
    _player.playerStateStream.listen((playerState) {
      final status = switch (playerState.processingState) {
        ProcessingState.idle => PlayerStatus.idle,
        ProcessingState.loading => PlayerStatus.loading,
        ProcessingState.buffering => PlayerStatus.buffering,
        ProcessingState.ready =>
          playerState.playing ? PlayerStatus.playing : PlayerStatus.paused,
        ProcessingState.completed => PlayerStatus.completed,
      };

      _emit(_state.copyWith(status: status));

      // Auto-play next on completion
      if (status == PlayerStatus.completed && _state.hasNext) {
        skipNext();
      }
    });

    // Position updates
    _player.positionStream.listen((pos) {
      _emit(_state.copyWith(position: pos));
    });

    // Duration updates
    _player.durationStream.listen((dur) {
      if (dur != null) {
        _emit(_state.copyWith(duration: dur));
      }
    });

    // Buffered position
    _player.bufferedPositionStream.listen((buf) {
      _emit(_state.copyWith(bufferedPosition: buf));
    });
  }

  /// Start playing a program within a playlist.
  Future<void> playProgram(
    RadioProgram program, {
    List<RadioProgram>? playlist,
    int startIndex = 0,
    Duration? startPosition,
  }) async {
    final programs = playlist ?? [program];
    final index = playlist != null ? startIndex : 0;

    _emit(_state.copyWith(
      currentProgram: program,
      playlist: programs,
      currentIndex: index,
      status: PlayerStatus.loading,
      position: Duration.zero,
      isLiveMode: false,
      clearError: true,
    ));

    try {
      await _player.setUrl(program.mp3Url);
      if (startPosition != null) {
        await _player.seek(startPosition);
      }
      await _player.play();
    } on Exception catch (e) {
      debugPrint('AudioPlayerService error: $e');
      _emit(_state.copyWith(
        status: PlayerStatus.error,
        errorMessage: '音檔無法播放',
      ));
    }
  }

  Future<void> play() => _player.play();

  Future<void> pause() => _player.pause();

  Future<void> togglePlayPause() {
    return _player.playing ? pause() : play();
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> seekForward({Duration amount = const Duration(seconds: 15)}) {
    final target = _state.position + amount;
    final clamped = target > _state.duration ? _state.duration : target;
    return seek(clamped);
  }

  Future<void> seekBackward({Duration amount = const Duration(seconds: 15)}) {
    final target = _state.position - amount;
    final clamped = target < Duration.zero ? Duration.zero : target;
    return seek(clamped);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _emit(_state.copyWith(playbackSpeed: speed));
  }

  Future<void> skipNext() async {
    if (!_state.hasNext) return;
    final nextIndex = _state.currentIndex + 1;
    final nextProgram = _state.playlist[nextIndex];
    _emit(_state.copyWith(currentIndex: nextIndex));
    await playProgram(
      nextProgram,
      playlist: _state.playlist,
      startIndex: nextIndex,
    );
  }

  Future<void> skipPrevious() async {
    // If more than 3 seconds in, restart current track
    if (_state.position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    if (!_state.hasPrevious) return;
    final prevIndex = _state.currentIndex - 1;
    final prevProgram = _state.playlist[prevIndex];
    _emit(_state.copyWith(currentIndex: prevIndex));
    await playProgram(
      prevProgram,
      playlist: _state.playlist,
      startIndex: prevIndex,
    );
  }

  Future<void> stop() async {
    await _player.stop();
    _emit(const RadioPlayerState());
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _stateController.close();
  }
}
