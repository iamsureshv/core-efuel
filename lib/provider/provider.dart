import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/model/leave_request_model.dart';
import 'package:efuelsoft/model/shift_add_and_delete_model.dart';
import 'package:efuelsoft/model/view_shift_detail_model.dart';
import 'package:efuelsoft/provider/provider_details.dart';
import 'package:efuelsoft/service/service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      throw Exception('Failed to register user');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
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
      String currentYear = DateTime.now().year.toString(); // Get current year

      String formattedFilter = "$selectedFilter-$currentYear";

      print("Selected Filter $formattedFilter");

      var params = {
        'userId': "4",
        if (selectedStatus.isNotEmpty) 'status': selectedStatus.toUpperCase(),
        if (selectedFilter.isNotEmpty) "month": formattedFilter
      };

      String queryString = Uri(queryParameters: params).query;
      String url = '${NetworkUrl.BASE_URL}efuel/attendance?$queryString';
      // var responseData;
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<AttendancesModel>(
            'attendence', (json) => AttendancesModel.fromJson(json));
      } else {
        return await loginService.getShiftDataServices(url);
        // Utils.printLog("Responce Body ::::::::::::: $url");
      }
      //  responseData;
    } catch (e) {
      Utils.printLog('Error in Shift List: $e');
      throw Exception('Failed to load shift list');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewShiftListProvider =
    FutureProvider.family<List<ViewShiftDataModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url = '${NetworkUrl.BASE_URL}efuel/shiftAndLeave?id=$params';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.viewShiftByIdServices(url);
      Utils.printLog("Responce in Provider:::::: $responseData");
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw Exception('Failed to register user');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final leaveShiftRequestProvider =
    FutureProvider.family<LeaveRequestModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // var selectedId = params['selectedId'];
      var body = params['jsonData'] as Map<String, dynamic>;

      String fileKeyName = "";

      String url = '${NetworkUrl.BASE_URL}efuel/leave';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.applyLeaveRequestServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw Exception('Failed to register user');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteShiftProvider =
    FutureProvider.family<dynamic, Map<String, dynamic>>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['selectedId'];

      String fileKeyName = "";

      String url = '${NetworkUrl.BASE_URL}efuel/deleteById?id=$selectedId';
      Utils.printLog("url ::::::::::::: $url");
      var responseData = await loginService.deleteIdByIdServices(url);
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw Exception('Failed to register user');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addAndCloseShiftProvider =
    FutureProvider.family<ShiftStartAndEndModel, Map<String, dynamic>>(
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
      return responseData;
    } catch (e) {
      Utils.printLog('Error in registrationUserProvider: $e');
      throw Exception('Failed to register user');
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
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

final longitudeProvider = StateProvider<double?>((ref) => null);
final latitudeProvider = StateProvider<double?>((ref) => null);
