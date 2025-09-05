import 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
import 'package:efuelsoft/model/create_dsr_api_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selectImageProvider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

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
  _PreviewDailySalesScreenState createState() =>
      _PreviewDailySalesScreenState();
}

class _PreviewDailySalesScreenState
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

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    // final selectedImage = ref.watch(selectedImageProvider);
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

                Container(
                  decoration: AppStyles.cardContainerDecoration(context),
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      _buildSectionTitle("Invoice PDF"),
                      // if (selectedImage != null)
                      //   Container(
                      //     padding: const EdgeInsets.symmetric(
                      //         horizontal: 12, vertical: 10),
                      //     decoration: BoxDecoration(
                      //       color: Constant.WHITE_SECONDARY,
                      //       borderRadius: BorderRadius.circular(12),
                      //     ),
                      //     child: Row(
                      //       children: [
                      //         const Icon(Icons.image, color: Colors.black54),
                      //         const SizedBox(width: 10),
                      //         // Show only the file name
                      //         Expanded(
                      //           child: Text(
                      //             selectedImage.path.split('/').last,
                      //             style: AppStyles.customTextStyle(
                      //               context,
                      //               Constant.BLACK_PRIMARY,
                      //               Constant.FONT_WEIGHT_400,
                      //               Constant.CONTAINER_SIZE_14,
                      //             ),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),

                      if (selectedImage != null)
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Image.file(selectedImage),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.only(
                                left: Constant.CONTAINER_SIZE_12),
                            decoration: BoxDecoration(
                              color: Constant.WHITE_SECONDARY,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                    ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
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
                                Utils.buildPopupMenu(
                                  context: context,
                                  onRemove: () {
                                    ref.invalidate(selectedImageProvider);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView(
                      children: [
                        Container(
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
                        SizedBox(height: 10),
                        Container(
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
                        SizedBox(height: 10),
                        Container(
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
                            : NetworkUrl.addDsrUrl,
                      };
                      Utils.printLog("Json Params $params");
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
                                context, const SalesListTabScreen());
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.SIZE_10,
              ),
            ),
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
      child: Text(title,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20)
          // style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                    FontWeight.w400,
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
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ),
        ],
      ),
    );
  }
}
