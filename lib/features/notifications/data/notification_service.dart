import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Coordinates FCM and foreground presentation without duplicating messages.
class NotificationService {
  NotificationService(this.messaging, this.local);
  final FirebaseMessaging messaging;
  final FlutterLocalNotificationsPlugin local;
  final _shown = <String>{};
  StreamSubscription<RemoteMessage>? _messages;
  Future<void> initialize({required String? Function() activeChat}) async {
    await local.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings()));
    await local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
            'messages', 'Messages',
            importance: Importance.high));
    _messages = FirebaseMessaging.onMessage.listen((message) {
      final id = message.messageId;
      if (id == null ||
          !_shown.add(id) ||
          activeChat() == message.data['chatId']) return;
      local.show(
          id.hashCode,
          message.notification?.title,
          message.notification?.body,
          const NotificationDetails(
              android: AndroidNotificationDetails('messages', 'Messages',
                  importance: Importance.high, priority: Priority.high),
              iOS: DarwinNotificationDetails()));
    });
  }

  Future<NotificationSettings> requestPermission() =>
      messaging.requestPermission();
  Future<void> dispose() async => _messages?.cancel();
}
