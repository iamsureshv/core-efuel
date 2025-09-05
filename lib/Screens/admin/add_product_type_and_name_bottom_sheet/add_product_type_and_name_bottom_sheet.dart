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
  int petrolPumpId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    _passwordController.text = widget.selectedValue ?? "";
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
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

  Widget _buildPasswordFields() {
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "",
          placeholder: StringsUtil.ENTER_TEXT,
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
      title: widget.isEdit ? "Confirm Updation" : "Confirm Addition",
      message: widget.isEdit
          ? "Are you sure you want to update this${widget.header.replaceAll('Edit', '')}?"
          : "Are you sure you want to add this${widget.header.replaceAll('Add', '')}?",
      onConfirm: () async {
        setState(() => _isLoading = true);
        final networkConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }
        try {
          if (!widget.isEdit) {
            Utils.printLog("Selected Type ${widget.selectedType}");
            final type = widget.selectedType?.trim();
            if (type != null && type.isNotEmpty) {
              final newValue = "$password#true";
              ref.read(dropdownProvider.notifier).addItem(type, newValue);
              if (mounted) {
                Utils.showToasts(
                  "${widget.header.replaceAll('Add', '').replaceAll("*", '').replaceAll("Custom", '')} successfully added.",
                  context,
                  ToastGravity.CENTER,
                );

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
            // final response = await ref.read(
            //   updatePutApiProvider({
            //     'jsonData': _getJson(),
            //     'url': NetworkUrl.updateDropDownUrl,
            //   }).future,
            // );

            final response = await ref.read(
              updatePutApiProvider({
                'jsonData': _getJson(),
                'url': NetworkUrl.updateDropDownUrl,
              }).future,
            );

            final message = (response.message?.isNotEmpty ?? false)
                ? response.message
                : response.error;

            final statusCode = response.statusCode ?? 500;

            if (!mounted) return;

            final type = widget.selectedType?.trim();
            if (type != null && type.isNotEmpty) {
              final newValue = "$password#true";
              ref
                  .read(dropdownProvider.notifier)
                  .updateItem(type, widget.selectedValue!, newValue);

              if (statusCode == 200) {
                Utils.showToasts(
                  message ?? "Updated successfully",
                  context,
                  ToastGravity.CENTER,
                );
                NavUtil.onBackPressed(context);
              } else if (message!.trim() ==
                  "Old value is currently in use and cannot be renamed.") {
                Utils.showToasts(
                    "Updated Successfully", context, ToastGravity.CENTER);
                NavUtil.onBackPressed(context);
              } else {
                Utils.showToasts(
                    "Updated Successfully", context, ToastGravity.CENTER);
                NavUtil.onBackPressed(context);
              }
            }

            setState(() => _isLoading = false);

            // final message = response.message?.isNotEmpty == true
            //     ? response.message
            //     : response.error;

            // final type = widget.selectedType?.trim();
            // if (type != null && type.isNotEmpty) {
            //   final newValue = "$password#true";
            //   ref
            //       .read(dropdownProvider.notifier)
            //       .updateItem(type, widget.selectedValue!, newValue);

            //   if (mounted && message != null && message.isNotEmpty) {

            //   }
            // }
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
