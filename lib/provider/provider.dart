import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/approved_advance_salary.dart';
import 'package:efuelsoft/model/creditSaleCalculation.dart';
import 'package:efuelsoft/model/customer_attendant_list_model.dart';
import 'package:efuelsoft/model/daily_sales_register_list_model.dart';
import 'package:efuelsoft/model/dashboard_models/attendance_report_model.dart';
import 'package:efuelsoft/model/dashboard_models/profit_and_loss_dashboard_model.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_non_fuel_model.dart';
import 'package:efuelsoft/model/density_register_detail_model.dart';
import 'package:efuelsoft/model/dispensingUnitDetails.dart';
import 'package:efuelsoft/model/fuel_price_details_model.dart';
import 'package:efuelsoft/model/get_all_givien_credit_model.dart';
import 'package:efuelsoft/model/get_all_tank_and_fuel_type_model.dart';
import 'package:efuelsoft/model/get_audit_report_by_date_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_chart_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/model/payment_recived_model.dart';
import 'package:efuelsoft/model/profit_and_loss_by_month_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/model/tank_details_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_sale_model.dart';
import 'package:efuelsoft/model/view_profit_and_loss_model.dart';
import 'package:efuelsoft/model/view_shift_detail_model.dart';
import 'package:efuelsoft/model/view_stock_variation_model.dart';

/**
 * @param  params
 * login
 *       After getting params ,it will send the params and url to the service method
 *       @return  Login
 *       it will return data what  service method  is returing after successfull call to api
 *       the data returns as data like login model class,storing in login model class
 * */

