import 'package:efuelsoft/model/login_model.dart';
import 'package:efuelsoft/provider/common_Provider/LoginProvider/login_notifier.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loginNotifierProvider = ChangeNotifierProvider((ref) => LoginState());

final loginDetailProvider =
    FutureProvider.family<Login, LoginUser>((ref, params) async {
  final apiService = ref.watch(loginApiProvider);
  var responseData = await apiService.loginUser(
      "${NetworkUrl.BASE_URL}efuel/auth/login",
      {
        "emailOrMobile": params.email,
        "password": params.password,
        "deviceId": params.deviceId
      },
      "Login");
  Utils.printLog("Response From Provider $responseData");
  if (responseData != null) {
    return responseData;
  } else {
    throw Exception();
  }
});

class LoginUser {
  final String email;
  final String password;
  final String deviceId;

  LoginUser(
      {required this.email, required this.password, required this.deviceId});
}
