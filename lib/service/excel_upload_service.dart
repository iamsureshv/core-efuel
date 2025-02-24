import 'dart:io';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/src/media_type.dart';

import 'package:efuelsoft/utility/network_url.dart';

class ExcelUploadService {
  static const String baseUrl = '';
  // '${NetworkUrl.baseUrl}school/user/class/uploadExcel?schoolId=3';

  Future<bool> uploadExcelFile(String filePath) async {
    var url = Uri.parse(baseUrl);
    print('url :::: $url');
    print('file path  :::: $filePath');
    var request = http.MultipartRequest('POST', url);
    var bytes = await File(filePath).readAsBytes();

    var multiPartFile = http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filePath,
      contentType: MediaType(
        'application',
        'vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ),
    );

    request.files.add(multiPartFile);

    try {
      var response = await request.send();

      var responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        print('File uploaded successfully');
        return true;
      } else {
        print('Failed to upload file: ${response.statusCode}');
        print('Response body: $responseBody');
        return false;
      }
    } catch (e) {
      print('Error uploading file: $e');
      return false;
    }
  }
}
