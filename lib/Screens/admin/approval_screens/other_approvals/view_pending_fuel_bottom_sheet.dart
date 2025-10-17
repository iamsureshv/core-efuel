import 'package:efuelsoft/common/app_imports.dart';

class ViewPendingFuelBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final FuelApprovalModel? data;

  const ViewPendingFuelBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingFuelBottomSheet> createState() =>
      _ViewPendingFuelBottomSheetState();
}

class _ViewPendingFuelBottomSheetState
    extends ConsumerState<ViewPendingFuelBottomSheet> {
  bool _isLoading = false;
  bool _isEditing = false;

  late TextEditingController _newFuelPriceController;
  FuelApprovalModel? _fuelData;
  int loginUserId = 0;
  int pumpId = 0;

  @override
  void initState() {
    super.initState();
    _initializeData();

    _fuelData = widget.data;
    _newFuelPriceController = TextEditingController();
  }

  Future<void> _initializeData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID) ?? 0;
    pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID) ??
            0;
    setState(() {});
  }

  @override
  void dispose() {
    _newFuelPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16)
              .copyWith(top: Constant.SIZE_10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),

                /// Header Row (Title + Edit Icon)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "${_fuelData?.fuelType ?? ""} ${StringsUtil.FUEL_PRICE_CHANGE_LABEL}",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ),
                    if (!_isEditing)
                      GestureDetector(
                        onTap: () => setState(() => _isEditing = true),
                        child: SvgPicture.asset(
                          ImageAndSvgUtils.EDIT_SVG,
                          color: Constant.GREEN_PRIMARY,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_16),

                _buildInfoRow(context,
                    label: StringsUtil.MANAGER_NAME_LABEL,
                    value: _fuelData?.createdBy ?? ""),
                const DividerWidget(),

                _buildInfoRow(context,
                    label: StringsUtil.DATE,
                    value: Utils.toSlashDateFormat(_fuelData?.date ?? "")),
                const DividerWidget(),

                _buildInfoRow(context,
                    label: StringsUtil.BEFORE_FUEL_PRICE_LABEL,
                    value: "₹ ${_fuelData?.price ?? 0}"),
                const DividerWidget(),

                /// Conditionally show editable field
                if (_isEditing) ...[
                  CommonTextFieldWidget(
                    header: StringsUtil.NEW_FUEL_PRICE_LABEL,
                    placeholder: StringsUtil.ENTER_NUMBER,
                    errorText: validationState.firstFieldError,
                    controller: _newFuelPriceController,
                    onChanged: (value) {
                      ref
                          .read(commonFormFieldsValidationProvider.notifier)
                          .setfirstField(value);
                    },
                    isDecimalEnable: true,
                  ),
                  const DividerWidget(),
                ] else ...[
                  _buildInfoRow(context,
                      label: StringsUtil.CHANGED_FUEL_PRICE_LABEL,
                      value: "₹ ${_fuelData?.oldPrice ?? 0}"),
                  const DividerWidget(),
                ],

                Text(
                  StringsUtil.DESCREPTION_LABEL,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(height: Constant.SIZE_05),
                Text(
                  _fuelData?.remark ?? "—",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_20),

                _buildActionButtons(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),

        /// Loader Overlay
        if (_isLoading)
          const Positioned.fill(
            child: Center(child: ColorLoader3()),
          ),
      ],
    );
  }

  /// Reusable info row
  Widget _buildInfoRow(BuildContext context,
      {required String label, required String value}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Text(
            value,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  /// Action Buttons
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        /// Cancel Button
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavUtil.onBackPressed(context),
            style: AppStyles.errorOutlineButtonStyle(),
            child: Text(
              _isEditing ? StringsUtil.CANCEL_TEXT : StringsUtil.REJECT,
              style: AppStyles.customTextStyle(
                context,
                Constant.RED_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.SIZE_10),

        /// Change / Approve Button
        Expanded(
          child: ElevatedButton(
            style: AppStyles.alertBoxButtonStyle(),
            onPressed: _isLoading
                ? null
                : () {
                    if (_isEditing) {
                      final isValid = ref
                          .read(commonFormFieldsValidationProvider.notifier)
                          .validateSingleFiels(
                              context, _newFuelPriceController.text);

                      if (!isValid) {
                        Utils.showToasts(StringsUtil.ENTER_UPDATED_FUEL_PRICE,
                            context, ToastGravity.CENTER);
                        return;
                      }

                      Utils.showCustomDialogueBox(
                        context: context,
                        title: StringsUtil.CONFIRM_FUEL_PRICE_CHANGE_HEADER,
                        message: StringsUtil.CONFIRM_FUEL_PRICE_CHANGE_MESSAGE,
                        onConfirm: () => _handleFuelPriceChange(context),
                      );
                    } else {
                      Utils.showCustomDialogueBox(
                        context: context,
                        title: StringsUtil.CONFIRM_APPROVAL_HEADER,
                        message: StringsUtil.CONFIRM_APPROVAL_MESSAGE,
                        onConfirm: () => _handleApproval(context),
                      );
                    }
                  },
            child: Text(
              _isEditing
                  ? StringsUtil.CHANGE_BUTTON_LABEL
                  : StringsUtil.APPROVE_LABEL,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Change fuel price logic (called when admin clicks Change)
  Future<void> _handleFuelPriceChange(BuildContext context) async {
    final newPriceText = _newFuelPriceController.text.trim();

    final double? newPrice = double.tryParse(newPriceText);
    if (newPrice == null || newPrice <= 0) {
      Utils.showToasts(
          "Enter a valid fuel price", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final params = {
        'url': "${NetworkUrl.updateFuelPriceUrl}?action=update",
        "jsonData": [
          {
            "id": _fuelData?.id ?? 0,
            "fuelType": _fuelData?.fuelType ?? "",
            "price": newPrice,
            "remark": '',
            "petrolPumpId": pumpId,
            "userId": loginUserId,
          }
        ]
      };

      final response = await ref.read(updatePutApiProvider(params).future);
      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(message ?? StringsUtil.SOMETHING_WENT_WRONG, context,
          ToastGravity.CENTER);
      if (statusCode == 200) {
        ref.invalidate(getFuelPriceDetailsProvider);
        ref.invalidate(getApprovalListProvider);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.showToasts(
          "Failed to update fuel price", context, ToastGravity.CENTER);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Normal approval logic
  Future<void> _handleApproval(BuildContext context) async {
    final fuelData = _fuelData;
    if (fuelData == null) return;

    setState(() => _isLoading = true);

    final isConnected =
        await ref.read(networkProvider.notifier).isNetworkAvailable();
    if (!isConnected) {
      Utils.showToasts(StringsUtil.NO_INTERNET, context, ToastGravity.CENTER);
      setState(() => _isLoading = false);
      return;
    }

    final params = {
      "url":
          "${NetworkUrl.approveOrRejectFuelUrl}?id=${fuelData.id}&status=Approved",
    };

    try {
      final response = await ref.read(updateTransactionProvider(params).future);
      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(message ?? StringsUtil.SOMETHING_WENT_WRONG, context,
          ToastGravity.CENTER);
      if (statusCode == 200) {
        ref.invalidate(getApprovalListProvider);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      Utils.showToasts(
          "Failed to approve fuel price", context, ToastGravity.CENTER);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
