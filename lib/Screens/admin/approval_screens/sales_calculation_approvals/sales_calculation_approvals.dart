import 'package:efuelsoft/common/app_imports.dart';

class SalesCalculationApprovalList extends ConsumerStatefulWidget {
  const SalesCalculationApprovalList({super.key, required this.petrolPumpId});

  final int petrolPumpId;
  @override
  ConsumerState<SalesCalculationApprovalList> createState() =>
      _SalesCalculationApprovalListState();
}

class _SalesCalculationApprovalListState
    extends ConsumerState<SalesCalculationApprovalList> {
  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': widget.petrolPumpId,
      'partUrl': NetworkUrl.salesCalculationApprovalListUrl,
    });

    final creditListAsync =
        ref.watch(getSalesCalculationApprovalProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: creditListAsync.when(
        loading: () => const Center(child: ColorLoader3()),
        error: (err, stack) => Utils.buildErrorMessage(context, "$err"),
        data: (creditList) {
          if (creditList == null || creditList.isEmpty) {
            return Utils.buildErrorMessage(
                context, StringsUtil.NO_SALES_DATA_AVAILABLE);
          }

          return ListView.separated(
            padding: EdgeInsets.all(Constant.SIZE_06),
            itemCount: creditList.length,
            separatorBuilder: (_, __) => SizedBox(height: Constant.SIZE_08),
            itemBuilder: (context, index) {
              final item = creditList[index];
              return _buildCreditPaymentTile(context, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildCreditPaymentTile(BuildContext context, dynamic item) {
    final createdDate = item?.createdDate?.toString() ?? '';
    final createdBy = item?.createdBy?.toString() ?? '';
    final salesCalculationId = item?.salesCalculationId?.toString() ?? '';
    final status = item?.status?.toString() ?? '';
    final openingBalance = item?.openingBalance?.toString() ?? '0.0';
    final closingBalance = item?.openingBalance?.toString() ?? '0.0';

    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_14,
          vertical: Constant.SIZE_05,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (createdDate.isNotEmpty)
              Text(
                createdDate,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            if (createdBy.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: Constant.SIZE_04),
                child: Text(
                  createdBy,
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
        trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
        onTap: () {
          NavUtil.navigateToPushScreen(
            context,
            SalesCalculationPage(
              id: salesCalculationId,
              saleDate: createdDate,
              status: status,
              managerName: createdBy,
              openingBalance: openingBalance,
              closingBalance: closingBalance,
              isApproval: true,
            ),
          );
        },
      ),
    );
  }
}
