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
  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isLoading = false;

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
                  height: Constant.CONTAINER_SIZE_50,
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
                          margin: EdgeInsets.symmetric(
                              horizontal: Constant.SIZE_08,
                              vertical: Constant.SIZE_08),
                          padding: EdgeInsets.symmetric(
                              horizontal: Constant.CONTAINER_SIZE_16,
                              vertical: Constant.SIZE_08),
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
                                  Constant.FONT_WEIGHT_400,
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
                    padding: EdgeInsets.all(Constant.SIZE_08),
                    child: ListView(
                      children: [
                        Container(
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          padding: EdgeInsets.all(Constant.SIZE_10),
                          margin: EdgeInsets.all(Constant.SIZE_08),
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
                                        vertical: Constant.SIZE_10,
                                        horizontal: Constant.CONTAINER_SIZE_12),
                                    decoration: BoxDecoration(
                                      color: Constant.WHITE_SECONDARY,
                                      borderRadius: BorderRadius.circular(
                                          Constant.CONTAINER_SIZE_12),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(ImageAndSvgUtils
                                            .IMAGE_PLACEHOLDER_SVG),
                                        SizedBox(width: Constant.SIZE_10),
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
                        SizedBox(height: Constant.SIZE_05),
                        Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: Constant.SIZE_08,
                          ),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(Constant.SIZE_08),
                                child: Text(
                                  'Dip Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_600,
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
                        SizedBox(height: Constant.SIZE_10),
                        Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: Constant.SIZE_08),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(Constant.SIZE_08),
                                child: Text(
                                  'Stock Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_600,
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
                        SizedBox(height: Constant.SIZE_10),
                        Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: Constant.SIZE_08),
                          decoration:
                              AppStyles.cardContainerDecoration(context),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(Constant.SIZE_08),
                                child: Text(
                                  'Sales Details:',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_600,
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
            if (_isLoading) const Center(child: ColorLoader3()),
          ],
        ),
      ),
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
                    if (mounted) {
                      setState(() {
                        _isLoading = true;
                      });
                    }
                    final List<Map<String, dynamic>> salesDataJsonList =
                        salesDataList.map((e) => e.toJson()).toList();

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
              widget.isEdit ? StringsUtil.UPDATE_TEXT : StringsUtil.SUBMIT_TEXT,
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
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
      padding: EdgeInsets.symmetric(
          vertical: Constant.SIZE_04, horizontal: Constant.CONTAINER_SIZE_16),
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
