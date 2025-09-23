import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:efuelsoft/model/advance_and_credit_list_model.dart';
import 'package:efuelsoft/model/all_complaines_list_model.dart';
import 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
import 'package:efuelsoft/model/all_dg_fuel_and_expense_model.dart';
import 'package:efuelsoft/model/all_transaction_type_model.dart';
import 'package:efuelsoft/model/approvals_models/pending_expanses_approval_model.dart';
import 'package:efuelsoft/model/approvals_models/sales_calculation_approval_model.dart';
import 'package:efuelsoft/model/approved_advance_salary.dart';
import 'package:efuelsoft/model/approved_request_list_model.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/closing_volume_list_model.dart';
import 'package:efuelsoft/model/compitator_list_model.dart';
import 'package:efuelsoft/model/compitator_performance_list_model.dart';
import 'package:efuelsoft/model/creditSaleCalculation.dart';
import 'package:efuelsoft/model/credit_advance_salary_list_model.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/credit_payment_approval_model.dart';
import 'package:efuelsoft/model/cso_reports_list_model.dart';
import 'package:efuelsoft/model/customer_attendant_list_model.dart';
import 'package:efuelsoft/model/daily_sales_register_list_model.dart';
import 'package:efuelsoft/model/dashboard_models/attendance_report_model.dart';
import 'package:efuelsoft/model/dashboard_models/payment_and_credit_model.dart';
import 'package:efuelsoft/model/dashboard_models/profit_and_loss_dashboard_model.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_fuel_model.dart';
import 'package:efuelsoft/model/dashboard_models/sales_and_purchase_non_fuel_model.dart';
import 'package:efuelsoft/model/dashboard_revenue_model.dart';
import 'package:efuelsoft/model/densityList_model.dart';
import 'package:efuelsoft/model/density_register_detail_model.dart';
import 'package:efuelsoft/model/despensing_unit_list_model.dart';
import 'package:efuelsoft/model/dip_and_stock_model.dart';
import 'package:efuelsoft/model/dispensingUnitDetails.dart';
import 'package:efuelsoft/model/dispensing_unitList_model.dart';
import 'package:efuelsoft/model/employee_attendance_model.dart';
import 'package:efuelsoft/model/employee_list_model.dart';
import 'package:efuelsoft/model/expenseSalecalculation.dart';
import 'package:efuelsoft/model/expenses_list_model.dart';
import 'package:efuelsoft/model/fuel_price_details_model.dart';
import 'package:efuelsoft/model/fuel_stock_levels_model.dart';
import 'package:efuelsoft/model/fuel_type_list_model.dart';
import 'package:efuelsoft/model/getCreate_Nonfuel_detail_model.dart';
import 'package:efuelsoft/model/getCredit_Details_Model.dart';
import 'package:efuelsoft/model/get_all_audit_report.dart';
import 'package:efuelsoft/model/get_all_givien_credit_model.dart';
import 'package:efuelsoft/model/get_all_month_profit_loss_model.dart';
import 'package:efuelsoft/model/get_all_tank_and_fuel_type_model.dart';
import 'package:efuelsoft/model/get_audit_report_by_date_model.dart';
import 'package:efuelsoft/model/get_credit_list_model.dart';
import 'package:efuelsoft/model/get_cso_reports_view_model.dart';
import 'package:efuelsoft/model/get_editable_competator_model.dart';
import 'package:efuelsoft/model/get_yesterday_sales_calculation_model.dart';
import 'package:efuelsoft/model/meeter_reading_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_chart_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/model/notification_list_model.dart';
import 'package:efuelsoft/model/paymentDetail_model.dart';
import 'package:efuelsoft/model/payment_recived_model.dart';
import 'package:efuelsoft/model/pending_approval_list_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/profit_and_loss_by_month_model.dart';
import 'package:efuelsoft/model/purchase_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/model/shift_add_and_delete_model.dart';
import 'package:efuelsoft/model/stock_level_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/tank_details_model.dart';
import 'package:efuelsoft/model/user_profile_model.dart';
import 'package:efuelsoft/model/view_approved_fuel_credit_model.dart';
import 'package:efuelsoft/model/view_audit_details_report_model.dart';
import 'package:efuelsoft/model/view_complaines_model.dart';
import 'package:efuelsoft/model/view_credit_customer_profile_model.dart';
import 'package:efuelsoft/model/view_cso_report_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';
import 'package:efuelsoft/model/view_employee_details_model.dart';
import 'package:efuelsoft/model/view_expanse_model.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_leave_and_pending_model.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_sale_model.dart';
import 'package:efuelsoft/model/view_other_expenses_model.dart';
import 'package:efuelsoft/model/view_profit_and_loss_model.dart';
import 'package:efuelsoft/model/view_shift_detail_model.dart';
import 'package:efuelsoft/model/view_stock_variation_model.dart';
import 'package:efuelsoft/network/ApiCallPresentor.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  Future<ShiftStartAndEndModel> remove(
      String partUrl,
      String requestDataKeyName,
      Map<String, dynamic> requestData,
      String fileKey,
      File fileName) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.postMultipartAPIData(
        partUrl, requestDataKeyName, requestData, fileKey, fileName);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = ShiftStartAndEndModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<UserProfileModel> getUserProfileService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        UserProfileModel parsedModel = UserProfileModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<PendingApprovalListModel> getApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        PendingApprovalListModel parsedModel =
            PendingApprovalListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ApprovedRequestListModel>> getApprovedrequestlistServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ApprovedRequestListModel> responseData = decodedData
          .map((item) => ApprovedRequestListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<CreditApprovalListModel>> getCreditApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<CreditApprovalListModel> responseData = decodedData
          .map((item) => CreditApprovalListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<AdvanceAndCreditListModel>>
      getCreditAndSalaryApprovalDataServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<AdvanceAndCreditListModel> responseData = decodedData
          .map((item) => AdvanceAndCreditListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<NotificationListModel>> getAllNotificationListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<NotificationListModel> responseData = decodedData
          .map((item) => NotificationListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<CreditPaymentModel> getCreditPaymentApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        CreditPaymentModel parsedModel =
            CreditPaymentModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
      // List<dynamic> decodedData = json.decode(response);

      // List<AdvanceAndCreditListModel> responseData = decodedData
      //     .map((item) => AdvanceAndCreditListModel.fromJson(item))
      //     .toList();

      // Utils.printLog('Parsed JSON: In Services $responseData');

      // return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<PendingApprovalExpansesModel> getExpansesApprovalDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        PendingApprovalExpansesModel parsedModel =
            PendingApprovalExpansesModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
      // List<dynamic> decodedData = json.decode(response);

      // List<AdvanceAndCreditListModel> responseData = decodedData
      //     .map((item) => AdvanceAndCreditListModel.fromJson(item))
      //     .toList();

      // Utils.printLog('Parsed JSON: In Services $responseData');

      // return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<SalesCalculationApprovalModel>>
      getSalesCalculationApprovalServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Ensure it's a List
      if (decodedData is List) {
        List<SalesCalculationApprovalModel> responseData = decodedData
            .map((item) => SalesCalculationApprovalModel.fromJson(item))
            .toList();

        Utils.printLog('Parsed JSON: In Services $responseData');
        return responseData;
      } else {
        throw Exception('Expected a List but got ${decodedData.runtimeType}');
      }
    } else {
      throw Exception('Failed to load data');
    }
  }

  // Future<List<SalesCalculationApprovalModel>>
  //     getSalesCalculationApprovalServices(String partUrl) async {
  //   ApiCallPresentor presenter = ApiCallPresentor();

  //   var response = await presenter.getAPIData(partUrl);

  //   if (response != null) {
  //     var decodedData = json.decode(response);

  //     // ✅ Correct handling for a JSON Map
  //     // if (decodedData is Map<String, dynamic>) {
  //     //   // if (decodedData.containsKey("message")) {
  //     //   CreditPaymentModel parsedModel =
  //     //       CreditPaymentModel.fromJson(decodedData);
  //     //   Utils.printLog('Parsed JSON: In Services $parsedModel');
  //     //   return parsedModel;
  //     // } else {
  //     //   throw "Unexpected JSON structure (expected Map)";
  //     // }
  //     // List<dynamic> decodedData = json.decode(response);

  //     List<SalesCalculationApprovalModel> responseData = decodedData
  //         .map((item) => SalesCalculationApprovalModel.fromJson(item))
  //         .toList();

  //     Utils.printLog('Parsed JSON: In Services $responseData');

  //     return responseData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  Future<List<AttendancesModel>> getShiftDataServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<AttendancesModel> responseData =
          decodedData.map((item) => AttendancesModel.fromJson(item)).toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<Uint8List?> downloadPurchaseDataServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    Uint8List? responseBytes = await presenter.getDownloadAPIData(partUrl);

    if (responseBytes != null) {
      return responseBytes;
    } else {
      throw Exception('Failed to download file');
    }
  }

  Future<DensityList> getDensityList(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DensityList parsedModel = DensityList.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetCreateNonFuelDetails> getcreateNonFueldetails(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetCreateNonFuelDetails parsedModel =
            GetCreateNonFuelDetails.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DispensingUnitList> getDispensingUnitList(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DispensingUnitList parsedModel =
            DispensingUnitList.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ExpenseSaleCalCulation> getExpensesSaleCalculation(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    Utils.printLog('Parsed JSON: In Services');
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ExpenseSaleCalCulation parsedModel =
            ExpenseSaleCalCulation.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<PayMentDetailSaleCalculation>> getSalePaymentDetail(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    Utils.printLog('Parsed JSON: In Services');

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decoded = json.decode(response);

      // ✅ Check for error response
      if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('error')) {
          throw Exception(decoded['error']); // 🚨 Throw readable error
        } else {
          throw Exception('Unexpected response format (expected a list)');
        }
      }

      // ✅ Normal expected response as list
      if (decoded is List) {
        List<PayMentDetailSaleCalculation> responseData = decoded
            .map((item) => PayMentDetailSaleCalculation.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $responseData');
        return responseData;
      } else {
        throw Exception('Unexpected JSON format');
      }
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<CreditSaleCalculation> getCreditSaleCalculation(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    Utils.printLog('Parsed JSON: In Services');
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        CreditSaleCalculation parsedModel =
            CreditSaleCalculation.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DispensingUnitDetails> getDispensingUnitDetils(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DispensingUnitDetails parsedModel =
            DispensingUnitDetails.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ReportSummaryModel> getReportSummaryServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ReportSummaryModel parsedModel =
            ReportSummaryModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ViewSalesCalculationModel> getFuleSalesDetailsServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewSalesCalculationModel parsedModel =
            ViewSalesCalculationModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DensityRegisterDetail> getDensityDetails(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DensityRegisterDetail parsedModel =
            DensityRegisterDetail.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetAllTankAndFuelTypeModel> getAllTankAndFuelTypeServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetAllTankAndFuelTypeModel parsedModel =
            GetAllTankAndFuelTypeModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  // Future<DensityResponse> createDensity(String partUrl, keyName, requestData,
  //     String fileKeyName, File selfemage, String requestType) async {
  //   print("requestData::::::: $requestData");
  //   ApiCallPresentor presenter = ApiCallPresentor();

  //   var response = await presenter.asyncPostFileUploadPresenter(
  //       partUrl, keyName, requestData, fileKeyName, selfemage, "selfemage");

  //   if (response != null) {
  //     var jsonResponse = json.decode(response);
  //     DensityResponse responseData = DensityResponse.fromJson(jsonResponse);
  //     Utils.printLog("responseData in Service: $responseData");
  //     return responseData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  Future<List<PurchaseListModel>> getPurchaseDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<PurchaseListModel> responseData =
          decodedData.map((item) => PurchaseListModel.fromJson(item)).toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewNonFuelPurchase>> getFuelPurchaseDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ViewNonFuelPurchase> responseData = decodedData
          .map((item) => ViewNonFuelPurchase.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services ${responseData}');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewNonFuelPurchaseModel>> getNonFuelPurchaseDataServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ViewNonFuelPurchaseModel> responseData = decodedData
          .map((item) => ViewNonFuelPurchaseModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<GetCreditListModel>> getCreditListServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    try {
      var response = await presenter.getAPIData(partUrl);

      if (response == null || response.isEmpty) {
        throw Exception("No response from server.");
      }

      final decoded = json.decode(response);

      // Case 1: API returned error object
      if (decoded is Map<String, dynamic> && decoded.containsKey("error")) {
        final errorMessage = decoded["error"] ?? "Unknown error occurred.";
        throw Exception(errorMessage);
      }

      // Case 2: API returned a list of data
      if (decoded is List) {
        return decoded
            .map((item) => GetCreditListModel.fromJson(item))
            .toList();
      }

      // Unexpected format
      throw Exception("Unexpected response format: $decoded");
    } catch (e) {
      Utils.printLog("Error in getCreditListServices: $e");
      rethrow; // pass the error up so UI can handle it
    }
  }

  // Future<List<GetCreditListModel>> getCreditListServices(String partUrl) async {
  //   ApiCallPresentor presenter = ApiCallPresentor();

  //   var response = await presenter.getAPIData(partUrl);

  //   if (response != null) {
  //     List<dynamic> decodedData = json.decode(response);

  //     List<GetCreditListModel> responseData =
  //         decodedData.map((item) => GetCreditListModel.fromJson(item)).toList();

  //     Utils.printLog('Parsed JSON: In Services $responseData');

  //     return responseData;
  //   } else {
  //     throw Exception('Failed to load data');
  //   }
  // }

  Future<ApprovedAdvanceSalary> getApprovedAdvanceSalaryListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      ApprovedAdvanceSalary responseData =
          ApprovedAdvanceSalary.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<AdvanceSalaryListModel> getAdvanceSalaryListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      AdvanceSalaryListModel responseData =
          AdvanceSalaryListModel.fromJson(jsonResponse);

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<PriceDetailsModel>> getProductPriceListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<PriceDetailsModel> responseData =
          decodedData.map((item) => PriceDetailsModel.fromJson(item)).toList();

      Utils.printLog('Parsed Product Price JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<ViewCreditCustomerProfileModel> getCreditCustomerDetailsServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      ViewCreditCustomerProfileModel responseData =
          ViewCreditCustomerProfileModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<CustomerAttendantListModel>> getCustomerAttendantListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<CustomerAttendantListModel> responseData = decodedData
          .map((item) => CustomerAttendantListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<CreditApprovalListModel>> getCreditCustomerListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<CreditApprovalListModel> responseData = decodedData
          .map((item) => CreditApprovalListModel.fromJson(item))
          .toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewShiftDataModel>> viewShiftByIdServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ViewShiftDataModel> parsedList = decodedData
          .map((item) =>
              ViewShiftDataModel.fromJson(item as Map<String, dynamic>))
          .toList();

      Utils.printLog(
          'Parsed JSON: In Services $parsedList'); // Debugging print statement

      return parsedList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<GetCreditDetailsModel>> GetCreditDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<GetCreditDetailsModel> parsedList = decodedData
          .map((item) =>
              GetCreditDetailsModel.fromJson(item as Map<String, dynamic>))
          .toList();

      Utils.printLog(
          'Parsed JSON: In Services $parsedList'); // Debugging print statement

      return parsedList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<List<ViewNonFuelCreditPendingApprovalModel>>
      getNonFuelPendingCreditDetailsService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is List) {
        // Success case: Parse the list of data
        List<ViewNonFuelCreditPendingApprovalModel> parsedList = decodedData
            .map((item) => ViewNonFuelCreditPendingApprovalModel.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else if (decodedData is Map<String, dynamic> &&
          decodedData.containsKey("error")) {
        throw decodedData["error"];
      } else {
        throw "Unexpected response format";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ViewFuelCreditPendingApprovalModel>>
      getFuelPendingCreditDetailsService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is List) {
        // Success case: Parse the list of data
        List<ViewFuelCreditPendingApprovalModel> parsedList = decodedData
            .map((item) => ViewFuelCreditPendingApprovalModel.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else if (decodedData is Map<String, dynamic> &&
          decodedData.containsKey("error")) {
        throw decodedData["error"];
      } else {
        throw "Unexpected response format";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ViewNonFuleSaleModel>> getNonFuelSaleDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is List) {
        List<ViewNonFuleSaleModel> parsedList = decodedData
            .map((item) =>
                ViewNonFuleSaleModel.fromJson(item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ViewStockVariationModel> getStockVariationService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    // if (response != null) {
    //   var decodedData = json.decode(response);

    //   if (decodedData is List) {
    //     List<ViewDailySalesRegisterModel> parsedList = decodedData
    //         .map((item) => ViewDailySalesRegisterModel.fromJson(
    //             item as Map<String, dynamic>))
    //         .toList();

    //     Utils.printLog('Parsed JSON: In Services $parsedList');
    //     return parsedList;
    //   } else {
    //     throw "Unexpected JSON structure (expected Map)";
    //   }
    // } else {
    //   throw 'Failed to load data';
    // }

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewStockVariationModel parsedModel =
            ViewStockVariationModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ViewDailySalesRegisterModel>> getSaleRegisterDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is List) {
        List<ViewDailySalesRegisterModel> parsedList = decodedData
            .map((item) => ViewDailySalesRegisterModel.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<CSOReportsListModel>> getCSOReportsService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Service $decodedData");

      if (decodedData is List) {
        List<CSOReportsListModel> parsedList = decodedData
            .map((item) => CSOReportsListModel.fromJson(item))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<CertificateListModel> getCertificateService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        CertificateListModel parsedModel =
            CertificateListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetAllAuditReportModel> getAllAuditReportService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetAllAuditReportModel parsedModel =
            GetAllAuditReportModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DashboardRevenueModel> getTotalFuelRevenueService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DashboardRevenueModel parsedModel =
            DashboardRevenueModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<FuelPriceDetails>> getFuelPriceDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      // var decodedData = json.decode(response);
      // Utils.printLog("Response Is Servces $decodedData");
      // // ✅ Correct handling for a JSON Map
      // if (decodedData is Map<String, dynamic>) {
      //   // if (decodedData.containsKey("message")) {
      //   FuelPriceDetails parsedModel = FuelTypFuelPriceDetailseListModel.fromJson(decodedData);
      //   Utils.printLog('Parsed JSON: In Services $parsedModel');
      //   return parsedModel;
      //   // } else if (decodedData.containsKey("error")) {
      //   //   throw decodedData["error"];
      //   // } else {
      //   //   throw "Unexpected response format";
      //   // }
      // } else {
      //   throw "Unexpected JSON structure (expected Map)";
      // }

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      if (decodedData is List) {
        List<FuelPriceDetails> parsedList = decodedData
            .map((item) =>
                FuelPriceDetails.fromJson(item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<FuelTypeListModel> getFuelTypeListService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        FuelTypeListModel parsedModel = FuelTypeListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  // Future<GetProfitListModel> getProfitAndLossService(String partUrl) async {
  //   ApiCallPresentor presenter = ApiCallPresentor();
  //   var response = await presenter.getAPIData(partUrl);

  //   if (response != null) {
  //     var decodedData = json.decode(response);
  //     Utils.printLog("Response Is Servces $decodedData");
  //     if (decodedData is Map<String, dynamic>) {
  //       GetProfitListModel parsedModel =
  //           GetProfitListModel.fromJson(decodedData);
  //       Utils.printLog('Parsed JSON: In Services $parsedModel');
  //       return parsedModel;
  //     } else {
  //       throw "Unexpected JSON structure (expected Map)";
  //     }
  //   } else {
  //     throw 'Failed to load data';
  //   }
  // }

  Future<GetProfitListModel> getProfitAndLossService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Services $decodedData");

      if (decodedData is Map<String, dynamic>) {
        final parsedModel = GetProfitListModel.fromJson(decodedData);

        final months = parsedModel.availableMonths;

        // ✅ Check for null or empty data
        if (months == null || months.isEmpty) {
          throw decodedData['message'] ?? 'No months available';
        }

        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<TankDetails> getTankDetailsService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Services $decodedData");

      if (decodedData is Map<String, dynamic>) {
        final parsedModel = TankDetails.fromJson(decodedData);

        final months = parsedModel.tankList;

        // ✅ Check for null or empty data
        if (months == null || months.isEmpty) {
          throw decodedData['message'] ?? 'No months available';
        }

        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ProfitAndLossByMonthModel> getProfitAndLossByMonthService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ProfitAndLossByMonthModel parsedModel =
            ProfitAndLossByMonthModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ViewProfitAndLossModel> viewProfitAndLossService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewProfitAndLossModel parsedModel =
            ViewProfitAndLossModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<CompetitorListModel> getPrimaryCompitatorService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      if (decodedData is Map<String, dynamic>) {
        CompetitorListModel parsedModel =
            CompetitorListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetEditableCompetatiorModel> getEditableCompitatorService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetEditableCompetatiorModel parsedModel =
            GetEditableCompetatiorModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<CompetitorPerformanceListModel> getCompitatorPerformanceService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        CompetitorPerformanceListModel parsedModel =
            CompetitorPerformanceListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetAuditByDateReportModel> getAuditReportByDateService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetAuditByDateReportModel parsedModel =
            GetAuditByDateReportModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetAuditDetailsModel> viewAuditReportDetailService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetAuditDetailsModel parsedModel =
            GetAuditDetailsModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ClosingVolumeFuelTypeModel>> getClosingVolumeService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      if (decodedData is List) {
        List<ClosingVolumeFuelTypeModel> parsedList = decodedData
            .map((item) => ClosingVolumeFuelTypeModel.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetCsoReportsViewModel> getCsoReportViewService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetCsoReportsViewModel parsedModel =
            GetCsoReportsViewModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
        // Utils.printLog("Response Is Servces $decodedData");
        // if (decodedData is List) {
        //   List<GetCsoReportsViewModel> parsedList = decodedData
        //       .map((item) =>
        //           GetCsoReportsViewModel.fromJson(item as Map<String, dynamic>))
        //       .toList();

        //   Utils.printLog('Parsed JSON: In Services $parsedList');
        //   return parsedList;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<ViewCsoListModel> viewCsoReportService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewCsoListModel parsedModel = ViewCsoListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<AllComplainesList> getAllComplainesService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        AllComplainesList parsedModel = AllComplainesList.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<NonFuleSaleListModel> getNonFuelSaleListService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        NonFuleSaleListModel parsedModel =
            NonFuleSaleListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<SaleCalculationListModel> getSaleCalculationListService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        SaleCalculationListModel parsedModel =
            SaleCalculationListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

//

  Future<ViewComplainesModel> viewComplainesListService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewComplainesModel parsedModel =
            ViewComplainesModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw Exception('Failed to load data');
    }
    // } else {
    //   throw 'Failed to load data';
    // }
  }

  Future<ViewOtherExpanseModel> viewOtherExpansesListService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewOtherExpanseModel parsedModel =
            ViewOtherExpanseModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw Exception('Failed to load data');
    }
    // } else {
    //   throw 'Failed to load data';
    // }
  }

  Future<ViewExpensesModel> viewExpansesListService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        ViewExpensesModel parsedModel = ViewExpensesModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw Exception('Failed to load data');
    }
    // } else {
    //   throw 'Failed to load data';
    // }
  }

  Future<List<ExpansesList>> getExpansesListService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);

      List<ExpansesList> responseData =
          decodedData.map((item) => ExpansesList.fromJson(item)).toList();

      Utils.printLog('Parsed JSON: In Services $responseData');

      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
    // } else {
    //   throw 'Failed to load data';
    // }
  }

  Future<DailySalesRegisterListModel> getDailySalesRegisterService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DailySalesRegisterListModel parsedModel =
            DailySalesRegisterListModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DipAndStockModel> getDipAndStockService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DipAndStockModel parsedModel = DipAndStockModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<YesterdaySalesCalculationModel> getSalesCalculationService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        YesterdaySalesCalculationModel parsedModel =
            YesterdaySalesCalculationModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<GetDailySalesRegisterModel> getAllSalesCalculationService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        GetDailySalesRegisterModel parsedModel =
            GetDailySalesRegisterModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<MeeterReadingModel> getMeeterReadingService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        MeeterReadingModel parsedModel =
            MeeterReadingModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ViewFuelCreditApprovedModel>> getFuelApprovedCreditDetailsService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);

      if (decodedData is List) {
        // Success case: Parse the list of data
        List<ViewFuelCreditApprovedModel> parsedList = decodedData
            .map((item) => ViewFuelCreditApprovedModel.fromJson(
                item as Map<String, dynamic>))
            .toList();

        Utils.printLog('Parsed JSON: In Services $parsedList');
        return parsedList;
      } else if (decodedData is Map<String, dynamic> &&
          decodedData.containsKey("error")) {
        throw decodedData["error"];
      } else {
        throw "Unexpected response format";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<List<ViewLeaveAndPendingModel>> viewLeaveByIdServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      List<dynamic> decodedData = json.decode(response);
      // Map each item to MyparsedListModel
      List<ViewLeaveAndPendingModel> parsedList = decodedData
          .map((item) =>
              ViewLeaveAndPendingModel.fromJson(item as Map<String, dynamic>))
          .toList();
      Utils.printLog('Parsed JSON: In Services $parsedList');

      return parsedList;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> viewRejectedCreditServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<FuelStockLevels> getStockLevelServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = FuelStockLevels.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<FuelStockLogResponse> getStockLevelVeriationServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = FuelStockLogResponse.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<ViewNonFuleStockLevelModel> getNonFuelStockLevelServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = ViewNonFuleStockLevelModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> createPostApiServices(
      String partUrl, requestData) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postAPIDataPresenter(partUrl, requestData);
    var responseData = SuccessErrorMessageModel.fromJson(response);
    Utils.printLog("responseData in Service: ${responseData.toString()}");
    return responseData;
  }

//Common delete api
  Future<SuccessErrorMessageModel> deleteIdByIdServices(
      String partUrl, requestData) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.postDeleteAPIData(partUrl, requestData);
    var responseData = SuccessErrorMessageModel.fromJson(response);
    Utils.printLog("Response Data in Service: ${responseData.toString()}");
    return responseData;
  }

  Future<EmployeeListModel> getEmployeeListServices(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = EmployeeListModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services ${responseData.toJson()}');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<AllTransactionTypeModel> getTransactionListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = AllTransactionTypeModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services ${responseData.toJson()}');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<AllDgFuelAndExpenseModel> getDgFuelAndExpensesServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);
    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = AllDgFuelAndExpenseModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services ${responseData.toJson()}');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<ViewEmployeeDetailsModel> getEmployeeDetailsServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = ViewEmployeeDetailsModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services $responseData');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<AllCreditCustomerTransactionModel> getCustomerTransactionServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData =
          AllCreditCustomerTransactionModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services $responseData');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<GetAllGivenCreditModel> getAllGivenCreditServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = GetAllGivenCreditModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services $responseData');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<PaymentReceivedModel> getPaymentReceivedServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = PaymentReceivedModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services $responseData');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<EmployeeAttendanceModel> employeeAttendanceServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var jsonResponse = json.decode(response);
      var responseData = EmployeeAttendanceModel.fromJson(jsonResponse);
      Utils.printLog('Parsed JSON: In Services $responseData');
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> updatePutAPiServices(
      String partUrl, String requestDate) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.putUrlAPIData(partUrl, requestDate);
    var responseData = SuccessErrorMessageModel.fromJson(response);
    Utils.printLog('Parsed JSON: In Services $response');
    return responseData;
  }

  Future<DespensingUnitListModel> getDespensingUnitListServices(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);
    Utils.printLog("Response in Servid=ce 1111s  $response");

    if (response != null) {
      var jsonResponse = json.decode(response);

      Utils.printLog("Response in Servid=ces  $jsonResponse");

      // ✅ Handle empty or message-only response
      if (jsonResponse is Map<String, dynamic> &&
          jsonResponse.containsKey("message") &&
          !jsonResponse.containsKey("dispensing-unit")) {
        return DespensingUnitListModel(
          dispensingUnit: [],
          message: jsonResponse["message"],
          status: jsonResponse["status"] ?? "empty", // handle null safely
        );
      }

      return DespensingUnitListModel.fromJson(jsonResponse);
    } else {
      Utils.printLog("Re&&&&&&&&&ce 1111s  $response");
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postMultipleImageFormDataServices(
    String partUrl,
    keyName,
    requestData,
    customerId,
    File diverImage,
    File receiptImage,
  ) async {
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostMultipleFileUploadPresenter(
        partUrl, keyName, requestData, customerId, diverImage, receiptImage);

    if (response != null) {
      var jsonResponse = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postMultipleBaseFormDataServices(
    String partUrl,
    keyName,
    requestData,
    customerId,
    File diverImage,
    File receiptImage,
    String remarks,
  ) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostMultipleBaseUploadPresenter(partUrl,
        keyName, requestData, customerId, diverImage, receiptImage, remarks);

    if (response != null) {
      var jsonResponse = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postMultipleBaselistFormDataServices(
    String partUrl,
    String keyName,
    String requestData,
    dynamic customerId,
    List<File> driverImages,
    List<File> receiptImages,
    String remarks,
  ) async {
    Utils.printLog("📤 Sending Request Data: $requestData");

    ApiCallPresentor presenter = ApiCallPresentor();

    try {
      final response = await presenter.asyncPostMultipleListBaseUploadPresenter(
        partUrl,
        keyName,
        requestData,
        customerId,
        driverImages,
        receiptImages,
        remarks,
      );

      if (response != null) {
        final jsonResponse = json.decode(response);
        final responseData = SuccessErrorMessageModel.fromJson(jsonResponse);

        Utils.printLog("✅ Parsed Response Data: $responseData");
        return responseData;
      } else {
        Utils.printLog("❌ Response was null");
        throw Exception('Failed to load data');
      }
    } catch (e) {
      Utils.printLog("❌ Exception in service method: $e");
      throw Exception('Service Error: $e');
    }
  }

  Future<SuccessErrorMessageModel> putMultipleEmployeeFormDataServices(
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
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPutMultipleEmploayeeUploadPresenter(
        url,
        fuelDataKey,
        fuelDate,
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

    if (response != null) {
      // var jsonResponse. = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(response);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postMultipleEmployeeFormDataServices(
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
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostMultipleEmploayeeUploadPresenter(
        url,
        fuelDataKey,
        fuelDate,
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

    if (response != null) {
      // var jsonResponse. = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(response);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> postMultiplePurchaseFormDataServices(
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
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostMultiplePurchaseUploadPresenter(
        url,
        fuelDataKey,
        fuelDate,
        petrolPumpID,
        imageKey1,
        invoicePdf,
        fuelTypeKey,
        fuelTypeData,
        imageKey2,
        image2,
        imageKey3,
        image3);

    if (response != null) {
      // var jsonResponse. = json.decode(response);
      Utils.printLog("Entered in serive class");
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(response);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SuccessErrorMessageModel> putMultiplePurchaseFormDataServices(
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
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPutMultiplePurchaseUploadPresenter(
        url,
        fuelDataKey,
        fuelDate,
        petrolPumpID,
        imageKey1,
        invoicePdf,
        fuelTypeKey,
        fuelTypeData,
        imageKey2,
        image2,
        imageKey3,
        image3);
    SuccessErrorMessageModel responseData =
        SuccessErrorMessageModel.fromJson(response);
    Utils.printLog("responseData in Service: $responseData");
    return responseData;
  }

  Future<SuccessErrorMessageModel> postFormDataServices(
      String partUrl,
      keyName,
      requestData,
      String fileKeyName,
      File selfemage,
      String requestType) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPostFileUploadPresenter(
        partUrl, keyName, requestData, fileKeyName, selfemage, "selfemage");

    if (response != null) {
      var jsonResponse = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
    } else {
      throw Exception('Failed to load data');
    }
  }

  Future<SalesAndPurchaseFuelModel> getDashboardSalesAndPurchaseFuleService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        SalesAndPurchaseFuelModel parsedModel =
            SalesAndPurchaseFuelModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<SalesAndPurchaseNonFuelModel>
      getDashboardSalesAndPurchaseNonFuleService(String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        SalesAndPurchaseNonFuelModel parsedModel =
            SalesAndPurchaseNonFuelModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DashboardProfitAndLossModel> getDashboardProfitAndLossService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DashboardProfitAndLossModel parsedModel =
            DashboardProfitAndLossModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<AttendanceReportModel> getDashboardAttendanceService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        AttendanceReportModel parsedModel =
            AttendanceReportModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<NonFuelSaleChartModel> getDashboardNonFuelSaleService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        NonFuelSaleChartModel parsedModel =
            NonFuelSaleChartModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<DashboardCreditAndPaymentModel> getDashboardCreditAndPaymentService(
      String partUrl) async {
    ApiCallPresentor presenter = ApiCallPresentor();
    var response = await presenter.getAPIData(partUrl);

    if (response != null) {
      // var decodedData = json.decode(response);
      // Utils.printLog("Service $decodedData");

      var decodedData = json.decode(response);
      Utils.printLog("Response Is Servces $decodedData");
      // ✅ Correct handling for a JSON Map
      if (decodedData is Map<String, dynamic>) {
        // if (decodedData.containsKey("message")) {
        DashboardCreditAndPaymentModel parsedModel =
            DashboardCreditAndPaymentModel.fromJson(decodedData);
        Utils.printLog('Parsed JSON: In Services $parsedModel');
        return parsedModel;
        // } else if (decodedData.containsKey("error")) {
        //   throw decodedData["error"];
        // } else {
        //   throw "Unexpected response format";
        // }
      } else {
        throw "Unexpected JSON structure (expected Map)";
      }
    } else {
      throw 'Failed to load data';
    }
  }

  Future<SuccessErrorMessageModel> putMultipartFormDataServices(
      String partUrl,
      keyName,
      requestData,
      String fileKeyName,
      File selfemage,
      String requestType) async {
    print("requestData::::::: $requestData");
    ApiCallPresentor presenter = ApiCallPresentor();

    var response = await presenter.asyncPutFileUploadPresenter(
        partUrl, keyName, requestData, fileKeyName, selfemage, "selfemage");

    if (response != null) {
      var jsonResponse = json.decode(response);
      SuccessErrorMessageModel responseData =
          SuccessErrorMessageModel.fromJson(jsonResponse);
      Utils.printLog("responseData in Service: $responseData");
      return responseData;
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


//2480