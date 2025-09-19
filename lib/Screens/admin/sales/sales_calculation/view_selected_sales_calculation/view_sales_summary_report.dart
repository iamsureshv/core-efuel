import 'package:efuelsoft/common/app_imports.dart';

class SalesSummaryReporttab extends ConsumerStatefulWidget {
  const SalesSummaryReporttab(
      {super.key, required this.saleDate, required this.openingBalance});
  final String saleDate;
  final String openingBalance;

  @override
  SalesSummaryReporttabState createState() => SalesSummaryReporttabState();
}

class SalesSummaryReporttabState extends ConsumerState<SalesSummaryReporttab> {
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    Utils.printLog("Opening Balance: ${widget.openingBalance}");
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  Widget _buildKeyValueRow(String key, String value,
      {bool isHighlighted = false}) {
    final isNegative = double.tryParse(value.replaceAll(",", "")) != null &&
        double.parse(value.replaceAll(",", "")) < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              key,
              style: AppStyles.customTextStyle(
                context,
                isHighlighted
                    ? Constant.BLACK_PRIMARY
                    : Constant.BLACK_SECONDARY,
                isHighlighted
                    ? Constant.FONT_WEIGHT_500
                    : Constant.FONT_WEIGHT_400,
                isHighlighted
                    ? Constant.CONTAINER_SIZE_16
                    : Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "₹ $value",
                    style: AppStyles.customTextStyle(
                      context,
                      isNegative || key == "Credit Given" || key == "Expenses"
                          ? Constant.RED_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      isHighlighted
                          ? Constant.FONT_WEIGHT_500
                          : Constant.FONT_WEIGHT_400,
                      isHighlighted
                          ? Constant.CONTAINER_SIZE_16
                          : Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String formatAmount(double? amount) {
    if (amount == null) return "0.00";
    return amount.toStringAsFixed(2);
  }

  String getFormattedDate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/reportsummary?petrolPumpId=$petrolPumpId&date=${widget.saleDate}",
    });

    final closingData = ref.watch(getSummaryReportProvider(params));

    return closingData.when(
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (response) {
        final data = response.data;
        if (data == null) {
          return const Center(child: Text('No data available'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: AppStyles.cardContainerDecoration(context),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildKeyValueRow('Opening Balance', widget.openingBalance,
                    isHighlighted: true),
                SizedBox(height: Constant.SIZE_10),

                // Fuel Sales as key-value row

                if (data.fuelSaleResponses == null ||
                    data.fuelSaleResponses!.isEmpty)
                  _buildKeyValueRow("Fuel Sales", "0.00", isHighlighted: true)
                else ...[
                  Text(
                    "Fuel Sales",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...data.fuelSaleResponses!.asMap().entries.map((entry) {
                    final index = entry.key;
                    final fuel = entry.value;
                    final isLast = index == data.fuelSaleResponses!.length - 1;

                    return Column(
                      children: [
                        _buildKeyValueRow(
                          "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2) ?? "0.00"} ltr)",
                          formatAmount(fuel.salesAmount),
                        ),
                        if (!isLast) const Divider(), // 👈 Divider added here
                      ],
                    );
                  }).toList(),
                ],

                SizedBox(height: Constant.SIZE_10),

                // Non-fuel Sales as key-value row
                if (data.nonFuelSaleResponses == null ||
                    data.nonFuelSaleResponses!.isEmpty)
                  _buildKeyValueRow("Non-fuel Sales", "0.00",
                      isHighlighted: true)
                else ...[
                  Text("Non-fuel Sales",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)),
                  const SizedBox(height: 6),
                  ...data.nonFuelSaleResponses!.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final isLast =
                        index == data.nonFuelSaleResponses!.length - 1;

                    return Column(
                      children: [
                        _buildKeyValueRow(
                          "${item.productCategory} (${item.uomQty ?? "0"})",
                          formatAmount(item.total),
                        ),
                        if (!isLast) const Divider(),
                      ],
                    );
                  }).toList(),
                ],

                SizedBox(height: Constant.SIZE_10),
                _buildKeyValueRow('Credit Payment Received',
                    formatAmount(data.creditPaymentReceived),
                    isHighlighted: true),
                _buildKeyValueRow(
                    'Credit Given', formatAmount(data.creditGiven),
                    isHighlighted: true),
                _buildKeyValueRow(
                    'Adavance Salary', formatAmount(data.advanceSalary),
                    isHighlighted: true),
                _buildKeyValueRow('Expenses', formatAmount(data.expenses),
                    isHighlighted: true),
                // _buildKeyValueRow(
                //     'Online Payment', formatAmount(data.),
                //     isHighlighted: true),
                _buildKeyValueRow('Total Sales', formatAmount(data.totalSale),
                    isHighlighted: true),
                _buildKeyValueRow(
                    'Total Payment', formatAmount(data.totalPayment),
                    isHighlighted: true),
                _buildKeyValueRow(
                    'Closing Balance', formatAmount(data.closingBalance),
                    isHighlighted: true),
              ],
            ),
          ),
        );
      },
    );
  }
}
