import 'package:file_picker/file_picker.dart';

class FilePickerService {
  Future<String?> pickExcelFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );

    if (result != null) {     return result.files.single.path;
    } else {
      return null;
    }
  }
}