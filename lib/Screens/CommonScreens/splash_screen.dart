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
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    String route = '/login';

    if (lastLoginStr != null) {
      final lastLogin = DateTime.tryParse(lastLoginStr);
      if (lastLogin != null) {
        final now = DateTime.now();
        final difference = now.difference(lastLogin).inDays;
        if (difference < 6) {
          if (role == "CUSTOMER_ATTENDANT") {
            route = '/customer';
          } else if (role == "SUPER_ADMIN") {
            route = '/super';
          } else {
            route = '/admin';
          }
        }
      }
    }

    // ignore: use_build_context_synchronously
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
          child: SvgPicture.asset(
        ImageAndSvgUtils.LOO,
        height: 200,
      )),
    );
  }

  @override
  void dispose() {
    // Restore status bar when leaving screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }
}
