import 'package:efuelsoft/common/app_imports.dart';

final totalDgFuelAmountProvider = StateProvider<double>((ref) => 0.0);
final totalExpenseAmountProvider = StateProvider<double>((ref) => 0.0);
final totalAdvanceSalaryExpenseProvider = StateProvider<double>((ref) => 0.0);

class FuelAndExpenseScreen extends ConsumerStatefulWidget {
  const FuelAndExpenseScreen({super.key, required this.saleDate});

  final String? saleDate;

  @override
  ConsumerState<FuelAndExpenseScreen> createState() =>
      _FuelAndExpenseScreenState();
}

class _FuelAndExpenseScreenState extends ConsumerState<FuelAndExpenseScreen> {
  int petrolPumpId = 0;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final queryParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/getsalesexpense?petrolPumpId=$petrolPumpId&date=${widget.saleDate ?? ''}",
    });

    final expenseData = ref.watch(getExpensesSaleCalculation(queryParams));

    final dgFuelList = expenseData.value?.dgFuelingResponses ?? [];
    final expenses = expenseData.value?.otherExpenses ?? [];
    final salaries = expenseData.value?.advanceSalary ?? [];
    final totalDGAmount =
        dgFuelList.fold<double>(0.0, (sum, item) => sum + (item.amount ?? 0.0));

    final totalOtherExpenses =
        expenses.fold<double>(0.0, (sum, item) => sum + (item.amount ?? 0.0));

    final totalAdvanceSalaries = salaries.fold<double>(
        0.0, (sum, item) => sum + (item.requestedAmount ?? 0.0));
    Utils.printLog("totalDGAmount :: $totalDGAmount");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(totalDgFuelAmountProvider.notifier).state = totalDGAmount;
      ref.read(totalExpenseAmountProvider.notifier).state = totalOtherExpenses;
      ref.read(totalAdvanceSalaryExpenseProvider.notifier).state =
          totalAdvanceSalaries;
    });

    return expenseData.when(
      data: (response) => _buildExpenseContent(context, response),
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(
        child: Text(
          "Error: $err",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseContent(
      BuildContext context, ExpenseSaleCalCulation response) {
    Utils.printLog("Expense Response: ${jsonEncode(response.toJson())}");

    final dgFuelList = response.dgFuelingResponses ?? [];
    final expenses = response.otherExpenses ?? [];
    // final salaries = response.advanceSalary ?? [];

    return ListView(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      children: [
        // DG Fuel Section
        // DG Fuel Section
        _buildCard(
          context,
          "DG Fuel",
          dgFuelList.isNotEmpty
              ? dgFuelList.map((fuel) {
                  return Column(
                    children: [
                      _buildInfoRow(
                        "Volume",
                        fuel.volume?.toStringAsFixed(2) ?? '0',
                      ),
                      const DividerWidget(),
                      _buildInfoRow(
                        "Amount",
                        fuel.amount?.toStringAsFixed(2) ?? '0',
                        isCurrency: true,
                      ),
                      // const DividerWidget(),
                      SizedBox(
                        height: Constant.CONTAINER_SIZE_15,
                      )
                    ],
                  );
                }).toList()
              : [
                  _buildNoDataText("No DG Fueling data available."),
                ],
        ),

        // Expense Section
        _buildCard(
            context,
            " Other  Expense",
            expenses.isNotEmpty
                ? expenses.map((exp) {
                    return _buildInfoRow(
                      exp.title ?? "Unknown",
                      exp.amount?.toStringAsFixed(2) ?? '0',
                      isCurrency: true,
                    );
                  }).toList()
                : [
                    _buildNoDataText("No expense data available."),
                  ]),

        // Advance Salary Section
        // _buildCard(
        //     context,
        //     "Advance Salary",
        //     salaries.isNotEmpty
        //         ? salaries.map((salary) {
        //             return Column(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               children: [
        //                 _buildInfoRow(
        //                   salary.userName ?? "Employee",
        //                   salary.requestedAmount?.toStringAsFixed(2) ?? '0',
        //                   isCurrency: true,
        //                 ),
        //               ],
        //             );
        //           }).toList()
        //         : [
        //             _buildNoDataText("No advance salary data available."),
        //           ]),
      ],
    );
  }

  Widget _buildNoDataText(String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, List<Widget> children) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: Constant.CONTAINER_SIZE_16,
        vertical: Constant.SIZE_08,
      ),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value, {bool isCurrency = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(":", style: TextStyle(fontSize: Constant.CONTAINER_SIZE_14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                isCurrency ? "₹ $value" : value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
