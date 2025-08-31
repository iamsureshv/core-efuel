import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_payment_sale_calculation.dart';
import 'package:efuelsoft/common/app_imports.dart';

class SummaryReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? saleId;

  const SummaryReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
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
      title: "Confirm Submission?",
      message:
          "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
      onConfirm: () async {
        final savedData = ref.read(salesCalculationProvider);

        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {


             // final hasPermission = await Utils.requestStoragePermission();

          // if (!hasPermission) {
          //   Utils.printLog("Storage permission denied");
          //   return;
          // }

          // final Directory downloadsDir =
          //     Directory('/storage/emulated/0/Download');

          // if (!downloadsDir.existsSync()) {
          //   downloadsDir.createSync(recursive: true);
          // }

          // final filePath =
          //     '${downloadsDir.path}/sales_data_${DateTime.now().millisecondsSinceEpoch}.txt';
          // final file = File(filePath);
          // final jsonString =
          //     const JsonEncoder.withIndent('  ').convert(savedData.toJson());
          // await file.writeAsString(jsonString);

          // Utils.printLog("Android file saved at: $filePath");
          // Utils.showToasts(
          //   "File downloaded successfully",
          //   // ignore: use_build_context_synchronously
          //   context,
          //   ToastGravity.CENTER,
          // );

          // Utils.printLog('Saved file to: $filePath');
          setState(() => _isLoading = true);

          final params = {
            'jsonData':
                widget.isEdit ? savedData.toUpdateJson() : savedData.toJson(),
            'url': widget.isEdit
                ? "${NetworkUrl.editSalesCalculationUrl}?petrolPumpId=$petrolPumpId&salesCalculationId=${widget.saleId}"
                : "${NetworkUrl.createSalesCalculationUrl}?petrolPumpId=$petrolPumpId&userId=$loginUserId",
          };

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
            // Show error and stay on same screen
            // ignore: use_build_context_synchronously
            Utils.showToasts(responseData.error!, context, ToastGravity.CENTER);
          } else if (hasMessage) {
            ref.invalidate(getDensityListProvider);
            // Show success and navigate
            Utils.showToasts(
                responseData.message!,
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            // ref.invalidate(getDensityListProvider);
            // ignore: use_build_context_synchronously
            NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
          }

          // final message = responseData.message?.isNotEmpty == true
          //     ? responseData.message
          //     : responseData.error;

          // Utils.showToasts(message!, context, ToastGravity.CENTER);

          // if (message != null && message.isNotEmpty) {
          //   ref.invalidate(getDensityListProvider);
          //   // ignore: use_build_context_synchronously
          //   NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
          // }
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

    // ✅ If no products found, return empty widget (skip label and section)
    if (productWidgets.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(
          "Non-Fuel Sales",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 6),
        ...List.generate(productWidgets.length, (index) {
          return Column(
            children: [
              productWidgets[index],
              if (index < productWidgets.length - 1)
                const Divider(thickness: 0.5),
            ],
          );
        }),
        const SizedBox(height: 10),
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

    Text("Credit Given: $totalGiven");
    Text("Credit Received: $totalReceived");
    Text("Advance Salary: $totalAdvance");

    final totalDgFuel = ref.watch(totalDgFuelAmountProvider);
    final otherexpense = ref.watch(totalExpenseAmountProvider);
    final advanceSalaryExpense = ref.watch(totalAdvanceSalaryExpenseProvider);

    final totalPayment = ref.watch(totalPaymentAmountProvider);
    final carryForward = ref.watch(totalCarryForwardAmountProvider);
    final grandaTotalPayment = totalPayment + carryForward;

    final GrandtotalExpanse = totalDgFuel + otherexpense + advanceSalaryExpense;

    final totalfuelSales = fuelSales.fold<double>(
      0.0,
      (prev, fuel) => prev + (fuel.salesAmount ?? 0.0),
    );
    final totalNonFuelSales = nonfuelSaleDetails?.nonFuelSales
            ?.expand((category) => category.productType ?? [])
            .expand((productType) => productType.product ?? [])
            .fold<double>(
                0.0, (sum, product) => sum + (product.total ?? 0.0)) ??
        0.0;
    final totalSale =
        (totalfuelSales + totalNonFuelSales + totalReceived + openingBalance) -
            (totalGiven + GrandtotalExpanse);

    Utils.printLog(" totalExpanse : $GrandtotalExpanse");
    Utils.printLog(" totalReceived : $totalReceived");
    Utils.printLog(" carryForward : $carryForward");
    Utils.printLog(" advanceSalaryExpense : $advanceSalaryExpense");
    Utils.printLog(" otherexpense : $otherexpense");
    Utils.printLog(" totalDgFuel : $totalDgFuel");

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 0,
              maxHeight: screenHeight * 0.7,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const DragIndicatorWidget(),
                  const SizedBox(height: 12),
                  Text(
                    widget.header,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    // padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildKeyValueRow(
                            'Opening Balance', formatAmount(openingBalance),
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

                        ...List.generate(fuelSales.length, (index) {
                          final fuel = fuelSales[index];
                          return Column(
                            children: [
                              _buildKeyValueRow(
                                "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2)} ltr)",
                                formatAmount(fuel.salesAmount),
                              ),
                              if (index < fuelSales.length - 1)
                                const Divider(
                                  thickness: 0.5,
                                ),
                            ],
                          );
                        }),

                        const SizedBox(height: 10),
                        buildProductDetails(nonfuelSaleDetails),

                        const SizedBox(height: 10),

                        _buildKeyValueRow('Credit Payment Received',
                            formatAmount(totalReceived),
                            isHighlighted: true),
                        const SizedBox(height: 10),
                        _buildKeyValueRow(
                            'Credit Given', '-${formatAmount(totalGiven)}',
                            isHighlighted: true),
                        const SizedBox(height: 10),

                        _buildKeyValueRow(
                            'Expenses', '-${formatAmount(GrandtotalExpanse)}',
                            isHighlighted: true),
                        const SizedBox(height: 10),

                        // _buildKeyValueRow('Online Total (Without Payment)',
                        //     formatAmount(data.onlinePaymentWithoutTotal)),
                        _buildKeyValueRow(
                            'Total Sales', formatAmount(totalSale),
                            isHighlighted: true),

                        // const Divider(),
                        const SizedBox(height: 10),

                        _buildKeyValueRow('Total Online Payment / Cash in Hand',
                            formatAmount(grandaTotalPayment),
                            isHighlighted: true),
                        // const Divider(),
                        const SizedBox(height: 10),

                        // _buildKeyValueRow(
                        //     'Total sale (-) Total Online Payment / Cash in Hand',
                        //     formatAmount(totalSale - grandaTotalPayment),
                        //     isHighlighted: true),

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
                                      const TextSpan(
                                          text:
                                              ') Total Online Payment / Cash in Hand'),
                                    ],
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
                                      SvgPicture.asset(
                                          ImageAndSvgUtils.RUPEE_SVG,
                                          width: 12,
                                          height: 12),
                                      const SizedBox(width: 4),
                                      Text(
                                        formatAmount(
                                            totalSale - grandaTotalPayment),
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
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
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: Constant.CONTAINER_SIZE_48,
                    child: ElevatedButton(
                      style: AppStyles.alertBoxButtonStyle(),
                      onPressed: submitData,
                      child: Text('Submit',
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ),
                  ),
                ],
              ),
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
          const Text(":", style: TextStyle(fontSize: 14)),
          Expanded(
            // flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                      width: 12, height: 12),
                  const SizedBox(width: 4),
                  Text(
                    value,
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
        ],
      ),
    );
  }
}
