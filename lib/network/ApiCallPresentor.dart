import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:efuelsoft/network/AppDataManager.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/**
 * class ApiCallPresentor
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This class will act as mediator for  service method and  request to the api
 * */

class ApiCallPresentor {
  /**
   * @param url and responseType
   *       from service method we will pass url and responseType to this method it will send the url to apiRequest method where the real call with happen.
   *       it is used for api's of get method
   * @return dynamic
   *         it will return the response of that api
   * */

  Future<dynamic> getAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      return responseBody;
    } else {
      throw Exception("Received null response body");
    }
  }

  Future<Uint8List?> getDownloadAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);

    Utils.printLog('Presentor Response status code: ${response}');

    try {
      // ✅ Correct way to read binary response
      final bytes = await consolidateHttpClientResponseBytes(response);
      return bytes;
    } catch (e) {
      Utils.printLog("Error reading response as bytes: $e");
      return null;
    }
  }

//   Future<Uint8List?> getDownloadAPIData(String url) async {
//   HttpClientResponse response = await appDataManager.apiHelper.apiRequest(url);
//   Utils.printLog('Presentor Response status code: ${response.statusCode}');

//   try {
//     final bytes = await consolidateHttpClientResponseBytes(response);
//     return bytes;
//   } catch (e) {
//     Utils.printLog("Error reading response as bytes: $e");
//     return null;
//   }
// }

  Future<dynamic> postAPIDataPresenter(String url, requestData) async {
    HttpClientResponse response = await appDataManager.apiHelper
        .apiPostRequestBodyRequest(url, requestData);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      // if (responseType == 'json') {
      //   return json.decode(responseBody) as Map<String, dynamic>;
      // } else {
      return responseBody;
      // }
    } else {
      throw Exception("Received null response body");
    }
  }

  Future<dynamic> postUrlAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiPostURLRequest(url);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      // if (responseType == 'json') {
      //   return json.decode(responseBody) as Map<String, dynamic>;
      // } else {
      return responseBody;
      // }
    } else {
      throw Exception("Received null response body");
    }
  }

  Future<dynamic> postDeleteAPIData(String url, requestData) async {
    HttpClientResponse response = await appDataManager.apiHelper
        .apiDeleteURLRequestHelper(url, requestData);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      return responseBody;
    } else {
      throw Exception("Received null response body");
    }
  }

  Future<dynamic> putUrlAPIData(String url, String requestData) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiPutURLRequestHelper(url, requestData);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      // if (responseType == 'json') {
      //   return json.decode(responseBody) as Map<String, dynamic>;
      // } else {
      return responseBody;
      // }
    } else {
      throw Exception("Received null response body");
    }
  }

  Future<dynamic> postMultipartAPIData(String url, String responseType,
      Map<String, dynamic> params, fileName, filePath) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequestPost(url, params);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      if (responseType == 'json') {
        return json.decode(responseBody) as Map<String, dynamic>;
      } else {
        return responseBody;
      }
    } else {
      throw Exception("Received null response body");
    }
  }

  //

  /**
   * @param url, jsonMap and requestType
   *    it is used for post method
   *      After getting params from service method it will send params to apiPostLoginRequest method where actual call will happen
   * @return response(dynmaic)
   *        the data from api...
   * */

  // Future<http.Response?> postApiData(
  //     String url, Map<String, dynamic> jsonMap, String requestType) async {
  //   try {
  //     final response =
  //         await appDataManager.apiHelper.apiPostLoginRequest(url, jsonMap);
  //     Utils.printLog(
  //         "response code ==${response.statusCode}  response==${response.body}");

<<<<<<< Updated upstream
      if (response != null) {
        return response;
      } else {
        var statusCode = response.statusCode;
        if (statusCode == Constant.STATUS_CODE_408)
          throw Exception("Timed out");
        else if (statusCode == Constant.STATUS_CODE_409)
          throw Exception("Network call failed");
      }
    } catch (e) {
      Utils.printLog('Error in postRequest: $e');
      rethrow;
    }
    return null;
  }
