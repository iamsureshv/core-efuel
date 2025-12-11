import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/Screens/admin/expense/view_rejected_dg_fuelling.dart';

class DgFuelingTabListScreen extends ConsumerStatefulWidget {
  const DgFuelingTabListScreen({super.key, required this.selectedTab});

  final ExpenseTab selectedTab;
  @override
  ConsumerState<DgFuelingTabListScreen> createState() =>
      DgFuelingTabListScreenState();
}

class DgFuelingTabListScreenState
    extends ConsumerState<DgFuelingTabListScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    _isInitialized = true;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.expensesListUrl,
    });

    final expenseList = ref.watch(getExpansesListProvider(params));
    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedExpensesStatusProvider);

    return RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getExpansesListProvider);
        },
      child: Scaffold(
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: expenseList.when(
            data: (purchaseList) {
              if (purchaseList.isEmpty) {
                return Center(child: _buildEmptyState(context));
              }
      
              purchaseList = purchaseList
                  .map((monthData) {
                    final useOriginalMonth =
                        selectedMonth == null || selectedMonth.trim().isEmpty;
      
                    final useOriginalStatus =
                        selectedStatus == null || selectedStatus.trim().isEmpty;
      
                    final isMonthMatch = useOriginalMonth ||
                        (monthData.month?.split("-").first.toLowerCase() ==
                            selectedMonth.toLowerCase());
      
                    final filteredPurchases =
                        (monthData.expenseList ?? <ExpenseList>[])
                            .where((expense) {
                      // Filter by month
                      if (!isMonthMatch) return false;
      
                      // Filter by status
                      if (useOriginalStatus) return true;
      
                      final expenseStatus = expense.status?.toLowerCase() ?? '';
                      final status = selectedStatus.toLowerCase();
                      if (status == "approved") {
                        return expenseStatus == "approved";
                      } else if (status == "pending") {
                        return expenseStatus == "pending";
                      } else {
                        return expenseStatus == status;
                      }
                    }).toList();
      
                    filteredPurchases.sort((a, b) {
                      DateTime dateA = DateFormat("dd-MM-yyyy")
                          .parse(a.createdDate ?? "01-01-1970");
                      DateTime dateB = DateFormat("dd-MM-yyyy")
                          .parse(b.createdDate ?? "01-01-1970");
                      return dateB.compareTo(dateA);
                    });
      
                    return monthData.copyWith(expenseList: filteredPurchases);
                  })
                  .where((monthData) => monthData.expenseList?.isNotEmpty == true)
                  .toList();
      
              if (purchaseList.isEmpty) {
                return Center(
                  child: Text(
                    "No Expenses available",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                );
              }
      
              // Build ListView
              return ListView.builder(
                itemCount: purchaseList.length,
                itemBuilder: (context, monthIndex) {
                  final monthData = purchaseList[monthIndex];
      
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Month Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration:
                            AppStyles.listCardHeaderContainerDecoration(context),
                        child: Text(
                          monthData.month ?? "Unknown Month",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                      // Expenses List
                      SizedBox(height: Constant.SIZE_05),
                      ...monthData.expenseList?.map<Widget>((request) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: Constant.SIZE_02),
                              child: Container(
                                margin: EdgeInsets.symmetric(
                                    vertical: Constant.SIZE_05),
                                decoration: AppStyles.listCardContainerDecoration(
                                    context),
                                child: ListTile(
                                  title: Text(
                                    Utils.toSlashDateFormat(
                                        request.createdDate ?? ""),
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_18,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        request.createdBy ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_SECONDARY,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        request.status ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Utils.handleStatusColor(
                                              request.status ?? ""),
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      SvgPicture.asset(
                                          ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                    ],
                                  ),
                                  onTap: () {
                                    ref.invalidate(viewExpansesListProvider);
      
                                    if (request.status == "Rejected") {
                                      Utils.printLog(
                                          "Rejected reason : ${request.rejectionReason}");
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(
                                                  Constant.CONTAINER_SIZE_20)),
                                        ),
                                        backgroundColor: Constant.WHITE_SECONDARY,
                                        builder: (context) {
                                          return ViewRejectedDGFuellingBottomSheet(
                                              expenseList: request);
                                        },
                                      );
                                    } else {
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        barrierColor: Colors.black54,
                                        builder: (context) => FuelInputDialog(
                                          fuelType: '',
                                          child: ViewDGFuellingBottomSheet(
                                            id: request.expenseId ?? 0,
                                            createdBy: request.createdBy ?? "",
                                            date: request.createdDate ?? "",
                                            header: request.status == "Approved"
                                                ? "Approved DG Fuelling Details"
                                                : "Pending  DG Fuelling",
                                            status: request.status ?? "",
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            );
                          }).toList() ??
                          [],
                      SizedBox(height: Constant.SIZE_08),
                    ],
                  );
                },
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (error, stack) => Center(
              child: Text(
                "No Expenses available",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: expenseList.maybeWhen(
          data: (data) {
            final dispensingUnit = data;
            if (dispensingUnit == null || dispensingUnit.isEmpty) return null;
            return Padding(
              padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
              child: FloatingActionButton(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                onPressed: () {
                  ref.invalidate(commonFormFieldsValidationProvider);
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    barrierColor: Colors.black54,
                    builder: (context) => const FuelInputDialog(
                      fuelType: '',
                      child: AddDGFuellingBottomSheet(
                          header: "Add DG Fuelling", isEdit: false),
                    ),
                  );
                },
                shape: const CircleBorder(),
                child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
              ),
            );
          },
          orElse: () => null,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "No DG Fuel Pending Approval",
                textAlign: TextAlign.center,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.invalidate(commonFormFieldsValidationProvider);
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    barrierColor: Colors.black54,
                    builder: (context) => const FuelInputDialog(
                      fuelType: '',
                      child: AddDGFuellingBottomSheet(
                          header: "Add DG Fuelling", isEdit: false),
                    ),
                  );
                },
                style: AppStyles.alertBoxButtonStyle(),
                icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
                label: Text(
                  "Add DG Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
