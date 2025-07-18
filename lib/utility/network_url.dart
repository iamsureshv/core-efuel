/**
 * class Network util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * Stores the url
 * reusability
 * */

class NetworkUrl {
  static const bool STUB_DATA = false;
//AWS
  static const String BASE_URL = 'http://34.205.228.234:9091/';
//Local
  // static const String BASE_URL = 'http://192.168.1.15:9091/';
  static const String loginUrl = "efuel/auth/login";

  static const String profileUrl = "efuel/user/getadminprofiledetails";
  static const String updateProfileUrl = "efuel/user/updateadminprofile";

  static const String notificaionUrl = "efuel/user/sendall";
  static const String markAsReadUrl = "efuel/user/markselectedread";

  static const String allTransactionUrl =
      "efuel/user/getalltransactiontypedetails";

  static const String fuelPriceDetailsUrl = "efuel/user/fuelpricedetails";

  static const String confirmPaymentUrl = "efuel/payment/confirmpaymennt";

  static const String allDgFuelAndExpenseUrl = "efuel/user/getdgfuelandexpense";
  static const String updateDgFuelAndExpenseUrl =
      "efuel/user/activeanddeactiveadminapproval";
  static const String updateTransactionUrl =
      "efuel/user/activeanddeactivetransactiontype";

  static const String updateNotificationSettingsUrl =
      "efuel/user/notificationsettings";

  //credit Customer

  static const String addCreditCustomerUrl = "efuel/addcreditcustomer";
  static const String editCreditCustomerUrl = "efuel/editcreditcustomer";

  static const String viewCreditCustomerUrl = "efuel/user/getcustomerprofile";

  static const String addReceivedPaymentUrl =
      "efuel/payment/getallrecivedpayment";
  static const String getGivenCreditUrl = "efuel/getgivencredit";

  // ACTIVE
  static const String shiftStartAndEndUrl = "efuel/shift";
  static const String shiftLeaveRequestUrl = "efuel/leave";
  static const String updateLeaveRequestUrl = "efuel/updateleave";
  static const String addCreditRequestUrl = "efuel/fuelcredit";
  static const String updateNonFuelCreditRequestUrl =
      "efuel/updatecreditsfornonfuel";
  static const String updateFuelCreditRequestUrl = "efuel/updatecreditsforfuel";
  static const String addNonFuelCreditRequestUrl = "efuel/nonfuelcredit";
  static const String creditApproveUrl = "efuel/creditapprove";
  static const String rejectedCreditUrl = "efuel/rejectedremarks";
  static const String creditCompleteUrl = "efuel/complete";
  static const String createAdvancesalaryUrl = "efuel/advancesalary";
  static const String updateAdvancesalaryUrl = "efuel/updateadvancesalary";
  static const String createNonFuelSaleUrl =
      "efuel/nonfuelsale/createnonfuelsale";

  static const String createFuelStockUrl = "efuel/stock/addfuelstock";
  static const String updateFuelStockUrl = "efuel/stock/updatefuelstock";
  static const String createNonFuelStockUrl = "efuel/stock/addnonfuelstock";
  static const String updateNonFuelStockUrl = "efuel/stock/updatenonfuelstock";
  static const String addDespensingUnitUrl = "efuel/user/adddispensingunit";
  static const String updateDespensingUnitUrl =
      "efuel/user/updatedispensingunit";
  static const String addPurchaseUrl = "efuel/fuelpurchase";
  static const String updatePurchaseUrl = "efuel/updatefuelpurchase";
  static const String addNonFuelPurchaseUrl = "efuel/nonfuelpurchase";
  static const String updateNonFuelPurchaseUrl = "efuel/updatenonfuelpurchase";
  static const String updateDropDownUrl = "efuel/admin/dropdown/update";

