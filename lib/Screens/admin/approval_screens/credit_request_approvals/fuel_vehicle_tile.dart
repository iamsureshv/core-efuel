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
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key(request.vehicleNumber ?? ""),
          initiallyExpanded: selected,
          onExpansionChanged: onExpansionChanged,
          title: Text(
            "${request.vehicleNumber?.isNotEmpty == true ? request.vehicleNumber : request.recipientName ?? 'No Name'}",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_18,
            ),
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
              SizedBox(height: Constant.SIZE_05),
              _buildRowsKeyValue(context, "Amount", request.price.toString()),
              SizedBox(height: Constant.SIZE_05),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Approve Liters*",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      vertical: Constant.CONTAINER_SIZE_10,
                      horizontal: Constant.CONTAINER_SIZE_10,
                    ),
                    hintText: StringsUtil.ENTER_NUMBER,
                    hintStyle: AppStyles.customTextStyle(
                      context,
                      Constant.GREYISH_BLUE,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    filled: true,
                    fillColor: Constant.WHITE_SECONDARY,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        Constant.CONTAINER_SIZE_10,
                      ),
                      borderSide: const BorderSide(
                        color: Constant.BLACK_SECONDARY,
                        width: 0.3,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        Constant.CONTAINER_SIZE_10,
                      ),
                      borderSide: const BorderSide(
                        color: Constant.GREEN_PRIMARY,
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        Constant.CONTAINER_SIZE_10,
                      ),
                      borderSide: const BorderSide(
                        color: Constant.BLACK_SECONDARY,
                        width: 0.2,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        Constant.CONTAINER_SIZE_10,
                      ),
                      borderSide: const BorderSide(
                        color: Constant.RED_PRIMARY,
                        width: 1.5,
                      ),
                    ),
                  ),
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
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRowsKeyValue(BuildContext context, String label, dynamic value) {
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
              child: Text(
                value?.toString() ?? '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
