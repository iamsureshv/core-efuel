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

  /**
   * @param BuildContext and Screen name
   *     this method is used to naviagte from one screen to another screen
   *    it will not remove back screens
   *  @return void
   * */
  static void navigateToPushScreen(BuildContext context, screen) {
    Navigator.of(context).push(createRoute(screen));
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (context) => screen),
    // );
  }

  Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!
        .pushNamed(routeName, arguments: arguments);
  }

  /**
   *
   * This method to call stateful widget screen. Which will clear previous screen.
   *   */
  static void navigateToWithReplacement(
      BuildContext context, StatefulWidget statefulWidget) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => statefulWidget,
      ),
    );
  }

  /**
   * This method will clear the current screen or closes the screen.
   * */
  static void onBackPressed(context) {
    Navigator.of(context).pop();
  }

  /** @copyright KSNALabs
   * params context and Screen class name as statefulWidget
   * date - 18-06-2024
   * return navigation
   **/
  static void navigationToWithReplacement(
      BuildContext context, StatefulWidget statefulWidget) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => statefulWidget,
      ),
    );
  }
}