=======
  //     if (response != null) {
  //       return response;
  //     } else {
  //       var statusCode = response.statusCode;
  //       if (statusCode == Constant.STATUS_CODE_408)
  //         throw Exception("Timed out");
  //       else if (statusCode == Constant.STATUS_CODE_409)
  //         throw Exception("Network call failed");
  //     }
  //   } catch (e) {
  //     Utils.printLog('Error in postRequest: $e');
  //     rethrow;
  //   }
  // }
>>>>>>> Stashed changes

  Future asyncPasswordPostFileUpload(
      String url, String keyName, String responseType) async {
    Utils.printLog('url :$url ,keyName :$keyName');
    var response = await appDataManager.apiHelper
        .asyncForgotPasswordPostFileUpload(url, keyName);
    print("response in Api Call Presenter===${response.statusCode}");

    if (response != null) {
      Utils.printLog(
          "response code in Api Call Presenter==${response.statusCode}");
      var responseBody = response.body;
      Utils.printLog('ResponseString in Api Call Presenter==$responseBody');
      return responseBody;
    } else {
      Utils.printLog('ResponseString== Error');
    }
  }

  Future asyncPostFileUploadPresenter(String url, keyName, String requestData,
      String fileKeyName, File? file, responceType) async {
    var response = await appDataManager.apiHelper.asyncPostFileUploadHelper(
        url, keyName, requestData, fileKeyName, file);
<<<<<<< Updated upstream
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }

  Future asyncPutFileUploadPresenter(String url, keyName, String requestData,
      String fileKeyName, File? file, responceType) async {
    var response = await appDataManager.apiHelper
        .asyncPutFileUploadHelper(url, keyName, requestData, fileKeyName, file);
=======
>>>>>>> Stashed changes
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }

  Future asyncPostMultipleFileUploadPresenter(
    String url,
    keyName,
    String requestData,
    customerId,
    File? driverImage,
    File? receiptImage,
  ) async {
    var response = await appDataManager.apiHelper
        .asyncPostMultipleFileUploadHelper(
            url, keyName, requestData, customerId, driverImage, receiptImage);
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }

  Future asyncPostMultipleBaseUploadPresenter(
      String url,
      keyName,
      String requestData,
      customerId,
      File? driverImage,
      File? receiptImage,
      String remarks) async {
    var response = await appDataManager.apiHelper.asyncPostMultipleUploadHelper(
        url,
        keyName,
        requestData,
        customerId,
        driverImage,
        receiptImage,
        remarks);
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }

  Future asyncPostMultiplePurchaseUploadPresenter(
    String url,
    String fuelDataKey,
    String fuelDate,
    int petrolPumpID,
<<<<<<< Updated upstream
    String imageKey1,
=======
>>>>>>> Stashed changes
    File? invoicePdf,
    String fuelTypeKey,
    String fuelTypeData,
  ) async {
    var response =
        await appDataManager.apiHelper.asyncPostPurchaseMultipleUploadHelper(
      url,
      fuelDataKey,
      fuelDate,
      petrolPumpID,
<<<<<<< Updated upstream
      imageKey1,
      invoicePdf,
      fuelTypeKey,
      fuelTypeData,
    );
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }

  Future asyncPutMultiplePurchaseUploadPresenter(
    String url,
    String fuelDataKey,
    String fuelDate,
    int petrolPumpID,
    String imageKey1,
    File? invoicePdf,
    String fuelTypeKey,
    String fuelTypeData,
  ) async {
    var response =
        await appDataManager.apiHelper.asyncPutPurchaseMultipleUploadHelper(
      url,
      fuelDataKey,
      fuelDate,
      petrolPumpID,
      imageKey1,
=======
>>>>>>> Stashed changes
      invoicePdf,
      fuelTypeKey,
      fuelTypeData,
    );
    print("response===${response.statusCode}");
    if (response != null) {
      Utils.printLog("response code ==${response.statusCode}");
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      Utils.printLog('ResponseString==$responseString');
      return responseString;
    } else {}
  }
}
