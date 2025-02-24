// import 'dart:convert';
// import 'package:efuelsoft/model/user_model.dart';
// import 'package:efuelsoft/network/ApiCallPresentor.dart';
// import 'package:efuelsoft/utility/network_url.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// /**
//  * class ApiServices and method getUsers
//  * Created On 11th June 2024
//  * Copy right @Ksnalabs
//  * This class act as mediatory between provider and ApiCallPresentor class
//  **/

// class ApiServices {

//   /**
//    *@param
//    *  url
//    *
//    * @return
//    * it wil return response of api ..
//    **/

//   Future<List<Data>> getUsers(String partUrl) async {
//     String url = '${NetworkUrl.baseUrl}api/users?page=2';
//     Future.delayed(const Duration(seconds: 12));
//     ApiCallPresentor presentor = ApiCallPresentor();
//     var response = await presentor.getAPIData(url, "responseType");
//     if (response != null && Utils.isReqSuccess(response)) {
//       var jsonData = await utf8.decoder.bind(response).join();
//       List<Data> userList = (json.decode(jsonData)['data'] as List)
//           .map((item) => Data.fromJson(item))
//           .toList();
//       return userList;
//     } else {
//       throw Exception(StringsUtil.FAILED_TO_UPDATE_TEXT);
//     }
//   }

//   /**
//    *@param
//    *  url, data
//    * data is object
//    * @return
//    * it wil return response(object) of api ..
//    **/

//   Future<Map<String, dynamic>> postUsers(
//       String url, Map<String, dynamic> data) async {
//     String baseUrl = '${NetworkUrl.baseUrl}api/users?page=2';
//     try {
//       final response = await ApiCallPresentor().postLoginRequest(
//           baseUrl, data);

//       if (response != null && response is Map<String, dynamic>) {
//         return response;
//       } else {
//         throw Exception(StringsUtil.FAILED_TO_UPDATE_TEXT);
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }

//   /**
//    *@param
//    *  url, data
//    * data is object
//    * @return
//    * it wil return response(object) of api ..
//    **/

//   Future<Map<String, dynamic>> putUsers(
//       String url, Map<String, dynamic> data) async {
//     String baseUrl = '${NetworkUrl.baseUrl}api/users?page=2';
//     try {
//       final response = await ApiCallPresentor()
//           .putApiRequest(baseUrl, data);
//       if (response != null && response is Map<String, dynamic>) {
//         return response;
//       } else {
//         throw Exception(StringsUtil.FAILED_TO_UPDATE_TEXT);
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }

//   /**
//    *@param
//    *  url, data,key name ,file
//    *  key name param act as key value for file
//    * data is object
//    * @return
//    * it wil return response(object) of api ..
//    **/

//   Future<Map<String, dynamic>> putMultipartApiRequest(
//       String url, Map<String, dynamic> data,keyname,file) async {
//     String baseUrl = '${NetworkUrl.baseUrl}api/users?page=2';

//     try {
//       final response = await ApiCallPresentor()
//           .putMultipartApiRequest(baseUrl, data,keyname, file); // Adjust as per your API structure

//       if (response != null && response is Map<String, dynamic>) {
//         // Handle success or error based on the structure of your API response
//         return response;
//       } else {
//         throw Exception(StringsUtil.FAILED_TO_UPDATE_TEXT);
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }
// }

// final userProvider = Provider<ApiServices>((ref) => ApiServices());
import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/model/leave_request_model.dart';
import 'package:efuelsoft/model/shift_add_and_delete_model.dart';
import 'package:efuelsoft/model/view_shift_detail_model.dart';
import 'package:efuelsoft/network/ApiCallPresentor.dart';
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
  Future<ShiftStartAndEndModel> remove(
      String partUrl,
      String requestDataKeyName,
      Map<String, dynamic> requestData,
      String fileKey,
      File fileName) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.postMultipartAPIData(
        partUrl, requestDataKeyName, requestData, fileKey, fileName);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = ShiftStartAndEndModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<AttendancesModel>> getShiftDataServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var jsonResponse = json.decode(response);
      // var responseData = AttendancesModel.fromJson(jsonResponse);
      // Utils.printLog("Parsed JSON: In Services $responseData");
      List<dynamic> decodedData = json.decode(response);

      // // Map each item to MyPatientListModel
      List<AttendancesModel> responseData =
          decodedData.map((item) => AttendancesModel.fromJson(item)).toList();

      Utils.printLog(
          'Parsed JSON: In Services $responseData'); // Debugging print statement

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewShiftDataModel>> viewShiftByIdServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      // Map each item to MyPatientListModel
      List<ViewShiftDataModel> patientList = decodedData
          .map((item) =>
              ViewShiftDataModel.fromJson(item as Map<String, dynamic>))
          .toList();

      Utils.printLog(
          'Parsed JSON: In Services $patientList'); // Debugging print statement

      return patientList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<LeaveRequestModel> applyLeaveRequestServices(
      String partUrl, requestData) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.postAPIDataPresenter(partUrl, requestData);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = LeaveRequestModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
      // List<dynamic> decodedData = json.decode(response);

      // Map each item to MyPatientListModel
      // List<ViewShiftDataModel> patientList = decodedData
      //     .map((item) =>
      //         ViewShiftDataModel.fromJson(item as Map<String, dynamic>))
      //     .toList();
      // LeaveRequestModel

      // Utils.printLog(
      //     'Parsed JSON: In Services $patientList'); // Debugging print statement

      // return patientList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewShiftDataModel>> deleteIdByIdServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.postUrlAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      // Map each item to MyPatientListModel
      List<ViewShiftDataModel> patientList = decodedData
          .map((item) =>
              ViewShiftDataModel.fromJson(item as Map<String, dynamic>))
          .toList();

      Utils.printLog(
          'Parsed JSON: In Services $patientList'); // Debugging print statement

      return patientList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<ShiftStartAndEndModel> postFormDataServices(String partUrl, keyName,
      requestData, File selfemage, String requestType) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostFileUploadPresenter(
        partUrl, keyName, requestData, selfemage, "selfemage");

    if (response != null) {
      var jsonResponse = json.decode(response);
      ShiftStartAndEndModel responseData =
          ShiftStartAndEndModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }
}

// }

/***
 * Integration with Flutter Riverpod:
 * - The loginApiProvider is a provider from flutter_riverpod, allowing the LoginService to be used in a reactive state management context within a Flutter application.
 */
final loginApiProvider = Provider<LoginService>((ref) => LoginService());
