import 'package:efuelsoft/model/approvals_models/pending_expanses_approval_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:efuelsoft/model/credit_payment_approval_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';

class RejectExpanseBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ExpenseData? data;

  const RejectExpanseBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<RejectExpanseBottomSheet> createState() =>
      _RejectExpanseBottomSheetState();
}

class _RejectExpanseBottomSheetState
    extends ConsumerState<RejectExpanseBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  late int paymentId;

  @override
  void initState() {
    super.initState();
    paymentId = widget.data?.id ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDragIndicator(),
                const SizedBox(height: 16),
                _buildHeader(context),
                const SizedBox(height: 8),
                _buildDescription(context),
                const SizedBox(height: 16),
                _buildRemarksField(validationState),
                const SizedBox(height: 16),
                _buildActionButtons(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: Constant.CONTAINER_SIZE_230,
            child: Center(child: ColorLoader3()),
          )
      ],
    );
  }

  Widget _buildDragIndicator() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Text(
      StringsUtil.CONFIRM_REJECTION_DES,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        FontWeight.w400,
        Constant.CONTAINER_SIZE_16,
      ),
    );
  }

  Widget _buildRemarksField(dynamic validationState) {
    return CommonTextFieldWidget(
      header: StringsUtil.REMARKS_TEXT,
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.descriptionError,
      controller: _remarksController,
      onChanged: (value) {
        ref.read(addExpensesProvider.notifier).setDescription(value);
      },
      isNumberEnable: false,
      maxLength: 200,
      maxLines: 3,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.outlineButtonStyle(),
            child: Text(
              StringsUtil.CANCEL_TEXT,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: _handleReject,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.RED_PRIMARY,
              minimumSize: Size(double.infinity, Constant.CONTAINER_SIZE_50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
            ),
            child: Text(
              StringsUtil.REJECT,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleReject() async {
    final isValid = ref
        .read(addExpensesProvider.notifier)
        .validateCertificates(context, _remarksController.text);

    if (!isValid) {
      Utils.showToasts("Please enter remarks", context, ToastGravity.CENTER);
      return;
    }

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
      return;
    }

    setState(() => _isLoading = true);

    final params = {
      "partUrl":
          "${NetworkUrl.approveOrRejectExpanseUrl}?expenseId=$paymentId&action=Rejected&remark=${_remarksController.text}&approverId=1",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);
      if (response != null) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(response.message!, context, ToastGravity.CENTER);
        ref.invalidate(getCreditPaymentApprovalListProvider);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.printLog("Error during rejection: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
