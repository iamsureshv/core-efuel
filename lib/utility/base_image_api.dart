import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';

class BaseApiImage {
  static String baseImageUrl(String imageType) {
    String? baseUrlImage =
        "${NetworkUrl.BASE_URL}efuel/auth/pictures/$imageType";

    Utils.printLog("Image Url $baseUrlImage");
    return baseUrlImage;
  }
}
