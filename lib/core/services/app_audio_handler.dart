import 'dart:async';

import 'package:audio_service/audio_service.dart';

import '../../features/news/services/tts_player_service.dart';
import '../../features/radio/services/audio_player_service.dart';

enum ActiveService { none, radio, tts }

class AppAudioHandler extends BaseAudioHandler {
  final AudioPlayerService _radioService;
  final TtsPlayerService _ttsService;

  ActiveService _activeService = ActiveService.none;

  AppAudioHandler(this._radioService, this._ttsService) {
    _radioService.stateStream.listen((state) {
      if (state.status == PlayerStatus.loading || state.status == PlayerStatus.playing) {
        _activeService = ActiveService.radio;
      }
      if (_activeService == ActiveService.radio) {
        _broadcastRadioState(state);
      }
    });

    _ttsService.stateStream.listen((state) {
      if (state.status == TtsStatus.loading || state.status == TtsStatus.playing) {
        _activeService = ActiveService.tts;
      }
      if (_activeService == ActiveService.tts) {
        _broadcastTtsState(state);
      }
    });
  }

  void _broadcastRadioState(RadioPlayerState state) {
    final playing = state.status == PlayerStatus.playing;
    final processingState = _mapRadioStatus(state.status);

    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: processingState,
      playing: playing,
      updatePosition: state.position,
      bufferedPosition: state.bufferedPosition,
      speed: state.playbackSpeed,
    ));

    final program = state.currentProgram;
    if (program != null) {
      mediaItem.add(MediaItem(
        id: program.mp3Url,
        title: program.title,
        album: '講客廣播',
        artUri: program.coverUrl.isNotEmpty ? Uri.parse(program.coverUrl) : null,
        duration: state.duration,
      ));
    }
  }

  void _broadcastTtsState(TtsPlayerState state) {
    final playing = state.status == TtsStatus.playing;
    final processingState = _mapTtsStatus(state.status);

    playbackState.add(playbackState.value.copyWith(
      controls: [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
      },
      androidCompactActionIndices: const [0, 1],
      processingState: processingState,
      playing: playing,
      updatePosition: state.position,
      bufferedPosition: Duration.zero,
      speed: 1.0,
    ));

    mediaItem.add(MediaItem(
      id: 'hakka-news-tts',
      title: '客語新聞朗讀',
      album: '客新聞',
      duration: state.duration,
    ));
  }

  AudioProcessingState _mapRadioStatus(PlayerStatus status) {
    switch (status) {
      case PlayerStatus.idle:
        return AudioProcessingState.idle;
      case PlayerStatus.loading:
        return AudioProcessingState.loading;
      case PlayerStatus.buffering:
        return AudioProcessingState.buffering;
      case PlayerStatus.playing:
      case PlayerStatus.paused:
        return AudioProcessingState.ready;
      case PlayerStatus.completed:
        return AudioProcessingState.completed;
      case PlayerStatus.error:
        return AudioProcessingState.error;
    }
  }

  AudioProcessingState _mapTtsStatus(TtsStatus status) {
    switch (status) {
      case TtsStatus.idle:
        return AudioProcessingState.idle;
      case TtsStatus.loading:
        return AudioProcessingState.loading;
      case TtsStatus.playing:
      case TtsStatus.paused:
        return AudioProcessingState.ready;
      case TtsStatus.error:
        return AudioProcessingState.error;
    }
  }

  @override
  Future<void> play() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.play();
    } else if (_activeService == ActiveService.tts) {
      await _ttsService.resume();
    }
  }

  @override
  Future<void> pause() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.pause();
    } else if (_activeService == ActiveService.tts) {
      await _ttsService.pause();
    }
  }

  @override
  Future<void> stop() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.stop();
    } else if (_activeService == ActiveService.tts) {
      await _ttsService.stop();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    if (_activeService == ActiveService.radio) {
      await _radioService.seek(position);
    }
  }

  @override
  Future<void> skipToNext() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.skipNext();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.skipPrevious();
    }
  }

  @override
  Future<void> fastForward() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.seekForward();
    }
  }

  @override
  Future<void> rewind() async {
    if (_activeService == ActiveService.radio) {
      await _radioService.seekBackward();
    }
  }
}
