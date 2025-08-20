import 'package:efuelsoft/model/booliean_approved_request.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BooleanApprovedNotifier extends StateNotifier<BoolieanApprovedRequest?> {
  final Ref ref;

  BooleanApprovedNotifier(this.ref) : super(null);
 

  Future<void> fetchBooleanApprovedData(
      int petrolPumpId, int loginUserId) async {
    try {
      var loginService = ref.read(loginApiProvider);

      String url =
          '${NetworkUrl.BASE_URL}efuel/user/booleanapprovedrequest?petrolPumpId=$petrolPumpId&userId=$loginUserId';
      state = await loginService.getBoleanApprovedServices(url);
      Utils.printLog('Boolean Approved Data: ${state?.toJson()}');
    } catch (e) {
      Utils.printLog('Error in fetching dropdown data: $e');
      throw ('Failed to load dropdown data');
    }
  }
 
}

final booleanApprovedReuestProvider = StateNotifierProvider<BooleanApprovedNotifier, BoolieanApprovedRequest?>(
  (ref) => BooleanApprovedNotifier(ref),
);
