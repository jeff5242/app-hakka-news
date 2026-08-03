import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../providers/tts_provider.dart';
import '../../services/tts_player_service.dart';

/// Floating action button for AI TTS playback on news detail page.
class TtsFab extends ConsumerWidget {
  const TtsFab({
    super.key,
    required this.ttsUrl,
  });

  /// The MP3 URL for TTS. If null, button shows "no TTS" message.
  final String? ttsUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ttsUrl == null) return const SizedBox.shrink();

    final ttsState = ref.watch(ttsCurrentStateProvider);
    final service = ref.read(ttsPlayerServiceProvider);

    // Initialize conflict manager (lazy)
    ref.read(audioConflictManagerProvider);

    return FloatingActionButton(
      onPressed: () => _handleTap(context, service, ttsState),
      backgroundColor: AppColors.primary,
      child: _buildIcon(ttsState.status),
    );
  }

  void _handleTap(
    BuildContext context,
    TtsPlayerService service,
    TtsPlayerState state,
  ) {
    switch (state.status) {
      case TtsStatus.idle:
      case TtsStatus.error:
        service.play(ttsUrl!);
      case TtsStatus.playing:
        service.pause();
      case TtsStatus.paused:
        service.resume();
      case TtsStatus.loading:
        break; // Do nothing while loading
    }
  }

  Widget _buildIcon(TtsStatus status) {
    return switch (status) {
      TtsStatus.idle =>
        const Icon(Icons.play_arrow_rounded, color: Colors.white),
      TtsStatus.loading => const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        ),
      TtsStatus.playing =>
        const Icon(Icons.pause_rounded, color: Colors.white),
      TtsStatus.paused =>
        const Icon(Icons.play_arrow_rounded, color: Colors.white),
      // 錯誤時仍顯示播放鍵，點擊可重試
      TtsStatus.error =>
        const Icon(Icons.play_arrow_rounded, color: Colors.white),
    };
  }
}
