import 'package:efuelsoft/Screens/CommonScreens/splash_screen.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

// 🔑 Navigator key used globally for navigation
final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey(debugLabel: "Main Navigator");

// Route fallback
String routeToGo = '/';

// Local notifications plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// Initialize local notifications
void initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) async {
      PushNotificationDetails.onNotificationTap(response.payload);
    },
  );
}

@pragma('vm:entry-point')
Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  // Firebase init
  if (Firebase.apps.isEmpty) {
    if (Utils.isiOSDevice) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  // Allow self-signed certs (for dev)
  HttpOverrides.global = MyHttpOverrides();

  // Portrait lock
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Init notifications
  initializeNotifications();

  // Request FCM permissions
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    debugPrint('✅ User granted notification permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    debugPrint('⚠️ User granted provisional permission');
  } else {
    debugPrint('❌ User declined notification permission');
  }

  // Status bar color
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Constant.GREEN_PRIMARY,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Background handler
  FirebaseMessaging.onBackgroundMessage(
    PushNotificationDetails.backgroundMessageHandler,
  );

  // Tap when app is in background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('🔔 Notification tapped (background)');
    if (message.data.isNotEmpty) {
      PushNotificationDetails.handleNotification(message);
    }
  });

  // Foreground message
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('📩 Foreground message received');
    if (message.data.isNotEmpty) {
      debugPrint('Title: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      PushNotificationDetails.handleNotification(message);
    }
  });

  FlutterNativeSplash.remove();

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      initialRoute: '/',
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/admin':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
          case '/customer':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/approval':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/expense':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/sales':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/shift':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/leave':
            return MaterialPageRoute(
              builder: (_) => const CustomerAttendentDashboardScreen(),
            );
          case '/notifictions':
            return MaterialPageRoute(
              builder: (_) => const AdminNotificationScreen(),
            );
          case '/super':
            return MaterialPageRoute(
              builder: (_) => const SuperAdminDashboardScreen(),
            );
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}

// import 'package:efuelsoft/Screens/CommonScreens/splash_screen.dart';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/firebase_options.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';

// final GlobalKey<NavigatorState> navigatorKey =
//     GlobalKey(debugLabel: "Main Navigator");
// String routeToGo = '/';

// void initializeNotifications() async {
//   const AndroidInitializationSettings initializationSettingsAndroid =
//       AndroidInitializationSettings('@mipmap/ic_launcher');
//   const InitializationSettings initializationSettings = InitializationSettings(
//     android: initializationSettingsAndroid,
//     iOS: DarwinInitializationSettings(),
//   );

//   await flutterLocalNotificationsPlugin.initialize(
//     initializationSettings,
//     onDidReceiveNotificationResponse: (NotificationResponse response) async {
//       PushNotificationDetails.onNotificationTap(response.payload);
//     },
//   );
// }

// @pragma('vm:entry-point')
// Future<void> main() async {
//    final binding = WidgetsFlutterBinding.ensureInitialized();
//   FlutterNativeSplash.preserve(widgetsBinding: binding);

//   if (Firebase.apps.isEmpty) {
//     if (Utils.isiOSDevice) {
//       await Firebase.initializeApp();
//     } else {
//       await Firebase.initializeApp(
//         options: DefaultFirebaseOptions.currentPlatform,
//       );
//     }
//   }

//   HttpOverrides.global = MyHttpOverrides();

//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//    FirebaseMessaging messaging = FirebaseMessaging.instance;

//   NotificationSettings settings = await messaging.requestPermission(
//     alert: true,
//     announcement: false,
//     badge: true,
//     carPlay: false,
//     criticalAlert: false,
//     provisional: false,
//     sound: true,
//   );

//   if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//     print('User granted permission');
//   } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
//     print('User granted provisional permission');
//   } else {
//     print('User declined or has not accepted permission');
//   }

//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Constant.GREEN_PRIMARY,
//       statusBarIconBrightness: Brightness.light,
//       statusBarBrightness: Brightness.light,
//     ),
//   );

//   FirebaseMessaging.onBackgroundMessage(
//     PushNotificationDetails.backgroundMessageHandler,
//   );

//   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//     print('Notification tapped while app in background');
//     if (message.data.isNotEmpty) {
//       PushNotificationDetails.backgroundMessageHandler(message);
//     }
//   });

//   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//     print('Got a message whilst in the foreground!');
//     if (message.data != null) {
//       print('Notification Title: ${message.notification?.title}');
//       print('Notification Body: ${message.notification?.body}');
//       PushNotificationDetails.backgroundMessageHandler(message);
//     }
//   });

//   FlutterNativeSplash.remove();

//   runApp(
//     const ProviderScope(
//       child: MyApp(),
//     ),
//   );
// }

// class MyHttpOverrides extends HttpOverrides {
//   @override
//   HttpClient createHttpClient(SecurityContext? context) {
//     return super.createHttpClient(context)
//       ..badCertificateCallback =
//           (X509Certificate cert, String host, int port) => true;
//   }
// }

// class MyApp extends ConsumerStatefulWidget {
//   const MyApp({super.key});

//   @override
//   _MyAppState createState() => _MyAppState();
// }

// class _MyAppState extends ConsumerState<MyApp> {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       navigatorKey: navigatorKey,
//       initialRoute: '/',
//       onGenerateRoute: (RouteSettings settings) {
//         switch (settings.name) {
//           case '/':
//             return MaterialPageRoute(builder: (_) => const SplashScreen());
//           case '/login':
//             return MaterialPageRoute(builder: (_) => const LoginScreen());
//           case '/admin':
//             return MaterialPageRoute(builder: (_) => const DashboardScreen());

//           case '/customer':
//             return MaterialPageRoute(
//                 builder: (_) => const CustomerAttendentDashboardScreen());
//           case '/super':
//             return MaterialPageRoute(
//                 builder: (_) => const SuperAdminDashboardScreen());
//           default:
//             return MaterialPageRoute(builder: (_) => const LoginScreen());
//         }
//       },
//     );
//   }
// }
