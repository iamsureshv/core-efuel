import 'package:efuelsoft/Screens/admin/approval_screens/credit_and_payment_approvals/reject_credit_payment_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/expanses_approvals/reject_expanse_bottom_sheet.dart';
import 'package:efuelsoft/model/approvals_models/pending_expanses_approval_model.dart';
import 'package:efuelsoft/model/credit_payment_approval_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ViewPendingExpanseBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ExpenseData? data;

  const ViewPendingExpanseBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingExpanseBottomSheet> createState() =>
      _ViewPendingExpanseBottomSheetState();
}

class _ViewPendingExpanseBottomSheetState
    extends ConsumerState<ViewPendingExpanseBottomSheet> {
  bool _isLoading = false;

  Future<void> _approvePayment() async {
    if (widget.data?.id == null) return;

    setState(() => _isLoading = true);

    final networkAvailable =
        await ref.read(networkProvider.notifier).isNetworkAvailable();

    if (!networkAvailable) {
      Utils.showToasts(
          StringsUtil.NO_CONNECTION_TEXT,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);
      setState(() => _isLoading = false);
      return;
    }

    final id = widget.data!.id;

    final params = {
      "partUrl":
          "${NetworkUrl.approveOrRejectExpanseUrl}?expenseId=$id&action=Approved&approverId=1",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error ?? StringsUtil.SOMETHING_WENT_WRONG;

      // ignore: use_build_context_synchronously
      Utils.showToasts(message!, context, ToastGravity.CENTER);
      ref.invalidate(getCreditPaymentApprovalListProvider);
      // ignore: use_build_context_synchronously
      NavUtil.onBackPressed(context);
    } catch (e) {
      Utils.printLog('Approval error: $e');
      Utils.showToasts(
        'Approval failed.',
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildInfo(String title, String? value, BuildContext context,
      {bool isBold = false, double size = 16}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_02),
        Text(
          value ?? "-",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            isBold ? FontWeight.w600 : FontWeight.w500,
            size,
          ),
        ),
        const Divider(
          color: Color(0xFFC6C6C6),
          thickness: 0.5,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_24,
                  ),
                ),
                const SizedBox(height: 5),
                const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                _buildInfo(
                    "Amount", "₹ ${data?.amount?.toStringAsFixed(2)}", context,
                    isBold: true, size: 28),
                // const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                if (data?.managerName != null)
                  // Text(
                  //   data!.managerName!,
                  //   style: AppStyles.customTextStyle(
                  //     context,
                  //     Constant.BLACK_PRIMARY,
                  //     FontWeight.w500,
                  //     Constant.CONTAINER_SIZE_16,
                  //   ),
                  // ),

                  _buildInfo("Manager Name", data?.managerName, context),

                // const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                // if (data?.expenseDate != null)
                //   Text(
                //     data!.expenseDate!,
                //     style: AppStyles.customTextStyle(
                //       context,
                //       Constant.BLACK_PRIMARY,
                //       FontWeight.w400,
                //       Constant.CONTAINER_SIZE_14,
                //     ),
                //   ),

                _buildInfo("Date", data?.expenseDate, context),

                // const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
                // _buildInfo("Paid Amount",
                //     "₹ ${data?.amount?.toStringAsFixed(2)}", context,
                //     isBold: true, size: 28),
                // _buildInfo("Payment Type", data?.paymentType, context),
                _buildInfo("Description", data?.description, context),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: RejectExpanseBottomSheet(
                              header: "",
                              data: data,
                              isEdit: false,
                            ),
                          );
                        },
                        style: AppStyles.errorOutlineButtonStyle(),
                        child: Text(
                          StringsUtil.REJECT,
                          style: AppStyles.customTextStyle(context,
                              Constant.RED_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize:
                              Size(double.infinity, Constant.CONTAINER_SIZE_50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                        onPressed: _isLoading ? null : _approvePayment,
                        child: Text(
                          StringsUtil.APPROVED_TEXT,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: Center(child: ColorLoader3()),
            ),
          ),
      ],
    );
  }
}
