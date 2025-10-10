import 'dart:async';

import 'package:efuelsoft/common/app_imports.dart';
import 'package:http/http.dart' as http;

/**
 * class ApiHelper
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * This is the class where actual call to the api
 * */

class ApiHelper {
  // Common Get Api
  Future apiRequest(String url) async {
    String? token = await Utils.getBearerToken();

    HttpClient httpClient = HttpClient();
    Utils.printLog("get call started==url==$url");
    HttpClientResponse? response;
    try {
      HttpClientRequest request;

      request = await httpClient.getUrl(Uri.parse(
        url,
      ));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');

      if (token != null) {
        Utils.printLog('Using token: $token');

        request.headers.set('Authorization', "Bearer $token");
      }
      response = await request.close();
      Utils.printLog("Network call success.");
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion== $excetion");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future apiPostRequestBodyRequest(String url, String requestBody) async {
    HttpClient httpClient = HttpClient();
    String? token = await Utils.getBearerToken();

    Utils.printLog("post call started==url==$url");

    HttpClientResponse? response;
    try {
      HttpClientRequest request;

      request = await httpClient.postUrl(Uri.parse(url));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');
      if (token != null) {
        request.headers.set('Authorization', "Bearer $token");
      }
      if (requestBody != null && requestBody.isNotEmpty) {
        Utils.printLog("post call started==body==$requestBody");

        request.write(requestBody);
      }

      response = await request.close();
      Utils.printLog("Network call success.");
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future apiPostURLRequest(String url) async {
    String? token = await Utils.getBearerToken();

    HttpClient httpClient = HttpClient();
    Utils.printLog("get call started==url==$url");
    HttpClientResponse? response;
    try {
      HttpClientRequest request;
      request = await httpClient.postUrl(Uri.parse(
        url,
      ));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');
      if (token != null) {
        request.headers.set('Authorization', "Bearer $token");
      }
      response = await request.close();
      print("Network call success.");
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  //* This Api Helper Method is used to call delete api through URL*//

  Future apiDeleteURLRequestHelper(String url, requestData) async {
    HttpClient httpClient = HttpClient();
    String? token = await Utils.getBearerToken();

    Utils.printLog("get call started==url==$url");
    HttpClientResponse? response;
    try {
      HttpClientRequest request;

      request = await httpClient.deleteUrl(Uri.parse(
        url,
      ));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');
      if (token != null) {
        request.headers.set('Authorization', "Bearer $token");
      }
      if (requestData != null && requestData.isNotEmpty) {
        String encodedParams = json.encode(requestData);

        Utils.printLog("Request Data $encodedParams");
        request.write(encodedParams);
      }
      response = await request.close();
      Utils.printLog("Network call success.");
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==$excetion");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future apiPutURLRequestHelper(String url, String requestData) async {
    String? token = await Utils.getBearerToken();

    HttpClient httpClient = HttpClient();
    Utils.printLog("Put call started==url==$url");
    Utils.printLog("Put call started==Body==$requestData");

    HttpClientResponse? response;
    try {
      HttpClientRequest request;

      request = await httpClient.putUrl(Uri.parse(
        url,
      ));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');

      if (token != null) {
        request.headers.set('Authorization', "Bearer $token");
      }

      if (requestData != null && requestData.isNotEmpty) {
        request.write(requestData);
      }
      response = await request.close();
      print("Network call success.");
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future<HttpClientResponse> apiRequestPost(
      String url, Map<String, dynamic> params) async {
    String? token = await Utils.getBearerToken();

    HttpClient httpClient = HttpClient();
    Utils.printLog("GET call started == url == $url");
    String encodedParams = json.encode(params);
    Utils.printLog("Encoded Parameters: $encodedParams");
    try {
      Utils.printLog("post methods ");
      HttpClientRequest request =
          await httpClient.openUrl('POST', Uri.parse(url));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-type', 'application/json');
      request.headers
          .set('Content-Length', utf8.encode(encodedParams).length.toString());
      if (token != null) {
        print(token);
        request.headers.set('Authorization', token);
        Utils.printLog("Authorization Header: Bearer $token");
      } else {
        Utils.printLog("Authorization Header is missing");
      }
      request.write(encodedParams);
      HttpClientResponse response =
          await request.close().timeout(const Duration(seconds: 15));
      Utils.printLog("Network call success...");
      Utils.printLog("Response status code: ${response.statusCode}");
      if (response.statusCode == 401) {
        Utils.printLog("Unauthorized access. Please check your credentials.");
      }
      return response;
    } on TimeoutException catch (_) {
      Utils.printLog('Time out');
      throw ("Time  out");
    } catch (exception) {
      Utils.printLog("Network call failed, exception == ${exception}");
      throw Exception("Network call failed");
    }
  }

  Future asyncPostFileUploadHelper(
    String url,
    String keyName,
    String requestData,
    String fileKeyName,
    File? file,
  ) async {
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("POST", Uri.parse(url));

      // Add text fields
      Utils.printLog("Data : ${requestData}");
      Utils.printLog("Key Name : ${keyName}");

      request.fields[keyName] = requestData;

      // Add token to request headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Content-Type'] = 'application/form-data';
      request.headers['Accept'] = 'application/json';
      if (file != null && file.path.isNotEmpty) {
        Utils.printLog("File Key Name : ${fileKeyName}");

        // Create multipart using filepath, string or bytes
        var pic = await http.MultipartFile.fromPath(fileKeyName, file.path);
        // Add multipart to request
        request.files.add(pic);
      }
      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future asyncPutFileUploadHelper(
    String url,
    String keyName,
    String requestData,
    String fileKeyName,
    File? file,
  ) async {
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("PUT", Uri.parse(url));

      // Add text fields
      Utils.printLog("Data : ${requestData}");
      Utils.printLog("Key Name : ${keyName}");
      Utils.printLog("File Key Name : ${fileKeyName}");

      request.fields[keyName] = requestData;

      // Add token to request headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Content-Type'] = 'application/form-data';
      request.headers['Accept'] = 'application/json';
      // if (file != null) {
      if (file != null && file.path.isNotEmpty && fileKeyName.isNotEmpty) {
        // Create multipart using filepath, string or bytes
        var pic = await http.MultipartFile.fromPath(fileKeyName, file.path);
        // Add multipart to request
        request.files.add(pic);
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future asyncPostMultipleFileUploadHelper(
      String url,
      String keyName,
      String requestData,
      customerId,
      File? driverPhoto,
      File? receiptPhoto) async {
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("POST", Uri.parse(url));
      // Add text fields
      Utils.printLog("Data : ${requestData}");
      Utils.printLog("Key Name : ${keyName}");
      Utils.printLog("Customer ID  : ${customerId}");

      request.fields[keyName] = requestData;
      request.fields["customerId"] = customerId;

      request.headers['Content-Type'] = 'multipart/form-data';

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      request.headers['Accept'] = 'application/json';
      if (driverPhoto != null && driverPhoto.path.isNotEmpty) {
        var pic =
            await http.MultipartFile.fromPath("driverPhotos", driverPhoto.path);
        request.files.add(pic);
      }

      if (receiptPhoto != null && receiptPhoto.path.isNotEmpty) {
        // Create multipart using filepath, string or bytes
        var pic = await http.MultipartFile.fromPath(
            "receiptPhotos", receiptPhoto.path);
        // Add multipart to request
        request.files.add(pic);
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future asyncPostMultipleUploadHelper(
      String url,
      String keyName,
      String requestData,
      customerId,
      File? driverPhoto,
      File? receiptPhoto,
      String remarks) async {
    var response;

    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("POST", Uri.parse(url));
      // Add text fields
      Utils.printLog("Data : ${requestData}");
      Utils.printLog("Key Name : ${keyName}");
      Utils.printLog("Customer ID : ${customerId}");

      request.fields[keyName] = requestData;
      // request.fields["customerId"] = customerId;
      request.fields["customerId"] = customerId.toString();

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      if (remarks != null && remarks.isNotEmpty) {
        request.fields["remarks"] = customerId.toString();
      }
      // Add token to request headers
      // request.headers['Content-Type'] = 'multipart/form-data';

      request.headers['Content-Type'] = 'application/form-data';
      request.headers['Accept'] = '*/*';

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future<http.StreamedResponse> asyncPostListMultipleUploadHelper(
    String url,
    String keyName,
    String requestData,
    dynamic customerId,
    List<File> driverPhotos,
    List<File> receiptPhotos,
    String remarks,
  ) async {
    try {
      final token = await Utils.getBearerToken();
      final request = http.MultipartRequest("POST", Uri.parse(url));

      // ✅ Add JSON data and basic fields
      request.fields[keyName] = requestData;
      request.fields["customerId"] = customerId.toString();

      if (remarks.isNotEmpty) {
        request.fields["remarks"] = remarks;
      }

      // ✅ Set headers
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = '*/*';

      Utils.printLog("Uploading to URL: $url");
      Utils.printLog("Customer ID: $customerId");
      Utils.printLog("Request JSON: $requestData");

      // ✅ Attach multiple driver photos
      for (int i = 0; i < driverPhotos.length; i++) {
        File file = driverPhotos[i];
        if (file.existsSync()) {
          request.files.add(await http.MultipartFile.fromPath(
            'driverPhotos', // ✅ Same key name for multiple files
            file.path,
          ));
          Utils.printLog("Attached driverPhoto[$i]: ${file.path}");
        }
      }

      // ✅ Attach multiple receipt photos
      for (int i = 0; i < receiptPhotos.length; i++) {
        File file = receiptPhotos[i];
        if (file.existsSync()) {
          request.files.add(await http.MultipartFile.fromPath(
            'receiptPhotos',
            file.path,
          ));
          Utils.printLog("Attached receiptPhoto[$i]: ${file.path}");
        }
      }

      Utils.printLog("📝 MultipartRequest created:");
      Utils.printLog("🔗 URL: ${request.url}");
      Utils.printLog("📄 Fields: ${request.fields}");
      Utils.printLog(
          "📁 Files attached: ${request.files.map((f) => f.filename).toList()}");

      // ✅ Send the request
      final streamedResponse = await request.send();
      Utils.printLog("Upload status: ${streamedResponse.statusCode}");

      return streamedResponse;
    } on TimeoutException {
      Utils.printLog('⏰ Request timed out');
      return http.StreamedResponse(Stream.empty(), 408);
    } catch (e) {
      Utils.printLog("❌ Upload failed: $e");
      return http.StreamedResponse(Stream.empty(), 409);
    }
  }

  Future asyncPostPurchaseMultipleUploadHelper(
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
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("POST", Uri.parse(url));
      // Add text fields

      if (fuelDate.isNotEmpty && fuelDataKey.isNotEmpty) {
        Utils.printLog("Json 1 : $fuelDate");
        Utils.printLog("Json 1 Key : $fuelDataKey");
        request.fields[fuelDataKey] = fuelDate;
      }

      if (petrolPumpID != 0) {
        Utils.printLog("Petrol Pump ID : $petrolPumpID");
        request.fields["petrolPumpId"] = petrolPumpID.toString();
      }
      if (fuelTypeData.isNotEmpty) {
        Utils.printLog("Json 2 Key : $fuelTypeKey");
        Utils.printLog("Json 2 : $fuelTypeData");
        request.fields[fuelTypeKey] = fuelTypeData;
      }
      request.headers['Content-Type'] = 'application/form-data';
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      request.headers['Accept'] = '*/*';

      if (invoicePdf != null && invoicePdf.path.isNotEmpty) {
        Utils.printLog("Image 1  : $invoicePdf");
        Utils.printLog("Image 1 Key  : $imageKey1");

        var pic = await http.MultipartFile.fromPath(imageKey1, invoicePdf.path);
        request.files.add(pic);
      }

      if (image2 != null && image2.path.isNotEmpty) {
        Utils.printLog("Image 2  : $image2");
        Utils.printLog("Image 2 Key  : $imageKey2");

        var pic = await http.MultipartFile.fromPath(imageKey2, image2.path);
        request.files.add(pic);
      }
      if (image3.isNotEmpty) {
        for (int i = 0; i < image3.length; i++) {
          File file = image3[i];
          if (file.path.isNotEmpty) {
            Utils.printLog("Image 3 [$i] : $file");
            Utils.printLog("Image 3 Key : $imageKey3");

            var pic = await http.MultipartFile.fromPath(imageKey3, file.path);
            request.files.add(pic);
          }
        }
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==$excetion");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future asyncPutPurchaseMultipleUploadHelper(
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
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("PUT", Uri.parse(url));

      if (fuelDate.isNotEmpty) {
        Utils.printLog("Json 1 : ${fuelDate}");
        Utils.printLog("Json 1 Key : ${fuelDataKey}");
        request.fields[fuelDataKey] = fuelDate;
      }

      if (petrolPumpID != 0) {
        Utils.printLog("Petrol Pump ID : ${petrolPumpID}");

        request.fields["petrolPumpId"] = petrolPumpID.toString();
      }
      if (fuelTypeData.isNotEmpty) {
        Utils.printLog("Json 2 Key : ${fuelTypeKey}");
        Utils.printLog("Json 2 : ${fuelTypeData}");
        request.fields[fuelTypeKey] = fuelTypeData;
      }
      request.headers['Content-Type'] = 'application/form-data';
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      request.headers['Accept'] = '*/*';

      if (invoicePdf != null && invoicePdf.path.isNotEmpty) {
        Utils.printLog("Image 1  : ${invoicePdf}");
        Utils.printLog("Image 1 Key  : ${imageKey1}");

        var pic = await http.MultipartFile.fromPath(imageKey1, invoicePdf.path);
        request.files.add(pic);
      }

      if (image2 != null && image2.path.isNotEmpty) {
        Utils.printLog("Image 2  : $image2");
        Utils.printLog("Image 2 Key  : $imageKey2");

        var pic = await http.MultipartFile.fromPath(imageKey2, image2.path);
        request.files.add(pic);
      }

      if (image3 != null && image3.isNotEmpty) {
        Utils.printLog("Im Here in multiple Image Upload");
        for (int i = 0; i < image3.length; i++) {
          File file = image3[i];
          if (file.path.isNotEmpty) {
            Utils.printLog("Image 3 [$i] : $file");
            Utils.printLog("Image 3 Key : $imageKey3");

            var pic = await http.MultipartFile.fromPath(imageKey3, file.path);
            request.files.add(pic);
          }
        }
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==${excetion}");
      return http.Response('Error', 409);
    }
    return response;
  }

  //Add Employee

  Future asyncPostEmployeeMultipleUploadHelper(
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
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("POST", Uri.parse(url));
      // Add text fields

      if (fuelDate.isNotEmpty && fuelDataKey.isNotEmpty) {
        Utils.printLog("Json 1 : $fuelDate");
        Utils.printLog("Json 1 Key : $fuelDataKey");
        request.fields[fuelDataKey] = fuelDate;
      }

      request.headers['Content-Type'] = 'application/form-data';
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      request.headers['Accept'] = '*/*';

      if (profileImage != null && profileImage.path.isNotEmpty) {
        Utils.printLog("Profile Image  : $profileImage");
        Utils.printLog("Profile Image Key  : $profileKey");
        var pic =
            await http.MultipartFile.fromPath(profileKey, profileImage.path);
        request.files.add(pic);
      }

      if (panImage != null && panImage.path.isNotEmpty) {
        Utils.printLog("Pan Image  : $panImage");
        Utils.printLog("Pan Image Key  : $panKey");

        var pic = await http.MultipartFile.fromPath(panKey, panImage.path);
        request.files.add(pic);
      }

      if (aadharImage != null && aadharImage.path.isNotEmpty) {
        Utils.printLog("AAdhar Image  : $aadharImage");
        Utils.printLog("AAdhar Image Key  : $aadharKey");

        var pic =
            await http.MultipartFile.fromPath(aadharKey, aadharImage.path);
        request.files.add(pic);
      }

      if (passBookImage != null && passBookImage.path.isNotEmpty) {
        Utils.printLog("Bank Pass Book   : $passBookImage");
        Utils.printLog("Bank PassBook Key  : $passBookKey");

        var pic =
            await http.MultipartFile.fromPath(passBookKey, passBookImage.path);
        request.files.add(pic);
      }

      if (verifiactionImage != null && verifiactionImage.path.isNotEmpty) {
        Utils.printLog("Verification   : $verifiactionImage");
        Utils.printLog("Police Verification Key  : $verificationKey");

        var pic = await http.MultipartFile.fromPath(
            verificationKey, verifiactionImage.path);
        request.files.add(pic);
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==$excetion");
      return http.Response('Error', 409);
    }
    return response;
  }

  Future asyncPutEmployeeMultipleUploadHelper(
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
    var response;
    String? token = await Utils.getBearerToken();

    try {
      Utils.printLog('URL : $url ');
      var request = http.MultipartRequest("PUT", Uri.parse(url));

      if (fuelDate.isNotEmpty && fuelDataKey.isNotEmpty) {
        Utils.printLog("Json 1 : $fuelDate");
        Utils.printLog("Json 1 Key : $fuelDataKey");
        request.fields[fuelDataKey] = fuelDate;
      }

      request.headers['Content-Type'] = 'application/form-data';
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
        Utils.printLog("Authorization Header: Bearer $token");
      }
      request.headers['Accept'] = '*/*';

      if (profileImage != null && profileImage.path.isNotEmpty) {
        Utils.printLog("Profile Image  : $profileImage");
        Utils.printLog("Profile Image Key  : $profileKey");
        var pic =
            await http.MultipartFile.fromPath(profileKey, profileImage.path);
        request.files.add(pic);
      }

      if (panImage != null && panImage.path.isNotEmpty) {
        Utils.printLog("Pan Image  : $panImage");
        Utils.printLog("Pan Image Key  : $panKey");

        var pic = await http.MultipartFile.fromPath(panKey, panImage.path);
        request.files.add(pic);
      }

      if (aadharImage != null && aadharImage.path.isNotEmpty) {
        Utils.printLog("AAdhar Image  : $aadharImage");
        Utils.printLog("AAdhar Image Key  : $aadharKey");

        var pic =
            await http.MultipartFile.fromPath(aadharKey, aadharImage.path);
        request.files.add(pic);
      }

      if (passBookImage != null && passBookImage.path.isNotEmpty) {
        Utils.printLog("Bank Pass Book   : $passBookImage");
        Utils.printLog("Bank PassBook Key  : $passBookKey");

        var pic =
            await http.MultipartFile.fromPath(passBookKey, passBookImage.path);
        request.files.add(pic);
      }

      if (verifiactionImage != null && verifiactionImage.path.isNotEmpty) {
        Utils.printLog("Verification   : $verifiactionImage");
        Utils.printLog("Police Verification Key  : $verificationKey");

        var pic = await http.MultipartFile.fromPath(
            verificationKey, verifiactionImage.path);
        request.files.add(pic);
      }

      response = await request.send();
      print(response);
    } on TimeoutException catch (_) {
      Utils.printLog('Timed out');
      return http.Response('Error', 408);
    } catch (excetion) {
      Utils.printLog("Network call failed, excetion==$excetion");
      return http.Response('Error', 409);
    }
    return response;
  }
}
