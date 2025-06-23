import 'dart:convert';

import 'package:efuelsoft/model/login_model.dart';
import 'package:efuelsoft/provider/common_Provider/LoginProvider/login_notifier.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginNotifierProvider = ChangeNotifierProvider((ref) => LoginState());

final loginDetailProvider =
    FutureProvider.family<Login, Map<String, dynamic>>((ref, params) async {
  final apiService = ref.watch(loginApiProvider);

  final body = params['jsonData'] is Map<String, dynamic>
      ? params['jsonData']
      : <String, dynamic>{};

  Utils.printLog("body ::::::::::::: $body");

  try {
    String partUrl = params['url'] ?? '';

    String url = '${NetworkUrl.BASE_URL}$partUrl';
    Utils.printLog("url ::::::::::::: $url");
    var responseData = await apiService.loginUser(
      url,
      json.encode(body),
    );

    return responseData;
  } catch (e) {
    Utils.printLog('Error in login : $e');
    throw ('Failed to login user');
  }
});

class LoginUser {
  final String email;
  final String password;
  final String deviceId;

  LoginUser(
      {required this.email, required this.password, required this.deviceId});
}
