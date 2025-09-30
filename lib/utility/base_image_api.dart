import 'package:efuelsoft/common/app_imports.dart';

class BaseApiImage {
  static String baseImageUrl(String imageType) {
    String? baseUrlImage =
        "${NetworkUrl.BASE_URL}efuel/auth/pictures/$imageType";

    Utils.printLog("Image Url $baseUrlImage");
    return baseUrlImage;
  }
}
