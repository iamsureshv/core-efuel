/// NetworkUrl
/// Stores API endpoints
/// Created: 12th June 2024
/// Copyright: @Ksnalabs
class NetworkUrl {
  static const bool STUB_DATA = false;

  // Base URLs

  // static const String BASE_URL = 'http://34.205.228.234:9091/'; // AWS
  static const String BASE_URL = 'http://13.203.37.119:9091/'; // New AWS Instance


  // static const String BASE_URL = 'http://192.168.1.7:9091/'; // Local

  // -------------------Auth -------------------
  static const String loginUrl = "efuel/auth/login";
  static const String emailOTPUrl = "efuel/auth/sendOtp";
  static const String validateOTPUrl = "efuel/auth/validateOtp";
  static const String resetPasswordUrl = "efuel/auth/resetPassword";
  static const String logoutApiUrl = "efuel/user/logout";
  static const String duplicatedeviceLogout = "efuel/auth/forcelogout";

  // ------------------- User / Profile -------------------
  static const String profileUrl = "efuel/user/getadminprofiledetails";
  static const String updateProfileUrl = "efuel/user/updateadminprofile";
  static const String setPasswordUrl = "efuel/user/updatePassword";

  // ------------------- Employee -------------------
  static const String addEmployeeUrl = "efuel/user/addemployee";
  static const String updateEmployeeUrl = "efuel/user/updateemployee";
  static const String allEmployeeUrl = "efuel/user/viewallemployee";
  static const String viewEmployeeUrl = "efuel/user/employeedocument";
  static const String employeeAttendanceUrl =
      "efuel/user/getemployeeattendance";
  static const String deleteEmployeeUrl = "efuel/user/removeemployee";
  static const String downloadEmployeeUrl = "efuel/user/getallemployeeexcel";
  static const String downloadEmployeeAttendanceUrl =
      "efuel/user/getemployeeattendanceexcel";

  // ------------------- Credit Customer -------------------

  static const String getCreditCustomerUrl = "efuel/credit/search";
  static const String addCreditCustomerUrl = "efuel/credit/addcreditcustomer";
  static const String editCreditCustomerUrl = "efuel/credit/editcreditcustomer";
  static const String viewCreditCustomerUrl = "efuel/user/getcustomerprofile";
  static const String deleteCreditCustomerUrl = "efuel/user/deletecustomer";

// Credit  Approval
  static const String getAllPendingPaymentUrl =
      "efuel/payment/getallpendingcreditpayment";

  // ------------------- Payments / Credits -------------------
  static const String getReceivedPaymentUrl =
      "efuel/payment/getallrecivedpayment";
  static const String getGivenCreditUrl = "efuel/credit/getgivencredit";
  static const String confirmPaymentUrl = "efuel/payment/confirmpaymennt";
  static const String updateConfirmPaymentUrl = "efuel/payment/updatePayment";
  static const String deleteConfirmPaymentUrl = "efuel/payment/deletePayment";

  static const String creditsaleCalculationUrl = "efuel/credit/getcredits";
  static const String downloadCreditUrl = "efuel/credit/creditexcel";

  // Approvals
  static const String approveOrRejectCreditUrl =
      "efuel/payment/approveorrejectpayment";
  static const String approveOrRejectExpanseUrl =
      "efuel/expense/approveorrejectpendingexpense";
  static const String approveOrRejectSalesCalculationUrl =
      "efuel/salesCalculation/approvesalescalculation";
  static const String approveOrRejectFuelUrl =
      "efuel/user/approveorrejectfuelprice";

  // ------------------- Shift & Leave -------------------

  static const String shiftStartAndEndUrl = "efuel/shift/shift";
  static const String shiftLeaveRequestUrl = "efuel/shift/leave";
  static const String updateLeaveRequestUrl = "efuel/shift/updateleave";

  // ------------------- Stock Management -------------------

  static const String createFuelStockUrl = "efuel/stock/addfuelstock";
  static const String updateFuelStockUrl = "efuel/stock/updatefuelstock";
  static const String createNonFuelStockUrl = "efuel/stock/addnonfuelstock";
  static const String updateNonFuelStockUrl = "efuel/stock/updatenonfuelstock";
  static const String allFuelStockUrl = "efuel/stock/getallstock";
  static const String allNonFuelStockUrl = "efuel/stock/getallnonfuelstock";

  // -------------------Daily Sales Register -------------------

  static const String getAllDsrListUrl =
      "efuel/sales/getLastSixMonthsSaleDates";
  static const String viewDsrUrl = "efuel/stock/getdsr";
  static const String getTankUrl = "efuel/stock/getalltankandfuelstock";
  static const String getMeterReadingUrl = "efuel/stock/getallmeterreading";
  static const String addDsrUrl = "efuel/stock/submitdsr";
  static const String updateDsrUrl = "efuel/stock/updatedsr";
  static const String downloadDsrUrl = "efuel/stock/downloaddsr";

  // ------------------- Sales Calculation -------------------

