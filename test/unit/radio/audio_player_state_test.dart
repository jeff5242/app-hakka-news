import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/radio/domain/radio_program.dart';
import 'package:hakka_news/features/radio/services/audio_player_service.dart';

void main() {
  group('RadioPlayerState', () {
    test('default state is idle with no program', () {
      const state = RadioPlayerState();

      expect(state.status, PlayerStatus.idle);
      expect(state.currentProgram, isNull);
      expect(state.isPlaying, false);
      expect(state.isActive, false);
    });

    test('isPlaying is true when status is playing', () {
      const state = RadioPlayerState(status: PlayerStatus.playing);

      expect(state.isPlaying, true);
      expect(state.isActive, true);
    });

    test('hasNext is true when not at end of playlist', () {
      final state = RadioPlayerState(
        playlist: [_makeProgram(1), _makeProgram(2), _makeProgram(3)],
        currentIndex: 1,
      );

      expect(state.hasNext, true);
      expect(state.hasPrevious, true);
    });

    test('hasNext is false at last item', () {
      final state = RadioPlayerState(
        playlist: [_makeProgram(1), _makeProgram(2)],
        currentIndex: 1,
      );

      expect(state.hasNext, false);
    });

    test('hasPrevious is false at first item', () {
      final state = RadioPlayerState(
        playlist: [_makeProgram(1), _makeProgram(2)],
        currentIndex: 0,
      );

      expect(state.hasPrevious, false);
    });

    test('copyWith preserves fields', () {
      final state = RadioPlayerState(
        status: PlayerStatus.playing,
        playlist: [_makeProgram(1)],
        playbackSpeed: 1.5,
      );
      final next = state.copyWith(position: const Duration(seconds: 30));

      expect(next.status, PlayerStatus.playing);
      expect(next.playbackSpeed, 1.5);
      expect(next.position, const Duration(seconds: 30));
    });

    test('copyWith clearProgram sets currentProgram to null', () {
      final state = RadioPlayerState(
        currentProgram: _makeProgram(1),
      );
      final next = state.copyWith(clearProgram: true);

      expect(next.currentProgram, isNull);
    });
  });

  group('PlayerStatus', () {
    test('isActive is false only for idle', () {
      const idleState = RadioPlayerState(status: PlayerStatus.idle);
      const loadingState = RadioPlayerState(status: PlayerStatus.loading);
      const pausedState = RadioPlayerState(status: PlayerStatus.paused);

      expect(idleState.isActive, false);
      expect(loadingState.isActive, true);
      expect(pausedState.isActive, true);
    });
  });
}

RadioProgram _makeProgram(int id) {
  return RadioProgram(
    id: id,
    title: 'Program $id',
    durationSec: 600,
    coverUrl: 'https://example.com/$id.jpg',
    description: 'Description',
    publishedAt: DateTime.now(),
    mp3Url: 'https://example.com/$id.mp3',
  );
}
