import 'package:efuelsoft/Screens/admin/expense/expense_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/expense/view_other_expenses_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/rejected_sales_calculation_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class OthersTabListsScreen extends ConsumerStatefulWidget {
  const OthersTabListsScreen({super.key, required this.selectedTab});

  final ExpenseTab selectedTab;
  @override
  ConsumerState<OthersTabListsScreen> createState() =>
      _OthersTabListsScreenState();
}

class _OthersTabListsScreenState extends ConsumerState<OthersTabListsScreen> {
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
    final selectedMonth = ref.watch(selectedFilterProvider);
    final selectedStatus = ref.watch(selectedStatusProvider);

    final params = jsonEncode({
      'id': loginUserId,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.otherExpensesListUrl,
    });

    final expenseList = ref.watch(getExpansesListProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
        child: expenseList.when(
          data: (list) =>
              _buildExpenseList(list, selectedMonth, selectedStatus),
          loading: () => Center(child: ColorLoader3()),
          error: (_, __) => _buildNoDataText(context),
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
                    child: AddOtherDGFuellingBottomSheet(
                        header: "Add Expense", isEdit: false),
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
    );
  }

  Widget _buildExpenseList(
      List<ExpansesList> data, String? selectedMonth, String? selectedStatus) {
    if (data.isEmpty) {
      return Center(child: _buildEmptyState(context));
    }
    final useOriginalMonth =
        selectedMonth == null || selectedMonth.trim().isEmpty;
    final useOriginalStatus =
        selectedStatus == null || selectedStatus.trim().isEmpty;
    final filteredList = data
        .map((monthData) {
          final isMonthMatch = useOriginalMonth ||
              monthData.month?.toLowerCase() ==
                  '${selectedMonth.toLowerCase()}-2025';

          final filteredExpenses =
              (monthData.expenseList ?? []).where((expense) {
            if (!isMonthMatch) return false;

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
          }).toList()
                ..sort((a, b) {
                  final dateA = DateFormat("dd-MM-yyyy")
                      .parse(expenseDateOrDefault(a.expenseDate));
                  final dateB = DateFormat("dd-MM-yyyy")
                      .parse(expenseDateOrDefault(b.expenseDate));
                  return dateB.compareTo(dateA); // Newest first
                });

          return monthData.copyWith(expenseList: filteredExpenses);
        })
        .where((monthData) => monthData.expenseList?.isNotEmpty == true)
        .toList();

    filteredList.sort((a, b) {
      final monthA = _parseMonth(a.month);
      final monthB = _parseMonth(b.month);
      return monthB.compareTo(monthA);
    });

    if (filteredList.isEmpty) return _buildNoDataText(context);

    return ListView.builder(
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final monthData = filteredList[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(context, monthData.month),
            ...?monthData.expenseList
                ?.map((expense) => _buildExpenseTile(context, expense)),
            SizedBox(height: Constant.SIZE_08),
          ],
        );
      },
    );
  }

  String expenseDateOrDefault(String? date) {
    return date?.isNotEmpty == true ? date! : "01-01-1970";
  }

  DateTime _parseMonth(String? monthStr) {
    if (monthStr == null) return DateTime(1970);
    try {
      final parts = monthStr.split("-");
      final monthName = parts[0];
      final year = int.tryParse(parts[1]) ?? 1970;
      final month = DateFormat.MMMM().parse(monthName).month;
      return DateTime(year, month);
    } catch (_) {
      return DateTime(1970);
    }
  }

  Widget _buildMonthHeader(BuildContext context, String? month) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
      color: Constant.GREEN_SECONDARY,
      child: Text(
        month ?? "Unknown Month",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildExpenseTile(BuildContext context, ExpenseList expense) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            expense.title ?? "",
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
              Row(
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.RUPEE_SVG,
                    width: Constant.CONTAINER_SIZE_12,
                    height: Constant.CONTAINER_SIZE_12,
                  ),
                  SizedBox(
                    width: Constant.SIZE_04,
                  ),
                  Text(
                    expense.amount?.toString() ?? "0.0",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    expense.createdBy??"",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                   " | ",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                    Utils.toSlashDateFormat(expense.expenseDate ?? ""),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                expense.status ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Utils.handleStatusColor(expense.status ?? ""),
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
              const SizedBox(width: 10),
              SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
            ],
          ),
          onTap: () {
            if (expense.status == "Rejected") {
              Utils.printLog("Rejected  Reso ${expense.rejectionReason}");
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_20)),
                ),
                backgroundColor: Constant.WHITE_SECONDARY,
                builder: (context) {
                  return ViewRejectedSalesCalculationBottomSheet(
                      shiftList: expense.rejectionReason ?? "");
                },
              );
            } else {
              ref.invalidate(viewOtherExpansesListProvider);
              showDialog(
                context: context,
                barrierDismissible: false,
                barrierColor: Colors.black54,
                builder: (context) => FuelInputDialog(
                  fuelType: '',
                  child: ViewOtherExpensesBottomSheet(
                    id: expense.expenseId ?? 0,
                    header: "",
                    status: expense.status ?? "",
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildNoDataText(BuildContext context) {
    return Center(
      child: Text(
        "No Expenses available",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_20,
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
                "No Expenses Added Yet",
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
                      child: AddOtherDGFuellingBottomSheet(
                          header: "Add Expense", isEdit: false),
                    ),
                  );
                },
                style: AppStyles.alertBoxButtonStyle(),
                icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
                label: Text(
                  "Add Expense",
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
