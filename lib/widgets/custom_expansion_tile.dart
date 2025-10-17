import 'package:efuelsoft/common/app_imports.dart';

class CustomExpansionTile extends StatefulWidget {
  final ProductDetails item;
  const CustomExpansionTile({Key? key, required this.item}) : super(key: key);

  @override
  State<CustomExpansionTile> createState() => _CustomExpansionTileState();
}

class _CustomExpansionTileState extends State<CustomExpansionTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: EdgeInsets.symmetric(
        horizontal: Constant.CONTAINER_SIZE_12,
        vertical: Constant.SIZE_02,
      ),
      trailing: SvgPicture.asset(
        _isExpanded
            ? ImageAndSvgUtils.ARROW_UPWARD_IOS
            : ImageAndSvgUtils.ARROW_DOWN_SVG,
        color: Colors.black,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.productCategory ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          Text(
            item.productName ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
      subtitle: Text(
        item.productType ?? "",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            Constant.CONTAINER_SIZE_12,
            Constant.SIZE_00,
            Constant.CONTAINER_SIZE_12,
            Constant.SIZE_00,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildKeyValue(
                  "Requested UOM/ Qty", item.requestedQuantity?.toString()),
              const DividerWidget(),
              _buildKeyValue(
                  "Approved UOM/ Qty", item.approvedQuantity?.toString()),
              const DividerWidget(),
              _buildKeyValue("Given UOM/ Qty", item.givenQuantity?.toString()),
              const DividerWidget(),
              _buildKeyValue("Product Amount", item.price?.toString()),
              SizedBox(height: Constant.SIZE_10),
            ],
          ),
        ),
      ],
      onExpansionChanged: (expanded) {
        setState(() {
          _isExpanded = expanded;
        });
      },
    );
  }

  Widget _buildKeyValue(String key, String? value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(key,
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
                value ?? "",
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
