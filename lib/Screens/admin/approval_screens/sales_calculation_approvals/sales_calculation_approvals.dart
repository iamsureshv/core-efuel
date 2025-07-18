import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_selected_sales_calculation/sale_calculation_details_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class SalesCalculationApprovalList extends ConsumerStatefulWidget {
  const SalesCalculationApprovalList({super.key});

  @override
  ConsumerState<SalesCalculationApprovalList> createState() =>
      SalesCalculationApprovalListState();
}

class SalesCalculationApprovalListState
    extends ConsumerState<SalesCalculationApprovalList> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/salesCalculation/listofsalescalculation",
    });
    final creditListAsync =
        ref.watch(getSalesCalculationApprovalProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: creditListAsync.when(
        loading: () => Center(child: ColorLoader3()),
        error: (err, stack) => _buildErrorMessage(context, err.toString()),
        data: (creditList) {
          final items = creditList;

          if (items == null || items.isEmpty) {
            return _buildNoDataMessage(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.all(6),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildCreditPaymentTile(context, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildCreditPaymentTile(BuildContext context, dynamic item) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.createdDate?.isNotEmpty ?? false)
              Text(
                item.createdDate!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            if (item.createdBy?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  item.createdBy!,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 15),
            SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ],
        ),
        onTap: () {
          NavUtil.navigateToPushScreen(
              context,
              SalesCalculationPage(
                id: item.salesCalculationId.toString() ?? "",
                saleDate: item.createdDate ?? "",
                status: item.status ?? "",
                managerName: item.createdBy ?? "",
                openingBalance: item.openingBalance.toString() ?? "0.0",
                closingBalance: item.openingBalance.toString() ?? "0.0",
                isApproval: true,
              ));
        },
      ),
    );
  }

  Widget _buildNoDataMessage(BuildContext context) {
    return Center(
      child: Text(
        'No credit requests available.',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          message,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
