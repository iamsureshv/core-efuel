import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/approved_request_list_model.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/credit_customer_list_model.dart';
import 'package:efuelsoft/model/getCredit_Details_Model.dart';
import 'package:efuelsoft/model/pending_approval_list_model.dart';
import 'package:efuelsoft/model/shift_add_and_delete_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_leave_and_pending_model.dart';
import 'package:efuelsoft/model/view_shift_detail_model.dart';
import 'package:efuelsoft/provider/provider_details.dart';
import 'package:efuelsoft/service/service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey(debugLabel: "Main Navigator");

String routeToGo = '/';

/**
 * @param  params
 * login
 *       After getting params ,it will send the params and url to the service method
 *       @return  Login
 *       it will return data what  service method  is returing after successfull call to api
 *       the data returns as data like login model class,storing in login model class
 * */

final deleteDoctorProvider =
    FutureProvider.family<ShiftStartAndEndModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var body = params['jsonData'] as Map<String, dynamic>;
      String endPointName = params['endPointName'];
      String requestType = params['request_type'];
      String source = params['source'];
      String requestKeyName = "";
      String fileKeyName = "";
      File selectedFile = File("");

      String url = '';

      var responseData = await loginService.remove(
          url, requestKeyName, body, fileKeyName, selectedFile);
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getShiftLitProvider =
    FutureProvider.family<List<AttendancesModel>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      final selectedFilter = ref.watch(selectedFilterProvider);
      final selectedStatus = ref.watch(selectedStatusProvider);

      Utils.printLog("Selected Filter $selectedFilter");
      String currentYear = DateTime.now().year.toString();

      String formattedFilter = "$selectedFilter-$currentYear";

      print("Selected Filter $formattedFilter");

      var params = {
        'userId': NetworkUrl.USER_ID,
        if (selectedStatus.isNotEmpty) 'status': selectedStatus,
        if (selectedFilter.isNotEmpty) "month": formattedFilter
      };

      String queryString = Uri(queryParameters: params).query;
      String url = '${NetworkUrl.BASE_URL}efuel/attendance?$queryString';
      // var responseData;
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<AttendancesModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => AttendancesModel.fromJson(json));
      } else {
        return await loginService.getShiftDataServices(url);
        // Utils.printLog("Responce Body ::::::::::::: $url");
      }
      //  responseData;
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw ('Failed to load shift list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCreditCustomerListProvider =
    FutureProvider.family<List<CreditApprovalListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
    if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<CreditApprovalListModel>(
            'credit_customer_list.json',
            'credit_customer_list',
            (json) => CreditApprovalListModel.fromJson(json));
      } else
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // final selectedFilter = ref.watch(selectedFilterProvider);
      // final selectedStatus = ref.watch(selectedStatusProvider);

      // Utils.printLog("Selected Filter $selectedFilter");
      // String currentYear = DateTime.now().year.toString();

      // String formattedFilter = "$selectedFilter-$currentYear";

      // print("Selected Filter $formattedFilter");

      // var params = {
      //   'userId': NetworkUrl.USER_ID,
      //   if (selectedStatus.isNotEmpty) 'status': selectedStatus,
      //   if (selectedFilter.isNotEmpty) "month": formattedFilter
      // };

      // String queryString = Uri(queryParameters: params).query;
      final serachWord=ref.watch(selectedsearchData);
      String url = '${NetworkUrl.BASE_URL}efuel/search?name=$serachWord';
      Utils.printLog(" url ::::::::::::: $url");
      // var responseData;
    
      //else {
        return await loginService.getCreditListServices(url);
      // }
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApproved_request_list_Provider =
    FutureProvider.family<List<ApprovedRequestListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url = '${NetworkUrl.BASE_URL}efuel/approved';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<ApprovedRequestListModel>(
            'stubdata.json',
            'Approved_request_list',
            (json) => ApprovedRequestListModel.fromJson(json));
      } else {
        return await loginService.getApprovedrequestlistServices(url);
      }
      //  responseData;
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw ('Failed to load shift list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApprovalListProvider =
    FutureProvider.family<List<PendingApprovalListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url = '${NetworkUrl.BASE_URL}efuel/getpendingleaves';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<PendingApprovalListModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => PendingApprovalListModel.fromJson(json));
      } else {
        return await loginService.getApprovalDataServices(url);
      }
      //  responseData;
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw ('Failed to load shift list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});
final getCreditApprovalListProvider =
    FutureProvider.family<List<CreditApprovalListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url = '${NetworkUrl.BASE_URL}efuel/search?name=';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<CreditApprovalListModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => CreditApprovalListModel.fromJson(json));
      } else {
        return await loginService.getCreditApprovalDataServices(url);
      }
      //  responseData;
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw ('Failed to load shift list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});
// String formatDateTime(String inputDate) {
//   try {
//     DateTime parsedDate = DateTime.parse(inputDate.replaceAll("+", " "));
//     return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
//   } catch (e) {
//     return inputDate; // Return original if parsing fails
//   }
// }

final viewShiftListProvider =
    FutureProvider.family<List<ViewShiftDataModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  // Decode the string back to a map
  Map<String, dynamic> decodedParams = jsonDecode(params);

  String rawStartDate = decodedParams['startDate'] ?? '';
  String rawEndDate = decodedParams['endDate'] ?? '';
  String id = decodedParams['id'] ?? '';

  if (rawStartDate.isEmpty || rawEndDate.isEmpty || id.isEmpty) {
    throw ("Invalid parameters received");
  }

  // Parse the input date
  DateTime startDateTime = DateFormat("dd-MM-yyyy HH:mm").parse(rawStartDate);

  DateTime endDateTime = DateFormat("dd-MM-yyyy HH:mm").parse(rawEndDate);

  // Format the date to "dd-MM-yyyy HH:mm"
  String formattedStartDate =
      DateFormat("dd-MM-yyyy HH:mm").format(startDateTime);
  String formattedEndDate = DateFormat("dd-MM-yyyy HH:mm").format(endDateTime);

  Utils.printLog("Formatted StartDate: $formattedStartDate");
  Utils.printLog("Formatted EndDate: $formattedEndDate");

  // Construct the URL with formatted dates
  String url =
      '${NetworkUrl.BASE_URL}efuel/present?startDate=$formattedStartDate&endDate=$formattedEndDate&userId=${NetworkUrl.USER_ID}';
  Utils.printLog("URL :::::  $url");
  if(NetworkUrl.STUB_DATA){
   return Utils.loadJsonData<ViewShiftDataModel>(
            'stubdata.json',
            'view_present_shift_list',
            (json) => ViewShiftDataModel.fromJson(json));

  }else{
 if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Utils.printLog("get call started==url==$url");

      var responseData = await loginService.viewShiftByIdServices(url);
      Utils.printLog("Response in Provider:::::: $responseData");
      return responseData;
    } catch (e) {
      Utils.printLog('Error in Provider: $e');
      throw ('Failed to fetch data');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
  }
 
});


