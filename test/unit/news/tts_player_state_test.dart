import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/services/tts_player_service.dart';

void main() {
  group('TtsPlayerState', () {
    test('default state is idle', () {
      const state = TtsPlayerState();

      expect(state.status, TtsStatus.idle);
      expect(state.isPlaying, false);
      expect(state.isActive, false);
    });

    test('isPlaying is true when status is playing', () {
      const state = TtsPlayerState(status: TtsStatus.playing);

      expect(state.isPlaying, true);
      expect(state.isActive, true);
    });

    test('isActive is true for non-idle statuses', () {
      const loading = TtsPlayerState(status: TtsStatus.loading);
      const paused = TtsPlayerState(status: TtsStatus.paused);
      const error = TtsPlayerState(status: TtsStatus.error);

      expect(loading.isActive, true);
      expect(paused.isActive, true);
      expect(error.isActive, true);
    });

    test('copyWith preserves fields', () {
      const state = TtsPlayerState(
        status: TtsStatus.playing,
        position: Duration(seconds: 30),
        duration: Duration(minutes: 5),
      );
      final next = state.copyWith(position: const Duration(seconds: 45));

      expect(next.status, TtsStatus.playing);
      expect(next.position, const Duration(seconds: 45));
      expect(next.duration, const Duration(minutes: 5));
    });

    test('copyWith clearError removes error message', () {
      const state = TtsPlayerState(
        status: TtsStatus.error,
        errorMessage: 'test error',
      );
      final next = state.copyWith(clearError: true);

      expect(next.errorMessage, isNull);
    });
  });
}