final getAllTransactionListProvider =
    FutureProvider.family<AllTransactionTypeModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<AllTransactionTypeModel>('stubdata.json',
        'pendingList', (json) => AllTransactionTypeModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      String partUrl = decodedParams['partUrl'] ?? '';
      String date = decodedParams['date'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$date';

      return await loginService.getTransactionListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAllDgFuelAndExpenseProvider =
    FutureProvider.family<AllDgFuelAndExpenseModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<AllDgFuelAndExpenseModel>('stubdata.json',
        'pendingList', (json) => AllDgFuelAndExpenseModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      String partUrl = decodedParams['partUrl'] ?? '';
      String date = decodedParams['date'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$date';

      return await loginService.getDgFuelAndExpensesServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateTransactionProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'] ?? '';
      String url = '${NetworkUrl.BASE_URL}$partUrl';
      var responseData = await loginService.updatePutAPiServices(url, "");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getProfileDetailsProvider =
    FutureProvider.family<UserProfileModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<UserProfileModel>('stubdata.json',
            'pendingList', (json) => UserProfileModel.fromJson(json));
      } else {
        var responseData = await loginService.getUserProfileService(url);

        return responseData;
      }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getPurchaseListProvider =
    FutureProvider.family<List<PurchaseListModel>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<PurchaseListModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => PurchaseListModel.fromJson(json));
      } else {
        return await loginService.getPurchaseDataServices(url);
      }
    } catch (e) {
      throw ('Failed to load purchase list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelPurchaseListProvider =
    FutureProvider.family<List<ViewNonFuelPurchase>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      int purchaseId = decodedParams['purchaseId'] ?? 0;
      String requestType = decodedParams['requestedType'] ?? '';
      String url =
          '${NetworkUrl.BASE_URL}efuel/purchase/getpurchase?purchaseId=$purchaseId&purchaseReqType=$requestType';

      return await loginService.getFuelPurchaseDataServices(url);
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewNonFuelPurchaseProvider =
    FutureProvider.family<List<ViewNonFuelPurchaseModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      Map<String, dynamic> decodedParams = jsonDecode(params);
      int purchaseId = decodedParams['purchaseId'] ?? 0;
      String requestType = decodedParams['requestedType'] ?? '';
      String partUrl = decodedParams['partUrl'] ?? '';

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?purchaseId=$purchaseId&purchaseReqType=$requestType';

      return await loginService.getNonFuelPurchaseDataServices(url);
    } catch (e) {
      throw ('Failed to load non-fuel purchase list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});
final downloadPurchaseListProvider =
    FutureProvider.family<Uint8List, Map<String, dynamic>>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  if (!networkConnected) {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
  try {
    final loginService = ref.read(loginApiProvider);
    String partUrl = params['url'] ?? "";
    String url = '${NetworkUrl.BASE_URL}$partUrl';

    final bytes = await loginService.downloadPurchaseDataServices(url);
    return bytes!;
  } catch (e) {
    throw ('$e');
  }
});

final getShiftLitProvider =
    FutureProvider.family<List<AttendancesModel>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      Map<String, dynamic> decodedParams = jsonDecode(params);

      int id = decodedParams['id'] ?? 0;

      String url = '${NetworkUrl.BASE_URL}efuel/shift/attendance?userId=$id';
      // var responseData;
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<AttendancesModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => AttendancesModel.fromJson(json));
      } else {
        return await loginService.getShiftDataServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

// final getCreditListProvider =
//     FutureProvider.family<List<GetCreditListModel>, String>(
//         (ref, params) async {
//   final networkConnected = ref.watch(networkProvider);
//   if (NetworkUrl.STUB_DATA) {
//     return Utils.loadJsonData<GetCreditListModel>('credit_list.json',
//         'credit_list', (json) => GetCreditListModel.fromJson(json));
//   } else if (networkConnected) {
//     try {
//       Map<String, dynamic> decodedParams = jsonDecode(params);

//       int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
//       var loginService = ref.read(loginApiProvider);
//       String url =
//           '${NetworkUrl.BASE_URL}efuel/credit/getcreditlist?petrolPumpId=$petrolPumpId';

//       return await loginService.getCreditListServices(url);
//     } catch (e) {
//       throw ('Failed to load customer list');
//     }
//   } else {
//     throw (StringsUtil.NO_CONNECTION_TEXT);
//   }
// });

final getCreditListProvider =
    FutureProvider.family<List<GetCreditListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<GetCreditListModel>(
      'credit_list.json',
      'credit_list',
      (json) => GetCreditListModel.fromJson(json),
    );
  } else if (networkConnected) {
    try {
      Map<String, dynamic> decodedParams = jsonDecode(params);

      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      var loginService = ref.read(loginApiProvider);

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/getcreditlist?petrolPumpId=$petrolPumpId';

      return await loginService.getCreditListServices(url);
    } catch (e) {
      // pass the actual error message
      throw Exception(e.toString());
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApprovedAdvanceSalaryListProvider =
    FutureProvider.family<ApprovedAdvanceSalary, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);

  int userId = decodedParams['userId'] ?? 0;
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String partUrl = decodedParams['partUrl'] ?? "";

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<ApprovedAdvanceSalary>(
        'advance_salary_list.json',
        'advance_salary_list',
        (json) => ApprovedAdvanceSalary.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?userId=$userId&petrolPumpId=$petrolPumpId';

      return await loginService.getApprovedAdvanceSalaryListServices(url);
    } catch (e) {
      throw ('Failed to load advance salary list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAdvanceSalaryListProvider =
    FutureProvider.family<AdvanceSalaryListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);

  String userId = decodedParams['userId'] ?? '';

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<AdvanceSalaryListModel>(
        'advance_salary_list.json',
        'advance_salary_list',
        (json) => AdvanceSalaryListModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/listofadvancesalary?userId=$userId';

      return await loginService.getAdvanceSalaryListServices(url);
    } catch (e) {
      throw ('Failed to load advance salary list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getProductPriceListProvider =
    FutureProvider.family<List<PriceDetailsModel>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<PriceDetailsModel>('advance_salary_list.json',
        'advance_salary_list', (json) => PriceDetailsModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int petrolPumpId =
          await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/pricedetails?reqType=$params&petrolPumpId=$petrolPumpId';

      return await loginService.getProductPriceListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getProductTypeListProvider =
    FutureProvider.family<List<PriceDetailsModel>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<PriceDetailsModel>('advance_salary_list.json',
        'advance_salary_list', (json) => PriceDetailsModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/pricedetails?reqType=$params';

      return await loginService.getProductPriceListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCreditCustomerListProvider =
    FutureProvider.family<List<CreditApprovalListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<CreditApprovalListModel>(
        'credit_customer_list.json',
        'credit_customer_list',
        (json) => CreditApprovalListModel.fromJson(json));
  } else if (networkConnected) {
    try {
      Map<String, dynamic> decodedParams = jsonDecode(params);
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? "";
      var loginService = ref.read(loginApiProvider);
      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

      return await loginService.getCreditCustomerListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCustomerAttendantListProvider =
    FutureProvider.family<List<CustomerAttendantListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<CustomerAttendantListModel>(
        'credit_customer_list.json',
        'credit_customer_list',
        (json) => CustomerAttendantListModel.fromJson(json));
  } else if (networkConnected) {
    try {
      Map<String, dynamic> decodedParams = jsonDecode(params);
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      var loginService = ref.read(loginApiProvider);
      String url =
          '${NetworkUrl.BASE_URL}efuel/user/customerattendancelist?petrolPumpId=$petrolPumpId';

      return await loginService.getCustomerAttendantListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCreditCustomerDetailsProvider =
    FutureProvider.family<ViewCreditCustomerProfileModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<ViewCreditCustomerProfileModel>(
        'credit_customer_list.json',
        'credit_customer_list',
        (json) => ViewCreditCustomerProfileModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      Map<String, dynamic> decodedParams = jsonDecode(params);

      int id = decodedParams['customerId'] ?? 0;
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? '';

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&customerId=$id';

      return await loginService.getCreditCustomerDetailsServices(url);
    } catch (e) {
      throw ('Failed to load Customer Details');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApprovedRequestProvider =
    FutureProvider.family<List<ApprovedRequestListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      Utils.printLog("Petrol pump Id : ${petrolPumpId}");
      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/approved?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<ApprovedRequestListModel>(
            'stubdata.json',
            'Approved_request_list',
            (json) => ApprovedRequestListModel.fromJson(json));
      } else {
        return await loginService.getApprovedrequestlistServices(url);
      }
      //  responseData;
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApprovalListProvider =
    FutureProvider.family<PendingApprovalListModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? '';

      String url =
          '${NetworkUrl.BASE_URL}efuel/shift/getpendingleavesandfuelapproval?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<PendingApprovalListModel>(
            'shift_attendance_list.json',
            'attendence',
            (json) => PendingApprovalListModel.fromJson(json));
      } else {
        return await loginService.getApprovalDataServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCreditAndSalaryApprovalListProvider =
    FutureProvider.family<List<AdvanceAndCreditListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/creditsalary?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<AdvanceAndCreditListModel>(
            'credit_and_advance_salary_list.json',
            'credit_customer_list',
            (json) => AdvanceAndCreditListModel.fromJson(json));
      } else {
        return await loginService.getCreditAndSalaryApprovalDataServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCreditPaymentApprovalListProvider =
    FutureProvider.family<CreditPaymentModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<CreditPaymentModel>(
            'credit_and_advance_salary_list.json',
            'credit_customer_list',
            (json) => CreditPaymentModel.fromJson(json));
      } else {
        return await loginService.getCreditPaymentApprovalDataServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getExpansesApprovalListProvider =
    FutureProvider.family<PendingApprovalExpansesModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<PendingApprovalExpansesModel>(
            'credit_and_advance_salary_list.json',
            'credit_customer_list',
            (json) => PendingApprovalExpansesModel.fromJson(json));
      } else {
        return await loginService.getExpansesApprovalDataServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getSalesCalculationApprovalProvider =
    FutureProvider.family<List<SalesCalculationApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<SalesCalculationApprovalModel>(
            'credit_and_advance_salary_list.json',
            'credit_customer_list',
            (json) => SalesCalculationApprovalModel.fromJson(json));
      } else {
        return await loginService.getSalesCalculationApprovalServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewShiftListProvider =
    FutureProvider.family<List<ViewShiftDataModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  int userId = decodedParams['userId'] ?? 0;

  String rawStartDate = decodedParams['startDate'] ?? '';
  String rawEndDate = decodedParams['endDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}efuel/shift/present?startDate=$rawStartDate&endDate=$rawEndDate&userId=$userId';
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<ViewShiftDataModel>('stubdata.json',
        'view_present_shift_list', (json) => ViewShiftDataModel.fromJson(json));
  } else {
    if (networkConnected) {
      try {
        var loginService = ref.read(loginApiProvider);

        var responseData = await loginService.viewShiftByIdServices(url);

        return responseData;
      } catch (e) {
        throw ('Failed to fetch data');
      }
    } else {
      throw (StringsUtil.NO_CONNECTION_TEXT);
    }
  }
});

final viewEmployeeAttedanceDetails =
    FutureProvider.family<List<ViewShiftDataModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  // int userId = decodedParams['userId'] ?? 0;

  String semiurl = decodedParams['semiurl'] ?? '';
  // String rawEndDate = decodedParams['endDate'] ?? '';

  String url = '${NetworkUrl.BASE_URL}${semiurl}';
  Utils.printLog("Url attedance details :$url");
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonData<ViewShiftDataModel>('stubdata.json',
        'view_present_shift_list', (json) => ViewShiftDataModel.fromJson(json));
  } else {
    if (networkConnected) {
      try {
        var loginService = ref.read(loginApiProvider);

        var responseData = await loginService.viewShiftByIdServices(url);

        return responseData;
      } catch (e) {
        throw ('Failed to fetch data');
      }
    } else {
      throw (StringsUtil.NO_CONNECTION_TEXT);
    }
  }
});

final getApprovedFuelCreditDetailsProvider =
    FutureProvider.family<List<ViewFuelCreditApprovedModel>, String>(
        (ref, params) async {
  print("📦 Provider received params: $params");
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';
  List<int> creditIds = List<int>.from(decodedParams['creditIds'] ?? []);

  // Convert list into a query parameter
  String creditIdsQuery = creditIds.map((id) => '$id').join(',');

  String url =
      '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditIds=$creditIdsQuery';

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getFuelApprovedCreditDetailsService(url);

      return responseData;
    } catch (e) {
      // throw e.toString();
      // if (!response.isSuccessful) {
      throw Exception('API Error: ${e.toString()} ');
// }
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getApprovalFuelCreditDetailsProvider =
    FutureProvider.family<List<ViewFuelCreditPendingApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String requestType = decodedParams['creditReqType'] ?? '';
  String date = decodedParams['createdDate'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';

  // String url = '';

  String url =
      '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&createdDate=$date';

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getFuelPendingCreditDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelCreditDetailsProvider =
    FutureProvider.family<List<ViewFuelCreditPendingApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String requestType = decodedParams['creditReqType'] ?? '';
  String creditId = decodedParams['creditId'] ?? '';
  String date = decodedParams['createdDate'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';

  String url = '';

  if (creditId.isNotEmpty) {
    url =
        '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditId=$creditId&creditReqType=$requestType&createdDate=$date';
  } else {
    url =
        '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&approvedDate=$date';
  }

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getFuelPendingCreditDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelSaleListProvider =
    FutureProvider.family<NonFuleSaleListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int id = decodedParams['id'] ?? 0;

  String url = '${NetworkUrl.BASE_URL}$partUrl?userId=$id';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<NonFuleSaleListModel>('stubdata.json',
            'pendingList', (json) => NonFuleSaleListModel.fromJson(json));
      } else {
        var responseData = await loginService.getNonFuelSaleListService(url);

        return responseData;
      }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAllComplainesProvider =
    FutureProvider.family<AllComplainesList, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  // String year = decodedParams['year'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonDataobject<AllComplainesList>('stubdata.json',
            'pendingList', (json) => AllComplainesList.fromJson(json));
      } else {
        var responseData = await loginService.getAllComplainesService(url);

        return responseData;
      }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCSOReportsProvider =
    FutureProvider.family<List<CSOReportsListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getCSOReportsService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAllCertificateProvider =
    FutureProvider.family<CertificateListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getCertificateService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addCertificateAPiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    // int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;
    List<File> image3 = params['image3'] as List<File>? ?? [];

    // List<File>? image3 = params['image3'] as List<File>? ?? List<File>();
    String imageKey3 = params['filekeyname3'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      "",
      File(''),
      "",
      "",
      '',
      File(''),
      imageKey3,
      image3,
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updateCertificateProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  // final networkConnected = ref.watch(networkProvider);
  // if (networkConnected) {
  try {
    var loginService = ref.read(loginApiProvider);
    // int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;
    List<File> image3 = params['image3'] as List<File>? ?? [];

    // List<File>? image3 = params['image3'] as List<File>? ?? List<File>();
    String imageKey3 = params['filekeyname3'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      "",
      File(''),
      "",
      "",
      "",
      File(''),
      imageKey3,
      image3,
    );

    Utils.printLog("Responce in Provider $responseData");
    return responseData;
  } catch (e) {
    throw ('Failed to load');
  }
  // } else {
  //   throw (StringsUtil.NO_CONNECTION_TEXT);
  // }
});

final updateAdminProfileProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  // final networkConnected = ref.watch(networkProvider);
  // if (networkConnected) {
  try {
    var loginService = ref.read(loginApiProvider);
    // int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 =
        Map<String, dynamic>.from(params['jsonData'] ?? {});
    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      "",
      "",
      "",
      File(''),
      "",
      [],
    );

    Utils.printLog("Responce in Provider $responseData");
    return responseData;
  } catch (e) {
    throw ('Failed to load');
  }
  // } else {
  //   throw (StringsUtil.NO_CONNECTION_TEXT);
  // }
});

