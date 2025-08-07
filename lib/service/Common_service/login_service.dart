import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/booliean_approved_request.dart';

/**
 * class LoginService
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 *This class is responsible for handling the login functionality in the application.
 *It sends a network request to an API endpoint to authenticate the user using the provided credentials.
 * Utilizes the ApiCallPresentor class to make the actual network request.Takes a URL (partUrl), request data (credentials), and request type as inputs.
 * Sends the request data to the specified endpoint to perform the login action.

 */

class LoginService {
  Future<Login> loginUser(
    String partUrl,
    String requestData,
  ) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postAPIDataPresenter(partUrl, requestData);
    Utils.printLog("responseData in Service1: $response");
    var responseData = Login.fromJson(response);
    Utils.printLog("responseData in Service: $responseData");
    return responseData;
  }

  Future<DropdownData> getAllDropdownServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      final data = json.decode(response);
      var dropdownData = DropdownData.fromJson(data);

      return dropdownData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<BoolieanApprovedRequest> getBoleanApprovedServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      final data = json.decode(response);
      var dropdownData = BoolieanApprovedRequest.fromJson(data);

      return dropdownData;
    } else {
      throw Exception('Failed to load data');
    }
  }
}

/***
 * Integration with Flutter Riverpod:
* - The loginApiProvider is a provider from flutter_riverpod, allowing the LoginService to be used in a reactive state management context within a Flutter application.
*/
final loginApiProvider = Provider<LoginService>((ref) => LoginService());
