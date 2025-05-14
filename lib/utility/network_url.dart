/**
 * class Network util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * Stores the url
 * reusability
 * */

class NetworkUrl {
  static const bool STUB_DATA = false;
  static const String BASE_URL = 'http://192.168.1.8:9091/';
  static const String USER_ID = "32";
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

  static const String createdensityRegister = "efuel/densityDetails/register";
  static const String editDensiity = "efuel/densityDetails/update";
  static const String allComplainesUrl = "efuel/user/getallcompiancedate";
  static const String createComplainesUrl = "efuel/user/createcompliance";
  static const String editComplainesUrl = "efuel/user/editcompliance";

  static const String viewComplainesUrl = "efuel/user/getallcompliancedetails";

  static const String addExpensesUrl = "efuel/adddgfuel";
  static const String updateExpensesUrl = "efuel/updatedgfuel";
  static const String expensesListUrl = "efuel/dgfuellist";
  static const String deleteExpensesUrl = "efuel/expensedelete";
  static const String viewExpensesUrl = "efuel/pendingapproveldgfuel";
  static const String viewOtherExpensesUrl = "efuel/getotherexpenses";
  static const String addOtherExpensesUrl = "efuel/addotherexpenses";
  static const String updateOtherExpensesUrl = "efuel/updateotherexpenses";
  static const String otherExpensesListUrl = "efuel/otherexpenselist";
  // static const String createNonFuelSale = "efuel/nonfuelfale/createnonfuelsale";

    static const String csoReportsUrl = "efuel/reportmonths";
    static const String getCsoReportsUrl = "efuel/getstockreport";
    static const String createInitialSetup ="efuel/admin/initialsetup";

}
