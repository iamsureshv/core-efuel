import 'package:efuelsoft/common/app_imports.dart';

class ViewCompletedCreditFuel extends ConsumerStatefulWidget {
  final String name;
  final String date;
  final String company;
  final int id;
  final String status;
  final List<int> creditIds;

  const ViewCompletedCreditFuel({
    required this.id,
    required this.name,
    required this.date,
    required this.company,
    required this.status,
    required this.creditIds,
    super.key,
  });

  @override
  ViewCompletedCreditFuelState createState() => ViewCompletedCreditFuelState();
}

class ViewCompletedCreditFuelState
    extends ConsumerState<ViewCompletedCreditFuel> {
  late final String _params;
  String? selectedVehicle;
  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd/MM/yyyy HH:mm").parse(date);
      return DateFormat("dd/MM/yyyy").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  String _formatApiDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  @override
  void initState() {
    super.initState();

    _params = jsonEncode({
      'id': widget.id.toString(),
      'creditIds': widget.creditIds,
      'createdDate': _formatApiDate(widget.date),
      'partUrl': "efuel/credit/fuelcreditapproveddetails?",
      'creditReqType': "FUEL"
    });
  }

  @override
  Widget build(BuildContext context) {
    // var params = jsonEncode({
    //   'id': widget.id.toString(),
    //   'creditIds': widget.creditIds,
    //   'createdDate': _formatApiDate(widget.date),
    //   'partUrl': "efuel/credit/fuelcreditapproveddetails?",
    //   'creditReqType': "FUEL"
    // });
    final creditDetials =
        ref.watch(getApprovedFuelCreditDetailsProvider(_params));
    Utils.printLog("creditDetials ::::  $creditDetials");
    Utils.printLog("creditDetials state: ${creditDetials.runtimeType}");
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Credit Approved Request",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              NavUtil.onBackPressed(context);
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              creditDetials.when(
                data: (data) {
                  // if (data == null) {
                  //   return Center(
                  //     child: Text(
                  //       "No Data Available",
                  //       style: AppStyles.customTextStyle(
                  //         context,
                  //         Constant.BLACK_PRIMARY,
                  //         FontWeight.w500,
                  //         Constant.CONTAINER_SIZE_16,
                  //       ),
                  //     ),
                  //   );
                  // }

                  if (data == null || data.isEmpty) {
                    // ✅ SAFELY CHECK EMPTY LIST
                    return Center(
                      child: Text(
                        "No Data Available",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            data.first.customerName ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_24,
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            data.first.createdBy ?? "",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            // _formatDate(data.first.createdDate ?? "")
                            //     .split(' ')
                            //     .first,
                            Utils.toSlashDateFormat(
                                data.first.createdDate ?? ""),
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      // const SizedBox(height: 10),
                      Container(
                        height: 50,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        padding: const EdgeInsets.all(8.0),
                        width: double.infinity,
                        decoration: AppStyles.listCardHeaderContainerDecoration(
                            context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Amount",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                            const Text(":"),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    SvgPicture.asset(
                                        ImageAndSvgUtils.RUPEE_SVG),
                                    SizedBox(
                                      width: 04,
                                    ),
                                    Text(
                                      data.first.vehicleDetails!
                                          .map((e) => e.price)
                                          .reduce((a, b) => a! + b!)
                                          .toString(),
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_24,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: data.first.vehicleDetails?.length ?? 0,
                          itemBuilder: (context, index) {
                            if (data.first.vehicleDetails == null ||
                                index >= data.first.vehicleDetails!.length) {
                              return const SizedBox();
                            }
                            final item = data.first.vehicleDetails![index];
                            return Container(
                              decoration:
                                  AppStyles.cardContainerDecoration(context),
                              margin: const EdgeInsets.all(5),
                              child: Theme(
                                data: Theme.of(context)
                                    .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  key: Key(
                                      item.vehicleNumber ?? index.toString()),
                                  initiallyExpanded: (index <
                                          data.first.vehicleDetails!.length) &&
                                      (selectedVehicle ==
                                          data.first.vehicleDetails![index]
                                              .toString()),
                                  onExpansionChanged: (isExpanded) {
                                    setState(() {
                                      selectedVehicle = isExpanded
                                          ? data.first.vehicleDetails![index]
                                              .toString()
                                          : null;
                                    });
                                  },
                                  title: Text(
                                    "${index + 1}. ${item.vehicleNumber?.trim().isNotEmpty == true ? item.vehicleNumber : item.recipientName}",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18),
                                  ),
                                  children: [
                                    buildRowsKeyValue(
                                        "Fuel Type", item.fuelType),
                                    const DividerWidget(),
                                    buildRowsKeyValue(
                                        "Fill Type", item.fillType),
                                    const DividerWidget(),
                                    buildRowsKeyValue("Litres",
                                        item.requestedLitres.toString()),
                                    const DividerWidget(),
                                    buildRowsKeyValue(
                                        "Amount", item.price.toString(),
                                        isIcon: true),
                                    if (widget.status == "Completed")
                                      const DividerWidget(),
                                    if (widget.status == "Completed")
                                      buildRowsKeyValue("Given Litres",
                                          item.approvedLitres.toString()),
                                    SizedBox(height: Constant.SIZE_08),
                                    GestureDetector(
                                      onTap: () {
                                        List<String> imageList = [
                                          item.driverPhoto ?? "",
                                          item.receiptPhoto ?? "",
                                        ];

                                        NavUtil.navigateToPushScreen(
                                          context,
                                          ImagePreviewPage(
                                              imageUrls: imageList),
                                        );
                                      },
                                      child: Text(
                                        "View Photo",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.GREEN_PRIMARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ]),
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (err, stack) => Center(
                    child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildRowsKeyValue(String label, dynamic value, {bool isIcon = false}) {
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  (isIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : SizedBox(),
                  SizedBox(
                    width: 04,
                  ),
                  Text(value.toString(),
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
