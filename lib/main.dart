import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/Screens/admin/OCR/scann_recepit_screen.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/admin_credit_list.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_report_lists.dart';
import 'package:efuelsoft/Screens/admin/daily_compalince/daily_compalince_list.dart';
import 'package:efuelsoft/Screens/admin/dashboard_reports/dashboard_reports.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/despensing_unit_list.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/add_employe_screen.dart';
import 'package:efuelsoft/Screens/admin/expense/expense_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/sales/view_registered_sales_screen.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_levels_list.dart';
import 'package:efuelsoft/Screens/setup/initials_setup.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';

import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/dispensing_unit_home.dart';
import 'package:efuelsoft/firebase_api.dart';
import 'package:efuelsoft/firebaseoption.dart';
import 'package:efuelsoft/model/login_model.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey(debugLabel: "Main Navigator");
String routeToGo = '/';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
void initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) async {
      print('payload ${response.payload}');
      Map<String, dynamic> payloadMap = response.payload is String
          ? jsonDecode(response.payload as String)
          : response.payload as Map<String, dynamic>;

      String filePath = payloadMap['action'] ?? '';
      print('FILE PATH  $filePath');

      if (filePath.isNotEmpty) {
        bool permissionStatus;
        final deviceInfo = await DeviceInfoPlugin().androidInfo;

        if (deviceInfo.version.sdkInt > 32) {
          permissionStatus = await Permission.photos.request().isGranted;
        } else {
          permissionStatus = await Permission.storage.request().isGranted;
        }
        debugPrint('permission : $permissionStatus');
        final file = File(filePath);
        if (await file.exists() && permissionStatus) {
          Utils.printLog("File exists, attempting to open.");
        } else {
          Utils.printLog("File does not exist at path: $filePath");
        }
      } else {
        Utils.printLog("Invalid file path.");
      }
    },
  );
}

@pragma('vm:entry-point')
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Utils.isiOSDevice) {
    await Firebase.initializeApp();
  } else {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  }
  HttpOverrides.global = MyHttpOverrides();
  FirebaseMessaging.instance.requestPermission();
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission');
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    print('User granted provisional permission');
  } else {
    print('User declined or has not accepted permission');
  }

  FireBaseApi().initNotification();
  HttpOverrides.global = MyHttpOverrides();
  initializeNotifications();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF007A4D),
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(
    ProviderScope(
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
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      if (message.notification != null) {
        print('Notification Title: ${message.notification?.title}');
        print('Notification Body: ${message.notification?.body}');
        _showNotification(
          message.notification!.title,
          message.notification!.body,
        );
      }
    });

    super.initState();
  }

  Future<void> _showNotification(String? title, String? body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails('your_channel_id', 'your_channel_name',
            channelDescription: 'your_channel_description',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: false);

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin
        .show(0, title, body, platformChannelSpecifics, payload: 'item x');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      initialRoute: (routeToGo.isNotEmpty) ? routeToGo : '/',
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => DashboardScreen(),
            );
          case '/main':
            return MaterialPageRoute(
              builder: (_) => LoginScreen(),
            );
          case '/login':
            return MaterialPageRoute(
              builder: (_) => LoginScreen(),
            );

          default:
            return _errorRoute();
        }
      },
    );
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: Constant.CONTAINER_SIZE_150,
                      height: Constant.CONTAINER_SIZE_150,
                      child: Icon(
                        Icons.delete_forever,
                        size: Constant.CONTAINER_SIZE_50,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: Constant.CONTAINER_SIZE_150,
                      height: Constant.CONTAINER_SIZE_150,
                      child: CircularProgressIndicator(
                          strokeWidth: Constant.SIZE_04,
                          value: Constant.SIZE_01),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: Constant.CONTAINER_SIZE_20,
              ),
              // const Text(StringsUtil.PAGE_NOT_FOUND),
              SizedBox(
                height: Constant.CONTAINER_SIZE_10,
              ),
            ],
          ),
        ),
      );
    });
  }
}
