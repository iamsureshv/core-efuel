import 'package:efuelsoft/common/app_imports.dart';

class AddProductTypeAndNameBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? selectedValue;
  final String? keys;
  final String? selectedType;

  const AddProductTypeAndNameBottomSheet(
      {super.key,
      required this.header,
      this.selectedValue,
      this.keys,
      this.selectedType,
      required this.isEdit});

  @override
  ConsumerState<AddProductTypeAndNameBottomSheet> createState() =>
      _AddProductTypeAndNameBottomSheetState();
}

class _AddProductTypeAndNameBottomSheetState
    extends ConsumerState<AddProductTypeAndNameBottomSheet> {
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    _passwordController.text = widget.selectedValue ?? "";
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            Constant.CONTAINER_SIZE_16,
            Constant.CONTAINER_SIZE_10,
            Constant.CONTAINER_SIZE_16,
            Constant.SIZE_00,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopIndicator(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(),
                SizedBox(height: Constant.CONTAINER_SIZE_30),
                _buildPasswordFields(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildSubmitButton(),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: Constant.CONTAINER_SIZE_220,
            child: Center(child: ColorLoader3()),
          )
      ],
    );
  }

  Widget _buildTopIndicator() {
    return Center(
      child: Container(
        width: Constant.CONTAINER_SIZE_40,
        height: Constant.SIZE_04,
        decoration: BoxDecoration(
          color: Constant.GREYISH_BLUE,
          borderRadius: BorderRadius.circular(Constant.SIZE_02),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }

  Widget _buildPasswordFields() {
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Enter ${widget.header}",
          placeholder: "Enter Text",
          errorText: null,
          controller: _passwordController,
          onChanged: (_) {},
          isLastField: true,
        ),
      ],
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
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
          padding: EdgeInsets.symmetric(
            vertical: Constant.CONTAINER_SIZE_12,
          ),
        ),
        onPressed: _onSubmit,
        child: Text(
          widget.isEdit ? StringsUtil.UPDATE_TEXT : StringsUtil.SUBMIT_TEXT,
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
    FocusScope.of(context).unfocus();
    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      if (mounted) {
        Utils.showToasts(
          "Fields cannot be empty",
          context,
          ToastGravity.CENTER,
        );
      }
      return;
    }

    await Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Addition",
      message: "Are you sure you want to add this ${widget.header}?",
      onConfirm: () async {
        setState(() => _isLoading = true);

        try {
          if (!widget.isEdit) {
            Utils.printLog("Selected Type ${widget.selectedType}");
            final type = widget.selectedType?.trim();
            if (type != null && type.isNotEmpty) {
              final newValue = "$password#true";
              ref.read(dropdownProvider.notifier).addItem(type, newValue);

              if (mounted) {
                Utils.showToasts(
                  "${widget.header} successfully added.",
                  context,
                  ToastGravity.CENTER,
                );
                ref.read(newlyAddedDropdownValueProvider.notifier).state =
                    newValue;
                NavUtil.onBackPressed(context);
              }
            } else {
              if (mounted) {
                Utils.showToasts(
                  "Invalid dropdown type.",
                  context,
                  ToastGravity.CENTER,
                );
              }
            }
          } else {
            final response = await ref.read(
              updatePutApiProvider({
                'jsonData': _getJson(),
                'url': NetworkUrl.updateDropDownUrl,
              }).future,
            );

            final message = response.message?.isNotEmpty == true
                ? response.message
                : response.error;

            final type = widget.selectedType?.trim();
            if (type != null && type.isNotEmpty) {
              final newValue = "$password#true";
              ref.read(dropdownProvider.notifier).addItem(type, newValue);

              if (mounted && message != null && message.isNotEmpty) {
                Utils.showToasts(message, context, ToastGravity.CENTER);
                ref.read(newlyAddedDropdownValueProvider.notifier).state =
                    newValue;
                NavUtil.onBackPressed(context);
              }
            }
          }
        } catch (e) {
          if (mounted) {
            Utils.showToasts(
              StringsUtil.SOMETHING_WENT_WRONG,
              context,
              ToastGravity.CENTER,
            );
          }
        } finally {
          if (mounted) {
            setState(() => _isLoading = false);
          }
        }
      },
    );
  }

  Map<String, dynamic> _getJson() {
    final type = widget.selectedType?.trim();
    Utils.printLog("Selected Type $type");
    final password = _passwordController.text.trim();

    final newValue = "$password#true";

    return {
      "key": type,
      "oldValue": "${widget.selectedValue}#true",
      "newValue": newValue,
      "pumpId": petrolPumpId
    };
  }
}
