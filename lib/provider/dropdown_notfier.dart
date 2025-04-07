import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DropdownNotifier extends StateNotifier<DropdownData?> {
  final Ref ref;

  DropdownNotifier(this.ref) : super(null);

  Future<void> fetchDropdownData() async {
    // final networkConnected = ref.watch(networkProvider);

    // if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      if (NetworkUrl.STUB_DATA) {
        state = await Utils.loadJsonDataobject<DropdownData>(
            'dropdown_list.json',
            'drop_down_list',
            (json) => DropdownData.fromJson(json));
      } else {
        String url = '${NetworkUrl.BASE_URL}efuel/dropdown';
        Utils.printLog("URL ::::::::::::: $url");
        state = await loginService.getAllDropdownServices(url);
      }
    } catch (e) {
      Utils.printLog('Error in fetching dropdown data: $e');
      throw ('Failed to load dropdown data');
    }
    // } else {
    //   throw (StringsUtil.NO_CONNECTION_TEXT);
    // }
  }

  Future<void> updateDropdowns(String category) async {
    try {
      var loginService = ref.read(loginApiProvider);
      if (NetworkUrl.STUB_DATA) {
        final stubData = await Utils.loadJsonDataobject<DropdownData>(
            'dropdown_list.json',
            'drop_down_list',
            (json) => DropdownData.fromJson(json));
        Utils.printLog(
            "${stubData.productType} Original Stub  Data  ${stubData.toString()}");
        state = DropdownData(
          fillType: state?.fillType ?? [],
          fuelType: state?.fuelType ?? [],
          status: state?.status ?? [],
          brand: state?.brand ?? [],
          paymentType: state?.paymentType ?? [],
          productCategory: state?.productCategory ?? [],
          productType: stubData.productType,
          productName: stubData.productName,
        );
      } else {
        String url = '${NetworkUrl.BASE_URL}efuel/products?category=$category';
        Utils.printLog(" url ::::::::::::: $url");
        final data = await loginService.getAllDropdownServices(url);
        Utils.printLog(
            "${data.productType} Original  Data  ${data.toString()}");

        state = DropdownData(
          fillType: state?.fillType ?? [],
          fuelType: state?.fuelType ?? [],
          status: state?.status ?? [],
          brand: state?.brand ?? [],
          paymentType: state?.paymentType ?? [],
          productCategory: state?.productCategory ?? [],
          productType: data.productType,
          productName: data.productName,
        );
      }
    } catch (e) {
      Utils.printLog("Error fetching dropdown data: $e");
    }
  }
}

// Riverpod Provider for DropdownNotifier
final dropdownProvider = StateNotifierProvider<DropdownNotifier, DropdownData?>(
  (ref) => DropdownNotifier(ref),
);
