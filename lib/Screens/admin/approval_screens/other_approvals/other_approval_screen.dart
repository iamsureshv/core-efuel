import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/view_pending_fuel_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/view_pending_leave_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class OtherApprovalScreen extends ConsumerStatefulWidget {
  const OtherApprovalScreen({super.key});

  @override
  ConsumerState<OtherApprovalScreen> createState() =>
      _OtherApprovalScreenState();
}

enum CreditTab { credit, payment }

class _OtherApprovalScreenState extends ConsumerState<OtherApprovalScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    final approvalAsync = ref.watch(getApprovalListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return true;
      },
      child: Scaffold(
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: approvalAsync.when(
            data: (approvalList) {
              final leaves = approvalList.pendingLeaves;
              final fuelApprovals = approvalList.pendingFuelApprovals;

              if (leaves.isEmpty && fuelApprovals.isEmpty) {
                return const Center(child: Text("No data available"));
              }

              return ListView(
                children: [
                  ...leaves.map((leave) => _buildLeaveCard(context, leave)),
                  ...fuelApprovals.map((fuel) => _buildFuelCard(context, fuel)),
                ],
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (error, _) => Center(
              child: Text(
                "$error",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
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
        margin: const EdgeInsets.only(bottom: 10, left: 10, right: 10, top: 5),
        padding: const EdgeInsets.all(10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Leave Request for ${_formattedLeave(leave.type)}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    leave.employeeName,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                    leave.startTime,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 16, color: Color(0xFF666666)),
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
        margin: const EdgeInsets.only(bottom: 10, left: 10, right: 10, top: 5),
        padding: const EdgeInsets.all(10),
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
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    fuel.price.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                    fuel.status,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 16, color: Color(0xFF666666)),
          ],
        ),
      ),
    );
  }

  void _showBottomSheet(BuildContext context, LeaveModel leave) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ViewPendingApprovalBottomSheet(leave: leave),
    );
  }

  String _formattedLeave(String type) {
    return {
          "HALF_DAY": "Half Day",
          "FULL_DAY": "Full Day",
        }[type] ??
        type;
  }
}
