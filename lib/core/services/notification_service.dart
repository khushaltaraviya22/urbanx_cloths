import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _bgHandler(RemoteMessage message) async {
  debugPrint('Background message: ${message.messageId}');
}

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(_bgHandler);
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    final token = await _fcm.getToken();
    debugPrint('FCM Token: $token');

    FirebaseMessaging.onMessage.listen((msg) {
      debugPrint('Foreground: ${msg.notification?.title}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      debugPrint('Opened from bg: ${msg.data}');
    });
  }

  static Future<String?> getToken() => _fcm.getToken();
  static Future<void> subscribeToTopic(String t) => _fcm.subscribeToTopic(t);
}
