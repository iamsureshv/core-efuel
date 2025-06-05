import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// push notitfication start
class PushNotificationDetails {
  final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey(debugLabel: "Main Navigator");
  String routeToGo = '/';
  static Future<void> backgroundMessageHandler(RemoteMessage message) async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: DarwinInitializationSettings(),
    );
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
    if (message.data != null) {
      print("Handling a background message: ${message.data}");

      String action = message.data['action'] ?? '';
      String title = message.data['title'] ?? '';
      String messages = message.data['body'] ?? '';

      Map<String, dynamic> listPayload = {
        'action': action,
        'title': title,
        'body': messages,
      };

      // Create a random notification ID
      int notificationId =
          DateTime.now().millisecondsSinceEpoch.remainder(100000);

      // Define BigTextStyleInformation to show full message
      final BigTextStyleInformation bigTextStyleInformation =
          BigTextStyleInformation(
        messages,
        contentTitle: title,
        summaryText: 'New message',
      );

      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'notification_channel_id',
        'com.ksnalabs.aimems.urgent',
        styleInformation: bigTextStyleInformation,
        sound: const RawResourceAndroidNotificationSound('sound2'),
        playSound: true,
        importance: Importance.max,
        priority: Priority.high,
      );

      const DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails();

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      await flutterLocalNotificationsPlugin.show(
        notificationId,
        title,
        messages,
        platformChannelSpecifics,
        payload: json.encode(listPayload),
      );
    }
  }
}
//Push notiifcation end//