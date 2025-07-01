import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoadingNotifier extends StateNotifier<bool> {
  LoadingNotifier() : super(false);

  void startLoading() {
    state = true;
  }

  void stopLoading() {
    state = false;
  }
}


class NetworkNotifier extends StateNotifier<bool> {
  NetworkNotifier() : super(false) {
    _checkNetworkStatus();
    Connectivity().onConnectivityChanged.listen((result) {
      _checkNetworkStatus();
    });
  }

  Future<void> _checkNetworkStatus() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        state = true;
      } else {
        state = false;
      }
    } on SocketException catch (_) {
      state = false;
    }
  }

  Future<bool> isNetworkAvailable() async {
    await _checkNetworkStatus();
    return state;
  }
}

// class NetworkNotifier extends StateNotifier<bool> {
//   NetworkNotifier() : super(false) {
//     _checkNetworkStatus();
//     Connectivity().onConnectivityChanged.listen((result) {
//       _checkNetworkStatus();
//     });
//   }

//   Future<void> _checkNetworkStatus() async {
//     try {
//       final result = await InternetAddress.lookup('google.com');
//       if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//         state = true;
//       } else {
//         state = false;
//       }
//     } on SocketException catch (_) {
//       state = false;
//     }
//   }

//   Future<bool> isNetworkAvailable() async {
//     // Ensure the network status is up-to-date
//     await _checkNetworkStatus();
//     return state;
//   }
// }
