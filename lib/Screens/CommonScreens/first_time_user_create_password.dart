import 'package:efuelsoft/common/app_imports.dart';

class FirstTimeUserCreatePassword extends ConsumerStatefulWidget {
  final String header;
  final int userId;
  final bool isSubscribed;
  final bool isFirstTime;
  final String? role;

  const FirstTimeUserCreatePassword(
      {super.key,
      required this.header,
      required this.isSubscribed,
      required this.isFirstTime,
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
            height: Constant.CONTAINER_SIZE_320,
            child: Center(child: ColorLoader3()),
          )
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

  Widget _buildPasswordFields() {
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Enter Password",
          placeholder: "Enter Password",
          errorText: null,
          controller: _passwordController,
          obscureText: _obscurePassword,
          onChanged: (_) {},
          onToggleObscureText: () {
            setState(() => _obscurePassword = !_obscurePassword);
          },
          isPasswordField: true,
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        CommonTextFieldWidget(
          header: "Confirm Password",
          placeholder: "Repeat Password Again",
          errorText: null,
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          onChanged: (_) {},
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
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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
    FocusScope.of(context).unfocus();

    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      if (mounted) {
        Utils.showToasts(
          "Password fields cannot be empty",
          context,
          ToastGravity.CENTER,
        );
      }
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

    setState(() => _isLoading = true);

    try {
      final response = await ref.read(
        updatePutApiProvider({
          'jsonData': _getResetPasswordJson(),
          'url': NetworkUrl.setPasswordUrl,
        }).future,
      );

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (mounted && message != null && message.isNotEmpty) {
        Utils.showToasts(message, context, ToastGravity.CENTER);

        if (widget.role == "ADMIN" && !widget.isSubscribed) {
          NavUtil.navigateToPushScreen(context, const InitialSetupScreen());
        } else {
          NavUtil.navigateToPushScreen(context, const DashboardScreen());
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
  }

  Map<String, dynamic> _getResetPasswordJson() {
    return {
      "userId": widget.userId,
      "newPassword": _passwordController.text,
      "confirmNewPassword": _confirmPasswordController.text,
    };
  }
}
