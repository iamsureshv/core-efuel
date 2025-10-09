import 'package:efuelsoft/common/app_imports.dart';

class ViewApprovedCreditFuel extends ConsumerStatefulWidget {
  final String name;
  final String approvedDate;
  final String company;
  final int id;
  final String status;
  final List<int> creditIds;

  const ViewApprovedCreditFuel({
    required this.id,
    required this.name,
    required this.approvedDate,
    required this.company,
    required this.status,
    required this.creditIds,
    super.key,
  });

  @override
  ViewApprovedCreditFuelState createState() => ViewApprovedCreditFuelState();
}

class ViewApprovedCreditFuelState
    extends ConsumerState<ViewApprovedCreditFuel> {
  String? selectedVehicle;

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'creditIds': widget.creditIds,
      'createdDate': widget.approvedDate,
      'partUrl': widget.status == "Approved"
          ? "efuel/credit/getcreditdetailsafterapprove?"
          : "efuel/credit/fuelcreditapproveddetails?",
      'creditReqType': "FUEL"
    });
    final creditDetials = ref.watch(getFuelCreditDetailsProvider(params));
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          StringsUtil.APPROVED_CREDIT_DETAILS_LABEL,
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
                if (data == null || data.isEmpty) {
                  return Center(
                    child: Text(
                      StringsUtil.NO_DATA_AVAILABLE,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: EdgeInsets.all(Constant.SIZE_08),
                  child: Column(children: [
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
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
                      padding: EdgeInsets.symmetric(
                          horizontal: Constant.SIZE_08,
                          vertical: Constant.SIZE_04),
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
                      padding:
                          EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Utils.toSlashDateFormat(data.first.createdDate ?? ""),
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: Constant.SIZE_05),
                    Container(
                      height: Constant.CONTAINER_SIZE_50,
                      margin:
                          EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
                      padding: EdgeInsets.all(Constant.SIZE_08),
                      width: double.infinity,
                      decoration:
                          AppStyles.listCardHeaderContainerDecoration(context),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              StringsUtil.AMOUNT_LABEL,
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
                                  SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG),
                                  SizedBox(
                                    width: Constant.SIZE_04,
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
                    SizedBox(height: Constant.SIZE_05),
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
                            margin: EdgeInsets.all(Constant.SIZE_05),
                            child: Theme(
                              data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                key:
                                    Key(item.vehicleNumber ?? index.toString()),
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
                                  buildRowsKeyValue(StringsUtil.FUEL_TYPE_LABEL,
                                      item.fuelType),
                                  const DividerWidget(),
                                  buildRowsKeyValue(StringsUtil.FILL_TYPE_LABEL,
                                      item.fillType),
                                  const DividerWidget(),
                                  buildRowsKeyValue(StringsUtil.LITRES_LABEL,
                                      item.requestedLitres.toString()),
                                  const DividerWidget(),
                                  buildRowsKeyValue(StringsUtil.AMOUNT_LABEL,
                                      item.price.toString(),
                                      isIcon: true),
                                  if (widget.status == "Completed Fuel")
                                    const DividerWidget(),
                                  if (widget.status == "Completed Fuel")
                                    buildRowsKeyValue(
                                        StringsUtil.GIVEN_LITRES_LABEL,
                                        item.approvedLitres.toString()),
                                  SizedBox(height: Constant.CONTAINER_SIZE_16),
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
              loading: () => const Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                  child: Padding(
                padding: EdgeInsets.all(Constant.SIZE_08),
                child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildRowsKeyValue(String label, dynamic value, {bool isIcon = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: 4, horizontal: Constant.CONTAINER_SIZE_16),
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  (isIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (isIcon) ? SizedBox(width: Constant.SIZE_04) : Container(),
                  Text(value.toString(),
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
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
