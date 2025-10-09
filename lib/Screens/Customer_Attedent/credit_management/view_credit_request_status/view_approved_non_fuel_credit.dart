import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/custom_expansion_tile.dart';

class ViewApprovedNonFuelCreditApproval extends ConsumerStatefulWidget {
  final int id;
  final String name;
  final String createddate;
  final String approveddate;
  final String company;
  final List<int> creditIds;
  final String status;
  final String customerAttendantName;

  const ViewApprovedNonFuelCreditApproval({
    required this.id,
    required this.name,
    required this.createddate,
    required this.approveddate,
    required this.company,
    required this.creditIds,
    required this.status,
    required this.customerAttendantName,
    super.key,
  });
  @override
  CreditPendingApprovalState createState() => CreditPendingApprovalState();
}

class CreditPendingApprovalState
    extends ConsumerState<ViewApprovedNonFuelCreditApproval> {
  @override
  void initState() {
    super.initState();
    Utils.printLog("${widget.name}  ${widget.approveddate}");
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'creditIds': widget.creditIds,
      'name': widget.status,
      'partUrl': "efuel/credit/getcreditdetailsafterapprove?",
      'createdDate': widget.approveddate,
      'creditReqType': "NON_FUEL"
    });
    final productDetials = ref.watch(getNonFuelCreditDetailsProvider(params));
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.status == StringsUtil.COMPLETED_LABEL
              ? StringsUtil.COMPLETED_CREDIT_DETAILS_LABEL
              : StringsUtil.APPROVED_CREDIT_DETAILS_LABEL,
          backgroundColor: Constant.WHITE_SECONDARY,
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
              Center(
                child: productDetials.when(
                  data: (data) {
                    final String totalAmount = data.first.productDetails!
                        .map((e) => e.price)
                        .reduce((a, b) => a! + b!)
                        .toString();
                    return Padding(
                      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_24),
                          ),
                          Text(
                            "${data.first.createdBy ?? ""} |  ${widget.customerAttendantName}",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          Text(
                            Utils.toSlashDateFormat(widget.approveddate ?? ""),
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          SizedBox(height: Constant.CONTAINER_SIZE_16),
                          _buildTotalAmountCard(totalAmount),
                          SizedBox(height: Constant.CONTAINER_SIZE_16),
                          _buildVehicleDetailsCard(data),
                          SizedBox(height: Constant.CONTAINER_SIZE_16),
                          Expanded(child: _buildLubricantsList(data)),
                        ],
                      ),
                    );
                  },
                  loading: () => const Center(child: ColorLoader3()),
                  error: (err, stack) => Center(
                      child: Text(
                    "$err",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard(String amount) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: Constant.GREEN_SECONDARY,
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(StringsUtil.TOTAL_AMOUNT,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16))),
          Text(":",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                "₹ $amount",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsCard(data) {
    final List<ViewNonFuelCreditPendingApprovalModel> driver = data;
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsUtil.VEHICLE_DETAILS_LABEL,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          SizedBox(height: Constant.SIZE_08),
          _buildDetailRow(
              StringsUtil.DRIVER_NAME_LABEL, driver.first.driverName ?? ""),
          const DividerWidget(),
          _buildDetailRow(StringsUtil.VEHICLE_NUMBER_LABEL,
              driver.first.vehicleNumber ?? ""),
          SizedBox(height: Constant.SIZE_08),
          if (widget.status == StringsUtil.COMPLETED_LABEL)
            Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  List<String> imageList = [
                    driver.first.driverPhoto ?? "",
                    driver.first.receiptPhoto ?? "",
                  ];
                  NavUtil.navigateToPushScreen(
                      context, ImagePreviewPage(imageUrls: imageList));
                },
                child: Text(
                  StringsUtil.VIEW_PHOTO_LABEL,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
            ),
          SizedBox(height: Constant.SIZE_08),
        ],
      ),
    );
  }

  Widget _buildLubricantsList(productList) {
    List<ViewNonFuelCreditPendingApprovalModel> productLists = productList;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      child: ListView.builder(
        itemCount: productLists.first.productDetails?.length ?? 0,
        itemBuilder: (context, index) {
          if (productLists.first.productDetails == null ||
              index >= productLists.first.productDetails!.length) {
            return const SizedBox();
          }
          final item = productLists.first.productDetails![index];

          return Padding(
            padding: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
            child: Container(
              decoration: AppStyles.cardContainerDecoration(context),
              child: CustomExpansionTile(item: item),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14))),
          Text(":",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
