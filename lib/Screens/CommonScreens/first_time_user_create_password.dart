import 'package:efuelsoft/common/app_imports.dart';

class FirstTimeUserCreatePassword extends ConsumerStatefulWidget {
  final String header;
  final int userId;
  final bool isInitialSetupComplete;
  final bool isFirstTime;
  final bool isEdit;
  final String? role;

  const FirstTimeUserCreatePassword(
      {super.key,
      required this.header,
      required this.isInitialSetupComplete,
      required this.isFirstTime,
      required this.isEdit,
      required this.role,
      required this.userId});

  @override
  ConsumerState<FirstTimeUserCreatePassword> createState() =>
      _FirstTimeUserCreatePasswordState();
}

class _FirstTimeUserCreatePasswordState
    extends ConsumerState<FirstTimeUserCreatePassword> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
            child: ColorLoader3(),
          )),
      ],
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

  Widget _buildPasswordFields(CommonFieldsValidationNotifier validationState) {
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Enter Password",
          placeholder: "Enter Password",
          errorText: validationState.firstFieldError,
          controller: _passwordController,
          obscureText: _obscurePassword,
          onChanged: (value) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setfirstField(value),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        CommonTextFieldWidget(
          header: "Confirm Password",
          placeholder: "Repeat Password Again",
          errorText: validationState.secondFieldError,
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          onChanged: (value) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setsecondField(value),
          onToggleObscureText: () {
            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
          },
          isPasswordField: true,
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
          StringsUtil.SUBMIT_TEXT,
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
    final confirmPassword = _confirmPasswordController.text.trim();

    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateTwoFiels(context, password, confirmPassword);

    if (!isValid) {
      Utils.showToasts(
          "Password fields cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    if (password != confirmPassword) {
      if (mounted) {
        Utils.showToasts(
          "Passwords do not match",
          context,
          ToastGravity.CENTER,
        );
      }
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Password Reset",
      message: "Are you sure you want to reset the password for this employee?",
      onConfirm: () async {
        final networkConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        setState(() => _isLoading = true);

        try {
          final params = {
            'jsonData': widget.isEdit
                ? _getResetPasswordJson()
                : _getChangePasswordJson(),
            'url': widget.isEdit
                ? NetworkUrl.resetPasswordUrl
                : NetworkUrl.setPasswordUrl,
          };

          final response = await ref.read(updatePutApiProvider(params).future);

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          if (mounted && message != null && message.isNotEmpty) {
            Utils.showToasts(message, context, ToastGravity.CENTER);

            if (statusCode == 200 && response.status != "erorr") {
              if (widget.isEdit) {
                NavUtil.onBackPressed(context);
              } else if (widget.role == "ADMIN" &&
                  widget.isInitialSetupComplete == false) {
                NavUtil.navigateToPushScreen(
                    context, const InitialSetupScreen());
              } else if (widget.role == "SUPER_ADMIN") {
                NavUtil.navigateToPushScreen(
                    context, const SuperAdminDashboardScreen());
              } else if (widget.role == "CUSTOMER_ATTENDANT") {
                NavUtil.navigateToPushScreen(
                    context, const CustomerAttendentDashboardScreen());
              } else {
                NavUtil.navigateToPushScreen(context, const DashboardScreen());
              }
              await SharedPreferenceUtils.saveDataInSF(
                  StringsUtil.ISFIRSTTIME, true);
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

  Map<String, dynamic> _getChangePasswordJson() {
    return {
      "userId": widget.userId,
      "newPassword": _passwordController.text,
      "confirmPassword": _confirmPasswordController.text
    };
  }

  Map<String, dynamic> _getResetPasswordJson() {
    return {
      "userId": widget.userId,
      "newPassword": _passwordController.text,
      "confirmNewPassword": _confirmPasswordController.text
    };
  }
}