  static const String dispensingUnitListsUrl =
      "efuel/salesCalculation/dispensing-units";
  static const String nozzleListsUrl = "efuel/salesCalculation/listOfNozzles";

  // ------------------- Stock Veriation -------------------

  static const String getStockVariationUrl =
      "efuel/stock/getstockvariationdetails";
  static const String downloadStockVariationUrl =
      "efuel/stock/exportstocklogexcel";

  // ------------------- Fuel Prices & Settings -------------------
  static const String fuelPriceDetailsUrl = "efuel/user/fuelpricedetails";
  static const String updateFuelPriceUrl = "efuel/user/updatefuelprice";
  static const String updateSellerMarginUrl = "efuel/user/updatesellermargine";
  static const String updateNotificationSettingsUrl =
      "efuel/user/notificationsettings";

  // ------------------- Purchase -------------------

  static const String purchaseListUrl = "efuel/purchase/purchaselist";
  static const String addPurchaseUrl = "efuel/purchase/fuelpurchase";
  static const String viewPurchaseUrl = "efuel/purchase/getpurchase";

  static const String updatePurchaseUrl = "efuel/purchase/updatefuelpurchase";
  static const String addNonFuelPurchaseUrl = "efuel/purchase/nonfuelpurchase";
  static const String updateNonFuelPurchaseUrl =
      "efuel/purchase/updatenonfuelpurchase";
  static const String downloadPurchaseUrl = "efuel/purchase/download";

  // ------------------- Sales -------------------
  static const String getSalesCalculationUrl =
      "efuel/sales/getallyesterdaysales";
  static const String getAllSalesCalculationDetailsUrl =
      "efuel/stock/dsrDetails";
  static const String totalFuelRevenueUrl = "efuel/sales/fuelrevenudetails";
  static const String createSalesCalculationUrl =
      "efuel/salesCalculation/addsalescalculation";
  static const String editSalesCalculationUrl =
      "efuel/salesCalculation/editsalescalculation";
  static const String closingVolumeUrl =
      "efuel/salesCalculation/getfueltypeandtanknumber";

  static const String deleteSalesCalculationUrl =
      "efuel/salesCalculation/deleteSalesCalculation";

  static const String salesCalculationApprovalListUrl =
      "efuel/salesCalculation/listofsalescalculation";

  // ------------------- Profit & Loss -------------------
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

  // ------------------- Dashboard -------------------
  static const String dboardSalesAndPurchaseFuelUrl =
      "efuel/dashboard/salesandpurchasefuel";
  static const String dboardSalesAndPurchaseNonFuelUrl =
      "efuel/dashboard/salesandpurchasenonfuel";
  static const String dboardSalesAndPurchaseNonFuelNewUrl =
      "efuel/dashboard/salesandpurchasenonfuelNew";

  static const String dboardProfitAndLossUrl =
      "efuel/dashboard/profitlossdashboard";
  static const String dboardNonFuelSaleUrl =
      "efuel/nonfuelsale/getAllMonthWiseNonFuelSale";
  static const String dboardAttendanceUrl = "efuel/shift/personalattendance";
  static const String dboardCreditAndPaymentUrl =
      "efuel/dashboard/creditandpayment";

  // ------------------- Complaints / Compliance -------------------

  static const String allComplainesUrl = "efuel/user/getallcompiancedate";
  static const String createComplainesUrl = "efuel/user/createcompliance";
  static const String editComplainesUrl = "efuel/user/editcompliance";
  static const String viewComplainesUrl = "efuel/user/getallcompliancedetails";

  // ------------------- DG Fuel & Expenses -------------------
  static const String allDgFuelAndExpenseUrl = "efuel/user/getdgfuelandexpense";
  static const String updateDgFuelAndExpenseUrl =
      "efuel/user/activeanddeactiveadminapproval";
  static const String addExpensesUrl = "efuel/expense/adddgfuel";
  static const String updateExpensesUrl = "efuel/expense/updatedgfuel";
  static const String expensesListUrl = "efuel/expense/dgfuellist";
  static const String deleteExpensesUrl = "efuel/expense/expensedelete";
  static const String viewExpensesUrl = "efuel/expense/pendingapproveldgfuel";

  // Other Expenses
  static const String viewOtherExpensesUrl = "efuel/expense/getotherexpenses";
  static const String addOtherExpensesUrl = "efuel/expense/addotherexpenses";
  static const String updateOtherExpensesUrl =
      "efuel/expense/updateotherexpenses";
  static const String otherExpensesListUrl = "efuel/expense/otherexpenselist";

  static const String downloadExpenseUrl =
      "efuel/expense/generateexpensereport";

  // ------------------- Fuel Credit -------------------
  static const String addCreditRequestUrl = "efuel/credit/fuelcredit";
  static const String updateFuelCreditRequestUrl =
      "efuel/credit/updatecreditsforfuel";
  static const String addNonFuelCreditRequestUrl = "efuel/credit/nonfuelcredit";
  static const String updateNonFuelCreditRequestUrl =
      "efuel/credit/updatecreditsfornonfuel";
  static const String creditApproveUrl = "efuel/credit/creditapprove";
  static const String rejectedCreditUrl = "efuel/credit/rejectedremarks";
  static const String creditCompleteUrl = "efuel/credit/complete";

