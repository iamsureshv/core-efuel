import 'package:efuelsoft/common/app_imports.dart';

class ViewRejectedSalesCalculationBottomSheet extends ConsumerStatefulWidget {
  const ViewRejectedSalesCalculationBottomSheet({
    super.key,
    required this.shiftList,
    this.openingBalance,
    this.managerName,
    this.saleId,
    this.status,
    this.closingBalance,
    this.saleDate,
  });

  final String? saleId;
  final String? status;
  final String shiftList;
  final String? managerName;
  final String? openingBalance;
  final String? closingBalance;

  final String? saleDate;
  @override
  ViewRejectedSalesCalculationBottomSheetState createState() =>
      ViewRejectedSalesCalculationBottomSheetState();
}

class ViewRejectedSalesCalculationBottomSheetState
    extends ConsumerState<ViewRejectedSalesCalculationBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            Text("Remarks",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20)),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            if (widget.openingBalance != null) ...[
              Text(Utils.toSlashDateFormat(widget.saleDate ?? ""),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16)),
              SizedBox(height: Constant.SIZE_06),
            ],
            Text(widget.shiftList ?? "",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_16)),
            SizedBox(height: Constant.SIZE_10),
            if (widget.openingBalance != null)
              Container(
                margin: EdgeInsets.all(Constant.SIZE_00),
                width: double.infinity,
                color: Constant.WHITE_PRIMARY,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
                  child: ElevatedButton(
                    onPressed: () {
                      NavUtil.navigateToPushScreen(
                        context,
                        SalesCalculationPage(
                          id: widget.saleId ?? "",
                          saleDate: widget.saleDate ?? "",
                          status: widget.status ?? "",
                          managerName: widget.managerName ?? "",
                          openingBalance: widget.openingBalance ?? "0.0",
                          closingBalance: widget.openingBalance ?? "0.0",
                        ),
                        // CreateSalesCalculationPage(
                        //   isEdit: false,
                        //   openingBalance: widget.openingBalance ?? "0.0",
                        //   saleDate: widget.saleDate ?? "",
                        // )
                      );
                    },
                    style: AppStyles.alertBoxButtonStyle(),
                    child: Text(
                      StringsUtil.SALES_SUBMIT_AGAIN_LABEL,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
