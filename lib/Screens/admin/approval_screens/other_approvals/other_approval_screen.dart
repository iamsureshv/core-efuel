import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/view_pending_fuel_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/view_pending_leave_bottom_sheet.dart';
import 'package:efuelsoft/model/pending_approval_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OtherApprovalScreen extends ConsumerWidget {
  const OtherApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvalAsync = ref.watch(getApprovalListProvider(""));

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