final getCSOReportsViewProvider =
    FutureProvider.family<GetCsoReportsViewModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String fromDate = decodedParams['fromDate'] ?? '';
  String toDate = decodedParams['toDate'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?fromDate=$fromDate&toDate=$toDate&petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getCsoReportViewService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewCSOReportsProvider =
    FutureProvider.family<ViewCsoListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String serialNo = decodedParams['serialNo'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&serialNo=$serialNo';
  Utils.printLog("url $url");
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.viewCsoReportService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getDailySalesRegisterProvider =
    FutureProvider.family<DailySalesRegisterListModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int id = decodedParams['id'] ?? 0;

  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$id';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDailySalesRegisterService(url);

      return responseData;
      // }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getMeterReadingProvider =
    FutureProvider.family<MeeterReadingModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String fuelType = decodedParams['fuelType'] ?? '';
  String yesterDayDate = decodedParams['yesterDayDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&fuelType=$fuelType&date=$yesterDayDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getMeeterReadingService(url);

      return responseData;
      // }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAllAuditReportProvider =
    FutureProvider.family<GetAllAuditReportModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getAllAuditReportService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getTotalRevenueProvider =
    FutureProvider.family<DashboardRevenueModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getTotalFuelRevenueService(url);
    } catch (e) {
      throw ('Failed to load revenue');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelTypeListProvider =
    FutureProvider.family<FuelTypeListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getFuelTypeListService(url);
    } catch (e) {
      // If `e` is an ApiException or plain String, pass it through
      if (e is ApiException) {
        throw e.message; // Only the custom message
      } else if (e is String) {
        rethrow;
      } else {
        throw 'Failed to load';
      }
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelPriceDetailsProvider =
    FutureProvider.family<List<FuelPriceDetails>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getFuelPriceDetailsService(url);
    } catch (e) {
      // If `e` is an ApiException or plain String, pass it through
      if (e is ApiException) {
        throw e.message; // Only the custom message
      } else if (e is String) {
        rethrow;
      } else {
        throw 'Failed to load';
      }
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getClosingVolumeProvider =
    FutureProvider.family<List<ClosingVolumeFuelTypeModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getClosingVolumeService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteAuditReportProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAuditByDateReportProvider =
    FutureProvider.family<GetAuditByDateReportModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String auditReportType = decodedParams['auditReportType'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&auditReportType=$auditReportType';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getAuditReportByDateService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewAuditReportDetailsProvider =
    FutureProvider.family<GetAuditDetailsModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String date = decodedParams['date'] ?? '';
  String auditReportType = decodedParams['auditReportType'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$date&auditReportType=$auditReportType';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.viewAuditReportDetailService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addAuditReportAPiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    // int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final createPostApiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    final body = params['jsonData'] is Map<String, dynamic>
        ? params['jsonData']
        : <String, dynamic>{};
    try {
      if (NetworkUrl.STUB_DATA) {
        SuccessErrorMessageModel params =
            {'success': "Successfully Added"} as SuccessErrorMessageModel;
        return params;
      } else {
        var loginService = ref.read(loginApiProvider);

        String partUrl = params['url'] ?? '';

        String url = '${NetworkUrl.BASE_URL}$partUrl';

        var responseData = await loginService.createPostApiServices(
          url,
          json.encode(body),
        );

        return responseData;
      }
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateListPutApiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    var body = params['jsonData'] as List<Map<String, dynamic>>;

    try {
      if (NetworkUrl.STUB_DATA) {
        SuccessErrorMessageModel params =
            {'success': "Successfully Added"} as SuccessErrorMessageModel;
        return params;
      } else {
        var loginService = ref.read(loginApiProvider);

        String partUrl = params['url'] ?? '';

        String url = '${NetworkUrl.BASE_URL}$partUrl';

        var responseData = await loginService.updatePutAPiServices(
          url,
          json.encode(body),
        );

        return responseData;
      }
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updatePutApiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
  (ref, params) async {
    final networkConnected = ref.watch(networkProvider);

    if (!networkConnected) {
      throw (StringsUtil.NO_CONNECTION_TEXT);
    }

    final jsonData = params['jsonData'];
    final partUrl = params['url'] ?? '';
    final url = '${NetworkUrl.BASE_URL}$partUrl';

    dynamic body;
    if (jsonData is Map<String, dynamic>) {
      body = json.encode(jsonData);
    } else if (jsonData is List<Map<String, dynamic>>) {
      body = json.encode(jsonData);
    } else {
      throw Exception("Invalid jsonData type. Must be Map or List<Map>.");
    }

    Utils.printLog("Request Body: $body");
    Utils.printLog("URL: $url");

    try {
      if (NetworkUrl.STUB_DATA) {
        await Future.delayed(const Duration(seconds: 1));
        return SuccessErrorMessageModel(message: "Stub: Successfully Added");
      } else {
        final loginService = ref.read(loginApiProvider);
        final responseData = await loginService.updatePutAPiServices(url, body);
        return responseData;
      }
    } catch (e) {
      throw Exception("Failed to update data.");
    }
  },
);

final getTankAndStockProvider =
    FutureProvider.family<DipAndStockModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String fuelType = decodedParams['fuelType'] ?? '';
  String yesterDayDate = decodedParams['yesterDayDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&fuelType=$fuelType&yesterdayDate=$yesterDayDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDipAndStockService(url);

      return responseData;
      // }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getDailySalesProvider =
    FutureProvider.family<YesterdaySalesCalculationModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String fuelType = decodedParams['fuelType'] ?? '';
  String yesterDayDate = decodedParams['yesterDayDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&fuelType=$fuelType&saleDate=$yesterDayDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getSalesCalculationService(url);

      return responseData;
      // }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getAllDailySalesRegisterProvider =
    FutureProvider.family<GetDailySalesRegisterModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String fuelType = decodedParams['fuelType'] ?? '';
  String yesterDayDate = decodedParams['yesterDayDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$yesterDayDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getAllSalesCalculationService(url);

      return responseData;
      // }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getExpansesListProvider =
    FutureProvider.family<List<ExpansesList>, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? "";
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getExpansesListService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewExpansesListProvider =
    FutureProvider.family<ViewExpensesModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?expenseId=$id&petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.viewExpansesListService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewOtherExpansesListProvider =
    FutureProvider.family<ViewOtherExpanseModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?expenseId=$id&petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.viewOtherExpansesListService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteExpansesProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      int roleId = params['roleId'] as int;
      String partUrl = params['partUrl'] as String;
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?expenseId=$id&roleId=$roleId';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      if (e is ApiException) {
        throw e.message; // Only the custom message
      } else if (e is String) {
        rethrow;
      } else {
        throw 'Failed to load';
      }
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deletePaymentProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl?paymentId=$id';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      if (e is ApiException) {
        throw e.message;
      } else if (e is String) {
        rethrow;
      } else {
        throw 'Failed to load';
      }
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteCertificateProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl?certificateId=$id';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});
final getSalesCalculationProvider =
    FutureProvider.family<SaleCalculationListModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String year = decodedParams['year'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl?userId=$id';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      if (!NetworkUrl.STUB_DATA) {
        SaleCalculationListModel stubData = SaleCalculationListModel(
          allDateWithMonth: AllDateWithMonths(
            month: "April",
            dateList: [
              DateLists(date: "01-04-2025", managerName: "Suresh Kumar"),
              DateLists(date: "02-04-2025", managerName: "Anita Sharma"),
              DateLists(date: "03-04-2025", managerName: "Rajeev Verma"),
              DateLists(date: "04-04-2025", managerName: "Deepa Nair"),
            ],
          ),
        );
        return stubData;
      } else {
        var responseData =
            await loginService.getSaleCalculationListService(url);

        return responseData;
      }
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getDensityListProvider =
    FutureProvider.family.autoDispose<DensityList, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';
  String url = '${NetworkUrl.BASE_URL}$partUrl';
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDensityList(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getcreateNonFueldetails = FutureProvider.family
    .autoDispose<GetCreateNonFuelDetails, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getcreateNonFueldetails(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getdispensingUnitList = FutureProvider.family
    .autoDispose<DispensingUnitList, String>((ref, params) async {
  // ref.keepAlive(); // <--- ensures provider value stays in memory

  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDispensingUnitList(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getExpensesSaleCalculation = FutureProvider.family
    .autoDispose<ExpenseSaleCalCulation, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getExpensesSaleCalculation(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getSaleCalculationPaymentDetail = FutureProvider.family
    .autoDispose<List<PayMentDetailSaleCalculation>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getSalePaymentDetail(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});
final getCreditSaleCalCulation = FutureProvider.family
    .autoDispose<CreditSaleCalculation, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getCreditSaleCalculation(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getdispensingUnitDetail = FutureProvider.family
    .autoDispose<DispensingUnitDetails, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  // ref.keepAlive(); // <--- ensures provider value stays in memory

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String url = '${NetworkUrl.BASE_URL}$partUrl';
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDispensingUnitDetils(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelSaleDetailsProvider = FutureProvider.family
    .autoDispose<ViewSalesCalculationModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      var responseData = await loginService.getFuleSalesDetailsServices(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getSummaryReportProvider = FutureProvider.family
    .autoDispose<ReportSummaryModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getReportSummaryServices(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewDailyRegisterProvider =
    FutureProvider.family<List<ViewDailySalesRegisterModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String partUrl = decodedParams['partUrl'] ?? '';
  String saleDate = decodedParams['saleDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?saleDate=$saleDate&petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getSaleRegisterDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewStockVariationProvider =
    FutureProvider.family<ViewStockVariationModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String partUrl = decodedParams['partUrl'] ?? '';
  String saleDate = decodedParams['saleDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$saleDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getStockVariationService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelSaleProvider =
    FutureProvider.family<List<ViewNonFuleSaleModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String soldDate = decodedParams['soldDate'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  int userId = decodedParams['userId'] ?? 0;

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?userId=$userId&soldDate=$soldDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getNonFuelSaleDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelApprovedCreditDetailsProvider =
    FutureProvider.family<List<ViewNonFuelCreditPendingApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String requestType = decodedParams['creditReqType'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';
  String date = decodedParams['createdDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&approvedDate=$date';
  Utils.printLog("URL Get Credit Details :::::  $url");

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getNonFuelPendingCreditDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelApprovalCreditDetails =
    FutureProvider.family<List<ViewNonFuelCreditPendingApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String requestType = decodedParams['creditReqType'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';
  String creditIds = decodedParams['creditIds'] ?? '';

  Utils.printLog("Selected Credit $creditIds");
  String date = decodedParams['createdDate'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&approvedDate=$date';
  Utils.printLog("URL Get Credit Details :::::  $url");

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getNonFuelPendingCreditDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelCreditDetailsProvider =
    FutureProvider.family<List<ViewNonFuelCreditPendingApprovalModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String requestType = decodedParams['creditReqType'] ?? '';
  String date = decodedParams['createdDate'] ?? '';
  String name = decodedParams['name'] ?? '';

  List<int> creditIds =
      List<int>.from(decodedParams['creditIds'] ?? []); // Extract list

  Utils.printLog("Selected Credit $creditIds");

  // Convert list into a query parameter
  String creditIdsQuery = creditIds.map((id) => '$id').join(',');
  Utils.printLog("Selected Credits $creditIdsQuery");

  String partUrl = decodedParams['partUrl'] ?? '';
  String id = decodedParams['id'] ?? '';

  String url = "";
  if (name.toString() == "Completed") {
    Utils.printLog("Completed  ID :::::  $name");

    url =
        '${NetworkUrl.BASE_URL}efuel/credit/nonfuelcreditapproveddetails?customerId=$id&creditIds=$creditIdsQuery';
  } else if (name.toString() == "Approved") {
    Utils.printLog("Approved ID :::::  $name");

    url =
        '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&approvedDate=$date';
  } else {
    Utils.printLog("Approveal ID :::::  $name");

    url =
        '${NetworkUrl.BASE_URL}${partUrl}customerId=$id&creditReqType=$requestType&createdDate=$date';
  }
  Utils.printLog("URL Get Credit Details :::::  $url");

  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var responseData =
          await loginService.getNonFuelPendingCreditDetailsService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewRejectedCredittProvider =
    FutureProvider.family<SuccessErrorMessageModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // Decode the string back to a map
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int customerId = decodedParams['customerId'];

      List<int> creditIds =
          List<int>.from(decodedParams['creditIds'] ?? []); // Extract list

      Utils.printLog("Selected Credit $creditIds");

      // Convert list into a query parameter
      String creditIdsQuery = creditIds.map((id) => '$id').join(',');
      Utils.printLog("Selected Credits $creditIdsQuery");

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?creditIds=$creditIdsQuery&customerId=$customerId';

      var responseData = await loginService.viewRejectedCreditServices(url);

      return responseData;
    } catch (e) {
      throw ('Failed to load leaves');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getFuelStockLevelsProvider =
    FutureProvider.family<FuelStockLevels, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

      var responseData = await loginService.getStockLevelServices(url);

      return responseData;
    } catch (e) {
      throw ('Failed to load fuel stock levels');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getStockLevelsVariationProvider =
    FutureProvider.family<FuelStockLogResponse, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

      var responseData = await loginService.getStockLevelVeriationServices(url);

      return responseData;
    } catch (e) {
      throw ('Failed to load fuel stock levels');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getNonFuelStockLevelsProvider =
    FutureProvider.family<ViewNonFuleStockLevelModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);

      String partUrl = decodedParams['partUrl'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

      var responseData = await loginService.getNonFuelStockLevelServices(url);

      return responseData;
    } catch (e) {
      throw ('Failed to load non-fuel stock levels');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewLeaveAndPendingListProvider =
    FutureProvider.family<List<ViewLeaveAndPendingModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // Decode the string back to a map
      Map<String, dynamic> decodedParams = jsonDecode(params);

      int userId = decodedParams['id'] ?? 0;
      String rawStartDate = decodedParams['startDate'] ?? '';
      String rawEndDate = decodedParams['endDate'] ?? '';
      String status = decodedParams['status'] ?? '';
      if (rawStartDate.isEmpty || rawEndDate.isEmpty) {
        throw ("Invalid parameters received");
      }

      // Parse the input date
      DateTime startDateTime = DateFormat("dd-MM-yyyy").parse(rawStartDate);

      DateTime endDateTime = DateFormat("dd-MM-yyyy").parse(rawEndDate);

      // Format the date to "dd-MM-yyyy HH:mm"
      String formattedStartDate =
          DateFormat("dd-MM-yyyy").format(startDateTime);
      String formattedEndDate = DateFormat("dd-MM-yyyy").format(endDateTime);

      Utils.printLog("Formatted StartDate: $formattedStartDate");
      Utils.printLog("Formatted EndDate: $formattedEndDate");

      String url =
          '${NetworkUrl.BASE_URL}efuel/shift/leavesbystatus?startDate=$formattedStartDate&userId=$userId&status=$status';

      // Append endDate only if status is FULL_DAY
      if (formattedStartDate != formattedEndDate) {
        url += "&endDate=$formattedEndDate";
      }

      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<ViewLeaveAndPendingModel>('stubdata.json',
            'pendingList', (json) => ViewLeaveAndPendingModel.fromJson(json));
      } else {
        var responseData = await loginService.viewLeaveByIdServices(url);

        return responseData;
      }
    } catch (e) {
      throw ('Failed to load leaves');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final leaveShiftRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    var body = params['jsonData'] as Map<String, dynamic>;

    try {
      if (NetworkUrl.STUB_DATA) {
        await addLeaveRequest(body);
        SuccessErrorMessageModel params =
            {'success': "Successfully Added"} as SuccessErrorMessageModel;
        return params;
      } else {
        var loginService = ref.read(loginApiProvider);

        String partUrl = params['url'] ?? '';

        String url = '${NetworkUrl.BASE_URL}$partUrl';

        var responseData = await loginService.createPostApiServices(
          url,
          json.encode(body),
        );

        return responseData;
      }
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

// Load JSON from assets and copy it to local storage
Future<File> loadAndCopyJsonToLocalStorage() async {
  final directory = await getApplicationDocumentsDirectory();
  final localFile = File('${directory.path}/attendance.json');

  if (!await localFile.exists()) {
    // Read JSON from assets
    String jsonString = await rootBundle.loadString('assets/attendance.json');

    // Write it to a file in local storage
    await localFile.writeAsString(jsonString);
  }
  return localFile;
}

Future<List<Map<String, dynamic>>> readAttendanceData() async {
  final file = await loadAndCopyJsonToLocalStorage();
  String jsonString = await file.readAsString();
  Map<String, dynamic> jsonData = json.decode(jsonString);
  return List<Map<String, dynamic>>.from(jsonData['attendence']);
}

Future<void> addLeaveRequest(Map<String, dynamic> newLeave) async {
  final file = await loadAndCopyJsonToLocalStorage();

  // Read existing data
  List<Map<String, dynamic>> attendanceData = await readAttendanceData();

  // Add new leave request
  attendanceData.add(newLeave);

  // Write updated JSON back to file
  String updatedJson = json.encode({"attendence": attendanceData});
  await file.writeAsString(updatedJson);
}

final createSalesCalculationProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String partUrl = params['url'];
      // String jsonKeyName = params['jsonKeyName'];
      var body = (params['jsonData'] as Map<String, dynamic>);

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.postFormDataServices(
          url, "SalesCalculationJson", json.encode(body), "", File(""), "");

      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateSalesCalculationProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String partUrl = params['url'];
      // String jsonKeyName = params['jsonKeyName'];
      var body = (params['jsonData'] as Map<String, dynamic>);

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultipartFormDataServices(
          url, "SalesCalculationJson", json.encode(body), "", File(""), "");

      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final creditNonFuelCustomerRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var body = (params['jsonData'] as List<Map<String, dynamic>>);

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.createPostApiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final initialSetupRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var body = (params['jsonData'] as Map<String, dynamic>);

      String partUrl = params['url'] ?? '';
      String url = '${NetworkUrl.BASE_URL}$partUrl';

      Utils.printLog("Submitting to URL: $url");
      var responseData = await loginService.createPostApiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      Utils.printLog('Error in initialSetupRequestProvider: $e');
      throw ('Failed to submit initial setup');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateCreditCustomerRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      List<Map<String, dynamic>>? body =
          params['jsonData'] is List<Map<String, dynamic>>
              ? params['jsonData'] as List<Map<String, dynamic>>
              : null;

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final editnonfuelsalecreate =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      List<Map<String, dynamic>>? body =
          params['jsonData'] is List<Map<String, dynamic>>
              ? params['jsonData'] as List<Map<String, dynamic>>
              : null;
      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';
      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final editnonfuelsale =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      // Extracts the List<Map<String, dynamic>> from params
      var body = (params['jsonData'] as List<
          Map<String,
              dynamic>>); // This assumes 'jsonData' holds the list of maps

      String partUrl = params['url'] ?? '';
      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body), // Sends the JSON-encoded body
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final creditCustomerRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = (params['jsonData'] as List<Map<String, dynamic>>);

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.createPostApiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateLeaveRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = params['jsonData'] as Map<String, dynamic>;
      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateAdvanceSalaryProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = params['jsonData'] as Map<String, dynamic>;

      String partUrl = params['url'] ?? '';
      int advanceSalaryId = params['advanceSalaryId'] ?? 0;

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?advanceSalaryId=$advanceSalaryId';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final createAdvanceSalaryProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    var body = params['jsonData'] as Map<String, dynamic>;

    try {
      if (NetworkUrl.STUB_DATA) {
        await addLeaveRequest(body);
        SuccessErrorMessageModel params =
            {'success': "Successfully Added"} as SuccessErrorMessageModel;
        return params;
      } else {
        var loginService = ref.read(loginApiProvider);

        String partUrl = params['url'] ?? '';

        String url = '${NetworkUrl.BASE_URL}$partUrl';

        var responseData = await loginService.createPostApiServices(
          url,
          json.encode(body),
        );

        return responseData;
      }
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final approveCreditRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var body = (params['jsonData'] as List<Map<String, dynamic>>)
          .map((map) =>
              map.map((key, value) => MapEntry(key, (value as int?) ?? 0)))
          .toList();

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteShiftProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['selectedId'];

      String url =
          '${NetworkUrl.BASE_URL}efuel/shift/leave?leaveId=$selectedId';

      var responseData = await loginService.deleteIdByIdServices(url, "");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteAdvanceSalaryProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['userId'];

      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/deleteadvancesalary?advanceSalaryId=$selectedId';

      var responseData = await loginService.deleteIdByIdServices(url, "");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deletePendingApprovalProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var selectedId = params['selectedId'];
      var body = (params['requestData'] as List<Map<String, dynamic>>)
          .map((map) =>
              map.map((key, value) => MapEntry(key, (value as int?) ?? 0)))
          .toList();
      String url =
          '${NetworkUrl.BASE_URL}efuel/credit/deletecredits?customerId=$selectedId';

      var responseData = await loginService.deleteIdByIdServices(url, body);
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteApiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['id'] as int;
      String fuelType = params['fuelType'] as String;
      String url =
          '${NetworkUrl.BASE_URL}efuel/stock/removestock?id=$id&stockType=$fuelType';

      var responseData = await loginService.deleteIdByIdServices(url, params);
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateApiByIdsProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
  (ref, params) async {
    final networkConnected = ref.watch(networkProvider);
    if (!networkConnected) {
      throw StringsUtil.NO_CONNECTION_TEXT;
    }

    try {
      final loginService = ref.read(loginApiProvider);
      final List<int> ids =
          params['id'] is int ? [params['id']] : List<int>.from(params['id']);
      final String partUrl = params['partUrl'] as String;
      final int petrolPumpId = params['petrolPumpId'] as int;
      final int userId = params['userId'] as int;

      final String idQuery = ids.join(',');
      final String url =
          '${NetworkUrl.BASE_URL}$partUrl?userId=$userId&petrolPumpId=$petrolPumpId&notificationIds=$idQuery';

      Utils.printLog("Formatted URL: $url");

      final responseData = await loginService.updatePutAPiServices(url, '');
      return responseData;
    } catch (e) {
      Utils.printLog('Error in updateApiByIdsProvider: $e');
      throw ('Failed to update notifications');
    }
  },
);

final deleteDespensingUnitProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl?dispensingUnitId=$id';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final approveAdvanceSalaryProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var selectedUserId = params['selectedId'];
      var isApproved = params['status'];
      var remarks = params['remarks'];
      var adminId = params['userId'];
      var approvedAmount = params['approvedAmount'];
      var partUrl = params['partUrl'];

      String url;
      if (approvedAmount == null || approvedAmount.toString().trim().isEmpty) {
        url =
            '${NetworkUrl.BASE_URL}$partUrl?requestId=$selectedUserId&isApproved=$isApproved&remarks=$remarks&approverUserId=$adminId';
      } else {
        url =
            '${NetworkUrl.BASE_URL}$partUrl?requestId=$selectedUserId&isApproved=$isApproved&approvedAmount=$approvedAmount&approverUserId=$adminId';
      }

      var responseData = await loginService.createPostApiServices(url, "");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final postApiThroughUrlProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var partUrl = params['partUrl'] ?? "";

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.createPostApiServices(url, "");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final approveAndLeaveProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedId = params['selectedId'];
      var status = params['status'];
      var remarks = params['remarks'];
      var adminId = params['userId'];

      String url = '';
      if (status == "false") {
        url =
            '${NetworkUrl.BASE_URL}efuel/shift/leaveapprove?leaveId=$selectedId&adminId=$adminId&approve=$status&remarks=$remarks';
      } else {
        url =
            '${NetworkUrl.BASE_URL}efuel/shift/leaveapprove?leaveId=$selectedId&adminId=$adminId&approve=$status';
      }

      var responseData = await loginService.updatePutAPiServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final rejectApprovalProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var selectedCustomerId = params['selectedId'];
      var body = (params['request'] as List<Map<String, dynamic>>)
          .map((map) =>
              map.map((key, value) => MapEntry(key, (value as int?) ?? 0)))
          .toList();
      var remarks = params['remarks'];
      var adminId = params['userId'];

      String url = '';

      url =
          '${NetworkUrl.BASE_URL}efuel/credit/creditapprove?customerId=$selectedCustomerId&remarks=$remarks&approve=false&approverId=$adminId';

      var responseData =
          await loginService.updatePutAPiServices(url, jsonEncode(body));
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final createCsoReportRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      final body = params['jsonData'] as Map<String, dynamic>;

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.createPostApiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateCsoReportRequestProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      final body = params['jsonData'] as Map<String, dynamic>;

      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updatePendingCreditProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String customerId = params['customerId']?.toString() ?? "0";

    String partUrl = params['url'] as String? ?? "";
    String jsonKeyName = params['jsonKeyName'] as String? ?? "";

    List<Map<String, dynamic>> body = (params['jsonData'] as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();

    File driverImage = params['selectedDriverImage'] as File? ?? File("");
    File receiptImage = params['selectedReceptImage'] as File? ?? File("");

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultipleImageFormDataServices(
      url,
      jsonKeyName,
      json.encode(body),
      customerId,
      driverImage,
      receiptImage,
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

// final updatePendingFuelCreditProvider =
//     FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
//         (ref, params) async {
//   final networkConnected = ref.watch(networkProvider);
//   if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

//   try {
//     var loginService = ref.read(loginApiProvider);

//     String customerId = params['customerId']?.toString() ?? "0";
//     String partUrl = params['url'] as String? ?? "";
//     String jsonKeyName = params['jsonKeyName'] as String? ?? "";

//     List<Map<String, dynamic>> body = (params['jsonData'] as List<dynamic>)
//         .map((e) => e as Map<String, dynamic>)
//         .toList();

//     String remarks = params['remarks'] as String? ?? "";

//     File? driverImage = File("");
//     File? receiptImage = File("");

//     String url = '${NetworkUrl.BASE_URL}$partUrl';

//     var responseData = await loginService.postMultipleBaseFormDataServices(
//       url,
//       jsonKeyName,
//       json.encode(body),
//       customerId,
//       driverImage,
//       receiptImage,
//       remarks,
//     );

//     return responseData;
//   } catch (e) {
//     throw ('Failed to update credit');
//   }
// });


// final updatePendingFuelCreditProvider =
//     FutureProvider.family<SuccessErrorMessageModel, Map<dynamic, dynamic>>(
//   (ref, params) async {
//     final networkConnected = ref.watch(networkProvider);
//     if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

//     try {
//       var loginService = ref.read(loginApiProvider);

//       String customerId = params['customerId']?.toString() ?? "0";
//       String partUrl = params['url'] as String? ?? "";
//       String jsonKeyName = params['jsonKeyName'] as String? ?? "";

//       List<Map<String, dynamic>> body = (params['jsonData'] as List<dynamic>)
//           .map((e) => e as Map<String, dynamic>)
//           .toList();

//       String remarks = params['remarks'] as String? ?? "";

//       // ✅ Read file lists from params
//       List<File> driverImages = (params['driverImages'] as List<dynamic>)
//           .map((e) => e as File)
//           .toList();
//       List<File> receiptImages = (params['receiptImages'] as List<dynamic>)
//           .map((e) => e as File)
//           .toList();


//           Utils.printLog("driverImages :::: $driverImages    receiptImages ::::$receiptImages  ");

//       String url = '${NetworkUrl.BASE_URL}$partUrl';

//       // ✅ Pass file lists to the service method
//       var responseData = await loginService.postMultipleBaselistFormDataServices(
//         url,
//         jsonKeyName,
//         json.encode(body),
//         customerId,
//         driverImages,
//         receiptImages,
//         remarks,
//       );

//       return responseData;
//     } catch (e) {
//       throw ('Failed to update credit');
//     }
//   },
// );

final updatePendingFuelCreditProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<dynamic, dynamic>>(
  (ref, params) async {
    final networkConnected = ref.watch(networkProvider);
    if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

    try {
      final loginService = ref.read(loginApiProvider);

      final String customerId = params['customerId']?.toString() ?? "0";
      final String partUrl = params['url'] as String? ?? "";
      final String jsonKeyName = params['jsonKeyName'] as String? ?? "";
      final String remarks = params['remarks'] as String? ?? "";

      final List<Map<String, dynamic>> body = (params['jsonData'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList();

      final List<File> driverImages = (params['driverImages'] as List<dynamic>)
          .whereType<File>()
          .toList();

      final List<File> receiptImages = (params['receiptImages'] as List<dynamic>)
          .whereType<File>()
          .toList();

      Utils.printLog("driverImages: $driverImages");
      Utils.printLog("receiptImages: $receiptImages");

      final String url = '${NetworkUrl.BASE_URL}$partUrl';

      final responseData = await loginService.postMultipleBaselistFormDataServices(
        url,
        jsonKeyName,
        json.encode(body),
        customerId,
        driverImages,
        receiptImages,
        remarks,
      );

      return responseData;
    } catch (e, stack) {
      Utils.printLog("❌ Error in updatePendingFuelCreditProvider: $e");
      Utils.printLog("🪵 Stacktrace: $stack");
      throw ('Failed to update credit');
    }
  },
);



final addDsrProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String fuelDataKey = params['fuelDataKey'] as String? ?? "";

    List<Map<String, dynamic>> invoiceData = (params['jsonInvoiceData'] as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();
    int userId = params['userId'] ?? 0;

    String url = '${NetworkUrl.BASE_URL}$partUrl?userId=$userId';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      fuelDataKey,
      json.encode(invoiceData),
      petrolPumpID,
      "",
      File(""),
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updateDsrProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String fuelDataKey = params['fuelDataKey'] as String? ?? "";

    List<Map<String, dynamic>> invoiceData = (params['jsonInvoiceData'] as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();

    String imageKey1 = "dailySalesReportImage";

    File? invoicePdf = params['invoicePdf'] as File? ?? File("");

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultiplePurchaseFormDataServices(
      url,
      fuelDataKey,
      json.encode(invoiceData),
      petrolPumpID,
      imageKey1,
      invoicePdf,
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final getAllAdminNotificationListProvider =
    FutureProvider.family<List<NotificationListModel>, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      Map<String, dynamic> decodedParams = jsonDecode(params);
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      int userId = decodedParams['userId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? '';

      String url =
          '${NetworkUrl.BASE_URL}$partUrl?userId=$userId&petrolPumpId=$petrolPumpId';
      if (NetworkUrl.STUB_DATA) {
        return Utils.loadJsonData<NotificationListModel>(
            'all_notification_list.json',
            'notification_list',
            (json) => NotificationListModel.fromJson(json));
      } else {
        return await loginService.getAllNotificationListServices(url);
      }
    } catch (e) {
      throw ('No Data Found');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final purchaseFuelProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String fuelDataKey = params['fuelDataKey'] as String? ?? "";

    Map<String, dynamic> invoiceData =
        params['jsonInvoiceData'] as Map<String, dynamic>;

    String fuelTypeKey = params['fuelTypeKey'] as String? ?? "";

    List<Map<String, dynamic>> fuelTypes =
        (params['jsonFuelTypesData'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();

    String imageKey1 = "invoicePdf";

    File? invoicePdf = params['invoicePdf'] as File? ?? File("");

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      fuelDataKey,
      json.encode(invoiceData),
      petrolPumpID,
      imageKey1,
      invoicePdf,
      fuelTypeKey,
      json.encode(fuelTypes),
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updatePurchaseFuelProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    int petrolPumpID = params['petrolPumpID'] ?? 0;
    String partUrl = params['url'] as String? ?? "";
    String fuelDataKey = params['fuelDataKey'] as String? ?? "";

    Map<String, dynamic> invoiceData =
        params['jsonInvoiceData'] as Map<String, dynamic>;

    String fuelTypeKey = params['fuelTypeKey'] as String? ?? "";

    List<Map<String, dynamic>> fuelTypes =
        (params['jsonFuelTypesData'] as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();

    File? invoicePdf = params['invoicePdf'] as File? ?? File("");

    String imageKey1 = "invoicePdf";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultiplePurchaseFormDataServices(
      url,
      fuelDataKey,
      json.encode(invoiceData),
      petrolPumpID,
      imageKey1,
      invoicePdf,
      fuelTypeKey,
      json.encode(fuelTypes),
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final addAndCloseShiftProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      String fileKeyName = params['filekeyname'];
      var body = params['jsonData'] as Map<String, dynamic>;
      File capturedImage = params['selectedImage'];

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.postFormDataServices(
          url, jsonKeyName, json.encode(body), fileKeyName, capturedImage, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getDespensingUnitListProvider =
    FutureProvider.family<DespensingUnitListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<DespensingUnitListModel>('credit_list.json',
        'credit_list', (json) => DespensingUnitListModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String partUrl = decodedParams['partUrl'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

      return await loginService.getDespensingUnitListServices(url);
    } catch (e) {
      throw ('Failed to load despensing unit list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addDespensingUnitProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      String fileKeyName = params['filekeyname'];
      var body = params['jsonData'] as Map<String, dynamic>;
      File capturedImage = params['selectedImage'];

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.postFormDataServices(
          url, jsonKeyName, json.encode(body), fileKeyName, capturedImage, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addExpensesToAPiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    final loginService = ref.read(loginApiProvider);
    final partUrl = params['url'] as String? ?? "";
    final jsonKey1 = params['jsonKey1'] as String? ?? "";
    final imageKey1 = params['filekeyname1'] as String? ?? "";
    final image1 = params['image1'] as File?;

    final jsonDataRaw = params['jsonData'];
    final json1 =
        jsonDataRaw is Map<String, dynamic> ? jsonDataRaw : <String, dynamic>{};

    final url = '${NetworkUrl.BASE_URL}$partUrl';
    Utils.printLog("URL: $url");

    final responseData =
        await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1 ?? File(""),
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    Utils.printLog("Response: $responseData");
    return responseData;
  } catch (e, stack) {
    Utils.printLog('Error in addExpensesToAPiProvider: $e\n$stack');
    throw ('Failed to upload Excel');
  }
});

final updateDgFuelProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String partUrl = params['url'] as String? ?? "";
      String jsonKey1 = params['jsonKey1'] as String? ?? "";

      Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

      File? image1 = params['image1'] as File? ?? File("");
      String imageKey1 = params['filekeyname1'] as String? ?? "";

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultiplePurchaseFormDataServices(
        url,
        jsonKey1,
        json.encode(json1),
        0,
        imageKey1,
        image1,
        "",
        "",
        "",
        File(""),
        "",
        [],
      );

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateOtherExpensesProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String partUrl = params['url'] as String? ?? "";
      String jsonKey1 = params['jsonKey1'] as String? ?? "";

      Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

      File? image1 = params['image1'] as File? ?? File("");
      String imageKey1 = params['filekeyname1'] as String? ?? "";

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultipartFormDataServices(
          url, jsonKey1, json.encode(json1), imageKey1, image1, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addOtherExpensesToAPiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final addComplainesToAPiProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKey1'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      "",
      "",
      "",
      File(""),
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updateComplainesProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      String partUrl = params['url'] as String? ?? "";
      String jsonKey1 = params['jsonKey1'] as String? ?? "";

      Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

      File? image1 = params['image1'] as File? ?? File("");
      String imageKey1 = params['filekeyname1'] as String? ?? "";

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultipartFormDataServices(
          url, jsonKey1, json.encode(json1), imageKey1, image1, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewComplainesProvider =
    FutureProvider.family<ViewComplainesModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String date = decodedParams['date'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?date=$date&petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.viewComplainesListService(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateDespensingUnitProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      String fileKeyName = params['filekeyname'];
      var body = params['jsonData'] as Map<String, dynamic>;
      File capturedImage = params['selectedImage'] ?? File("");
      Utils.printLog(" capturedImage  :::: $capturedImage");
      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultipartFormDataServices(
          url, jsonKeyName, json.encode(body), fileKeyName, capturedImage, "");

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

// final updateDespensingUnitProvider =
//     FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
//   (ref, params) async {
//     final networkConnected = ref.watch(networkProvider);
//     if (!networkConnected) {
//       throw Exception(StringsUtil.NO_CONNECTION_TEXT);
//     }

//     try {
//       final loginService = ref.read(loginApiProvider);
//       final String partUrl = params['url'];
//       final String jsonKeyName = params['jsonKeyName'];
//       final Map<String, dynamic> body = params['jsonData'] as Map<String, dynamic>;
//       final String url = '${NetworkUrl.BASE_URL}$partUrl';

//       final dynamic imageParam = params['selectedImage'];
//       final String? fileKeyName = params['filekeyname'];

//       File? capturedImage;
//       if (imageParam != null && imageParam is File) {
//         capturedImage = imageParam;
//         Utils.printLog("Captured image path: ${capturedImage.path}");
//       } else {
//         Utils.printLog("No image selected for update.");
//       }

//       SuccessErrorMessageModel response;
//       if (capturedImage != null && fileKeyName != null) {
//         response = await loginService.putMultipartFormDataServices(
//           url,
//           jsonKeyName,
//           json.encode(body),
//           fileKeyName,
//           capturedImage,
//           "",
//         );
//       } else {
//         response = await loginService.putMultipartFormDataServices(
//           url,
//           jsonKeyName,
//           json.encode(body),
//           "",
//           File(""),
//           ""
//         );
//       }

//       Utils.printLog("Response in Provider: $response");
//       return response;
//     } catch (e, st) {
//       Utils.printLog("updateDespensingUnitProvider Error: $e");
//       Utils.printLog("Stack Trace: $st");
//       throw Exception("Failed to update dispensing unit: $e");
//     }
//   },
// );

final getDensityDetails =
    FutureProvider.family<DensityRegisterDetail, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getDensityDetails(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getTankAndFuleDensityDetails =
    FutureProvider.family<GetAllTankAndFuelTypeModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);

  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);

      var responseData = await loginService.getAllTankAndFuelTypeServices(url);

      return responseData;
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final createDensityRegister =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      var body = params['jsonData'] as List<Map<String, dynamic>>;

      List<File> image3 = params['image3'] as List<File>? ?? [];
      String imageKey3 = params['filekeyname3'] as String? ?? "";

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData =
          await loginService.postMultiplePurchaseFormDataServices(
        url,
        jsonKeyName,
        json.encode(body),
        0,
        "",
        File(''),
        "",
        "",
        '',
        File(''),
        imageKey3,
        image3,
      );

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateDensityRegister =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String partUrl = params['url'];
      String jsonKeyName = params['jsonKeyName'];
      var body = params['jsonData'] as List<Map<String, dynamic>>;

      List<File> image3 = params['image3'] as List<File>? ?? [];
      String imageKey3 = params['filekeyname3'] as String? ?? "";

      Utils.printLog("Multiple images $image3");

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.putMultiplePurchaseFormDataServices(
        url,
        jsonKeyName,
        json.encode(body),
        0,
        "",
        File(''),
        "",
        "",
        '',
        File(''),
        imageKey3,
        image3,
      );

      Utils.printLog("Responce in Provider $responseData");
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getProfitAndLossProvider =
    FutureProvider.family<GetProfitListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getProfitAndLossService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getTankDetailsProvider =
    FutureProvider.family<TankDetails, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';

  String url = '${NetworkUrl.BASE_URL}$partUrl';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getTankDetailsService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getProfitAndLossByMonthProvider =
    FutureProvider.family<ProfitAndLossByMonthModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String fromDate = decodedParams['fromDate'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&monthYear=$fromDate';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getProfitAndLossByMonthService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final viewProfitAndLossProvider =
    FutureProvider.family<ViewProfitAndLossModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String monthYear = decodedParams['monthYear'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&monthYear=$monthYear';
  Utils.printLog("url $url");
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.viewProfitAndLossService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getprimaryCompitatorProvider =
    FutureProvider.family<CompetitorListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getPrimaryCompitatorService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getEditCompitatorProvider =
    FutureProvider.family<GetEditableCompetatiorModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String competitorName = decodedParams['competitorName'] ?? '';
  String monthYear = decodedParams['monthYear'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&competitorName=$competitorName&monthYear=$monthYear';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getEditableCompitatorService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getCompitatorPerformaceProvider =
    FutureProvider.family<CompetitorPerformanceListModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String primary = decodedParams['primaryCompetitorName'] ?? '';
  String secondry = decodedParams['secondaryCompetitorName'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&primaryCompetitorName=$primary&secondaryCompetitorName=$secondry';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getCompitatorPerformanceService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteCompitatorProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      var partUrl = params['url'];

      var body = params['requestData'] as List<String>;

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.deleteIdByIdServices(url, body);
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final updateCompetatorProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);

      var body = params['jsonData'];
      String partUrl = params['url'] ?? '';

      String url = '${NetworkUrl.BASE_URL}$partUrl';

      var responseData = await loginService.updatePutAPiServices(
        url,
        json.encode(body),
      );
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getEmployeeListProvider =
    FutureProvider.family<EmployeeListModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<EmployeeListModel>('stubdata.json',
        'pendingList', (json) => EmployeeListModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      Map<String, dynamic> decodedParams = jsonDecode(params);
      String partUrl = decodedParams['partUrl'] ?? '';
      String date = decodedParams['date'] ?? '';
      int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&date=$date';

      return await loginService.getEmployeeListServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getEmployeeAttendanceProvider =
    FutureProvider.family<EmployeeAttendanceModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int id = decodedParams['userId'] ?? '';

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<EmployeeAttendanceModel>('credit_list.json',
        'credit_list', (json) => EmployeeAttendanceModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String url = '${NetworkUrl.BASE_URL}$partUrl?userId=$id';

      return await loginService.employeeAttendanceServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addCreditCustomerProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKeyName'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

    String jsonKey2 = params['jsonKeyName2'] as String? ?? "";

    List<Map<String, dynamic>> json2 = (params['jsonData2'] as List<dynamic>)
        .map((e) => e as Map<String, dynamic>)
        .toList();

    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    File? image2 = params['image2'] as File? ?? File("");
    String imageKey2 = params['filekeyname2'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      jsonKey2,
      json.encode(json2),
      imageKey2,
      image2,
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updateCreditCustomerProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String jsonKey1 = params['jsonKeyName'] as String? ?? "";

    Map<String, dynamic> json1 = params['jsonData'] as Map<String, dynamic>;

    File? image1 = params['image1'] as File? ?? File("");
    String imageKey1 = params['filekeyname1'] as String? ?? "";

    File? image2 = params['image2'] as File? ?? File("");
    String imageKey2 = params['filekeyname2'] as String? ?? "";

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultiplePurchaseFormDataServices(
      url,
      jsonKey1,
      json.encode(json1),
      0,
      imageKey1,
      image1,
      "",
      "",
      imageKey2,
      image2,
      "",
      [],
    );

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final getAllTransactionProvider =
    FutureProvider.family<AllCreditCustomerTransactionModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  int customerId = decodedParams['customerId'] ?? 0;

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<AllCreditCustomerTransactionModel>(
        'credit_list.json',
        'credit_list',
        (json) => AllCreditCustomerTransactionModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&customerId=$customerId';

      return await loginService.getCustomerTransactionServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final givienCreditProvider =
    FutureProvider.family<GetAllGivenCreditModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int customerId = decodedParams['customerId'] ?? 0;

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<GetAllGivenCreditModel>('credit_list.json',
        'credit_list', (json) => GetAllGivenCreditModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String url = '${NetworkUrl.BASE_URL}$partUrl?customerId=$customerId';

      return await loginService.getAllGivenCreditServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final paymentRecivedProvider =
    FutureProvider.family<PaymentReceivedModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  int customerId = decodedParams['customerId'] ?? 0;

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<PaymentReceivedModel>('credit_list.json',
        'credit_list', (json) => PaymentReceivedModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String url =
          '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&customerId=$customerId';

      return await loginService.getPaymentReceivedServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteEmployeeProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl?employeeId=$id';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final deleteCreditCustomerProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      int id = params['selectedId'] as int;
      String partUrl = params['partUrl'] as String;
      String url = '${NetworkUrl.BASE_URL}$partUrl?customerId=$id';

      var responseData = await loginService.deleteIdByIdServices(url, '');
      return responseData;
    } catch (e) {
      throw ('Failed to load');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final getEmployeeDetailsProvider =
    FutureProvider.family<ViewEmployeeDetailsModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);

  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int id = decodedParams['userId'] ?? '';

  if (NetworkUrl.STUB_DATA) {
    return Utils.loadJsonDataobject<ViewEmployeeDetailsModel>(
        'credit_list.json',
        'credit_list',
        (json) => ViewEmployeeDetailsModel.fromJson(json));
  } else if (networkConnected) {
    try {
      var loginService = ref.read(loginApiProvider);
      String url = '${NetworkUrl.BASE_URL}$partUrl?userId=$id';

      return await loginService.getEmployeeDetailsServices(url);
    } catch (e) {
      throw ('Failed to load customer list');
    }
  } else {
    throw (StringsUtil.NO_CONNECTION_TEXT);
  }
});

final addEmployeeDetailsProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
          Utils.printLog("entered provider ");
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;
Utils.printLog("networkConnected  :: $networkConnected");
  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String employeeKey = params['employeeKey'] as String? ?? "";

    Map<String, dynamic> employeeData =
        params['jsonEmployeeData'] as Map<String, dynamic>;
        Utils.printLog("json employee data in provider ::: $employeeData");

    String profileKey = params['profileImageKey'] as String? ?? "";
    File? profileImage = params['selectedProfileImage'] as File? ?? File("");

    String panKey = params['panImageKey'] as String? ?? "";
    File? panImage = params['selectedPanImage'] as File? ?? File("");

    String aadharKey = params['aadharImageKey'] as String? ?? "";
    File? aadharImage = params['selectedAadharImage'] as File? ?? File("");

    String passBookKey = params['bankPassbookImageKey'] as String? ?? "";
    File? passBookImage = params['selectedPassBookImage'] as File? ?? File("");

    String verificationKey =
        params['policeVerificationImageKey'] as String? ?? "";
    File? verifiactionImage =
        params['selectedVerifiactionImage'] as File? ?? File("");

    String url = '${NetworkUrl.BASE_URL}$partUrl';

<<<<<<< Updated upstream
    var responseData = await loginService.postMultiplePurchaseFormDataServices(
      url,
      employeeKey,
      json.encode(employeeData),
      0,
      "",
      File(""),
      "",
      "",
      "",
      File(""),
      "",
      [],
    );
    Utils.printLog(" responseData in provider ::: $responseData");
=======
    var responseData = await loginService.postMultipleEmployeeFormDataServices(
        url,
        employeeKey,
        json.encode(employeeData),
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

>>>>>>> Stashed changes
    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final updateEmployeeDetailsProvider =
    FutureProvider.family<SuccessErrorMessageModel, Map<String, dynamic>>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  if (!networkConnected) throw StringsUtil.NO_CONNECTION_TEXT;

  try {
    var loginService = ref.read(loginApiProvider);

    String partUrl = params['url'] as String? ?? "";
    String employeeKey = params['employeeKey'] as String? ?? "";

    Map<String, dynamic> employeeData =
        params['jsonEmployeeData'] as Map<String, dynamic>;

    String profileKey = params['profileImageKey'] as String? ?? "";
    File? profileImage = params['selectedProfileImage'] as File? ?? File("");

    String panKey = params['panImageKey'] as String? ?? "";
    File? panImage = params['selectedPanImage'] as File? ?? File("");

    String aadharKey = params['aadharImageKey'] as String? ?? "";
    File? aadharImage = params['selectedAadharImage'] as File? ?? File("");

    String passBookKey = params['bankPassbookImageKey'] as String? ?? "";
    File? passBookImage = params['selectedPassBookImage'] as File? ?? File("");

    String verificationKey =
        params['policeVerificationImageKey'] as String? ?? "";
    File? verifiactionImage =
        params['selectedVerifiactionImage'] as File? ?? File("");

    String url = '${NetworkUrl.BASE_URL}$partUrl';

    var responseData = await loginService.putMultipleEmployeeFormDataServices(
        url,
        employeeKey,
        json.encode(employeeData),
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

    return responseData;
  } catch (e) {
    throw ('Failed to update credit');
  }
});

final dashboardSalesAndPurchaseFuelProvider =
    FutureProvider.family<SalesAndPurchaseFuelModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String selectedYear = decodedParams['year'] ?? '';
  String month = decodedParams['selectedMonth'] ?? '';

  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '';
  if (month.isNotEmpty) {
    url =
        '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&year=$selectedYear&month=$month';
  } else {
    url =
        '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&year=$selectedYear';
  }
  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardSalesAndPurchaseFuleService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final dashboardSalesAndPurchaseNonFuelProvider =
    FutureProvider.family<SalesAndPurchaseNonFuelModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String selectedYear = decodedParams['year'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String month = decodedParams['selectedMonth'] ?? '';
  String category = decodedParams['productCategory'] ?? '';

  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&year=$selectedYear&month=$month&productCategory=$category';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardSalesAndPurchaseNonFuleService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final dashboardProfitAndLossProvider =
    FutureProvider.family<DashboardProfitAndLossModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  String year = decodedParams['year'] ?? '';
  String month = decodedParams['month'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId&year=$year&month=$month';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardProfitAndLossService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final dashboardNonFuelSaleProvider =
    FutureProvider.family<NonFuelSaleChartModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardNonFuelSaleService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final booleanApprovedRequestProvider =
    FutureProvider.family<NonFuelSaleChartModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardNonFuelSaleService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final dashboardAttendanceProvider =
    FutureProvider.family<AttendanceReportModel, String>((ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);

  int userId = decodedParams['userId'] ?? 0;
  String year = decodedParams['year'] ?? '';
  String partUrl = decodedParams['partUrl'] ?? '';
  String month = decodedParams['month'] ?? '';
  String url =
      '${NetworkUrl.BASE_URL}$partUrl?userId=$userId&month=$month&year=$year';

  if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardAttendanceService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final dashboardCreditAndPaymentProvider =
    FutureProvider.family<DashboardCreditAndPaymentModel, String>(
        (ref, params) async {
  final networkConnected = ref.watch(networkProvider);
  Map<String, dynamic> decodedParams = jsonDecode(params);
  String partUrl = decodedParams['partUrl'] ?? '';
  int petrolPumpId = decodedParams['petrolPumpId'] ?? 0;
  String url = '${NetworkUrl.BASE_URL}$partUrl?petrolPumpId=$petrolPumpId';
  if (NetworkUrl.STUB_DATA) {
    final stubData =
        await Utils.loadJsonDataobject<DashboardCreditAndPaymentModel>(
            'credit_and_payment_dashboard.json',
            'credit_and_payment',
            (json) => DashboardCreditAndPaymentModel.fromJson(json));
    Utils.printLog("Credit Stub Data: ${jsonEncode(stubData.toJson())}");

    return stubData;
  } else if (networkConnected) {
    try {
      var loginService = ref.watch(loginApiProvider);
      return await loginService.getDashboardCreditAndPaymentService(url);
    } catch (e) {
      throw e.toString();
    }
  } else {
    throw Exception(StringsUtil.NO_CONNECTION_TEXT);
  }
});

final networkProvider = StateNotifierProvider<NetworkNotifier, bool>((ref) {
  return NetworkNotifier();
});

/**
 * @param  bool
 *   notifer used for displaying loader  in UI part
 * @return bool
 *      if  return true it will display loader or else it will not display
 * */

final loadingProvider = StateNotifierProvider<LoadingNotifier, bool>((ref) {
  return LoadingNotifier();
});

final profileImageProvider = FutureProvider<MemoryImage>((ref) async {
  final profile =
      await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
  if (profile != null && profile.isNotEmpty) {
    return MemoryImage(base64Decode(profile));
  } else {
    final bytes = await rootBundle.load(ImageAndSvgUtils.PLASEHOLDER_JPG);
    return MemoryImage(bytes.buffer.asUint8List());
  }
});

final authProvider = StateProvider<bool>((ref) => false);
final editnonfuelsaleCal = StateProvider<bool>((ref) => false);

final bottomNavigationProvider = StateProvider<int>((ref) => 0);
final intialsetupindex = StateProvider<int>((ref) => 0);
final selectedTabIndexProvider = StateProvider<int>((ref) => 0);

final bottomDrawerProvider = StateProvider<bool>((ref) => false);

final selectedCreditRequestTypeProvider =
    StateProvider.autoDispose<String>((ref) => '');
final selectedCreditMonthProvider =
    StateProvider.autoDispose<String>((ref) => '');
final selectedCreditStockProvider =
    StateProvider.autoDispose<String>((ref) => '');

final selectedFilterProvider = StateProvider.autoDispose<String>((ref) => '');
final selectedStatusProvider = StateProvider.autoDispose<String>((ref) => '');
final selectedExpensesStatusProvider =
    StateProvider.autoDispose<String>((ref) => '');
final selectedsearchData = StateProvider.autoDispose<String>((ref) => '');

final selectedPendingCreditProvider =
    StateProvider<List<ViewFuelCreditPendingApprovalModel>?>((ref) => null);

final selectedPendingNonFuelCreditProvider =
    StateProvider<List<ViewNonFuelCreditPendingApprovalModel>?>((ref) => null);

final selectedNonFuelSaleProvider =
    StateProvider<List<ViewNonFuelCreditPendingApprovalModel>?>((ref) => null);

final nonFuelSaleDataProvider =
    StateProvider<GetCreateNonFuelDetails?>((ref) => null);

final storePetrolPumpIdProvider = StateProvider<int?>((ref) => 0);

final longitudeProvider = StateProvider<double?>((ref) => null);
final latitudeProvider = StateProvider<double?>((ref) => null);

final searchQueryProvider = StateProvider<String>((ref) => '');
final locationDataProvider = StateProvider<List<Placemark>?>((ref) => null);

final selectedMonthProvider = StateProvider<String>((ref) => 'All');

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

final itpscarryForward = StateProvider<String>((ref) => "");
// providers/nozzle_ids_provider.dart
final nozzleIdMapProvider = StateProvider<Map<String, List<int>>>((ref) => {});

final nozzleIdsProvider = StateProvider<List<int>>((ref) => []);
final dispensingUnitsProvider = StateProvider<List<String>>((ref) => []);
