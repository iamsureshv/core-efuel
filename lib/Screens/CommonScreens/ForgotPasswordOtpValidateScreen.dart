import 'dart:async';
import 'package:efuelsoft/Screens/CommonScreens/forgot_password.dart';
import 'package:efuelsoft/Screens/CommonScreens/reset_password_screen.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class ForgetPasswordOtpValidationScreen extends ConsumerStatefulWidget {
  final String emailID;
  const ForgetPasswordOtpValidationScreen({super.key, required this.emailID});

  @override
  ConsumerState<ForgetPasswordOtpValidationScreen> createState() =>
      _ForgetPasswordOtpValidationScreenState();
}

class _ForgetPasswordOtpValidationScreenState
    extends ConsumerState<ForgetPasswordOtpValidationScreen> {
  final TextEditingController _otpController = TextEditingController();
  final StreamController<ErrorAnimationType> _errorController =
      StreamController<ErrorAnimationType>();
  bool _isLoading = false;
  String _currentText = "";

  @override
  void dispose() {
    _otpController.dispose();
    _errorController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: screenHeight,
        child: Stack(
          children: [
            _buildHeader(context, screenHeight),
            _buildFormCard(context),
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

  Widget _buildFormCard(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            decoration: AppStyles.loginContainer(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitleText(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildOtpTextField(context),
                SizedBox(height: Constant.CONTAINER_SIZE_10),
                _buildSubmitButton(context),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
                _buildResendLink(context),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
                _buildBackButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleText(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            "Verify Your Email",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "We have sent a 4-digit OTP to your ${widget.emailID}",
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

  Widget _buildOtpTextField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: PinCodeTextField(
        appContext: context,
        pastedTextStyle: const TextStyle(
          color: Constant.GREEN_PRIMARY,
          fontWeight: FontWeight.bold,
        ),
        length: 4,
        blinkWhenObscuring: true,
        animationType: AnimationType.fade,
        pinTheme: PinTheme(
          shape: PinCodeFieldShape.box,
          borderRadius: BorderRadius.circular(Constant.SIZE_05),
          borderWidth: Constant.SIZE_01,
          fieldHeight: Constant.PADDING_HEIGHT_50,
          fieldWidth: Constant.PADDING_HEIGHT_50,
          activeFillColor: Constant.WHITE_PRIMARY,
          inactiveFillColor: Constant.WHITE_PRIMARY,
          inactiveColor: Constant.BLACK_SECONDARY,
          selectedFillColor: Constant.grey,
        ),
        cursorColor: Constant.BLACK_PRIMARY,
        animationDuration: const Duration(milliseconds: 120),
        enableActiveFill: true,
        errorAnimationController: _errorController,
        controller: _otpController,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        onChanged: (value) => _currentText = value,
        beforeTextPaste: (text) => true,
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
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
        onPressed: _isLoading ? null : () => _handleOtpSubmit(context),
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

  Widget _buildBackButton(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: () {
          NavUtil.navigateToPushScreen(context, const ForgetPasswordScreen());
        },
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

  Widget _buildResendLink(BuildContext context) {
    final recognizer = TapGestureRecognizer()
      ..onTap = () => _handleResendOtp(context);

    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_25),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "Didn't receive the OTP? ",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
            TextSpan(
              text: "Resend OTP",
              recognizer: recognizer,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleOtpSubmit(BuildContext context) async {
    final otp = _otpController.text;
    final isValid = ref
        .read(addExpensesProvider.notifier)
        .validateCertificates(context, otp);

    if (!isValid) {
      Utils.showToasts("OTP cannot be empty", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    final params = {
      'jsonData': {},
      'url': "${NetworkUrl.validateOTPUrl}?emailId=${widget.emailID}&otp=$otp",
    };

    try {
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
          ForgetPasswordResetScreen(emailID: widget.emailID),
        );
      }
    } catch (e) {
      Utils.printLog("OTP Validation Failed: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResendOtp(BuildContext context) async {
    setState(() => _isLoading = true);

    final params = {
      'jsonData': {},
      'url': "${NetworkUrl.emailOTPUrl}?emailId=${widget.emailID}",
    };

    try {
      final response = await ref.read(createPostApiProvider(params).future);
      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message, context, ToastGravity.CENTER);
      }
    } catch (e) {
      Utils.printLog("Resend OTP Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
