import 'package:efuelsoft/common/app_imports.dart';

class SummaryReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const SummaryReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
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
              'jsonData': savedData.toJson(),
              'url':
                  "${NetworkUrl.createSalesCalculationUrl}?petrolPumpId=2&userId=3",
            };

            final SuccessErrorMessageModel responseData =
                await ref.read(createSalesCalculationProvider(params).future);

            final message = responseData.message?.isNotEmpty == true
                ? responseData.message
                : responseData.error;

            if (message != null && message.isNotEmpty) {
              Utils.showToasts(message, context, ToastGravity.CENTER);
              NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
            }
          } catch (e) {
            Utils.printLog('Error during submission: $e');
          } finally {
            if (mounted) setState(() => _isLoading = false);
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTopIndicator(),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKeyValueRow('Opening Balance', '30,000',
                      isHighlighted: true),
                  const SizedBox(height: 10),

                  // Fuel Sales Section
                  Text(
                    "Fuel Sales",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  _buildKeyValueRow('MS (50 ltr)', '5,000'),
                  const DividerWidget(),
                  _buildKeyValueRow('XP 95 (20 ltr)', '2,500'),
                  const DividerWidget(),

                  _buildKeyValueRow('HSD (50 ltr)', '4,500'),
                  const DividerWidget(),

                  _buildKeyValueRow('XG (20 ltr)', '2,000'),
                  const SizedBox(height: 10),

                  // Non-fuel Sales Section
                  Text(
                    "Non-fuel Sales",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  _buildKeyValueRow('Lubricant (2)', '2,000'),
                  const DividerWidget(),

                  _buildKeyValueRow('Snack (30)', '500'),
                  const SizedBox(height: 10),

                  // Other transactions
                  _buildKeyValueRow('Credit Payment Received', '3,000'),
                  const DividerWidget(),

                  _buildKeyValueRow('Credit Given & Expenses', '-4,000'),
                  const DividerWidget(),

                  _buildKeyValueRow('Expenses', '-1,000'),
                ],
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
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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

  Widget _buildTopIndicator() {
    return Center(
      child: Container(
        width: Constant.CONTAINER_SIZE_40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
