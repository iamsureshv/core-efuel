import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DropdownNotifier extends StateNotifier<DropdownData?> {
  final Ref ref;

  DropdownNotifier(this.ref) : super(null);

  Future<void> fetchDropdownData() async {
    // final networkConnected = ref.watch(networkProvider);

    // if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider); // Read LoginService

      String url = '${NetworkUrl.BASE_URL}efuel/dropdown';
      Utils.printLog("URL ::::::::::::: $url");

      state = await loginService.getAllDropdownServices(url);
    } catch (e) {
      Utils.printLog('Error in fetching dropdown data: $e');
      throw ('Failed to load dropdown data');
    }
    // } else {
    //   throw (StringsUtil.NO_CONNECTION_TEXT);
    // }
  }
}

// Riverpod Provider for DropdownNotifier
final dropdownProvider = StateNotifierProvider<DropdownNotifier, DropdownData?>(
  (ref) => DropdownNotifier(ref),
);
// class DropdownNotifier extends StateNotifier<DropdownData?> {
//   final Ref ref; // Store ref as an instance variable

//   DropdownNotifier(this.ref) : super(null);

//   Future<void> fetchDropdownData() async {
//     final networkConnected = ref.watch(networkProvider); // Read network state
//     if (networkConnected) {
//       try {
//         var loginService = ref.read(loginApiProvider); // Read login service

//         String url = '${NetworkUrl.BASE_URL}efuel/dropdown';
//         Utils.printLog("URL ::::::::::::: $url");

//         state = await loginService.getAllDropdownServices(url);
//       } catch (e) {
//         Utils.printLog('Error in Shift List: $e');
//         throw ('Failed to load customer list');
//       }
//     } else {
//       throw (StringsUtil.NO_CONNECTION_TEXT);
//     }
//   }
// }

// // Riverpod Provider
// final dropdownProvider = StateNotifierProvider<DropdownNotifier, DropdownData?>(
//   (ref) => DropdownNotifier(ref),
// );
// class DropdownNotifier extends StateNotifier<DropdownData?> {
//   DropdownNotifier(ref) : super(null);

//   Future<void> fetchDropdownData() async {
//     final networkConnected = ref.watch(networkProvider);
//     if (networkConnected) {
//       try {
//         var loginService = ref.read(loginApiProvider);

//         String url = '${NetworkUrl.BASE_URL}efuel/dropdown';
//         Utils.printLog(" url ::::::::::::: $url");

//         state = await loginService.getAllDropdownServices(url);
//       } catch (e) {
//         Utils.printLog('Error in Shift List: $e');
//         throw ('Failed to load customer list');
//       }
//     } else {
//       throw (StringsUtil.NO_CONNECTION_TEXT);
//     }
//   }
// }

// // Riverpod Provider
// final dropdownProvider = StateNotifierProvider<DropdownNotifier, DropdownData?>(
//   (ref) => DropdownNotifier(ref),
// );
