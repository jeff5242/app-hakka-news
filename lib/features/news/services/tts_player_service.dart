import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

enum TtsStatus { idle, loading, playing, paused, error }

class TtsPlayerState {
  const TtsPlayerState({
    this.status = TtsStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  final TtsStatus status;
  final Duration position;
  final Duration duration;
  final String? errorMessage;

  bool get isPlaying => status == TtsStatus.playing;
  bool get isActive => status != TtsStatus.idle;

  TtsPlayerState copyWith({
    TtsStatus? status,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TtsPlayerState(
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Separate audio player for TTS playback.
///
/// - Independent from [AudioPlayerService] (radio)
/// - Does NOT support background playback (stops when leaving detail page)
/// - Mutual exclusion with radio is handled by [AudioConflictManager]
class TtsPlayerService {
  TtsPlayerService();

  final AudioPlayer _player = AudioPlayer();
  final _stateController = StreamController<TtsPlayerState>.broadcast();

  TtsPlayerState _state = const TtsPlayerState();

  TtsPlayerState get state => _state;
  Stream<TtsPlayerState> get stateStream => _stateController.stream;

  /// Callback invoked when TTS starts playing — used by conflict manager.
  VoidCallback? onPlaybackStarted;

  void _emit(TtsPlayerState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  Future<void> init() async {
    _player.playerStateStream.listen((ps) {
      final status = switch (ps.processingState) {
        ProcessingState.idle => TtsStatus.idle,
        ProcessingState.loading => TtsStatus.loading,
        ProcessingState.buffering => TtsStatus.loading,
        ProcessingState.ready =>
          ps.playing ? TtsStatus.playing : TtsStatus.paused,
        ProcessingState.completed => TtsStatus.idle,
      };
      _emit(_state.copyWith(status: status));
    });

    _player.positionStream.listen((pos) {
      _emit(_state.copyWith(position: pos));
    });

    _player.durationStream.listen((dur) {
      if (dur != null) {
        _emit(_state.copyWith(duration: dur));
      }
    });
  }

  Future<void> play(String url) async {
    _emit(_state.copyWith(status: TtsStatus.loading, clearError: true));
    onPlaybackStarted?.call();

    try {
      await _player.setUrl(url);
      await _player.play();
    } on Exception catch (e) {
      debugPrint('TTS play error: $e');
      _emit(_state.copyWith(
        status: TtsStatus.error,
        errorMessage: '此文章暫無語音版本',
      ));
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> resume() => _player.play();

  Future<void> togglePlayPause() {
    return _player.playing ? pause() : resume();
  }

  Future<void> stop() async {
    await _player.stop();
    _emit(const TtsPlayerState());
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _stateController.close();
  }
}
