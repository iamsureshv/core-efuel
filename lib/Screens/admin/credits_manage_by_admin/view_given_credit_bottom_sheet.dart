import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/get_all_givien_credit_model.dart';

class ViewGivenCreditBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final Credits givenCreditData;
  final int customerId;

  const ViewGivenCreditBottomSheet({
    super.key,
    required this.header,
    required this.givenCreditData,
    required this.customerId,
  });

  @override
  ConsumerState<ViewGivenCreditBottomSheet> createState() =>
      _ViewGivenCreditBottomSheetState();
}

class _ViewGivenCreditBottomSheetState
    extends ConsumerState<ViewGivenCreditBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final credit = widget.givenCreditData;

    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            Text(
              "₹ ${credit.totalAmount?.toStringAsFixed(2) ?? '0.00'}",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_28,
              ),
            ),
            SizedBox(height: Constant.SIZE_10),
            Text(
              credit.createdBy ?? "-",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_18,
              ),
            ),
            SizedBox(height: Constant.SIZE_04),
            Text(
              Utils.toSlashDateFormat(credit.createdDate ?? "-"),
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            const DividerWidget(),
            if (credit.fuelDetails != null && credit.fuelDetails!.isNotEmpty)
              _buildFuelDetails(credit.fuelDetails!.first),
            if (credit.productDetails != null &&
                credit.productDetails!.isNotEmpty)
              _buildProductDetails(credit.productDetails!.first),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelDetails(fuel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(StringsUtil.FUEL_TYPE_LABEL),
              _value(fuel.fuelType ?? "-"),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(StringsUtil.FUEL_QTY_LABEL),
              _value("${fuel.fuelQuantity ?? 0} L"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetails(product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(product.productName ?? "-"),
        _value(product.productType ?? "-"),
        SizedBox(height: Constant.SIZE_10),
        _value(product.givenQuantity?.toString() ?? "0"),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_16,
      ),
    );
  }

  Widget _value(String text) {
    return Text(
      text,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_500,
        Constant.CONTAINER_SIZE_16,
      ),
    );
  }
}
