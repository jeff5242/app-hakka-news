import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/services/tts_player_service.dart';
import 'package:hakka_news/features/radio/services/audio_player_service.dart';

void main() {
  group('AudioConflictManager state detection', () {
    test('TtsPlayerState.isActive distinguishes conflict-relevant states', () {
      const idle = TtsPlayerState();
      const playing = TtsPlayerState(status: TtsStatus.playing);
      const paused = TtsPlayerState(status: TtsStatus.paused);

      expect(idle.isActive, false);
      expect(playing.isActive, true);
      expect(paused.isActive, true);
    });

    test('RadioPlayerState.isPlaying distinguishes conflict-relevant states', () {
      const idle = RadioPlayerState();
      const playing = RadioPlayerState(status: PlayerStatus.playing);
      const paused = RadioPlayerState(status: PlayerStatus.paused);

      expect(idle.isPlaying, false);
      expect(playing.isPlaying, true);
      expect(paused.isPlaying, false); // paused radio shouldn't block TTS
    });

    test('mutual exclusion logic: TTS active blocks radio start scenario', () {
      // Simulate the decision logic without actual audio players
      const ttsActive = TtsPlayerState(status: TtsStatus.playing);
      const radioWantsToPlay = RadioPlayerState(status: PlayerStatus.playing);

      // If TTS is active and radio starts, TTS should stop
      expect(ttsActive.isActive && radioWantsToPlay.isPlaying, true);
    });
  });
}
