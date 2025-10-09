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
  String? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    _params = _buildParams();
  }

  /// Builds encoded params for API call.
  String _buildParams() {
    return jsonEncode({
      'id': widget.id.toString(),
      'creditIds': widget.creditIds,
      'createdDate': widget.date,
      'partUrl': "efuel/credit/fuelcreditapproveddetails?",
      'creditReqType': "FUEL",
    });
  }

  /// Calculates total price from all vehicle details.
  String _calculateTotalAmount(List<VehicleDetails>? vehicles) {
    if (vehicles == null || vehicles.isEmpty) return "0";
    final total = vehicles
        .map((e) => e.price ?? 0.0)
        .fold<double>(0.0, (sum, price) => sum + price);
    return total.toStringAsFixed(2);
  }

  /// Common row builder for key–value display.
  Widget _buildRow(
    BuildContext context, {
    required String label,
    required String value,
    bool isIcon = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Constant.SIZE_04,
        horizontal: Constant.CONTAINER_SIZE_16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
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
                  if (isIcon)
                    SvgPicture.asset(
                      ImageAndSvgUtils.RUPEE_SVG,
                      width: Constant.CONTAINER_SIZE_12,
                      height: Constant.CONTAINER_SIZE_12,
                    ),
                  if (isIcon) const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      value.isNotEmpty ? value : "-",
                      textAlign: TextAlign.right,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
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

  /// Builds the ExpansionTile for each vehicle item.
  Widget _buildVehicleTile(
      BuildContext context, VehicleDetails item, int index) {
    final title = item.vehicleNumber?.trim().isNotEmpty == true
        ? item.vehicleNumber
        : item.recipientName;

    return Container(
      decoration: _selectedVehicle == item.vehicleNumber
          ? AppStyles.cardContainerDecoration(context)
          : AppStyles.listCardContainerDecoration(context),
      margin: EdgeInsets.all(Constant.SIZE_05),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key(item.vehicleNumber ?? index.toString()),
          initiallyExpanded: _selectedVehicle == item.vehicleNumber,
          onExpansionChanged: (expanded) {
            setState(() {
              _selectedVehicle =
                  expanded ? item.vehicleNumber ?? "$index" : null;
            });
          },
          title: Text(
            "${index + 1}. $title",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          children: [
            _buildRow(context,
                label: StringsUtil.FUEL_TYPE_LABEL,
                value: item.fuelType ?? "-"),
            const DividerWidget(),
            _buildRow(context,
                label: StringsUtil.FILL_TYPE_LABEL,
                value: item.fillType ?? "-"),
            const DividerWidget(),
            _buildRow(context,
                label: StringsUtil.LITRES_LABEL,
                value: item.requestedLitres?.toString() ?? "-"),
            const DividerWidget(),
            _buildRow(context,
                label: StringsUtil.AMOUNT_LABEL,
                value: item.price?.toString() ?? "0",
                isIcon: true),
            if (widget.status == StringsUtil.COMPLETED_LABEL)
              const DividerWidget(),
            if (widget.status == StringsUtil.COMPLETED_LABEL)
              _buildRow(context,
                  label: StringsUtil.GIVEN_LITRES_LABEL,
                  value: item.approvedLitres?.toString() ?? "-"),
            SizedBox(height: Constant.SIZE_08),
            GestureDetector(
              onTap: () {
                final imageList = [
                  if (item.driverPhoto?.isNotEmpty == true) item.driverPhoto!,
                  if (item.receiptPhoto?.isNotEmpty == true) item.receiptPhoto!,
                ];

                if (imageList.isEmpty) {
                  Utils.showToasts(StringsUtil.NO_PHOTO_AVAILABLE_LABEL,
                      context, ToastGravity.CENTER);
                  return;
                }

                NavUtil.navigateToPushScreen(
                    context, ImagePreviewPage(imageUrls: imageList));
              },
              child: Text(
                StringsUtil.VIEW_PHOTO_LABEL,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            SizedBox(height: Constant.SIZE_08),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final creditDetails =
        ref.watch(getApprovedFuelCreditDetailsProvider(_params));
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          StringsUtil.COMPLETED_CREDIT_DETAILS_LABEL,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: creditDetails.when(
          data: (data) {
            if (data == null || data.isEmpty) {
              return _buildEmptyState(context);
            }

            final model = data.first;
            final vehicles = model.vehicleDetails ?? [];

            return Padding(
              padding: EdgeInsets.all(Constant.SIZE_08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(context, model),
                  SizedBox(height: Constant.SIZE_10),
                  _buildTotalAmountSection(context, vehicles),
                  SizedBox(height: Constant.SIZE_06),
                  Expanded(
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) =>
                          _buildVehicleTile(context, vehicles[index], index),
                    ),
                  ),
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
            ),
          ),
        ),
      ),
    );
  }

  /// Header section for customer name, createdBy, and date.
  Widget _buildHeaderInfo(
      BuildContext context, ViewFuelCreditApprovedModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextLine(context, model.customerName ?? "",
            fontSize: Constant.CONTAINER_SIZE_24,
            fontWeight: Constant.FONT_WEIGHT_600),
        _buildTextLine(context, model.createdBy ?? "",
            fontSize: Constant.CONTAINER_SIZE_16,
            fontWeight: Constant.FONT_WEIGHT_500,
            color: Constant.BLACK_SECONDARY),
        _buildTextLine(
            context, Utils.toSlashDateFormat(model.createdDate ?? ""),
            fontSize: Constant.CONTAINER_SIZE_16,
            fontWeight: Constant.FONT_WEIGHT_400,
            color: Constant.BLACK_SECONDARY),
      ],
    );
  }

  /// Total amount row container.
  Widget _buildTotalAmountSection(
      BuildContext context, List<VehicleDetails> vehicles) {
    final total = _calculateTotalAmount(vehicles);
    return Container(
      height: Constant.CONTAINER_SIZE_50,
      margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
      padding: EdgeInsets.all(Constant.SIZE_08),
      width: double.infinity,
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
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
                  SizedBox(width: Constant.SIZE_04),
                  Text(
                    total,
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
    );
  }

  /// Displays text line with consistent style.
  Widget _buildTextLine(
    BuildContext context,
    String text, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) {
    final double fs = fontSize ?? Constant.CONTAINER_SIZE_16;
    final FontWeight fw = fontWeight ?? FontWeight.w400;
    final Color col = color ?? Constant.BLACK_PRIMARY;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.SIZE_08, vertical: Constant.SIZE_04),
      child: Text(
        text,
        style: AppStyles.customTextStyle(
          context,
          col,
          fw,
          fs,
        ),
      ),
    );
  }

  /// Displays an empty state message.
  Widget _buildEmptyState(BuildContext context) {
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
}
