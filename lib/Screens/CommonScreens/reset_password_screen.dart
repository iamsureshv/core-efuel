import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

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
            buildHeader(context, screenHeight),
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: buildFormCard(context),
                ),
              ),
            ),
            if (_isLoading) Positioned.fill(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  Widget buildHeader(BuildContext context, double screenHeight) {
    return Container(
      height: screenHeight * 0.5,
      width: double.infinity,
      padding: EdgeInsets.only(bottom: screenHeight * 0.09),
      decoration: const BoxDecoration(
        color: Constant.GREEN_PRIMARY,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Center(
        child: SizedBox(
          height: 100,
          width: 200,
          child: Image.asset(
            ImageAndSvgUtils.LOGO_IMG,
            fit: BoxFit.contain,
          ),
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
              FontWeight.w700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Submits the new password",
            style: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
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
          backgroundColor: const Color(0xFF007A4D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: _isLoading ? null : () => _handleSubmit(context),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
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
      final params = {
        'jsonData': getResetPasswordJson(password, confirmPassword),
        'url': NetworkUrl.resetPasswordUrl,
      };

      final response = await ref.read(updatePutApiProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        Utils.showToasts(message, context, ToastGravity.CENTER);
        if (mounted) {
          NavUtil.navigateToPushScreen(context, LoginScreen());
        }
      }
    } catch (e) {
      Utils.showToasts("Something went wrong", context, ToastGravity.CENTER);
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