final getCreditDetailsProvider =
    FutureProvider.family<List<GetCreditDetailsModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  // // Decode the string back to a map
  // Map<String, dynamic> decodedParams = jsonDecode(params);

  // String rawStartDate = decodedParams['id'] ?? '';
  // String rawEndDate = decodedParams['creditId'] ?? '';
  // String id = decodedParams['creditType'] ?? '';

  // if (rawStartDate.isEmpty || rawEndDate.isEmpty || id.isEmpty) {
  //   throw ("Invalid parameters received");
  // }



  // Construct the URL with formatted dates
  String url =
      'http://192.168.1.9:9091/efuel/getcreditdetails?userId=5&creditId=&creditType=Fuel';

  Utils.printLog("URL getcreditdetails :::::  $url");
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Utils.printLog("get call started==url==$url");

      var responseData = await loginService.GetCreditDetailsService(url);
      Utils.printLog("Response in Provider:::::: $responseData");
      return responseData;
    } catch (e) {
      Utils.printLog('Error in Provider: $e');
      throw ('Failed to fetch data');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewLeaveAndPendingListProvider =
    FutureProvider.family<List<ViewLeaveAndPendingModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // Decode the string back to a map
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String rawStartDate = decodedParams['startDate'] ?? '';
      String rawEndDate = decodedParams['endDate'] ?? '';
      String status = decodedParams['status'] ?? '';

      String id = decodedParams['id'] ?? '';

      if (rawStartDate.isEmpty || rawEndDate.isEmpty || id.isEmpty) {
        throw ("Invalid parameters received");
      }

      // Parse the input date
      DateTime startDateTime = DateFormat("dd-MM-yyyy").parse(rawStartDate);

      DateTime endDateTime = DateFormat("dd-MM-yyyy").parse(rawEndDate);

      // Format the date to "dd-MM-yyyy HH:mm"
      String formattedStartDate =
          DateFormat("dd-MM-yyyy").format(startDateTime);
      String formattedEndDate = DateFormat("dd-MM-yyyy").format(endDateTime);

      Utils.printLog("Formatted StartDate: $formattedStartDate");
      Utils.printLog("Formatted EndDate: $formattedEndDate");

      String url =
          '${NetworkUrl.BASE_URL}efuel/leavesbystatus?startDate=$formattedStartDate&userId=${NetworkUrl.USER_ID}&status=$status';

// Append endDate only if status is FULL_DAY
      if (formattedStartDate != formattedEndDate) {
        url += "&endDate=$formattedEndDate";
      }

      Utils.printLog("url ::::::::::::: $url");

      // String url =
      //     '${NetworkUrl.BASE_URL}efuel/leavesByStatus?startDate=$formattedStartDate&userId=${NetworkUrl.USER_ID}&endDate=$formattedEndDate&status=$status';
      // Utils.printLog("url ::::::::::::: $url");
      if(NetworkUrl.STUB_DATA){
             return Utils.loadJsonData<ViewLeaveAndPendingModel>(
            'stubdata.json',
            'pendingList',
            (json) => ViewLeaveAndPendingModel.fromJson(json));
           
      } else{
           var responseData = await loginService.viewLeaveByIdServices(url);
      Utils.printLog("Responce in Provider:::::: $responseData");
      return responseData;
      }
   
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to load leaves');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final leaveShiftRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    var body = params['jsonData'] as Map<String, dynamic>;

    try {
      if (NetworkUrl.STUB_DATA) {
        await addLeaveRequest(body);
        SuccessErrorMessageModel params =
            {'success': "Successfully Added"} as SuccessErrorMessageModel;
        return params;
      } else {
        var loginService = ref.read(loginApiProvider);

        String partUrl = params['url'] ?? '';

        String url = '${NetworkUrl.BASE_URL}$partUrl';
        Utils.printLog("url ::::::::::::: $url");
        var responseData = await loginService.applyLeaveRequestServices(
          url,
          json.encode(body),
        );

        return responseData;
      }
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

// Load JSON from assets and copy it to local storage
Future<File> loadAndCopyJsonToLocalStorage() async {
  final directory = await getApplicationDocumentsDirectory();
  final localFile = File('${directory.path}/attendance.json');

  if (!await localFile.exists()) {
    // Read JSON from assets
    String jsonString = await rootBundle.loadString('assets/attendance.json');

    // Write it to a file in local storage
    await localFile.writeAsString(jsonString);
  }
  return localFile;
}

Future<List<Map<String, dynamic>>> readAttendanceData() async {
  final file = await loadAndCopyJsonToLocalStorage();
  String jsonString = await file.readAsString();
  Map<String, dynamic> jsonData = json.decode(jsonString);
  return List<Map<String, dynamic>>.from(jsonData['attendence']);
}

Future<void> addLeaveRequest(Map<String, dynamic> newLeave) async {
  final file = await loadAndCopyJsonToLocalStorage();

  // Read existing data
  List<Map<String, dynamic>> attendanceData = await readAttendanceData();

  // Add new leave request
  attendanceData.add(newLeave);

  // Write updated JSON back to file
  String updatedJson = json.encode({"attendence": attendanceData});
  await file.writeAsString(updatedJson);
}

final creditCustomerRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = params['jsonData'] as List<Map<String, dynamic>>;
      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.creditCustomerRequestServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateLeaveRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = params['jsonData'] as Map<String, dynamic>;
      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.updatePendingLeaveServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteShiftProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['selectedId'];

      String fileKeyName = "";

      String url = '${NetworkUrl.BASE_URL}efuel/leave?leaveId=$selectedId';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.deleteIdByIdServices(url);
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final approveAndLeaveProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['selectedId'];
      var status = params['status'];
      var remarks = params['remarks'];

      String url = '';
      if (status == "false") {
        url =
            '${NetworkUrl.BASE_URL}efuel/leaveApprove?leaveId=$selectedId&adminId=9&approve=$status&remarks=$remarks';
      } else {
        url =
            '${NetworkUrl.BASE_URL}efuel/leaveApprove?leaveId=$selectedId&adminId=9&approve=$status';
      }

      // String url =
      //     '${NetworkUrl.BASE_URL}efuel/leaveApprove?leaveId=$selectedId&adminId=9&approve=$status&remarks=$remarks';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.approveAndRejectServices(url);
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addAndCloseShiftProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      String fileKeyName = params['filekeyname'];
      var body = params['jsonData'] as Map<String, dynamic>;
      File capturedImage = params['selectedImage'];

      String url = '${NetworkUrl.BASE_URL}$partUrl';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.postFormDataServices(
          url, jsonKeyName, json.encode(body), capturedImage, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw ('Failed to register user');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final networkProvider = StateNotifierProvider<NetworkNotifier, bool>((ref) {
  return NetworkNotifier();
});

/**
 * @param  bool
 *   notifer used for displaying loader  in UI part
 * @return bool
 *      if  return true it will display loader or else it will not display
 * */

final loadingProvider = StateNotifierProvider<LoadingNotifier, bool>((ref) {
  return LoadingNotifier();
});

final alertMessageProvider = StateProvider<String?>((ref) => null);

final authProvider = StateProvider<bool>((ref) => false);

final bottomNavigationProvider = StateProvider<int>((ref) => 0);

final bottomDrawerProvider = StateProvider<bool>((ref) => false);

final selectedFilterProvider = StateProvider.autoDispose<String>((ref) => '');
final selectedStatusProvider = StateProvider.autoDispose<String>((ref) => '');
final selectedsearchData = StateProvider.autoDispose<String>((ref) => '');

// final selectedCreditCustomerProvider =
//     StateProvider.autoDispose<CreditCustomerListModel>((ref) => null);

final selectedCreditCustomerProvider =
    StateProvider<CreditApprovalListModel?>((ref) => null);

final longitudeProvider = StateProvider<double?>((ref) => null);
final latitudeProvider = StateProvider<double?>((ref) => null);

//selected Shift details

final selectedShiftStartDateProvider =
    StateProvider.autoDispose<String>((ref) => '');
final selectedShiftEndDateProvider =
    StateProvider.autoDispose<String>((ref) => '');
