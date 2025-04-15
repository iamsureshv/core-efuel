/**
 * class Network util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * Stores the url
 * reusability
 * */

class NetworkUrl {
  static const bool STUB_DATA = false;
  static const String BASE_URL = 'http://192.168.1.7:9091/';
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
      "efuel/nonFuelSale/createNonFuelSale";
  static const String createFuelStockUrl = "efuel/stock/addFuelStock";
  static const String updateFuelStockUrl = "efuel/stock/updateFuelStock";
  static const String createNonFuelStockUrl = "efuel/stock/addNonFuelStock";
  static const String updateNonFuelStockUrl = "efuel/stock/updateNonFuelStock";

    static const String addDespensingUnitUrl = "efuel/user/addDispensingUnit";

}
