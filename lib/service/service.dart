import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/approved_request_list_model.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/getCredit_Details_Model.dart';
import 'package:efuelsoft/model/pending_approval_list_model.dart';
import 'package:efuelsoft/model/shift_add_and_delete_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_leave_and_pending_model.dart';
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

  Future<List<PendingApprovalListModel>> getApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<PendingApprovalListModel> responseData = decodedData
          .map((item) => PendingApprovalListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ApprovedRequestListModel>> getApprovedrequestlistServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ApprovedRequestListModel> responseData = decodedData
          .map((item) => ApprovedRequestListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<CreditApprovalListModel>> getCreditApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<CreditApprovalListModel> responseData = decodedData
          .map((item) => CreditApprovalListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<AttendancesModel>> getShiftDataServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<AttendancesModel> responseData =
          decodedData.map((item) => AttendancesModel.fromJson(item)).toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  // Future<DropdownData> getAllDropdownServices(String partUrl) async {
  //   ApiCallPresentor presenter = ApiCallPresentor();

  //   var response = await presenter.getAPIData(partUrl);

  //   if (response != null) {
  //     final data = json.decode(response);
  //     var dropdownData = DropdownData.fromJson(data);

  //     return dropdownData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }
// }

  // Future<DropdownData> getAllDropdownServices(String partUrl) async {
  //   ApiCallPresentor presenter = ApiCallPresentor();

  //   var response = await presenter.getAPIData(partUrl);

  //   if (response != null) {
  //     final data = json.decode(response);
  //     var state = DropdownData.fromJson(data);

  //     return state;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  Future<List<CreditApprovalListModel>> getCreditListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<CreditApprovalListModel> responseData = decodedData
          .map((item) => CreditApprovalListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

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

  Future<List<GetCreditDetailsModel>> GetCreditDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<GetCreditDetailsModel> patientList = decodedData
          .map((item) =>
              GetCreditDetailsModel.fromJson(item as Map<String, dynamic>))
          .toList();

      Utils.printLog(
          'Parsed JSON: In Services $patientList'); // Debugging print statement

      return patientList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewLeaveAndPendingModel>> viewLeaveByIdServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);
      // Map each item to MyPatientListModel
      List<ViewLeaveAndPendingModel> patientList = decodedData
          .map((item) =>
              ViewLeaveAndPendingModel.fromJson(item as Map<String, dynamic>))
          .toList();
      Utils.printLog('Parsed JSON: In Services $patientList');

      return patientList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> applyLeaveRequestServices(
      String partUrl, requestData) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postAPIDataPresenter(partUrl, requestData);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> creditCustomerRequestServices(
      String partUrl, requestData) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postAPIDataPresenter(partUrl, requestData);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> deleteIdByIdServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postDeleteAPIData(partUrl);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> approveAndRejectServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.putUrlAPIData(partUrl, '');

    if (response != null) {
      // Decode JSON correctly as a Map
      // Map<String, dynamic> decodedData = json.decode(response);

      // Utils.printLog(
      //     'Parsed JSON: In Services $decodedData'); // Debugging print statement

      // return decodedData;

      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> updatePendingLeaveServices(
      String partUrl, String requestDate) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.putUrlAPIData(partUrl, requestDate);

    if (response != null) {
      // Decode JSON correctly as a Map
      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog(
          'Parsed JSON: In Services $responseData'); // Debugging print statement

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postFormDataServices(String partUrl, keyName,
      requestData, File selfemage, String requestType) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostFileUploadPresenter(
        partUrl, keyName, requestData, selfemage, "selfemage");

    if (response != null) {
      var jsonResponse = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }
}

/***
 * Integration with Flutter Riverpod:
 * - The loginApiProvider is a provider from flutter_riverpod, allowing the LoginService to be used in a reactive state management context within a Flutter application.
 */
final loginApiProvider = Provider<LoginService>((ref) => LoginService());
