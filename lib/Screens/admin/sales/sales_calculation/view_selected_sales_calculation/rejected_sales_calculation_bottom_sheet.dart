import 'package:efuelsoft/common/app_imports.dart';

class ViewRejectedSalesCalculationBottomSheet extends ConsumerStatefulWidget {
  const ViewRejectedSalesCalculationBottomSheet({
    super.key,
    required this.shiftList,
  });

  final String shiftList;
  @override
  ViewRejectedSalesCalculationBottomSheetState createState() =>
      ViewRejectedSalesCalculationBottomSheetState();
}

class ViewRejectedSalesCalculationBottomSheetState
    extends ConsumerState<ViewRejectedSalesCalculationBottomSheet> {
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    Utils.printLog(" Remakfkv ${widget.shiftList}");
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
                Text("Remarks",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20)),
                const SizedBox(height: 10),
                Text(widget.shiftList ?? "",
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

  @override
  void dispose() {
    super.dispose();
  }
}
