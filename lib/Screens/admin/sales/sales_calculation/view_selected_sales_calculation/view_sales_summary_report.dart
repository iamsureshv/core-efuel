import 'package:efuelsoft/common/app_imports.dart';

class SalesSummaryReporttab extends ConsumerStatefulWidget {
  const SalesSummaryReporttab({super.key});

  @override
  SalesSummaryReporttabState createState() => SalesSummaryReporttabState();
}

class SalesSummaryReporttabState extends ConsumerState<SalesSummaryReporttab> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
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
            // flex: 4,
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
                  // SvgPicture.asset("assets/svgs/rupee.svg",
                  //     width: 18, height: 18),
                  // const SizedBox(width: 4),
                  Text(
                    "₹ $value",
                    style: AppStyles.customTextStyle(
                        context,
                        isNegative
                            ? Constant.RED_PRIMARY
                            : Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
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
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final formattedDate = getFormattedDate(yesterday);

    final params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/reportsummary?petrolPumpId=$petrolPumpId&date=$formattedDate",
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
                _buildKeyValueRow(
                    'Opening Balance', formatAmount(data.openingBalance),
                    isHighlighted: true),
                const SizedBox(height: 10),

                // Fuel Sales
                Text("Fuel Sales",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16)),
                const SizedBox(height: 6),
                ...?data.fuelSaleResponses?.map((fuel) => _buildKeyValueRow(
                      "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2)} ltr)",
                      formatAmount(fuel.salesAmount),
                    )),
                const SizedBox(height: 10),

                // Non-fuel Sales
                Text("Non-fuel Sales",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16)),
                const SizedBox(height: 6),
                ...?data.nonFuelSaleResponses?.map((item) => _buildKeyValueRow(
                      "${item.productCategory} (${item.uomQty})",
                      formatAmount(item.total),
                    )),
                const SizedBox(height: 10),

                _buildKeyValueRow('Credit Payment Received',
                    formatAmount(data.creditPaymentReceived)),
                _buildKeyValueRow(
                    'Credit Given', '-${formatAmount(data.creditGiven)}'),
                _buildKeyValueRow(
                    'Expenses', '-${formatAmount(data.expenses)}'),
                const Divider(),
                _buildKeyValueRow(
                    'Online Payment', formatAmount(data.onlinePayment)),
                _buildKeyValueRow('Online Total (Without Payment)',
                    formatAmount(data.onlinePaymentWithoutTotal)),
                const Divider(),
                _buildKeyValueRow('Total Sales', formatAmount(data.total),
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
