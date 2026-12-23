import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static const String topic = 'new_posts';
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static Future<void> init() async {
    if (kIsWeb) return;
    await _fcm.requestPermission();
    await _fcm.subscribeToTopic(topic);
  }

  static Future<void> stop() async {
    if (kIsWeb) return;
    await _fcm.unsubscribeFromTopic(topic);
  }
}