import 'package:efuelsoft/common/app_imports.dart';

class AddProductTypeAndNameBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? selectedValue;
  final String? keys;
  final String? selectedType;

  const AddProductTypeAndNameBottomSheet({
    super.key,
    required this.header,
    this.selectedValue,
    this.keys,
    this.selectedType,
    required this.isEdit,
  });

  @override
  ConsumerState<AddProductTypeAndNameBottomSheet> createState() =>
      _AddProductTypeAndNameBottomSheetState();
}

class _AddProductTypeAndNameBottomSheetState
    extends ConsumerState<AddProductTypeAndNameBottomSheet> {
  final TextEditingController _passwordController = TextEditingController();
  int petrolPumpId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            Constant.CONTAINER_SIZE_16,
            Constant.SIZE_10,
            Constant.CONTAINER_SIZE_16,
            Constant.SIZE_00,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(),
                SizedBox(height: Constant.CONTAINER_SIZE_30),
                _buildPasswordFields(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildSubmitButton(),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: const Center(child: ColorLoader3()),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Text(
      widget.header.replaceAll('*', ''),
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildPasswordFields(CommonFieldsValidationNotifier validationState) {
    return CommonTextFieldWidget(
      header: "",
      placeholder: StringsUtil.ENTER_TEXT,
      errorText: validationState.firstFieldError,
      controller: _passwordController,
      onChanged: (value) => ref
          .read(commonFormFieldsValidationProvider.notifier)
          .setfirstField(value),
      isLastField: true,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_48,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
          padding: EdgeInsets.symmetric(
            vertical: Constant.CONTAINER_SIZE_12,
          ),
        ),
        onPressed: _onSubmit,
        child: Text(
          widget.isEdit ? StringsUtil.SAVECHANGES : StringsUtil.SUBMIT_TEXT,
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    FocusScope.of(context).requestFocus(FocusNode());
    final password = _passwordController.text.trim();
    final cleanHeader = _cleanHeader(widget.header);

    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateSingleFiels(context, password);

    if (!isValid) {
      Utils.showToasts(
          "$cleanHeader cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    await Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit ? "Confirm Updation" : "Confirm Addition",
      message: widget.isEdit
          ? "Are you sure you want to update this $cleanHeader?"
          : "Are you sure you want to add this $cleanHeader?",
      onConfirm: () async {
        if (mounted) setState(() => _isLoading = true);

        try {
          final isConnected =
              await ref.read(networkProvider.notifier).isNetworkAvailable();
          if (!isConnected) {
            Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
            return;
          }

          if (!widget.isEdit) {
            await _handleAdd(password, cleanHeader);
          } else {
            await _handleUpdate(password);
          }
        } catch (e) {
          Utils.printLog("Error: $e");
          if (mounted) {
            Utils.showToasts(
              StringsUtil.SOMETHING_WENT_WRONG,
              context,
              ToastGravity.CENTER,
            );
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _handleAdd(String password, String cleanHeader) async {
    final type = widget.selectedType?.trim();
    if (type == null || type.isEmpty) {
      if (mounted) {
        Utils.showToasts(
            "Invalid dropdown type.", context, ToastGravity.CENTER);
      }
      return;
    }

    final newValue = "$password#true";
    ref.read(dropdownProvider.notifier).addItem(type, newValue);

    if (mounted) {
      Utils.showToasts(
        "$cleanHeader successfully added.",
        context,
        ToastGravity.CENTER,
      );
      NavUtil.onBackPressed(context);
    }
  }

  Future<void> _handleUpdate(String password) async {
    final response = await ref.read(
      updatePutApiProvider({
        'jsonData': _getJson(password),
        'url': NetworkUrl.updateDropDownUrl,
      }).future,
    );

    final message = (response.message?.isNotEmpty ?? false)
        ? response.message
        : response.error;

    final statusCode = response.statusCode ?? 500;

    final type = widget.selectedType?.trim();
    if (type == null || type.isEmpty) return;

    final newValue = "$password#true";
    ref
        .read(dropdownProvider.notifier)
        .updateItem(type, widget.selectedValue ?? "", newValue);

    if (!mounted) return;

    if (statusCode == 200) {
      Utils.showToasts(
          message ?? "Updated successfully", context, ToastGravity.CENTER);
    } else if (message?.trim() ==
        "Old value is currently in use and cannot be renamed.") {
      Utils.showToasts("Updated Successfully", context, ToastGravity.CENTER);
    } else {
      Utils.showToasts("Updated Successfully", context, ToastGravity.CENTER);
    }

    NavUtil.onBackPressed(context);
  }

  Map<String, dynamic> _getJson(String password) {
    final type = widget.selectedType?.trim();
    final newValue = "$password#true";

    return {
      "key": type ?? "",
      "oldValue": "${widget.selectedValue ?? ""}#true",
      "newValue": newValue,
      "pumpId": petrolPumpId,
    };
  }

  String _cleanHeader(String header) {
    return header
        .replaceAll('Add', '')
        .replaceAll('Edit', '')
        .replaceAll('Custom', '')
        .replaceAll('*', '')
        .trim();
  }
}
