import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/app_audio_handler.dart';
import 'features/news/providers/tts_provider.dart';
import 'features/news/services/tts_player_service.dart';
import 'features/radio/providers/radio_providers.dart';
import 'features/radio/services/audio_player_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final radioService = AudioPlayerService();
  final ttsService = TtsPlayerService();
  await ttsService.init();

  await AudioService.init(
    builder: () => AppAudioHandler(radioService, ttsService),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'tw.milkidea.hakka_news.channel.audio',
      androidNotificationChannelName: '音訊播放',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        audioPlayerServiceProvider.overrideWithValue(radioService),
        ttsPlayerServiceProvider.overrideWithValue(ttsService),
      ],
      child: const HakkaNewsApp(),
    ),
  );
}
