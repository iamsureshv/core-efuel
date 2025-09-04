import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/confirm_payment_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ViewReceivedPaymentBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final Map<String, dynamic> transactionData;
  final int customerId;

  const ViewReceivedPaymentBottomSheet({
    super.key,
    required this.header,
    required this.transactionData,
    required this.customerId,
  });

  @override
  ConsumerState<ViewReceivedPaymentBottomSheet> createState() =>
      _ViewReceivedPaymentBottomSheetState();
}

class _ViewReceivedPaymentBottomSheetState
    extends ConsumerState<ViewReceivedPaymentBottomSheet> {
  PaymentReciveList? selectedTransaction;
  bool _isLoading = false;
  String userRole = "";
  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
    if (widget.transactionData.isNotEmpty) {
      selectedTransaction = PaymentReciveList.fromJson(widget.transactionData);
    }
  }

  Future<void> _fetchLoginUserDetails() async {
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (selectedTransaction == null) {
      return const Center(child: Text("No transaction data available."));
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                const SizedBox(height: 16),

                if (selectedTransaction?.status != "Approved" ||
                    userRole == "ADMIN")
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Text(
                          selectedTransaction?.status == "Pending"
                              ? "Waiting for admin approval"
                              : selectedTransaction?.status ?? "",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                      ),
                      if (selectedTransaction?.status != "Approved" ||
                          userRole == "ADMIN")
                        Align(
                          alignment: Alignment.topRight,
                          child: GestureDetector(
                            onTap: () => _handleDelete(
                                context, selectedTransaction?.paymentId),
                            child: SvgPicture.asset(
                              ImageAndSvgUtils.TRASH_BIN_SVG,
                              color: Constant.RED_PRIMARY,
                              width: 20,
                              height: 20,
                            ),
                          ),
                        ),
                    ],
                  ),

                SizedBox(height: Constant.SIZE_10),

                /// Amount
                Text(
                  "₹ ${selectedTransaction?.amount?.toStringAsFixed(2) ?? '0.00'}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_25,
                  ),
                ),
                SizedBox(height: Constant.SIZE_10),

                Text(
                  Utils.toSlashDateFormat(selectedTransaction?.date ?? "-"),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                const DividerWidget(),

                /// Payment Type
                _buildLabelValue(
                  context,
                  label: "Payment Type",
                  value: selectedTransaction?.paymentType ?? "-",
                ),

                /// Transaction Number
                _buildLabelValue(
                  context,
                  label: "Transaction Number",
                  value: selectedTransaction?.transactionNumber ?? "-",
                ),

                /// Remark
                _buildLabelValue(
                  context,
                  label: "Remark",
                  value: selectedTransaction?.remark ?? "-",
                ),

                if (selectedTransaction?.status != "Approved" ||
                    userRole == "ADMIN")
                  _buildEditButton(context, selectedTransaction),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: Center(
                child: ColorLoader3(),
              ),
            ),
          )
      ],
    );
  }

  Future<void> _handleDelete(BuildContext context, int? paymentId) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete the submitted payment details? This action cannot be undone and will remove the request before admin approval.",
      onConfirm: () async {
        setState(() => _isLoading = true);

        final params = {
          'selectedId': paymentId,
          'partUrl': NetworkUrl.deleteConfirmPaymentUrl,
        };

        final response = await ref.read(deletePaymentProvider(params).future);

        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error ?? "Action completed";

        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.invalidate(getAllTransactionProvider);
          Utils.showToasts(message!, context, ToastGravity.CENTER);
          NavUtil.onBackPressed(context);
          if (mounted) {
            setState(() => _isLoading = false);
          }
        });
      },
    );
  }

  Widget _buildLabelValue(BuildContext context,
      {required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w400,
            14,
          ),
        ),
        SizedBox(height: Constant.SIZE_10),
        Text(
          value,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF000000),
            FontWeight.w500,
            16,
          ),
        ),
        const DividerWidget(),
      ],
    );
  }

  Widget _buildEditButton(BuildContext context, PaymentReciveList? data) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () {
                NavUtil.onBackPressed(context);

                // ref.invalidate(addExpensesProvider);
                Utils.showAnimatedBottomDialog(
                  context: context,
                  header: "Confirm Payment",
                  child: ConfirmPaymentBottomSheet(
                    header: "Edit Confirm Payment",
                    customerId: widget.customerId,
                    data: data,
                    isEdit: true,
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.EDIT_SVG,
                    color: Constant.GREEN_PRIMARY,
                    width: Constant.CONTAINER_SIZE_16,
                    height: Constant.CONTAINER_SIZE_16,
                  ),
                  SizedBox(width: Constant.SIZE_05),
                  Text(
                    'Edit',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
