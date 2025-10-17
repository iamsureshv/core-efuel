import 'package:efuelsoft/common/app_imports.dart';

class OtherApprovalScreen extends ConsumerStatefulWidget {
  const OtherApprovalScreen({super.key, required this.petrolPumpId});

  final int petrolPumpId;
  @override
  ConsumerState<OtherApprovalScreen> createState() =>
      _OtherApprovalScreenState();
}

class _OtherApprovalScreenState extends ConsumerState<OtherApprovalScreen> {
  int loginUserId = 0;

  fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': widget.petrolPumpId,
    });
    final approvalAsync = ref.watch(getApprovalListProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: approvalAsync.when(
          data: (approvalList) {
            final leaves = approvalList.pendingLeaves;
            final fuelApprovals = approvalList.pendingFuelApprovals;

            if (leaves.isEmpty && fuelApprovals.isEmpty) {
              return Center(
                child: Text(
                  StringsUtil.NO_DATA_AVAILABLE,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
              );
            }

            return ListView(
              children: [
                ...leaves.map((leave) => _buildLeaveCard(context, leave)),
                ...fuelApprovals.map((fuel) => _buildFuelCard(context, fuel)),
              ],
            );
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (error, _) => Center(
            child: Text(
              "$error",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveCard(BuildContext context, LeaveModel leave) {
    return GestureDetector(
      onTap: () => _showBottomSheet(context, leave),
      child: Container(
        margin: EdgeInsets.only(
            bottom: Constant.SIZE_10,
            left: Constant.SIZE_05,
            right: Constant.SIZE_05,
            top: Constant.SIZE_05),
        padding: EdgeInsets.all(Constant.SIZE_10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Leave Request for ${Utils.formattedText(leave.type)}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    leave.employeeName,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                    Utils.toSlashDateFormat(leave.startTime),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: Constant.CONTAINER_SIZE_16,
                color: Constant.BLACK_SECONDARY),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelCard(BuildContext context, FuelApprovalModel fuel) {
    return GestureDetector(
      onTap: () => Utils.showAnimatedBottomDialog(
        context: context,
        header: "",
        child: ViewPendingFuelBottomSheet(
          header: "",
          data: fuel,
          isEdit: false,
        ),
      ),
      child: Container(
        margin: EdgeInsets.only(
            bottom: Constant.SIZE_10,
            left: Constant.SIZE_05,
            right: Constant.SIZE_05,
            top: Constant.SIZE_05),
        padding: EdgeInsets.all(Constant.SIZE_10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${fuel.fuelType} Fuel Price Changes",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    fuel.createdBy ?? '',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    Utils.toSlashDateFormat(fuel.date ?? ""),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios,
                size: Constant.CONTAINER_SIZE_16,
                color: Constant.BLACK_SECONDARY),
          ],
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, LeaveModel leave) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Constant.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      builder: (_) => ViewPendingApprovalBottomSheet(leave: leave),
    );
  }
}
