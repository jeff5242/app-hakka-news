import 'package:flutter/foundation.dart';

/// Feature-flagged push notification service.
///
/// Firebase initialization requires google-services.json / GoogleService-Info.plist.
/// When these are not present, this service operates in stub mode.
const kEnableFirebase = bool.fromEnvironment(
  'ENABLE_FIREBASE',
  defaultValue: false,
);

class PushNotificationService {
  PushNotificationService({
    this.onNotificationTapped,
  });

  /// Callback when user taps a notification — receives the payload data.
  final void Function(Map<String, dynamic> payload)? onNotificationTapped;

  Future<void> initialize() async {
    if (!kEnableFirebase) {
      debugPrint('[Push] Firebase disabled — running in stub mode');
      return;
    }

    // TODO: When Firebase is configured:
    // 1. await Firebase.initializeApp();
    // 2. Request iOS permission
    // 3. Get FCM token
    // 4. Listen to onMessageOpenedApp
    // 5. Check getInitialMessage
    debugPrint('[Push] Firebase initialized');
  }

  Future<String?> getToken() async {
    if (!kEnableFirebase) return null;
    // TODO: return FirebaseMessaging.instance.getToken()
    return null;
  }

  Future<void> subscribeToTopic(String topic) async {
    if (!kEnableFirebase) {
      debugPrint('[Push] Stub subscribe: $topic');
      return;
    }
    // TODO: FirebaseMessaging.instance.subscribeToTopic(topic)
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    if (!kEnableFirebase) {
      debugPrint('[Push] Stub unsubscribe: $topic');
      return;
    }
    // TODO: FirebaseMessaging.instance.unsubscribeFromTopic(topic)
  }
}
