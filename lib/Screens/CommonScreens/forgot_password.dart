import 'package:efuelsoft/Screens/CommonScreens/ForgotPasswordOtpValidateScreen.dart';
import 'package:efuelsoft/Screens/CommonScreens/login_screen.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ForgetPasswordScreen extends ConsumerStatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  ForgetPasswordScreenState createState() => ForgetPasswordScreenState();
}

class ForgetPasswordScreenState extends ConsumerState<ForgetPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: screenHeight,
        curve: Curves.easeInOut,
        child: Stack(
          children: [
            _buildHeader(context, screenHeight),
            _buildFormCard(context, validationState),
            if (_isLoading) Positioned.fill(child: ColorLoader3()),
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

  Widget _buildFormCard(BuildContext context, dynamic validationState) {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_15),
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            width: double.infinity,
            decoration: AppStyles.loginContainer(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildEmailField(context, validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_25),
                _buildSendOtpButton(context),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
                _buildBackButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            "Forgot password",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          SizedBox(height: Constant.SIZE_05),
          Text(
            "Sends an OTP to the company email entered for password recovery",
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

  Widget _buildEmailField(BuildContext context, dynamic validationState) {
    return CommonTextFieldWidget(
      header: "Email*",
      placeholder: "Enter Your Email ID",
      errorText: validationState.totalAmountError,
      controller: emailController,
      onChanged: (value) =>
          ref.read(addExpensesProvider.notifier).setTotalAmount(value),
    );
  }

  Widget _buildSendOtpButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_50,
      child: ElevatedButton(
        onPressed: () => _handleSendOtp(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
        ),
        child: Text(
          "Send Otp",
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

  Widget _buildBackButton(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: () => NavUtil.navigateToPushScreen(
          context,
          const LoginScreen(),
        ),
        child: Text(
          "Back",
          style: AppStyles.customTextStyle(
            context,
            Constant.GREEN_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  Future<void> _handleSendOtp(BuildContext context) async {
    final email = emailController.text.trim();
    final provider = ref.read(addExpensesProvider.notifier);

    if (provider.validateCertificates(context, email)) {
      setState(() => _isLoading = true);

      try {
        final params = {
          'jsonData': {},
          'url': "${NetworkUrl.emailOTPUrl}?emailId=$email",
        };

        final response = await ref.read(createPostApiProvider(params).future);

        if (!mounted) return;

        final isSuccess = response.message?.isNotEmpty == true;
        final message = isSuccess ? response.message : response.error;

        Utils.showToasts(
          message ?? 'Something went wrong',
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );

        setState(() => _isLoading = false);

        if (isSuccess) {
          NavUtil.navigateToPushScreen(
            // ignore: use_build_context_synchronously
            context,
            ForgetPasswordOtpValidationScreen(emailID: email),
          );
        }
      } catch (e) {
        Utils.printLog("OTP Send Error: $e");
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      Utils.showToasts("Email cannot be empty", context, ToastGravity.CENTER);
    }
  }
}
