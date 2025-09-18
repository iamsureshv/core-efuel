import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';

class FuelVehicleTile extends StatelessWidget {
  final PendingVehicleDetails request;
  final TextEditingController controller;
  final bool selected;
  final ValueChanged<bool> onExpansionChanged;

  const FuelVehicleTile({
    super.key,
    required this.request,
    required this.controller,
    required this.selected,
    required this.onExpansionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: selected
          ? AppStyles.cardContainerDecoration(context)
          : AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Constant.transparent),
        child: ExpansionTile(
          showTrailingIcon: false,
          tilePadding: EdgeInsets.only(right: 8 , left: 10),
          key: Key(request.vehicleNumber ?? ""),
          initiallyExpanded: selected,
          onExpansionChanged: onExpansionChanged,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "${request.vehicleNumber?.isNotEmpty == true ? request.vehicleNumber : request.recipientName ?? 'No Name'}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              ),
                 Icon(
                      selected ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Constant.BLACK_PRIMARY,
                      size: Constant.CONTAINER_SIZE_28,
                    ),
            ],
          ),
          children: [
            _buildRowsKeyValue(context, "Fuel Type", request.fuelType),
            const DividerWidget(),
            _buildRowsKeyValue(context, "Fill Type", request.fillType),
            const DividerWidget(),
            _buildRowsKeyValue(
              context,
              "Request Litres",
              request.price == 0.0 ? "Full Tank" : "${request.requestedLitres}",
            ),
            if (request.price != 0.0) ...[
              const DividerWidget(),
              SizedBox(height: Constant.SIZE_05),
              _buildRowsKeyValue(context, "Amount", request.price.toString(),
                  isHighlighted: true),
              SizedBox(height: Constant.SIZE_05),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: CommonTextFieldWidget(
                  header: "Approve Liters*",
                  placeholder: StringsUtil.ENTER_NUMBER,
                  errorText: null,
                  controller: controller,
                  onChanged: (value) {
                    final approved = double.tryParse(value.trim()) ?? 0.0;
                    final requested = request.requestedLitres ?? 0.0;

                    if (approved > requested) {
                      controller.clear();
                      Utils.showToasts(
                        "Approved Litres must be less than Requested Litres",
                        context,
                        ToastGravity.CENTER,
                      );
                    }
                  },
                  isTransparent: true,
                  isDecimalEnable: true,
                ),
              ),
            ] else
              SizedBox(height: Constant.CONTAINER_SIZE_10)
          ],
        ),
      ),
    );
  }

  Widget _buildRowsKeyValue(BuildContext context, String label, dynamic value,
      {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isHighlighted) ...[
                    SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                        width: 12, height: 12),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    value,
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
    );
  }
}
