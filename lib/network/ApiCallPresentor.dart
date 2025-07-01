import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/network/AppDataManager.dart';
import 'package:flutter/foundation.dart';

/**
 * class ApiCallPresentor
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This class will act as mediator for  service method and  request to the api
 * */

class ApiCallPresentor {
  // Future<dynamic> getAPIData(String url) async {
  //   HttpClientResponse response =
  //       await appDataManager.apiHelper.apiRequest(url);

  //   Utils.printLog('Presentor Response status code: ${response.statusCode}');
  //   var responseBody = await response.transform(utf8.decoder).join();
  //   Utils.printLog('Presentor Response body: $responseBody');

  //   if (response.statusCode >= 200 && response.statusCode < 300) {
  //     return responseBody;
  //   } else {
  //     final message = Utils.handleStatusCode(response.statusCode);
  //     throw Exception(message); // or return {'error': message} if you prefer
  //   }
  // }

  Future<dynamic> getAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);

    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');

    // ✅ Always return body if it's a valid JSON, even on error
    try {
      final jsonBody = responseBody;
      // Return body to allow service layer to handle it
      return jsonBody;
    } catch (_) {
      // Not a JSON response, then throw
      final message = Utils.handleStatusCode(response.statusCode);
      throw Exception(message);
    }
  }

  Future<Uint8List?> getDownloadAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);

    Utils.printLog('Presentor Response status code: ${response}');

    try {
      final bytes = await consolidateHttpClientResponseBytes(response);
      return bytes;
    } catch (e) {
      Utils.printLog("Error reading response as bytes: $e");
      return null;
    }
  }

  Future<dynamic> postAPIDataPresenter(String url, requestData) async {
    HttpClientResponse response = await appDataManager.apiHelper
        .apiPostRequestBodyRequest(url, requestData);
    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');
    if (responseBody != null) {
      return responseBody;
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
      return responseBody;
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
      return responseBody;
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

  Future asyncPostFileUploadPresenter(String url, keyName, String requestData,
      String fileKeyName, File? file, responceType) async {
    var response = await appDataManager.apiHelper.asyncPostFileUploadHelper(
        url, keyName, requestData, fileKeyName, file);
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
      String imageKey1,
      File? invoicePdf,
      String fuelTypeKey,
      String fuelTypeData,
      String imageKey2,
      File image2,
      String imageKey3,
      List<File> image3) async {
    var response = await appDataManager.apiHelper
        .asyncPostPurchaseMultipleUploadHelper(
            url,
            fuelDataKey,
            fuelDate,
            petrolPumpID,
            imageKey1,
            invoicePdf,
            fuelTypeKey,
            fuelTypeData,
            imageKey2,
            image2,
            imageKey3,
            image3);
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
      String imageKey2,
      File? image2,
      String imageKey3,
      List<File> image3) async {
    var response =
        await appDataManager.apiHelper.asyncPutPurchaseMultipleUploadHelper(
      url,
      fuelDataKey,
      fuelDate,
      petrolPumpID,
      imageKey1,
      invoicePdf,
      fuelTypeKey,
      fuelTypeData,
      imageKey2,
      image2,
      imageKey3,
      image3,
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
