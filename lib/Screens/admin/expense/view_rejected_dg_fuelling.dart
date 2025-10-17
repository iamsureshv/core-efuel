import 'package:efuelsoft/common/app_imports.dart';

class ViewRejectedDGFuellingBottomSheet extends ConsumerStatefulWidget {
  const ViewRejectedDGFuellingBottomSheet({
    super.key,
    required this.expenseList,
  });

  final ExpenseList expenseList;
  @override
  ViewRejectedSalesCalculationBottomSheetState createState() =>
      ViewRejectedSalesCalculationBottomSheetState();
}

class ViewRejectedSalesCalculationBottomSheetState
    extends ConsumerState<ViewRejectedDGFuellingBottomSheet> {
  @override
  void initState() {
    super.initState();
    Utils.printLog("${widget.expenseList.rejectionReason}");
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(Constant.CONTAINER_SIZE_20)),
            color: Constant.WHITE_PRIMARY,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: Constant.CONTAINER_SIZE_50,
                    height: Constant.SIZE_05,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(Constant.SIZE_10),
                    ),
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildRow(
                    StringsUtil.DATE, widget.expenseList.createdDate ?? "-"),
                const DividerWidget(),
                _buildRow(StringsUtil.CREATED_BY_LABEL,
                    widget.expenseList.createdBy ?? "-"),
                const DividerWidget(),
                Text(StringsUtil.REMARKS_TEXT,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14)),
                SizedBox(height: Constant.SIZE_10),
                Text(widget.expenseList.rejectionReason ?? "",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_16)),
                SizedBox(height: Constant.SIZE_10),
              ],
            ),
          ),
        ),
        Positioned(
          top: -Constant.CONTAINER_SIZE_50,
          right: Constant.CONTAINER_SIZE_12,
          child: GestureDetector(
            onTap: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Container(
              padding: EdgeInsets.all(Constant.SIZE_08),
              decoration: BoxDecoration(
                color: Constant.WHITE_PRIMARY,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: Constant.SIZE_05,
                  ),
                ],
              ),
              child: Icon(
                Icons.close,
                size: Constant.CONTAINER_SIZE_24,
                color: Constant.BLACK_PRIMARY,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(String label, dynamic value, {bool showIcon = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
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
                  (showIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (showIcon) ? SizedBox(width: Constant.SIZE_04) : Container(),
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
