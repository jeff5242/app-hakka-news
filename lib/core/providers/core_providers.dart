import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/app_api_client.dart';
import '../network/radio_api_client.dart';
import '../network/wp_api_client.dart';

/// WordPress REST API client singleton.
final wpApiClientProvider = Provider<WpApiClient>((ref) {
  return WpApiClient();
});

/// 講客廣播 API client singleton.
final radioApiClientProvider = Provider<RadioApiClient>((ref) {
  return RadioApiClient();
});

/// Self-hosted backend API client singleton.
final appApiClientProvider = Provider<AppApiClient>((ref) {
  return AppApiClient();
});
