import 'package:efuelsoft/Screens/admin/approval_screens/advance_salary_approvals/view_advance_salary_approval_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/non_fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CreditApprovalList extends ConsumerStatefulWidget {
  const CreditApprovalList({super.key});

  @override
  CreditApprovalListState createState() => CreditApprovalListState();
}

class CreditApprovalListState extends ConsumerState<CreditApprovalList> {
  int petrolPumpId = 0;
  int loginUserId = 0;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);

    setState(() {
      petrolPumpId = pumpId;
      loginUserId = userId;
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
    });
    final asyncData = ref.watch(getCreditAndSalaryApprovalListProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: asyncData.when(
        data: (list) => _buildList(context, list),
        loading: () => Center(child: ColorLoader3()),
        error: (err, _) => _buildErrorState(context, err),
      ),
    );
  }

  Widget _buildList(
      BuildContext context, List<AdvanceAndCreditListModel> list) {
    final filtered = list.where((item) {
      final type = item.creditRequestedType?.toUpperCase();
      return type == "FUEL" || type == "NON_FUEL";
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildListItem(context, filtered[index]),
    );
  }

  Widget _buildListItem(BuildContext context, AdvanceAndCreditListModel item) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: _buildTitleSection(context, item),
          trailing: _buildTrailingSection(context, item),
          onTap: () => _handleTap(context, item),
        ),
      ),
    );
  }

  Widget _buildTitleSection(
      BuildContext context, AdvanceAndCreditListModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.customerName?.isNotEmpty == true
              ? item.customerName!
              : 'Advance Salary',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        SizedBox(height: Constant.SIZE_04),
        Text(
          item.requestedByUser?.isNotEmpty == true
              ? item.requestedByUser!
              : item.createdBy ?? '',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          Utils.toSlashDateFormat(item.createdDate ?? ''),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ],
    );
  }

  Widget _buildTrailingSection(
      BuildContext context, AdvanceAndCreditListModel item) {
    final isCredit = item.creditRequestedType?.isNotEmpty == true;
    final trailingText =
        isCredit ? item.creditRequestedType! : item.requestedAmount.toString();

    return SizedBox(
      width: Constant.CONTAINER_SIZE_100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            Utils.formattedText(trailingText),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          SizedBox(width: Constant.CONTAINER_SIZE_10),
          SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        'No credit requests available.',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
        child: Text(
          error.toString(),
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

  void _handleTap(BuildContext context, AdvanceAndCreditListModel item) {
    ref.invalidate(getFuelCreditDetailsProvider);

    final type = item.creditRequestedType?.toUpperCase();
    final id = item.customerId ?? 0;
    final date = item.createdDate ?? "";

    if (type == "NON_FUEL") {
      NavUtil.navigateToPushScreen(
          context,
          NonFuelCreditApprovalDetailScreen(
              id: id, date: date, loginUserId: loginUserId));
    } else if (type == "FUEL") {
      ref.invalidate(getApprovalFuelCreditDetailsProvider);
      NavUtil.navigateToPushScreen(
          context,
          FuelCreditApprovalDetailScreen(
              id: id, date: date, loginUserId: loginUserId));
    } else {
      ref.invalidate(getAdvanceSalaryListProvider);

      //
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_16)),
        ),
        builder: (context) =>
            ViewAdvanceSalaryApprovalBottomSheet(requestData: item),
      );
    }
  }
}
