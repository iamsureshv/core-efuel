import 'package:flutter/material.dart';

// PageRoute createRoute(Widget destination) {
//   return PageRouteBuilder(
//       transitionDuration: const Duration(milliseconds: 500),
//       pageBuilder: (context, animation, secondaryAnimation) => destination,
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         const begin = Offset(0.0, 1.0);
//         const end = Offset.zero;
//         const curve = Curves.easeInOut;

//         final tween =
//             Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//         final offsetAnimation = animation.drive(tween);

//         return SlideTransition(
//           position: offsetAnimation,
//           child: child,
//         );
//       });
// }

// PageRoute createRoute(Widget destination) {
//   return PageRouteBuilder(
//     transitionDuration: const Duration(milliseconds: 500),
//     pageBuilder: (context, animation, secondaryAnimation) => destination,
//     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//       const curve = Curves.easeInOut;
//       final curvedAnimation = CurvedAnimation(parent: animation, curve: curve);

//       return FadeTransition(
//         opacity: curvedAnimation,
//         child: ScaleTransition(
//           scale: Tween<double>(begin: 0.9, end: 1.0).animate(curvedAnimation),
//           child: child,
//         ),
//       );
//     },
//   );
// }

PageRoute createRoute(Widget destination) {
  return PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 500),
    pageBuilder: (context, animation, secondaryAnimation) => destination,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      final tween =
          Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      final offsetAnimation = animation.drive(tween);

      return SlideTransition(
        position: offsetAnimation,
        child: child,
      );
    },
  );
}


// import 'package:flutter/material.dart';

// PageRoute createRoute(Widget destination) {
//   return PageRouteBuilder(
//     pageBuilder: (context, animation, secondaryAnimation) => destination,
//     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//       const begin = Offset(1.0, 0.0);
//       const end = Offset.zero;
//       const curve = Curves.easeInOut;
//       var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//       var offsetAnimation = animation.drive(tween);

//       return SlideTransition(
//         position: offsetAnimation,
//         child: child,
//       );
//     },
//   );
// }