import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/common/app_imports.dart';

class SummaryReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? saleId;
  final String? openingBalance;

  const SummaryReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    required this.openingBalance,
    this.saleId,
  });

  @override
  ConsumerState<SummaryReportBottomSheet> createState() =>
      _SummaryReportBottomSheetState();
}

class _SummaryReportBottomSheetState
    extends ConsumerState<SummaryReportBottomSheet> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Future<void> submitData() async {
    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATE_HEADER
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        final savedData = ref.read(salesCalculationProvider);

        // debug: ensure paymentId fields are included
        Utils.printLog("=== SUBMISSION PAYMENTS DEBUG ===");
        Utils.printLog(
            "SalePaymentInputs: ${savedData.salePaymentInputs?.map((p) => p.toJson()).toList()}");
        Utils.printLog(
            "UpiPaymentInputs: ${savedData.upiPaymentInputs?.map((u) => u.toJson()).toList()}");
        Utils.printLog("=== END DEBUG ===");

        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) return;

        try {
          setState(() => _isLoading = true);

          // Ensure UPI paymentIds (per-transaction) are preserved in the final payload.
          final Map<String, dynamic> jsonMap = widget.isEdit
              ? Map<String, dynamic>.from(savedData.toUpdateJson())
              : Map<String, dynamic>.from(savedData.toJson());

          // Prefer the provider's UPI list (this matches the earlier debug print)
          final providerUpi = savedData.upiPaymentInputs ?? [];
          if (providerUpi.isNotEmpty) {
            jsonMap['upiPaymentInputs'] =
                providerUpi.map((u) => u.toJson()).toList();
          } else {
            // fallback to selected payment details if provider empty
            final selectedUpi = ref.read(selectedpaymentdetailsProvider) ?? [];
            jsonMap['upiPaymentInputs'] =
                selectedUpi.map((u) => u.toJson()).toList();
          }

          // debug: final UPI payload (should match the `UpiPaymentInputs` log above)
          Utils.printLog('FINAL UPI PAYLOAD: ${jsonMap['upiPaymentInputs']}');

          final params = {
            'jsonData': jsonMap,
            'url': widget.isEdit
                ? "${NetworkUrl.editSalesCalculationUrl}?petrolPumpId=$petrolPumpId&salesCalculationId=${widget.saleId}&userId=$loginUserId"
                : "${NetworkUrl.createSalesCalculationUrl}?petrolPumpId=$petrolPumpId&userId=$loginUserId",
          };

          final SuccessErrorMessageModel responseData = widget.isEdit
              ? await ref.read(updateSalesCalculationProvider(params).future)
              : await ref.read(createSalesCalculationProvider(params).future);

          if (responseData.error?.isNotEmpty == true) {
            Utils.showToasts(responseData.error!, context, ToastGravity.CENTER);
          } else if (responseData.message?.isNotEmpty == true) {
            ref.invalidate(getDensityListProvider);
            Utils.showToasts(
                responseData.message!, context, ToastGravity.CENTER);
            NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  /// FORMAT AMOUNT
  String formatAmount(double? amount) => (amount ?? 0.0).toStringAsFixed(2);

  /// 🔥 FUEL GROUPING (ONLY ADDITION)
  Map<String, Map<String, double>> groupFuelSales(List<dynamic> fuelSales) {
    final Map<String, Map<String, double>> grouped = {};
    print("Grouping fuel sales: $fuelSales");

    for (final fuel in fuelSales) {
      final fuelType = fuel.fuelType ?? 'Unknown';
      final qty = (fuel.quantity as num?)?.toDouble() ?? 0.0;
      final amount = (fuel.salesAmount as num?)?.toDouble() ?? 0.0;

      grouped.putIfAbsent(
        fuelType,
        () => {'quantity': 0.0, 'amount': 0.0},
      );

      grouped[fuelType]!['quantity'] = grouped[fuelType]!['quantity']! + qty;
      grouped[fuelType]!['amount'] = grouped[fuelType]!['amount']! + amount;
    }

    return grouped;
  }

  Widget buildProductDetails(GetCreateNonFuelDetails? data) {
    if (data == null || data.nonFuelSales == null) {
      return const SizedBox.shrink();
    }

    List<Widget> productWidgets = [];

    for (var sale in data.nonFuelSales!) {
      if (sale.productType == null) continue;

      for (var type in sale.productType!) {
        if (type.product == null) continue;

        for (var product in type.product!) {
          final quantity = product.uomQty ?? 0;
          final total = product.total ?? 0;
          final name = product.productName ?? 'Unnamed Product';
          final unit = product.uomQty ?? '';

          productWidgets.add(
            _buildKeyValueRow(
              "$name ( $unit)",
              formatAmount(total),
            ),
          );
        }
      }
    }

    if (productWidgets.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Constant.SIZE_10),
        Text(
          "Non-Fuel Sales",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        SizedBox(height: Constant.SIZE_06),
        ...List.generate(productWidgets.length, (index) {
          return Column(
            children: [
              productWidgets[index],
              if (index < productWidgets.length - 1)
                const Divider(thickness: 0.5),
            ],
          );
        }),
        SizedBox(height: Constant.SIZE_10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;

    final fuelSales = ref.watch(fuelSaleResponsesProvider);
    final groupedFuelSales = groupFuelSales(fuelSales);

    Utils.printLog("Fuel Sales in bottom sheet: $fuelSales");

    final totalGiven = ref.watch(totalCreditGivenProvider);
    final totalReceived = ref.watch(totalCreditReceivedProvider);
    final advanceSalaryExpense = ref.watch(totalAdvanceSalaryExpenseProvider);
    final nonfuelSaleDetails = ref.watch(nonFuelSaleDataProvider);

    final totalDgFuel = ref.watch(totalDgFuelAmountProvider);
    final otherexpense = ref.watch(totalExpenseAmountProvider);
    final totalPayment = ref.watch(totalPaymentAmountProvider);
    final carryForward = ref.watch(totalCarryForwardAmountProvider);

    final grandaTotalPayment = totalPayment + carryForward;
    final grandtotalExpanse = totalDgFuel + otherexpense;

    final totalfuelSales = fuelSales.fold<double>(
      0.0,
      (prev, fuel) => prev + ((fuel.salesAmount as num?)?.toDouble() ?? 0.0),
    );

    final openingBalancess =
        double.tryParse(widget.openingBalance ?? "0.0") ?? 0.0;

    final totalNonFuelSales = nonfuelSaleDetails?.nonFuelSales
            ?.expand((c) => c.productType ?? [])
            .expand((p) => p.product ?? [])
            .fold<double>(0.0, (sum, p) => sum + (p.total ?? 0.0)) ??
        0.0;

    Utils.printLog(
        "/////////////////////////////////////////////////////////////////////////////");

    Utils.printLog("Total Fuel Sales: $totalfuelSales");
    Utils.printLog("Total Non-Fuel Sales: $totalNonFuelSales");
    Utils.printLog("Total totalReceived: $totalReceived");
    Utils.printLog("Total openingBalancess: $openingBalancess");
    Utils.printLog("Total totalGiven: $totalGiven");
    Utils.printLog("Total grandtotalExpanse: $grandtotalExpanse");
    Utils.printLog("advanceSalaryExpense: $advanceSalaryExpense");
    Utils.printLog("carryForward: $carryForward");
    Utils.printLog("totalPayment: $totalPayment");
    Utils.printLog("grandaTotalPayment: $grandaTotalPayment");

    Utils.printLog(
        "/////////////////////////////////////////////////////////////////////////////");
    final totalSale = (totalfuelSales +
            totalNonFuelSales +
            totalReceived +
            openingBalancess) -
        (totalGiven + grandtotalExpanse + advanceSalaryExpense);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.7,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_20),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildKeyValueRow(
                            'Opening Balance', widget.openingBalance ?? "0.0",
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        /// 🔥 FUEL SALES (UI SAME)
                        Text("Fuel Sales",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                        SizedBox(height: Constant.SIZE_06),

                        ...groupedFuelSales.entries.map((entry) {
                          final fuelType = entry.key;
                          final qty = entry.value['quantity'] ?? 0.0;
                          final amount = entry.value['amount'] ?? 0.0;

                          return Column(
                            children: [
                              _buildKeyValueRow(
                                "$fuelType (${qty.toStringAsFixed(2)} ltr)",
                                formatAmount(amount),
                              ),
                              const Divider(thickness: 0.5),
                            ],
                          );
                        }).toList(),

                        SizedBox(height: Constant.SIZE_10),
                        buildProductDetails(nonfuelSaleDetails),
                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow('Credit Payment (Cash)',
                            formatAmount(totalReceived),
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow(
                            'Credit Given', '-${formatAmount(totalGiven)}',
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow('Adavance Salary',
                            '-${formatAmount(advanceSalaryExpense)}',
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow(
                            'Expenses', '-${formatAmount(grandtotalExpanse)}',
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow(
                            'Total Sales', formatAmount(totalSale),
                            isHighlighted: true),

                        SizedBox(height: Constant.SIZE_10),

                        _buildKeyValueRow(
                            'Total Payment', formatAmount(grandaTotalPayment),
                            isHighlighted: true),
                        SizedBox(height: Constant.SIZE_10),

                        Padding(
                          padding:
                              EdgeInsets.symmetric(vertical: Constant.SIZE_08),
                          child: Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Total sale ('),
                                      TextSpan(
                                        text: '-',
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.RED_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
                                      ),
                                      const TextSpan(text: ') Total  Payment '),
                                    ],
                                  ),
                                ),
                              ),
                              Text(
                                ":",
                                style: TextStyle(
                                    fontSize: Constant.CONTAINER_SIZE_14),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Column(
                                    children: [
                                      Text(
                                        "Closing Balance",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SvgPicture.asset(
                                              ImageAndSvgUtils.RUPEE_SVG,
                                              color: (double.tryParse(formatAmount(
                                                              totalSale -
                                                                  grandaTotalPayment)) ??
                                                          0) <
                                                      0
                                                  ? Constant.RED_PRIMARY
                                                  : Constant.BLACK_PRIMARY,
                                              width: Constant.CONTAINER_SIZE_12,
                                              height:
                                                  Constant.CONTAINER_SIZE_12),
                                          SizedBox(width: Constant.SIZE_04),
                                          Text(
                                            formatAmount(
                                                totalSale - grandaTotalPayment),
                                            style: AppStyles.customTextStyle(
                                              context,
                                              (double.tryParse(formatAmount(
                                                              totalSale -
                                                                  grandaTotalPayment)) ??
                                                          0) <
                                                      0
                                                  ? Constant.RED_PRIMARY
                                                  : Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_500,
                                              Constant.CONTAINER_SIZE_16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: Constant.CONTAINER_SIZE_48,
                  child: ElevatedButton(
                    style: AppStyles.alertBoxButtonStyle(),
                    onPressed: submitData,
                    child: Text(
                      widget.isEdit ? 'Update' : 'Submit',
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
        ),
        if (_isLoading)
          const Positioned.fill(
            child: Center(child: ColorLoader3()),
          ),
      ],
    );
  }

  Widget _buildKeyValueRow(String key, String value,
      {bool isHighlighted = false}) {
    final isNegative = value.contains('-');

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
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
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: RichText(
                text: TextSpan(
                  children: [
                    WidgetSpan(
                      child: SvgPicture.asset(
                        ImageAndSvgUtils.RUPEE_SVG,
                        width: Constant.CONTAINER_SIZE_12,
                        height: Constant.CONTAINER_SIZE_12,
                      ),
                    ),
                    const WidgetSpan(child: SizedBox(width: 4)),
                    TextSpan(
                      text: value,
                      style: AppStyles.customTextStyle(
                        context,
                        isNegative
                            ? Constant.RED_PRIMARY
                            : Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
