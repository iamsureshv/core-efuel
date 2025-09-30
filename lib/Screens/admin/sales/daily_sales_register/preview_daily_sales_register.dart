import 'package:efuelsoft/common/app_imports.dart';

class PreviewDailySalesScreen extends ConsumerStatefulWidget {
  final List<SalesEntry> salesDataList;
  final bool isEdit;
  final String createdDate;

  const PreviewDailySalesScreen(
      {Key? key,
      required this.isEdit,
      required this.salesDataList,
      required this.createdDate})
      : super(key: key);

  @override
  PreviewDailySalesScreenState createState() => PreviewDailySalesScreenState();
}

class PreviewDailySalesScreenState
    extends ConsumerState<PreviewDailySalesScreen> {
  int selectedIndex = 0;
  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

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

  @override
  Widget build(BuildContext context) {
    final salesDataList = widget.salesDataList;
    final selectedImage =
        ref.watch(fuelTypeImageProvider)[salesDataList.first.fuelType];

    final createdDate = widget.createdDate;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Sales Preview",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            Column(
              children: [
                // Custom Tab Bar
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: salesDataList.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == selectedIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Constant.BLACK_PRIMARY
                                : Constant.transparent,
                            borderRadius:
                                BorderRadius.circular(Constant.SIZE_10),
                            border: Border.all(
                              color: Constant.GREYISH_BLUE,
                              width: 0.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              salesDataList[index].fuelType,
                              style: AppStyles.customTextStyle(
                                  context,
                                  isSelected
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  FontWeight.w400,
                                  Constant.CONTAINER_SIZE_14),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: Constant.SIZE_08),

                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView(
                      children: [
                        Container(
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.all(
                            8.0,
                          ),
                          child: Column(
                            children: [
                              _buildSectionTitle("Invoice PDF"),
                              SizedBox(height: Constant.SIZE_08),
                              if (selectedImage != null)
                                GestureDetector(
                                  onTap: () {
                                    NavUtil.navigateToPushScreen(
                                        context,
                                        ImagePreviewPage(
                                            imageUrls: [selectedImage]));
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: Constant.CONTAINER_SIZE_12),
                                    decoration: BoxDecoration(
                                      color: Constant.WHITE_SECONDARY,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(ImageAndSvgUtils
                                            .IMAGE_PLACEHOLDER_SVG),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            selectedImage.path.split('/').last,
                                            style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              Constant.FONT_WEIGHT_400,
                                              Constant.CONTAINER_SIZE_14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                          ),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Dip Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w600,
                                      Constant.CONTAINER_SIZE_20),
                                ),
                              ),
                              ...salesDataList[selectedIndex]
                                  .dipDetails
                                  .map((dip) {
                                return Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildRow("Tank Number", dip.tankNumber),
                                    const DividerWidget(),
                                    _buildRow("Dip", dip.dip),
                                    const DividerWidget(),
                                    _buildRow("Water Dip", dip.waterDip),
                                    const DividerWidget(),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                          ),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Stock Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w600,
                                      Constant.CONTAINER_SIZE_20),
                                ),
                              ),
                              ...salesDataList[selectedIndex].stockDetails.map(
                                    (stock) => Column(
                                      children: [
                                        _buildRow("Current Stock",
                                            stock.currentStock),
                                        const DividerWidget(),
                                        _buildRow("Receipt", stock.receipt),
                                        const DividerWidget(),
                                        _buildRow("Cumulative Sale",
                                            stock.currentStock),
                                        const DividerWidget(),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                          ),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Sales Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w600,
                                      Constant.CONTAINER_SIZE_20),
                                ),
                              ),
                              ...salesDataList[selectedIndex].sales.map(
                                    (stock) => Column(
                                      children: [
                                        _buildRow("Testing Quantity",
                                            stock.testingQuantity),
                                        const DividerWidget(),
                                        _buildRow("Yesterday Sales",
                                            stock.yesterdaySales),
                                        const DividerWidget(),
                                        _buildRow(
                                            "Today Sale", stock.todaysSales),
                                        const DividerWidget(),
                                        _buildRow("Cumulative Sales",
                                            stock.cumulativeSales),
                                        const DividerWidget(),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              ),
          ],
        ),
      ),
      // bottomNavigationBar: _buildBottomBar(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_08),
          child: ElevatedButton(
            onPressed: () async {
              await Utils.showCustomDialogueBox(
                context: context,
                title: widget.isEdit ? "Confirm Update" : 'Confirm Submission?',
                message: widget.isEdit
                    ? StringsUtil.UPDATE_SUBMISSION_MSG
                    : 'Do you want to submit this data? Make sure all fields are filled accurately before proceeding',
                onConfirm: () async {
                  final networkConnected = await ref
                      .read(networkProvider.notifier)
                      .isNetworkAvailable();

                  if (!networkConnected) {
                    Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                    return;
                  } else {
                    Utils.printLog("Submitting fuel Purchase $salesDataList");
                    if (mounted) {
                      setState(() {
                        _isLoading = true;
                      });
                    }
                    final List<Map<String, dynamic>> salesDataJsonList =
                        salesDataList.map((e) => e.toJson()).toList();

                    Utils.printLog("Final Data $salesDataJsonList");
                    try {
                      final params = {
                        'petrolPumpID': petrolPumpId,
                        'userId': loginUserId,
                        'fuelDataKey': "dailySalesData",
                        'jsonInvoiceData': salesDataJsonList,
                        'url': widget.isEdit
                            ? "${NetworkUrl.updateDsrUrl}?date=$createdDate&petrolPumpId=$petrolPumpId"
                            : "${NetworkUrl.addDsrUrl}?userId=$loginUserId&petrolPumpId=$petrolPumpId",
                      };
                      Utils.printLog("Json Params $params");

                      // Download Started
//                       final hasPermission =
//                           await Utils.requestStoragePermission();

//                       if (!hasPermission) {
//                         Utils.printLog("Storage permission denied");
//                         return;
//                       }

//                       final Directory downloadsDir =
//                           Directory('/storage/emulated/0/Download');

//                       if (!downloadsDir.existsSync()) {
//                         downloadsDir.createSync(recursive: true);
//                       }

//                       String filePath = '${downloadsDir.path}/sales.txt';

// // Avoid overwriting, add (1), (2)...
//                       int count = 1;
//                       while (File(filePath).existsSync()) {
//                         filePath = '${downloadsDir.path}/sales($count).txt';
//                         count++;
//                       }

//                       final file = File(filePath);

// // ✅ Write params as JSON
//                       final jsonString = jsonEncode(params);
//                       await file.writeAsString(jsonString);

//                       Utils.printLog("Android file saved at: $filePath");
//                       Utils.showToasts(
//                         "File downloaded successfully",
//                         // ignore: use_build_context_synchronously
//                         context,
//                         ToastGravity.CENTER,
//                       );

//                       await OpenFile.open(filePath);
// Download Ended
                      final SuccessErrorMessageModel responseData;
                      if (widget.isEdit) {
                        responseData =
                            await ref.read(updateDsrProvider(params).future);
                      } else {
                        responseData =
                            await ref.read(addDsrProvider(params).future);
                      }

                      if (responseData != null) {
                        String? message =
                            responseData.message?.isNotEmpty == true
                                ? responseData.message
                                : responseData.error;

                        Utils.printLog("Final Message: $message");

                        if (message != null && message.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Utils.showToasts(
                                message, context, ToastGravity.CENTER);
                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                            NavUtil.navigateToPushScreen(
                                context,
                                const SalesListTabScreen(
                                    selectedStock: StockTab.stockVariation));
                            ref.invalidate(getDailySalesRegisterProvider);
                          });
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });
                      }
                    }
                  }
                },
              );
            },
            style: AppStyles.alertBoxButtonStyle(),
            child: Text(
              widget.isEdit ? 'Update' : 'Submit',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.topLeft,
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(value.toString(),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ),
        ],
      ),
    );
  }
}
