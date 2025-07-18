import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/service/Common_service/login_service.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DropdownNotifier extends StateNotifier<DropdownData?> {
  final Ref ref;

  DropdownNotifier(this.ref) : super(null);

  Future<void> fetchDropdownData(int petrolPumpId) async {
    try {
      var loginService = ref.read(loginApiProvider);

      if (NetworkUrl.STUB_DATA) {
        state = await Utils.loadJsonDataobject<DropdownData>(
            'dropdown_list.json',
            'drop_down_list',
            (json) => DropdownData.fromJson(json));
      } else {
        String url =
            '${NetworkUrl.BASE_URL}efuel/dropdown?petrolPumpId=$petrolPumpId';
        Utils.printLog("URL ::::::::::::: $url");
        state = await loginService.getAllDropdownServices(url);
      }
    } catch (e) {
      Utils.printLog('Error in fetching dropdown data: $e');
      throw ('Failed to load dropdown data');
    }
  }

  Future<void> updateDropdowns(String category, int petrolPumpId) async {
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
          upiPayment: stubData.upiPayment,
        );
      } else {
        String url =
            '${NetworkUrl.BASE_URL}efuel/products?category=$category&petrolPumpId=$petrolPumpId';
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
          upiPayment: data.upiPayment,
        );
      }
    } catch (e) {
      Utils.printLog("Error fetching dropdown data: $e");
    }
  }

  Future<void> updateNewDropdowns(String category, int petrolPumpId) async {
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
          upiPayment: stubData.upiPayment,
        );
      } else {
        String url =
            '${NetworkUrl.BASE_URL}efuel/dropdown?key=$category&petrolPumpId=$petrolPumpId';
        Utils.printLog(" url ::::::::::::: $url");
        final data = await loginService.getAllDropdownServices(url);
        Utils.printLog("${data.productType} Original Data ${data.toString()}");

        state = DropdownData(
          fillType: state?.fillType ?? [],
          fuelType: state?.fuelType ?? [],
          status: state?.status ?? [],
          brand: state?.brand ?? [],
          paymentType: state?.paymentType ?? [],
          productCategory: state?.productCategory ?? [],
          productType: data.productType,
          productName: data.productName,
          upiPayment: data.upiPayment,
        );
      }
    } catch (e) {
      Utils.printLog("Error fetching dropdown data: $e");
    }
  }

  void addItem(String type, String value) {
    final current = state;

    if (current == null || value.trim().isEmpty) return;

    switch (type) {
      case 'product_category':
        final updatedList = [...current.productCategory];
        if (!updatedList.contains(value)) updatedList.add(value);
        state = current.copyWith(productCategory: updatedList);
        break;
      case 'product_type':
        final updatedList = [...current.productType];
        if (!updatedList.contains(value)) updatedList.add(value);
        state = current.copyWith(productType: updatedList);
        break;
      case 'product_name':
        final updatedList = [...current.productName];
        if (!updatedList.contains(value)) updatedList.add(value);
        state = current.copyWith(productName: updatedList);
        break;
      // Add more cases if needed
      default:
        Utils.printLog("Unknown dropdown type: $type");
    }
  }

  // void updateItem(String type, String oldValue, String newValue) {
  //   final current = state;
  //   if (current == null) return;

  //   List<String> updatedList(List<String> list) {
  //     return list.map((e) => e == oldValue ? newValue : e).toList();
  //   }

  //   switch (type) {
  //     case 'product_category':
  //       state = current.copyWith(
  //           productCategory: updatedList(current.productCategory));
  //       break;
  //     case 'product_type':
  //       state = current.copyWith(productType: updatedList(current.productType));
  //       break;
  //     case 'product_name':
  //       state = current.copyWith(productName: updatedList(current.productName));
  //       break;
  //     default:
  //       Utils.printLog("Unknown dropdown type: $type");
  //   }
  // }

  void updateItem(String type, String oldValue, String newValue) {
    final current = state;
    if (current == null) return;

    List<String> updatedList(List<String> list) {
      return list.map((e) {
        final base = e.split('#').first;
        return base == oldValue ? newValue : e;
      }).toList();
    }

    switch (type) {
      case 'product_category':
        state = current.copyWith(
          productCategory: updatedList(current.productCategory),
        );
        break;
      case 'product_type':
        state = current.copyWith(
          productType: updatedList(current.productType),
        );
        break;
      case 'product_name':
        state = current.copyWith(
          productName: updatedList(current.productName),
        );
        break;
      default:
        Utils.printLog("Unknown dropdown type: $type");
    }
  }

  void removeItem(String type, String value) {
    final current = state;
    if (current == null) return;

    List<String> filteredList(List<String> list) {
      return list.where((item) => item.split('#').first != value).toList();
    }

    switch (type) {
      case 'product_category':
        state = current.copyWith(
          productCategory: filteredList(current.productCategory),
        );
        break;
      case 'product_type':
        state = current.copyWith(
          productType: filteredList(current.productType),
        );
        break;
      case 'product_name':
        state = current.copyWith(
          productName: filteredList(current.productName),
        );
        break;
      // Add more cases as needed
      default:
        Utils.printLog("Unknown dropdown type: $type");
    }
  }
}

// Riverpod Provider for DropdownNotifier
final dropdownProvider = StateNotifierProvider<DropdownNotifier, DropdownData?>(
  (ref) => DropdownNotifier(ref),
);
