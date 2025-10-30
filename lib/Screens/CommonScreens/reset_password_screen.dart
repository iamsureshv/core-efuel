import 'package:efuelsoft/common/app_imports.dart';

class ForgetPasswordResetScreen extends ConsumerStatefulWidget {
  final String emailID;

  const ForgetPasswordResetScreen({super.key, required this.emailID});

  @override
  ForgetPasswordResetScreenState createState() =>
      ForgetPasswordResetScreenState();
}

class ForgetPasswordResetScreenState
    extends ConsumerState<ForgetPasswordResetScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight,
        child: Stack(
          children: [
            _buildHeader(context, screenHeight),
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: buildFormCard(context),
                ),
              ),
            ),
            if (_isLoading) const Positioned.fill(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double screenHeight) {
    return Container(
      height: screenHeight * 0.5,
      width: double.infinity,
      padding: EdgeInsets.only(bottom: screenHeight * 0.20),
      decoration: BoxDecoration(
        color: Constant.GREEN_PRIMARY,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Constant.CONTAINER_SIZE_15),
          bottomRight: Radius.circular(Constant.CONTAINER_SIZE_15),
        ),
      ),
      child: Center(
        child: SvgPicture.asset(
          ImageAndSvgUtils.LOGO_IMG_SVG,
          height: Constant.CONTAINER_SIZE_50,
        ),
      ),
    );
  }

  Widget buildFormCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppStyles.loginContainer(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTitle(context),
          const SizedBox(height: 20),
          CommonTextFieldWidget(
            header: "Enter Password*",
            placeholder: "Enter New Password",
            controller: _passwordController,
            onChanged: (value) {},
            obscureText: true,
          ),
          const SizedBox(height: 15),
          CommonTextFieldWidget(
            header: "Confirm Password*",
            placeholder: "Repeat Password Again",
            controller: _confirmPasswordController,
            onChanged: (value) {},
            obscureText: true,
          ),
          const SizedBox(height: 25),
          buildSubmitButton(context),
        ],
      ),
    );
  }

  Widget buildTitle(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            "Reset Password",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Submits the new password",
            style: AppStyles.customTextStyle(
              context,
              Constant.GREYISH_BLUE,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: _isLoading ? null : () => _handleSubmit(context),
        child: Text(
          "Submit",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit(BuildContext context) async {
    FocusScope.of(context).requestFocus(FocusNode());

    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password.isEmpty || confirmPassword.isEmpty) {
      Utils.showToasts(
          "Password fields cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    if (password != confirmPassword) {
      Utils.showToasts("Passwords do not match", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    try {
      ref.invalidate(updatePutApiProvider);
      final params = {
        'jsonData': getResetPasswordJson(password, confirmPassword),
        'url': NetworkUrl.resetPasswordUrl,
      };

      final response = await ref.read(updatePutApiProvider(params).future);
      if (!mounted) return;

      final isSuccess = response.message?.isNotEmpty == true;
      final message = isSuccess ? response.message : response.error;

      Utils.showToasts(
        message ?? StringsUtil.SOMETHING_WENT_WRONG,
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );

      setState(() => _isLoading = false);

      if (isSuccess) {
        // ignore: use_build_context_synchronously
        NavUtil.clearAndNavigateTo(context, const LoginScreen());
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      Utils.showToasts(
          StringsUtil.SOMETHING_WENT_WRONG, context, ToastGravity.CENTER);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> getResetPasswordJson(
      String newPassword, String confirmPassword) {
    return {
      "emailId": widget.emailID,
      "newPassword": newPassword,
      "confirmNewPassword": confirmPassword,
    };
  }
}
