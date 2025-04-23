/**
 * class Network util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * Stores the url
 * reusability
 * */

class NetworkUrl {
  static const bool STUB_DATA = false;
<<<<<<< Updated upstream
  static const String BASE_URL = 'http://192.168.1.9:9091/';
=======
  static const String BASE_URL = 'http://192.168.1.7:9091/';
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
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
  static const String getSalesCalculationUrl = "efuel/sales/getallyesterdaysales";
  static const String getMeterReadingUrl = "efuel/stock/getallmeterreading";

  

  static const String addDsrUrl = "efuel/stock/submitdsr";
  static const String updateDsrUrl = "efuel/stock/updatedsr";

  static const String downloadPurchaseUrl = "efuel/download";
=======
      "efuel/nonFuelSale/createNonFuelSale";
  static const String createFuelStockUrl = "efuel/stock/addFuelStock";
  static const String updateFuelStockUrl = "efuel/stock/updateFuelStock";
  static const String createNonFuelStockUrl = "efuel/stock/addNonFuelStock";
  static const String updateNonFuelStockUrl = "efuel/stock/updateNonFuelStock";

    static const String addDespensingUnitUrl = "efuel/user/addDispensingUnit";

>>>>>>> Stashed changes
}
