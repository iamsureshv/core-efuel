import 'package:efuelsoft/common/app_imports.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final lastLoginStr =
        await SharedPreferenceUtils.getStringValuesSF("lastLogin");
    // final isSubScribed =
    //     await SharedPreferenceUtils.getBoolValuesSF(StringsUtil.ISSUBCRIBED);
    final isIntialSetup =
        await SharedPreferenceUtils.getBoolValuesSF(StringsUtil.ISINITIALSETUP);
    final isFirstTime =
        await SharedPreferenceUtils.getBoolValuesSF(StringsUtil.ISFIRSTTIME);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    // debugPrint(" [SplashScreen] lastLoginStr: $lastLoginStr");
    // debugPrint(" [SplashScreen] isSubScribed: $isSubScribed");
    // debugPrint(" [SplashScreen] isFirstTime: $isFirstTime");
    // debugPrint(" [SplashScreen] role: $role");


    

    String route = '/login';

    if (lastLoginStr != null) {
      final lastLogin = DateTime.tryParse(lastLoginStr);
      if (lastLogin != null) {
        final now = DateTime.now();
        final difference = now.difference(lastLogin).inDays;
        debugPrint(
            " [SplashScreen] Last login: $lastLogin | Days since: $difference");

        if (difference < 6) {
          if (role == "CUSTOMER_ATTENDANT") {
            route = '/customer';
            debugPrint(" Navigating to CUSTOMER dashboard");
          } else if (role == "SUPER_ADMIN") {
            route = '/super';
            debugPrint(" Navigating to SUPER ADMIN dashboard");
          } else {
            if (isFirstTime == true) {
              route = '/login';
              debugPrint(" First-time login detected → Navigating to Login");
            } else if (isIntialSetup != true &&
                role == StringsUtil.ROLE_ADMIN) {
              route = '/initial';
              debugPrint(" User not subscribed → Navigating to Initial screen");
            } else {
              route = '/admin';
              debugPrint(" Navigating to ADMIN dashboard");
            }
          }
        } else {
          route = '/login';
          debugPrint(" Last login was 6+ days ago → Redirecting to Login");
        }
      } else {
        route = '/login';
        debugPrint(
            " Date parsing failed for lastLoginStr: $lastLoginStr → Redirecting to Login");
      }
    } else {
      route = '/login';
      debugPrint("ℹ No last login found in storage → Redirecting to Login");
    }

    debugPrint(" Final Route: $route");

    // ignore: use_build_context_synchronously
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SvgPicture.asset(
          ImageAndSvgUtils.SPLASH_LOGO_ICON,
          height: Constant.CONTAINER_SIZE_200,
        ),
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }
}
