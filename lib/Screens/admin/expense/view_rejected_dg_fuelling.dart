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
    fetchLoginUserDetails();

    Utils.printLog(" Remakfkv ${widget.expenseList.rejectionReason}");
  }

  int loginUserId = 0;
  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);

    setState(() {
      loginUserId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            color: Colors.white,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _buildRow("Date", widget.expenseList.createdDate ?? "-"),
                const DividerWidget(),
                _buildRow("Created By", widget.expenseList.createdBy ?? "-"),
                const DividerWidget(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("Remarks",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_14)),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(widget.expenseList.rejectionReason ?? "",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_16)),
                ),
                SizedBox(height: Constant.SIZE_10),
              ],
            ),
          ),
        ),
        Positioned(
          top: -50,
          right: 12,
          child: GestureDetector(
            onTap: () {
              Utils.printLog("Bottom close button clicked");
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.close,
                size: 24,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(String label, dynamic value, {bool showIcon = false}) {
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
                  (showIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (showIcon)
                      ? SizedBox(
                          width: Constant.SIZE_04,
                        )
                      : Container(),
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

  @override
  void dispose() {
    super.dispose();
  }
}
