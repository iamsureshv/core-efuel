// import 'package:school/utility/route_animation.dart';
import 'package:efuelsoft/utility/route_animation.dart';
import 'package:flutter/material.dart';

/**
 * class Navi Util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * Navigations from one screen to another screen .
 * */

class NavUtil {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Navigate to screen without clearing back stack
  static void navigateToPushScreen(BuildContext context, screen) {
    Navigator.of(context).push(createRoute(screen));
  }

  /// Navigate with replacement (replaces current screen)
  static void navigateToWithReplacement(
      BuildContext context, StatefulWidget statefulWidget) {
    Navigator.of(context).pushReplacement(createRoute(statefulWidget));
  }

  /// Clear the current screen
  static void onBackPressed(context) {
    Navigator.of(context).pop();
  }

  /// Clear all previous routes, navigate to a fresh screen (like login)
  static void clearAndNavigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).pushAndRemoveUntil(
      createRoute(screen),
      (Route<dynamic> route) => false, // removes all previous routes
    );
  }
}
