// import 'package:efuelsoft/Screens/AdminDashboard.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';

// /**
//  * class Route Provider
//  * Created On 12th June 2024
//  * Copy right @Ksnalabs
//  * this provider will help to navigate to different screen...
//  **/

// final routerProvider = Provider<GoRouter>((ref) {
//   final auth = ref.watch(authProvider);

//   return GoRouter(
//     routes: [
//       GoRoute(
//         path: '/',
//         builder: (context, state) => DashboardScreen(),
//       ),
//       GoRoute(
//         path: '/dashboard',
//         builder: (context, state) => auth ? DashboardScreen() : DashboardScreen(),
//       ),
//     ],
//   );
// });
