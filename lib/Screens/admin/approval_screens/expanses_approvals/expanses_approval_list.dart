import 'package:efuelsoft/Screens/admin/approval_screens/expanses_approvals/view_pending_expanse_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ExpansesApprovalList extends ConsumerStatefulWidget {
  const ExpansesApprovalList({super.key});

  @override
  ConsumerState<ExpansesApprovalList> createState() =>
      ExpansesApprovalListListState();
}

class ExpansesApprovalListListState
    extends ConsumerState<ExpansesApprovalList> {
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
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/expense/getpendingexpense",
    });
    final creditListAsync = ref.watch(getExpansesApprovalListProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: creditListAsync.when(
        loading: () => Center(child: ColorLoader3()),
        error: (err, stack) => _buildErrorMessage(context, err.toString()),
        // data: (creditList) {
        //   final items = creditList.expenseData ?? [];

        //   if (items.isEmpty) {
        //     return _buildNoDataMessage(context);
        //   }

        //   // 🔥 Sort by date (latest first)
        //   items.sort((a, b) {
        //     final dateA =
        //         DateTime.tryParse(a.expenseDate ?? '') ?? DateTime(1900);
        //     final dateB =
        //         DateTime.tryParse(b.expenseDate ?? '') ?? DateTime(1900);
        //     return dateB.compareTo(dateA); // descending
        //   });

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

        data: (creditList) {
          final items = creditList.expenseData ?? [];

          if (items.isEmpty) {
            return _buildNoDataMessage(context);
          }

          final formatter = DateFormat("dd/MM/yyyy");

          // 🔥 Sort by parsed date (latest first)
          items.sort((a, b) {
            final dateA = (a.expenseDate != null && a.expenseDate!.isNotEmpty)
                ? formatter.parse(a.expenseDate!)
                : DateTime(1900);
            final dateB = (b.expenseDate != null && b.expenseDate!.isNotEmpty)
                ? formatter.parse(b.expenseDate!)
                : DateTime(1900);
            return dateB.compareTo(dateA); // descending order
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
      ),
    );
  }

  Widget _buildCreditPaymentTile(BuildContext context, ExpenseData item) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_14, vertical: Constant.SIZE_05),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.title?.isEmpty ?? true)
              Text(
                "DG Fueling",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            if (item.title?.isNotEmpty ?? false)
              Text(
                item.title!,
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
            if (item.expenseDate?.isNotEmpty ?? false)
              Padding(
                padding: EdgeInsets.only(top: Constant.SIZE_02),
                child: Text(
                  item.expenseDate!,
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
                "₹ ${item.amount?.toStringAsFixed(2)}",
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
            header: item.title ?? "DG Fueling",
            child: ViewPendingExpanseBottomSheet(
              header: item.title ?? "DG Fueling",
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
        'No Expanse requests available.',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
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