  static const String viewDsrUrl = "efuel/stock/getdsr";
  static const String getTankUrl = "efuel/stock/getalltankandfuelstock";
  static const String getSalesCalculationUrl =
      "efuel/sales/getallyesterdaysales";
  static const String getMeterReadingUrl = "efuel/stock/getallmeterreading";
  static const String addDsrUrl = "efuel/stock/submitdsr";
  static const String updateDsrUrl = "efuel/stock/updatedsr";
  static const String downloadDsrUrl = "efuel/stock/downloaddsr";
  static const String downloadDensityUrl =
      "efuel/densityDetails/export-density-details";
  static const String downloadPurchaseUrl = "efuel/download";
  static const String createdensityRegister =
      "efuel/densityDetails/registerDensityDetails";
  static const String updateDensityRegister =
      "efuel/densityDetails/updateDensityDetails";

  static const String allComplainesUrl = "efuel/user/getallcompiancedate";
  static const String createComplainesUrl = "efuel/user/createcompliance";
  static const String editComplainesUrl = "efuel/user/editcompliance";
  static const String viewComplainesUrl = "efuel/user/getallcompliancedetails";
  static const String addExpensesUrl = "efuel/expense/adddgfuel";
  static const String updateExpensesUrl = "efuel/expense/updatedgfuel";
  static const String expensesListUrl = "efuel/expense/dgfuellist";
  static const String deleteExpensesUrl = "efuel/expense/expensedelete";
  static const String viewExpensesUrl = "efuel/expense/pendingapproveldgfuel";
  static const String viewOtherExpensesUrl = "efuel/expense/getotherexpenses";
  static const String addOtherExpensesUrl = "efuel/expense/addotherexpenses";
  static const String updateOtherExpensesUrl =
      "efuel/expense/updateotherexpenses";
  static const String otherExpensesListUrl = "efuel/expense/otherexpenselist";

  static const String createInitialSetup = "efuel/admin/initialsetup";
  static const String getAllCertificateUrl = "efuel/user/getallcertificate";
  static const String viewCertificateUrl = "efuel/user/getcertificate";
  static const String deleteCertificateUrl = "efuel/user/deletecertificate";
  static const String addCertificateUrl = "efuel/user/certificateupload";
  static const String updateCertificateUrl = "efuel/user/updatecertificate";
//CSO Reports
  static const String csoReportsUrl = "efuel/reportmonths";
  static const String getCsoReportsUrl = "efuel/getstockreport";
  static const String createCsoReportsUrl = "efuel/createcsoreport";
  static const String updateCsoReportsUrl = "efuel/updatecsoreport";

  static const String viewCsoReportsUrl = "efuel/getcsoreport";
  //Audit Reports
  static const String getAllAuditReportsUrl = "efuel/audit/types";
  static const String addNewAuditReportsUrl =
      "efuel/audit/addnewauditreporttype";
  static const String updateAuditReportsUrl = "efuel/audit/editcustomreport";
  static const String deleteAuditReportsUrl =
      "efuel/audit/deleteauditreporttype";

  static const String deleteDropdownUrl = "efuel/admin/dropdown/delete";

  static const String getAllAuditDateUrl = "efuel/audit/getallauditdate";
  static const String addAuditReportUrl = "efuel/audit/createaudit";
  static const String updateAuditReportUrl = "efuel/audit/editaudit";
  static const String viewAuditReportUrl = "efuel/audit/getauditdetails";

  static const String createAnnounceMentUrl = "efuel/user/createannouncement";
  static const String updateFuelPriceUrl = "efuel/user/updatefuelprice";
  static const String updateSellerMarginUrl = "efuel/user/updatesellermargine";
  static const String getStockVariationUrl =
      "efuel/stock/getstockvariationdetails";

  // profit and loss
  static const String getProfitLossUrl =
      "efuel/profitloss/getprofitlossmonthyear";

  static const String createProfitLossUrl =
      "efuel/profitloss/submitprofitandloss";

  static const String updateProfitLossUrl =
      "efuel/profitloss/updateprofitandloss";

  static const String getProfitLossByMonthUrl =
      "efuel/profitloss/getprofitlossrequireddata";
  static const String viewProfitLossUrl =
      "efuel/profitloss/getprofitlossdetails";
  static const String downloadProfitLossUrl = "efuel/profitloss/downloadexcel";

