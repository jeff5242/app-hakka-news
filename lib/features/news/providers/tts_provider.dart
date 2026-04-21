import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_conflict_manager.dart';
import '../../radio/providers/radio_providers.dart';
import '../services/tts_player_service.dart';

final ttsPlayerServiceProvider = Provider<TtsPlayerService>((ref) {
  final service = TtsPlayerService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final ttsPlayerStateProvider = StreamProvider<TtsPlayerState>((ref) {
  final service = ref.watch(ttsPlayerServiceProvider);
  return service.stateStream;
});

final ttsCurrentStateProvider = Provider<TtsPlayerState>((ref) {
  return ref.watch(ttsPlayerStateProvider).valueOrNull ??
      ref.read(ttsPlayerServiceProvider).state;
});

/// Initializes conflict manager to wire up TTS ↔ Radio mutual exclusion.
final audioConflictManagerProvider = Provider<AudioConflictManager>((ref) {
  return AudioConflictManager(
    radioService: ref.read(audioPlayerServiceProvider),
    ttsService: ref.read(ttsPlayerServiceProvider),
  );
});
