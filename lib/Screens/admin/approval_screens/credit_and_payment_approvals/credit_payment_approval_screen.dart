import 'package:efuelsoft/Screens/admin/approval_screens/credit_and_payment_approvals/view_pending_credit_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CreditPaymentApprovalList extends ConsumerStatefulWidget {
  const CreditPaymentApprovalList({super.key});

  @override
  ConsumerState<CreditPaymentApprovalList> createState() =>
      CreditPaymentApprovalListState();
}

class CreditPaymentApprovalListState
    extends ConsumerState<CreditPaymentApprovalList> {
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getAllPendingPaymentUrl
    });
    final creditListAsync =
        ref.watch(getCreditPaymentApprovalListProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: creditListAsync.when(
        loading: () => const Center(child: ColorLoader3()),
        error: (err, stack) => _buildErrorMessage(context, err.toString()),
        data: (creditList) {
          var items = creditList.pendingCreditPaymentList;

          if (items == null || items.isEmpty) {
            return _buildNoDataMessage(context);
          }

          // 🔑 Sort items by date (latest first)
          items.sort((a, b) {
            final dateA = DateTime.tryParse(a.date ?? '') ?? DateTime(1900);
            final dateB = DateTime.tryParse(b.date ?? '') ?? DateTime(1900);
            return dateB.compareTo(dateA); // descending
          });

          return ListView.separated(
            padding: EdgeInsets.all(Constant.SIZE_06),
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(height: Constant.SIZE_08),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildCreditPaymentTile(context, item);
            },
          );
        },

        // data: (creditList) {
        //   final items = creditList.pendingCreditPaymentList;

        //   if (items == null || items.isEmpty) {
        //     return _buildNoDataMessage(context);
        //   }

        //   return ListView.separated(
        //     padding: EdgeInsets.all(Constant.SIZE_06),
        //     itemCount: items.length,
        //     separatorBuilder: (_, __) => SizedBox(height: Constant.SIZE_08),
        //     itemBuilder: (context, index) {
        //       final item = items[index];
        //       return _buildCreditPaymentTile(context, item);
        //     },
        //   );
        // },
      ),
    );
  }

  Widget _buildCreditPaymentTile(BuildContext context, dynamic item) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_14, vertical: Constant.SIZE_05),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.customerName?.isNotEmpty ?? false)
              Text(
                item.customerName!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            if (item.managerName?.isNotEmpty ?? false)
              Padding(
                padding: EdgeInsets.only(top: Constant.SIZE_04),
                child: Text(
                  item.managerName!,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            if (item.date?.isNotEmpty ?? false)
              Padding(
                padding: EdgeInsets.only(top: Constant.SIZE_02),
                child: Text(
                  Utils.toSlashDateFormat(item.date ?? ""),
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
            if (item.amount != null)
              Text(
                "₹ ${item.amount.toStringAsFixed(2)}",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            SizedBox(width: Constant.CONTAINER_SIZE_15),
            SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ],
        ),
        onTap: () {
          Utils.showAnimatedBottomDialog(
            context: context,
            header: item.customerName ?? "Customer",
            child: ViewPendingCreditBottomSheet(
              header: item.customerName ?? "Customer",
              data: item,
              isEdit: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoDataMessage(BuildContext context) {
    return Center(
      child: Text(
        'No credit payment requests available',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_20,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Text(
          message,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