  // ------------------- Advance Salary -------------------
  static const String createAdvancesalaryUrl = "efuel/credit/advancesalary";
  static const String updateAdvancesalaryUrl =
      "efuel/credit/updateadvancesalary";

  static const String approvedAdvanceSalaryUrl =
      "efuel/credit/approvedadvancesalaries";

  static const String downloadAdvanceSalaryUrl =
      "efuel/shift/advancesalaryexcel";
  static const String approveAdvanceSalaryUrl =
      "efuel/credit/approveadvancesalary";

  // ------------------- Non Fuel Sale -------------------
  static const String createNonFuelSaleUrl =
      "efuel/nonfuelsale/createnonfuelsale";

  // ------------------- Despensing Unit -------------------
  static const String addDespensingUnitUrl = "efuel/user/adddispensingunit";
  static const String deleteDespensingUnitUrl =
      "efuel/user/deletedispensingunit";
  static const String updateDespensingUnitUrl =
      "efuel/user/updatedispensingunit";

  // ------------------- Audit -------------------
  static const String getAllAuditReportsUrl = "efuel/audit/types";
  static const String addNewAuditReportsUrl =
      "efuel/audit/addnewauditreporttype";
  static const String updateAuditReportsUrl = "efuel/audit/editcustomreport";
  static const String deleteAuditReportsUrl =
      "efuel/audit/deleteauditreporttype";
  static const String getAllAuditDateUrl = "efuel/audit/getallauditdate";
  static const String addAuditReportUrl = "efuel/audit/createaudit";
  static const String updateAuditReportUrl = "efuel/audit/editaudit";
  static const String viewAuditReportUrl = "efuel/audit/getauditdetails";

  // ------------------- CSO Reports -------------------
  static const String csoReportsUrl = "efuel/report/reportmonths";
  static const String getCsoReportsUrl = "efuel/report/getstockreport";
  static const String createCsoReportsUrl = "efuel/report/createcsoreport";
  static const String updateCsoReportsUrl = "efuel/report/updatecsoreport";
  static const String viewCsoReportsUrl = "efuel/report/getcsoreport";

  // ------------------- Density -------------------
  static const String createdensityRegister =
      "efuel/densityDetails/registerDensityDetails";
  static const String updateDensityRegister =
      "efuel/densityDetails/updateDensityDetails";
  static const String downloadDensityUrl =
      "efuel/densityDetails/export-density-details";

  // ------------------- Announcements -------------------
  static const String createAnnounceMentUrl = "efuel/user/createannouncement";

  // ------------------- Dropdown -------------------
  static const String updateDropDownUrl = "efuel/admin/dropdown/update";
  static const String deleteDropdownUrl = "efuel/admin/dropdown/delete";

  // ------------------- Fuel Type -------------------
  static const String allFuelTypesUrl = "efuel/user/getallfueltype";

  // ------------------- Competitor -------------------

  static const String getPrimaryCompitatorUrl =
      "efuel/competitor/getcompetitornames";
  static const String getCompitatorPerformanceUrl =
      "efuel/competitor/getcompetitorperformance";
  static const String addCompitatorUrl = "efuel/competitor/addcompetitor";
  static const String getEditCompitatorUrl =
      "efuel/competitor/getcompetitorfuelpurchasevolume";
  static const String updateCompitatorUrl = "efuel/competitor/editcompetitor";
  static const String deleteCompitatorUrl = "efuel/competitor/removecompetitor";

  // ------------------- Certificates -------------------

  static const String getAllCertificateUrl = "efuel/user/getallcertificate";
  static const String viewCertificateUrl = "efuel/user/getcertificate";
  static const String deleteCertificateUrl = "efuel/user/deletecertificate";
  static const String addCertificateUrl = "efuel/user/certificateupload";
  static const String updateCertificateUrl = "efuel/user/updatecertificate";

  // ------------------- Transaction Types -------------------

  static const String allTransactionUrl =
      "efuel/user/getalltransactiontypedetails";
  static const String updateTransactionUrl =
      "efuel/user/activeanddeactivetransactiontype";

  // ------------------- GST -------------------
  static const String downloadGstUrl = "efuel/report/generategstreport";

  // ------------------- Initial Setup -------------------
  static const String createInitialSetup = "efuel/admin/initialsetup";

  // ------------------- Notifications -------------------
  static const String notificaionUrl = "efuel/user/sendall";
  static const String markAsReadUrl = "efuel/user/markselectedread";

  static const String booleanApprovedRequestUrl =
      "efuel/user/booleanapprovedrequest";
  static const String densitylistUrl =
      "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=";
  static const String tankDetails =
      "efuel/user/getAllTankAndFuelTypes?petrolPumpId=";
  static const String getTankAndFuelType =
      "efuel/salesCalculation/getTankAndFuelType?petrolPumpId=";
}
