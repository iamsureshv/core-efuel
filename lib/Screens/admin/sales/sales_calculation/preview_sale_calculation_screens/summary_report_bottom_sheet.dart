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
      // ignore: use_build_context_synchronously
      context: context,
      title: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATE_HEADER
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        final savedData = ref.read(salesCalculationProvider);

        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {
          setState(() => _isLoading = true);

          final params = {
            'jsonData':
                widget.isEdit ? savedData.toUpdateJson() : savedData.toJson(),
            'url': widget.isEdit
                ? "${NetworkUrl.editSalesCalculationUrl}?petrolPumpId=$petrolPumpId&salesCalculationId=${widget.saleId}&userId=$loginUserId"
                : "${NetworkUrl.createSalesCalculationUrl}?petrolPumpId=$petrolPumpId&userId=$loginUserId",
          };

          Utils.printLog(" sale cal save data :::: $savedData");
          Utils.printLog(
              " sale cal save data totalAmount:::: ${savedData.totalAmount}");

          final SuccessErrorMessageModel responseData;
          if (widget.isEdit) {
            responseData =
                await ref.read(updateSalesCalculationProvider(params).future);
          } else {
            responseData =
                await ref.read(createSalesCalculationProvider(params).future);
          }

          final hasError = responseData.error?.isNotEmpty == true;
          final hasMessage = responseData.message?.isNotEmpty == true;

          if (hasError) {
            Utils.showToasts(
                responseData.error ?? "",
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
          } else if (hasMessage) {
            ref.invalidate(getDensityListProvider);
            // Show success and navigate
            Utils.showToasts(
                responseData.message!,
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            // ignore: use_build_context_synchronously
            NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
          }
        } catch (e) {
          Utils.printLog('Error during submission: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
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

  String getFormattedDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String formatAmount(double? amount) {
    if (amount == null) return "0.00";
    return amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final openingBalance = ref.watch(openingBalanceProvider);
    final fuelSales = ref.watch(fuelSaleResponsesProvider);
    final totalGiven = ref.watch(totalCreditGivenProvider);
    final totalReceived = ref.watch(totalCreditReceivedProvider);
    final totalAdvance = ref.watch(totalAdvanceSalaryProvider);
    final nonfuelSaleDetails = ref.watch(nonFuelSaleDataProvider);

    Text("Fuel Sales: $fuelSales");
    Text("Credit Received: $totalReceived");
    Text("Advance Salary: $totalAdvance");
    Utils.printLog("opening balance bottom shreeef :: $openingBalance");
    final totalDgFuel = ref.watch(totalDgFuelAmountProvider);
    final otherexpense = ref.watch(totalExpenseAmountProvider);
    final advanceSalaryExpense = ref.watch(totalAdvanceSalaryExpenseProvider);

    final totalPayment = ref.watch(totalPaymentAmountProvider);
    final carryForward = ref.watch(totalCarryForwardAmountProvider);
    final grandaTotalPayment = totalPayment + carryForward;

    final grandtotalExpanse = totalDgFuel + otherexpense;

    final totalfuelSales = fuelSales.fold<double>(
      0.0,
      (prev, fuel) => prev + (fuel.salesAmount ?? 0.0),
    );
    double openingBalancess =
        double.tryParse(widget.openingBalance ?? "0.0") ?? 0.0;

    Utils.printLog(" totalfuelSales : $totalfuelSales");
    final totalNonFuelSales = nonfuelSaleDetails?.nonFuelSales
            ?.expand((category) => category.productType ?? [])
            .expand((productType) => productType.product ?? [])
            .fold<double>(
                0.0, (sum, product) => sum + (product.total ?? 0.0)) ??
        0.0;

    final totalSale = (totalfuelSales +
            totalNonFuelSales +
            totalReceived +
            openingBalancess) -
        (totalGiven + grandtotalExpanse + advanceSalaryExpense);

    Utils.printLog(" totalExpanse : $grandtotalExpanse");
    Utils.printLog(" totalReceived : $totalReceived");
    Utils.printLog(" carryForward : $carryForward");
    Utils.printLog(" advanceSalaryExpense : $advanceSalaryExpense");
    Utils.printLog(" otherexpense : $otherexpense");
    Utils.printLog(" totalDgFuel : $totalDgFuel");

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 0,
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
                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildKeyValueRow('Opening Balance',
                                  widget.openingBalance ?? "0.0",
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),

                              // Fuel Sales
                              Text("Fuel Sales",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16)),
                              SizedBox(height: Constant.SIZE_06),

                              ...List.generate(fuelSales.length, (index) {
                                final fuel = fuelSales[index];
                                return Column(
                                  children: [
                                    _buildKeyValueRow(
                                      "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2)} ltr)",
                                      formatAmount(fuel.salesAmount),
                                    ),
                                    if (index < fuelSales.length - 1)
                                      const Divider(thickness: 0.5),
                                  ],
                                );
                              }),
                              SizedBox(height: Constant.SIZE_10),
                              buildProductDetails(nonfuelSaleDetails),
                              SizedBox(height: Constant.SIZE_10),
                              _buildKeyValueRow('Credit Payment (Cash)',
                                  formatAmount(totalReceived),
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),
                              _buildKeyValueRow('Credit Given',
                                  '-${formatAmount(totalGiven)}',
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),
                              _buildKeyValueRow('Adavance Salary',
                                  '-${formatAmount(advanceSalaryExpense)}',
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),

                              _buildKeyValueRow('Expenses',
                                  '-${formatAmount(grandtotalExpanse)}',
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),

                              _buildKeyValueRow(
                                  'Total Sales', formatAmount(totalSale),
                                  isHighlighted: true),

                              SizedBox(height: Constant.SIZE_10),

                              _buildKeyValueRow('Total Payment ',
                                  formatAmount(grandaTotalPayment),
                                  isHighlighted: true),
                              SizedBox(height: Constant.SIZE_10),

                              Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Constant.SIZE_08),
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
                                            const TextSpan(
                                                text: 'Total sale ('),
                                            TextSpan(
                                              text: '-',
                                              style: AppStyles.customTextStyle(
                                                context,
                                                Constant.RED_PRIMARY,
                                                Constant.FONT_WEIGHT_500,
                                                Constant.CONTAINER_SIZE_16,
                                              ),
                                            ),
                                            const TextSpan(
                                                text: ') Total  Payment '),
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
                                                    color: (double.tryParse(
                                                                    formatAmount(
                                                                        totalSale -
                                                                            grandaTotalPayment)) ??
                                                                0) <
                                                            0
                                                        ? Constant.RED_PRIMARY
                                                        : Constant
                                                            .BLACK_PRIMARY,
                                                    width: Constant
                                                        .CONTAINER_SIZE_12,
                                                    height: Constant
                                                        .CONTAINER_SIZE_12),
                                                SizedBox(
                                                    width: Constant.SIZE_04),
                                                Text(
                                                  formatAmount(totalSale -
                                                      grandaTotalPayment),
                                                  style:
                                                      AppStyles.customTextStyle(
                                                    context,
                                                    (double.tryParse(formatAmount(
                                                                    totalSale -
                                                                        grandaTotalPayment)) ??
                                                                0) <
                                                            0
                                                        ? Constant.RED_PRIMARY
                                                        : Constant
                                                            .BLACK_PRIMARY,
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
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: Constant.CONTAINER_SIZE_20),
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
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: Center(
                child: ColorLoader3(),
              ),
            ),
          ),
      ],
    );
  }
  //   return Stack(
  //     children: [
  //       Padding(
  //         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
  //         child: ConstrainedBox(
  //           constraints: BoxConstraints(
  //             minHeight: 0,
  //             maxHeight: screenHeight * 0.7,
  //           ),
  //           child: SingleChildScrollView(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //              SizedBox(
  //                   width: double.infinity,
  //                   height: Constant.CONTAINER_SIZE_48,
  //                   child: ElevatedButton(
  //                     style: AppStyles.alertBoxButtonStyle(),
  //                     onPressed: submitData,
  //                     child: Text(widget.isEdit ? 'Update' : 'Submit',
  //                         style: AppStyles.customTextStyle(
  //                             context,
  //                             Constant.WHITE_PRIMARY,
  //                             Constant.FONT_WEIGHT_500,
  //                             Constant.CONTAINER_SIZE_16)),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),

  //       if (_isLoading)
  //         Positioned.fill(
  //           child: Container(
  //             color: Constant.transparent,
  //             child: Center(
  //               child: ColorLoader3(),
  //             ),
  //           ),
  //         ),
  //     ],
  //   );
  // }

  // ToDO create one Util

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
          Text(":", style: TextStyle(fontSize: Constant.CONTAINER_SIZE_14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: RichText(
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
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
