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
          setState(() => _isLoading = true);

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

          final message = responseData.message?.isNotEmpty == true
              ? responseData.message
              : responseData.error;

          if (message != null && message.isNotEmpty) {
            ref.invalidate(getDensityListProvider);
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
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

  String getFormattedDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String formatAmount(double? amount) {
    if (amount == null) return "0.00";
    return amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    // final yesterday = DateTime.now().subtract(const Duration(days: 1));
    // final formattedDate = getFormattedDate(yesterday);

    // final params = jsonEncode({
    //   'partUrl':
    //       "efuel/salesCalculation/reportsummary?petrolPumpId=$petrolPumpId&date=$formattedDate",
    // });
    // final closingData = ref.watch(getSummaryReportProvider(params));
    final openingBalance = ref.watch(openingBalanceProvider);
    final fuelSales = ref.watch(fuelSaleResponsesProvider);
    final totalGiven = ref.watch(totalCreditGivenProvider);
    final totalReceived = ref.watch(totalCreditReceivedProvider);
    final totalAdvance = ref.watch(totalAdvanceSalaryProvider);

    Text("Credit Given: $totalGiven");
    Text("Credit Received: $totalReceived");
    Text("Advance Salary: $totalAdvance");

    final totalDgFuel = ref.watch(totalDgFuelAmountProvider);
    final totalExpenses = ref.watch(totalExpenseAmountProvider);

    final totalPayment = ref.watch(totalPaymentAmountProvider);

    final totalExpanse = totalDgFuel - totalExpenses;

    final totalSale =
        (totalDgFuel + totalExpenses) - (totalPayment + openingBalance);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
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
                    // ...?data.fuelSaleResponses?.map((fuel) => _buildKeyValueRow(
                    //       "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2)} ltr)",
                    //       formatAmount(fuel.salesAmount),
                    //     )),
                    ...fuelSales.map((fuel) => _buildKeyValueRow(
                          "${fuel.fuelType} (${fuel.quantity?.toStringAsFixed(2)} ltr)",
                          formatAmount(fuel.salesAmount),
                        )),
                    const SizedBox(height: 10),

                    // // Non-fuel Sales
                    // Text("Non-fuel Sales",
                    //     style: AppStyles.customTextStyle(
                    //         context,
                    //         Constant.BLACK_PRIMARY,
                    //         Constant.FONT_WEIGHT_500,
                    //         Constant.CONTAINER_SIZE_16)),
                    // const SizedBox(height: 6),
                    // ...?data.nonFuelSaleResponses
                    //     ?.map((item) => _buildKeyValueRow(
                    //           "${item.productCategory} (${item.uomQty})",
                    //           formatAmount(item.total),
                    //         )),
                    // const SizedBox(height: 10),

                    _buildKeyValueRow(
                        'Credit Payment Received', formatAmount(totalReceived)),
                    const Divider(),

                    _buildKeyValueRow(
                        'Credit Given', '-${formatAmount(totalGiven)}'),
                    const Divider(),

                    _buildKeyValueRow(
                        'Expenses', '-${formatAmount(totalExpanse)}'),
                    const Divider(),

                    // _buildKeyValueRow('Online Total (Without Payment)',
                    //     formatAmount(data.onlinePaymentWithoutTotal)),
                    _buildKeyValueRow('Total Sales', formatAmount(totalSale),
                        isHighlighted: true),

                    const Divider(),

                    _buildKeyValueRow('Total Online Payment / Cash in Hand',
                        formatAmount(totalPayment),
                        isHighlighted: true),
                    const Divider(),

                    _buildKeyValueRow(
                        'Total sale (-) Total Online Payment / Cash in Hand',
                        formatAmount(totalSale - totalPayment),
                        isHighlighted: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: Constant.CONTAINER_SIZE_48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    foregroundColor: Constant.WHITE_PRIMARY,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Constant.SIZE_10),
                    ),
                  ),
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
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
      ],
    );
  }

  Widget _buildKeyValueRow(String key, String value,
      {bool isHighlighted = false}) {
    final isNegative = value.contains('-');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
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
          const SizedBox(width: 8),
          const Text(":", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/svgs/rupee.svg",
                      width: 18, height: 18),
                  const SizedBox(width: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isNegative
                          ? Constant.RED_PRIMARY
                          : Constant.BLACK_PRIMARY,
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
