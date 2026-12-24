import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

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
   static const String _workerUrl =
  'https://foodshare-notify.d20231106358.workers.dev';

  static Future<void> announcePost(String postId) async {
    if (kIsWeb) return;
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) return;

      final res = await http.post(
        Uri.parse(_workerUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'postId': postId}),
      );
      debugPrint('announcePost: ${res.statusCode} ${res.body}');
    } catch (e) {
      debugPrint('announcePost error: $e');
    }
  }
}