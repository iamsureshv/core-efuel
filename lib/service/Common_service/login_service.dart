import 'dart:convert';
import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/model/forgot_password_generator_otp_value.dart';
import 'package:efuelsoft/model/login_model.dart';
import 'package:efuelsoft/network/ApiCallPresentor.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * class LoginService
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 *This class is responsible for handling the login functionality in the application.
 *It sends a network request to an API endpoint to authenticate the user using the provided credentials.
 * Utilizes the ApiCallPresentor class to make the actual network request.Takes a URL (partUrl), request data (credentials), and request type as inputs.
 * Sends the request data to the specified endpoint to perform the login action.

 */

class LoginService {
  // Future<Login> loginUser(String partUrl, Map<String, dynamic> requestData,
  //     String requestType) async {
  //   print("requestData::::::: $requestData");
  //   await Future.delayed(const Duration(seconds: 2));
  //   ApiCallPresentor presenter = ApiCallPresentor();
  //   var response = await presenter.postApiData(
  //       partUrl, requestData, StringsUtil.LOGIN_USER);
  //   if (response!.statusCode == 200) {
  //     var jsonResponse = json.decode(response.body);
  //     var responseData = Login.fromJson(jsonResponse);
  //     Utils.printLog("responseData in Service: $responseData");
  //     return responseData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  // Future<ForgotPasswordOtpGeneratorModel> forgotPasswordOtpValidation(
  //     String partUrl,
  //     Map<String, dynamic> requestData,
  //     String requestType) async {
  //   print("requestData::::::: $requestData");
  //   ApiCallPresentor presenter = ApiCallPresentor();
  //   var response = await presenter.postApiData(
  //       partUrl, requestData, StringsUtil.LOGIN_USER);
  //   if (response!.statusCode == 200) {
  //     var jsonResponse = json.decode(response.body);
  //     var responseData = ForgotPasswordOtpGeneratorModel.fromJson(jsonResponse);
  //     Utils.printLog("responseData in Service: $responseData");
  //     return responseData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  Future<ForgotPasswordOtpGeneratorModel> forgotPassword(
      String partUrl, String requestType) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.asyncPasswordPostFileUpload(
        partUrl, "userData", StringsUtil.REGISTER_USER);
    Utils.printLog("Response Data in Register Service: $response");

    if (response != null) {
      Utils.printLog("responseData in Service: $response");
      try {
        var jsonResponse = json.decode(response);
        var registerResponse =
            ForgotPasswordOtpGeneratorModel.fromJson(jsonResponse);
        return registerResponse;
      } catch (e) {
        Utils.printLog("Failed to decode JSON: $e, response: $response");
        throw Exception('Failed to parse response');
      }
    } else {
      throw Exception('Failed to register user');
    }
  }

  Future<DropdownData> getAllDropdownServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      final data = json.decode(response);
      var dropdownData = DropdownData.fromJson(data);

      return dropdownData;
    } else {
      throw Exception('Failed to load data');
    }
  }
  // getAllDropdownServices(String url) {}
}

/***
 * Integration with Flutter Riverpod:
* - The loginApiProvider is a provider from flutter_riverpod, allowing the LoginService to be used in a reactive state management context within a Flutter application.
*/
final loginApiProvider = Provider<LoginService>((ref) => LoginService());
