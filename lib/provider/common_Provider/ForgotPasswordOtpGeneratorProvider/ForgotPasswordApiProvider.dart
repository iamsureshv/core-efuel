// import 'package:efuelsoft/model/forgot_password_generator_otp_value.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/service/Common_service/login_service.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// final forgotPasswordOtpValidationProviderProvider = FutureProvider.family<
//     ForgotPasswordOtpGeneratorModel, Map<String, dynamic>>((ref, params) async {
//   final networkConnected = ref.watch(networkProvider);
//   if (networkConnected) {
//     try {
//       var loginService = ref.read(loginApiProvider);

//       var body = params['jsonData'] as Map<String, dynamic>;

//       String otp = params['otp'];

//       Utils.printLog("Otp ${body['otp']}");
//       Utils.printLog("OTP $otp");
//       String url = '';
//       // '${NetworkUrl.baseUrl}validateTheOtp?otp=$otp';
//       var responseData = await loginService.forgotPasswordOtpValidation(
//           url, body, StringsUtil.LOGIN_USER);
//       return responseData;
//     } catch (e) {
//       Utils.printLog('Error in forgotPasswordOtpGeneratorProvider: $e');
//       throw Exception('Failed to register user');
//     }
//   } else {
//     throw Exception('No network connection');
//   }
// });

// final forgotPasswordOtpGeneratorProvider = FutureProvider.family<
//     ForgotPasswordOtpGeneratorModel, Map<String, dynamic>>((ref, params) async {
//   final networkConnected = ref.watch(networkProvider);
//   if (networkConnected) {
//     try {
//       var loginService = ref.read(loginApiProvider);
//       var body = params['jsonData'] as Map<String, dynamic>;
//       String userId = body['userId'];
//       String emailId = body['emailId'];

//       Utils.printLog("Username ${body['userId']}");
//       Utils.printLog("EmailId ${body['emailId']}");

//       String url = '';
//       // '${NetworkUrl.signUpBaseUrl}${NetworkUrl.forgotPasswordURL}?toEmail=nagamma@mailinator.com&subject=emaill&body=emailbody&employeeNo=Na001';
//       // '${NetworkUrl.baseUrl}${NetworkUrl.forgotPasswordUrl}?toEmail=$emailId&subject=Email  validation NBT&body=otp';

//       var responseData = await loginService.forgotPassword(
//         url,
//         StringsUtil.REGISTER_USER,
//       );
//       Utils.printLog("Response in Provider $responseData");

//       return responseData;
//     } catch (e) {
//       Utils.printLog('Error in forgotPasswordOtpGeneratorProvider: $e');
//       throw Exception('Failed to register user');
//     }
//   } else {
//     throw Exception('No network connection');
//   }
// });

// final forgotPasswordResetPasswordProvider = FutureProvider.family<
//     ForgotPasswordOtpGeneratorModel, Map<String, dynamic>>((ref, params) async {
//   final networkConnected = ref.watch(networkProvider);
//   if (networkConnected) {
//     try {
//       var loginService = ref.read(loginApiProvider);
//       String password = params['password'];

//       String url = '';
//       // '${NetworkUrl.baseUrl}updateTheNewPassword?passwordString=$password';
//       var body = params['url'] as Map<String, dynamic>;
//       var responseData = await loginService.forgotPasswordOtpValidation(
//           url, body, StringsUtil.LOGIN_USER);
//       return responseData;
//     } catch (e) {
//       Utils.printLog('Error in forgotPasswordOtpGeneratorProvider: $e');
//       throw Exception('Failed to register user');
//     }
//   } else {
//     throw Exception('No network connection');
//   }
// });
