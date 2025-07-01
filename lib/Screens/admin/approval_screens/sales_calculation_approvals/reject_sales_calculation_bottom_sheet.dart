import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RejectSalesCalculationBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? data;

  const RejectSalesCalculationBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<RejectSalesCalculationBottomSheet> createState() =>
      _RejectSalesCalculationBottomSheetState();
}

class _RejectSalesCalculationBottomSheetState
    extends ConsumerState<RejectSalesCalculationBottomSheet> {
  final TextEditingController _remarksController = TextEditingController();
  bool _isLoading = false;
  String salesId = "0";
  int loginUserId = 0;

  @override
  void initState() {
    super.initState();
    salesId = widget.data ?? "0";
    fetchLoginUserDetails();
  }

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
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
      isLastField: true,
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
    FocusScope.of(context).unfocus();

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
          "${NetworkUrl.approveOrRejectSalesCalculationUrl}?salesCalculationId=$salesId&isApproved=false&petrolPumpId=$petrolPumpId&approvedById=$loginUserId&remarks=${_remarksController.text}",
    };

    try {
      final response = await ref.read(postApiThroughUrlProvider(params).future);
      if (response != null) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(response.message!, context, ToastGravity.CENTER);
        ref.invalidate(getSalesCalculationApprovalProvider);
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
