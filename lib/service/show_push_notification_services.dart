import 'dart:convert';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/main.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class PushNotificationDetails {
  // static final GlobalKey<NavigatorState> navigatorKey =
  //     GlobalKey<NavigatorState>();

  /// Foreground/Background/Tapped handler
  static Future<void> handleNotification(RemoteMessage message) async {
    debugPrint("🔔 FCM Data: ${message.data}");
    final action = (message.data['action'] ?? '').toString();
    _navigateBasedOnAction(action);
  }

  /// Background/Terminated notification
  @pragma('vm:entry-point')
  static Future<void> backgroundMessageHandler(RemoteMessage message) async {
    debugPrint("📩 Background Notification Data: ${message.data}");

    final action = (message.data['action'] ?? '').toString();
    final title = message.data['title'] ?? '';
    final body = message.data['body'] ?? '';

    // Local notification payload
    Map<String, dynamic> payload = {
      'action': action,
      'title': title,
      'body': body,
    };

    final androidDetails = AndroidNotificationDetails(
      'notification_channel_id',
      'Efuel Notifications',
      channelDescription: 'App Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      styleInformation: BigTextStyleInformation(body),
    );

    const iOSDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000), // random ID
      title,
      body,
      details,
      payload: json.encode(payload),
    );
  }

  /// Handle tap on local notification
  static Future<void> onNotificationTap(String? payload) async {
    if (payload == null) return;
    final Map<String, dynamic> data = json.decode(payload);
    final action = (data['action'] ?? '').toString();
    _navigateBasedOnAction(action);
  }

  /// 🚀 Navigate to screen based on action
  static void _navigateBasedOnAction(String action) {
    debugPrint("➡️ Navigating with action: $action $navigatorKey");

    // Normalize for comparison
    final normalized = action.trim().toLowerCase();
 Utils.printLog(" normalized :::: Action $normalized");
    switch (normalized) {
      // === Existing routes ===
       case 'logout':
        navigatorKey.currentState?.pushNamed('/login');
      
        break;
      case 'login':
        navigatorKey.currentState?.pushNamed('/login');
        break;
      case 'admin':
        navigatorKey.currentState?.pushNamed('/admin');
        break;
      case 'customer':
        navigatorKey.currentState?.pushNamed('/customer');
        break;
      case 'super':
        navigatorKey.currentState?.pushNamed('/super');
        break;

      // === Credit Module ===
      case 'credit created':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'approved': // credit approve
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;

      // === Advance Salary ===
      case 'advance salary request':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'true': // approved
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'false': // rejected
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;

      // === Expense ===
      case 'dg fuel expense created':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'other expense created':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'expense approved':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'expense rejected':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;

      // === Leave Request ===
      case 'leave request submitted':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'approved': // leave approved
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;
      case 'rejected':
        navigatorKey.currentState?.pushNamed('/notifictions');
        break;

      // Default fallback
      default:
        navigatorKey.currentState?.pushNamed('/');
    }
  }
}

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();

// class PushNotificationDetails {
//   static final GlobalKey<NavigatorState> navigatorKey =
//       GlobalKey<NavigatorState>();

//   /// Foreground/Background/Tapped handler
//   static Future<void> handleNotification(RemoteMessage message) async {
//     debugPrint("🔔 FCM Data: ${message.data}");
//     final action = message.data['action'] ?? '';
//     _navigateBasedOnAction(action);
//   }

//   /// Background/Terminated notification
//   @pragma('vm:entry-point')
//   static Future<void> backgroundMessageHandler(RemoteMessage message) async {
//     debugPrint("📩 Background Notification Data: ${message.data}");

//     final action = message.data['action'] ?? '';
//     final title = message.data['title'] ?? '';
//     final body = message.data['body'] ?? '';

//     // Local notification payload
//     Map<String, dynamic> payload = {
//       'action': action,
//       'title': title,
//       'body': body,
//     };

//     // Notification channel details
//     final androidDetails = AndroidNotificationDetails(
//       'notification_channel_id',
//       'Efuel Notifications',
//       channelDescription: 'App Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       playSound: true,
//       styleInformation: BigTextStyleInformation(body),
//     );

//     const iOSDetails = DarwinNotificationDetails();

//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: iOSDetails,
//     );

//     await flutterLocalNotificationsPlugin.show(
//       DateTime.now().millisecondsSinceEpoch.remainder(100000), // random ID
//       title,
//       body,
//       details,
//       payload: json.encode(payload),
//     );
//   }

//   /// Handle tap on local notification
//   static Future<void> onNotificationTap(String? payload) async {
//     if (payload == null) return;
//     final Map<String, dynamic> data = json.decode(payload);
//     final action = data['action'] ?? '';
//     _navigateBasedOnAction(action);
//   }

//   /// 🚀 Navigate to screen based on action
//   static void _navigateBasedOnAction(String action) {
//     debugPrint("➡️ Navigating with action: $action");

//     switch (action) {
//       case 'login':
//         navigatorKey.currentState?.pushNamed('/login');
//         break;
//       case 'admin':
//         navigatorKey.currentState?.pushNamed('/admin');
//         break;
//       case 'customer':
//         navigatorKey.currentState?.pushNamed('/customer');
//         break;
//       case 'super':
//         navigatorKey.currentState?.pushNamed('/super');
//         break;
//       default:
//         navigatorKey.currentState?.pushNamed('/');
//     }
//   }
// }
