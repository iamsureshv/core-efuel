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
  Future<dynamic> getAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);

    Utils.printLog('Presentor Response status code: ${response.statusCode}');
    var responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody');

    if (response.statusCode == 401) {
      await Utils.sessionExpired();
    } else {
      try {
        final jsonBody = responseBody;
        Utils.printLog("Response Body $jsonBody");
        return jsonBody;
      } catch (_) {
        final message = Utils.handleStatusCode(response.statusCode);
        throw Exception(message);
      }
    }
  }

  // class ApiCallPresentor {
  Future<Uint8List?> getDownloadAPIData(String url) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiRequest(url);

    Utils.printLog('Presentor Response status code: ${response.statusCode}');

    try {
      final contentType = response.headers.contentType?.mimeType ?? "";

      // Case 1: Error JSON
      if (contentType.contains("application/json")) {
        final jsonString = await response.transform(utf8.decoder).join();
        final json = jsonDecode(jsonString);
        final message = json['message'] ?? "Unknown error";
        throw message;
      }

      // Case 2: Excel / File bytes
      final bytes = await consolidateHttpClientResponseBytes(response);
      return bytes;
    } catch (e) {
      Utils.printLog("Error reading response: $e");
      rethrow;
    }
  }
// }

  // Future<Uint8List?> getDownloadAPIData(String url) async {
  //   HttpClientResponse response =
  //       await appDataManager.apiHelper.apiRequest(url);

  //   Utils.printLog('Presentor Response status code: ${response}');

  //   try {
  //     final bytes = await consolidateHttpClientResponseBytes(response);
  //     return bytes;
  //   } catch (e) {
  //     Utils.printLog("Error reading response as bytes: $e");
  //     return null;
  //   }
  // }

// Normal Post APi
  Future<Map<String, dynamic>> postAPIDataPresenter(
      String url, requestData) async {
    HttpClientResponse response = await appDataManager.apiHelper
        .apiPostRequestBodyRequest(url, requestData);
    final statusCode = response.statusCode;
    final responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      return {
        ...parsedBody,
        'statusCode': statusCode,
      };
    } else {
      throw Exception("Received null or empty response body");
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
//Common delete api

  Future<dynamic> postDeleteAPIData(String url, requestData) async {
    HttpClientResponse response = await appDataManager.apiHelper
        .apiDeleteURLRequestHelper(url, requestData);

    final statusCode = response.statusCode;
    final responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception(
            "Expected Map<String, dynamic>, got ${parsedBody.runtimeType}");
      }
    }
  }

  Future<Map<String, dynamic>> putUrlAPIData(
      String url, String requestData) async {
    HttpClientResponse response =
        await appDataManager.apiHelper.apiPutURLRequestHelper(url, requestData);

    final statusCode = response.statusCode;
    final responseBody = await response.transform(utf8.decoder).join();
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception(
            "Expected Map<String, dynamic>, got ${parsedBody.runtimeType}");
      }
    } else {
      throw Exception("Received null or empty response body");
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

  Future<String?> asyncPostMultipleListBaseUploadPresenter(
    String url,
    String keyName,
    String requestData,
    dynamic customerId,
    List<File> driverImages,
    List<File> receiptImages,
    String remarks,
  ) async {
    try {
      final response =
          await appDataManager.apiHelper.asyncPostListMultipleUploadHelper(
        url,
        keyName,
        requestData,
        customerId,
        driverImages,
        receiptImages,
        remarks,
      );

      if (response != null) {
        Utils.printLog("📦 Response status code: ${response.statusCode}");

        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);

        Utils.printLog("✅ Response body: $responseString");
        return responseString;
      } else {
        Utils.printLog("❌ Null response received");
        return null;
      }
    } catch (e) {
      Utils.printLog("❌ Exception in presenter: $e");
      return null;
    }
  }

  Future asyncPutMultipleEmploayeeUploadPresenter(
      String url,
      String fuelDataKey,
      String fuelDate,
      String profileKey,
      File? profileImage,
      String panKey,
      File? panImage,
      String aadharKey,
      File? aadharImage,
      String passBookKey,
      File? passBookImage,
      String verificationKey,
      File? verifiactionImage) async {
    var response = await appDataManager.apiHelper
        .asyncPutEmployeeMultipleUploadHelper(
            url,
            fuelDataKey,
            fuelDate,
            profileKey,
            profileImage,
            panKey,
            panImage,
            aadharKey,
            aadharImage,
            passBookKey,
            passBookImage,
            verificationKey,
            verifiactionImage);
    final statusCode = response.statusCode;
    var responseData = await response.stream.toBytes();
    var responseBody = String.fromCharCodes(responseData);
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception("Received null or empty response body");
      }
    }
  }

  Future asyncPostMultipleEmploayeeUploadPresenter(
      String url,
      String fuelDataKey,
      String fuelDate,
      String profileKey,
      File? profileImage,
      String panKey,
      File? panImage,
      String aadharKey,
      File? aadharImage,
      String passBookKey,
      File? passBookImage,
      String verificationKey,
      File? verifiactionImage) async {
    var response = await appDataManager.apiHelper
        .asyncPostEmployeeMultipleUploadHelper(
            url,
            fuelDataKey,
            fuelDate,
            profileKey,
            profileImage,
            panKey,
            panImage,
            aadharKey,
            aadharImage,
            passBookKey,
            passBookImage,
            verificationKey,
            verifiactionImage);
    final statusCode = response.statusCode;
    var responseData = await response.stream.toBytes();
    var responseBody = String.fromCharCodes(responseData);
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception("Received null or empty response body");
      }
    }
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
    final statusCode = response.statusCode;
    var responseData = await response.stream.toBytes();
    var responseBody = String.fromCharCodes(responseData);
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception("Received null or empty response body");
      }
    }
    // print("response===${response.statusCode}");
    // if (response != null) {
    //   Utils.printLog("response code ==${response.statusCode}");
    //   var responseData = await response.stream.toBytes();
    //   var responseString = String.fromCharCodes(responseData);
    //   Utils.printLog('ResponseString==$responseString');
    //   return responseString;
    // } else {}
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

    final statusCode = response.statusCode;
    var responseData = await response.stream.toBytes();
    var responseBody = String.fromCharCodes(responseData);
    Utils.printLog('Presentor Response body: $responseBody :::: $statusCode');

    if (responseBody.isNotEmpty) {
      final parsedBody = jsonDecode(responseBody);
      if (parsedBody is Map) {
        final castedMap = Map<String, dynamic>.from(parsedBody);
        return {
          ...castedMap,
          'statusCode': statusCode,
        };
      } else {
        throw Exception("Received null or empty response body");
      }
    }
  }
}