  //competitor
  static const String getPrimaryCompitatorUrl =
      "efuel/competitor/getcompetitornames";
  static const String getCompitatorPerformanceUrl =
      "efuel/competitor/getcompetitorperformance";
  static const String addCompitatorUrl = "efuel/competitor/addcompetitor";
  static const String getEditCompitatorUrl =
      "efuel/competitor/getcompetitorfuelpurchasevolume";
  static const String updateCompitatorUrl = "efuel/competitor/editcompetitor";
  static const String deleteCompitatorUrl = "efuel/competitor/removecompetitor";

  static const String downloadExpenseUrl =
      "efuel/expence/generateexpensereport";
  static const String creditsaleCalculationUrl = "efuel/getcredits";

  static const String downloadGstUrl = "efuel/generategstreport";
  static const String downloadCreditUrl = "efuel/creditexcel";
  // static const String downloadAdvanceSalaryUrl = "efuel/creditexcel";

  static const String addEmployeeUrl = "efuel/user/addemployee";
  static const String updateEmployeeUrl = "efuel/user/updateemployee";
  static const String allEmployeeUrl = "efuel/user/viewallemployee";
  static const String viewEmployeeUrl = "efuel/user/employeedocument";
  static const String employeeAttendanceUrl =
      "efuel/user/getemployeeattendance";

  static const String deleteEmployeeUrl = "efuel/user/removeemployee";
  static const String deleteCreditCustomerUrl = "efuel/user/deletecustomer";

  static const String downloadEmployeeUrl = "efuel/user/getallemployeeexcel";

  static const String downloadAdvanceSalaryUrl = "efuel/advancesalaryexcel";

  static const String downloadEmployeeAttendanceUrl =
      "efuel/user/getemployeeattendanceexcel";

  static const String approveOrRejectExpanseUrl =
      "efuel/expense/approveorrejectpendingexpense";

  static const String approveOrRejectSalesCalculationUrl =
      "efuel/salesCalculation/approvesalescalculation";

  static const String approveOrRejectCreditUrl =
      "efuel/payment/approveorrejectpayment";
  static const String approveOrRejectFuelUrl =
      "efuel/user/approveorrejectfuelprice";

  static const String dboardSalesAndPurchaseFuelUrl =
      "efuel/dashboard/salesandpurchasefuel";
  static const String dboardSalesAndPurchaseNonFuelUrl =
      "efuel/dashboard/salesandpurchasenonfuel";
  static const String dboardProfitAndLossUrl =
      "efuel/dashboard/profitlossdashboard";

  static const String dboardNonFuelSaleUrl =
      "efuel/nonfuelsale/getAllMonthWiseNonFuelSale";

  static const String dboardAttendanceUrl = "efuel/personalattendance";
  static const String dboardCreditAndPaymentUrl =
      "efuel/dashboard/creditandpayment";

  //Sales Calculation Apis

  static const String closingVolumeUrl =
      "efuel/salesCalculation/getfueltypeandtanknumber";

  static const String createSalesCalculationUrl =
      "efuel/salesCalculation/addsalescalculation";
  static const String editSalesCalculationUrl =
      "efuel/salesCalculation/editsalescalculation";

  static const String allFuelStockUrl = "efuel/stock/getallstock";
  static const String allNonFuelStockUrl = "efuel/stock/getallnonfuelstock";
  static const String totalFuelRevenueUrl = "efuel/sales/fuelrevenudetails";
  static const String allFuelTypesUrl = "efuel/user/getallfueltype";
  static const String emailOTPUrl = "efuel/auth/sendOtp";
  static const String validateOTPUrl = "efuel/auth/validateOtp";
  static const String setPasswordUrl = "efuel/user/updatePassword";
  static const String resetPasswordUrl = "efuel/auth/resetPassword";
  static const String logoutApiUrl = "efuel/auth/logout";
}
