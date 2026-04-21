import '../../features/news/services/tts_player_service.dart';
import '../../features/radio/services/audio_player_service.dart';

/// Manages mutual exclusion between TTS and Radio playback.
///
/// Rule: starting one automatically pauses/stops the other.
/// - Starting TTS → pause radio
/// - Starting radio → stop TTS
class AudioConflictManager {
  AudioConflictManager({
    required this.radioService,
    required this.ttsService,
  }) {
    _setup();
  }

  final AudioPlayerService radioService;
  final TtsPlayerService ttsService;

  void _setup() {
    // When TTS starts playing → pause radio
    ttsService.onPlaybackStarted = () {
      if (radioService.state.isPlaying) {
        radioService.pause();
      }
    };

    // When radio starts playing → stop TTS
    radioService.stateStream.listen((state) {
      if (state.isPlaying && ttsService.state.isActive) {
        ttsService.stop();
      }
    });
  }
}
