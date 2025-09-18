import 'package:efuelsoft/common/app_imports.dart';

class CustomExpansionTile extends StatefulWidget {
  final ProductDetails item; // replace with your actual model type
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
      tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),

     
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
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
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
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],

      // 👇 this toggles the icon state
      onExpansionChanged: (expanded) {
        setState(() {
          _isExpanded = expanded;
        });
      },
    );
  }

  Widget _buildKeyValue(String key, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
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
