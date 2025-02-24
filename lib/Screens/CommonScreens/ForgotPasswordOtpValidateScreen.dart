import 'dart:async';

import 'package:efuelsoft/Screens/CommonScreens/ForgotPassword.dart';
import 'package:efuelsoft/Screens/CommonScreens/reset_password_screen.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class ForgetPasswordOtpValidationScreen extends ConsumerStatefulWidget {
  const ForgetPasswordOtpValidationScreen({super.key});

  @override
  ForgetPasswordOtpValidationScreenstate createState() =>
      ForgetPasswordOtpValidationScreenstate();
}

class ForgetPasswordOtpValidationScreenstate
    extends ConsumerState<ForgetPasswordOtpValidationScreen> {
  bool _isPasswordVisible = false;

  String deviceID = "";
  TextEditingController textEditingController = TextEditingController();
  bool networkAvailable = false;
  final TextEditingController _usernameController = TextEditingController();
  bool _isLoading = false;
  OutlineInputBorder? _outlineInputBorder;
  bool _validation = false;
  String currentText = "";
  final formKey = GlobalKey<FormState>();
  StreamController<ErrorAnimationType>? errorController;
  @override
  void initState() {
    super.initState();
    errorController = StreamController<ErrorAnimationType>();
    // getDeviceDToken();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300), // Smooth transition
        curve: Curves.easeInOut, // Smooth animation curve
        // padding: EdgeInsets.only(
        //     bottom: keyboardHeight), // Adjust on keyboard open
        height: screenHeight,
        child: Stack(
          children: [
            // Green Background Container (Takes Half Screen Height)
            Container(
              height: screenHeight * 0.5,
              padding: EdgeInsets.only(bottom: screenHeight * 0.23),
              decoration: const BoxDecoration(
                color: Color(0xFF007A4D), // Green color
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Center(
                child: Text(
                  "Logo",
                  style: AppStyles.whiteHeadText(context),
                ),
              ),
            ),

            // Positioned White Card in the Center
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: AppStyles.loginContainer(context),
                    child: Column(
                      mainAxisSize: MainAxisSize.min, // Keep height minimal
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Text(
                                "Verify Your Email",
                                style: AppStyles.textHeaderStyle(context),
                                //  TextStyle(
                                //   fontFamily: 'Outfit',
                                //   fontSize: 24,
                                //   color: Color(0xFF333333),
                                //   fontWeight: FontWeight.w700,
                                // ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                "We have sent a 4-digit OTP to your XXXXweq@gmail.com",
                                style: AppStyles.placeholder(context),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mobile Number / Email Field
                        // Text(
                        //   "Email",
                        //   style: AppStyles.textStyle(context),
                        // ),
                        // const SizedBox(height: 5),

                        //   Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 25,
                        //   ),
                        //   child: PinCodeTextField(
                        //     appContext: context,
                        //     pastedTextStyle: TextStyle(
                        //       color: Colors.green.shade600,
                        //       fontWeight: FontWeight.bold,
                        //     ),
                        //     length: 4,
                        //     blinkWhenObscuring: true,
                        //     animationType: AnimationType.fade,
                        //     pinTheme: PinTheme(
                        //       shape: PinCodeFieldShape.box,
                        //       borderRadius:
                        //           BorderRadius.circular(Constant.SIZE_05),
                        //       fieldHeight: Constant.CONTAINER_SIZE_50,
                        //       fieldWidth: Constant.CONTAINER_SIZE_40,
                        //       activeFillColor: Colors.white,
                        //       inactiveFillColor: const Color(0xFFEFEDED),
                        //       inactiveColor:
                        //           const Color.fromARGB(255, 44, 44, 44),
                        //       selectedFillColor: Colors.grey,
                        //     ),
                        //     cursorColor: Colors.black,
                        //     animationDuration: const Duration(milliseconds: 120),
                        //     enableActiveFill: true,
                        //     errorAnimationController: errorController,
                        //     controller: _usernameController,
                        //     keyboardType: TextInputType.number,
                        //     inputFormatters: [
                        //       FilteringTextInputFormatter.digitsOnly,
                        //       LengthLimitingTextInputFormatter(4),
                        //     ],
                        //     boxShadows: const [
                        //       BoxShadow(
                        //         offset: Offset(0, 1),
                        //         color: Colors.black12,
                        //         blurRadius: 10,
                        //       )
                        //     ],
                        //     onCompleted: (v) {
                        //       debugPrint("Completed");
                        //     },
                        //     onChanged: (value) {
                        //       debugPrint(value);
                        //       setState(() {
                        //         currentText = value;
                        //       });
                        //     },
                        //     beforeTextPaste: (text) {
                        //       debugPrint("Allowing to paste $text");
                        //       return true;
                        //     },
                        //   ),
                        // ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: PinCodeTextField(
                            appContext: context,
                            pastedTextStyle: TextStyle(
                              color: Constant.green700,
                              fontWeight: FontWeight.bold,
                            ),
                            length: Constant.MAX_LINE_4,
                            blinkWhenObscuring: true,
                            animationType: AnimationType.fade,
                            pinTheme: PinTheme(
                              shape: PinCodeFieldShape.box,
                              borderRadius:
                                  BorderRadius.circular(Constant.SIZE_05),
                              borderWidth: Constant.SIZE_01,
                              fieldHeight: Constant.PADDING_HEIGHT_50,
                              fieldWidth: Constant.PADDING_HEIGHT_50,
                              activeFillColor: Constant.white,
                              inactiveFillColor: Constant.pinBoxinactivefill,
                              inactiveColor: Constant.pinBox,
                              selectedFillColor: Constant.grey,
                            ),
                            cursorColor: Constant.black,
                            animationDuration: Duration(milliseconds: 120),
                            enableActiveFill: true,
                            errorAnimationController: errorController,
                            controller: _usernameController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(
                                  Constant.MAX_LINE_6),
                            ],
                            onCompleted: (v) {
                              debugPrint("Completed");
                              NavUtil.navigateToPushScreen(
                                  context, ForgetPasswordResetScreen());
                            },
                            onChanged: (value) {
                              debugPrint(value);
                              setState(() {
                                currentText = value;
                              });
                            },
                            beforeTextPaste: (text) {
                              debugPrint("Allowing to paste $text");
                              return true;
                            },
                          ),
                        ),

                        const SizedBox(height: 5),

                        ////////////////////////////////////
                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF007A4D),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              NavUtil.navigateToPushScreen(
                                  context, ForgetPasswordResetScreen());
                              // Login Logic
                            },
                            child: Text(
                              "Submit",
                              style: AppStyles.whiteSubText(context),
                              // TextStyle(
                              //   fontFamily: 'Outfit',
                              //   fontSize: 16,
                              //   fontWeight: FontWeight.bold,
                              //   color: Colors.white,
                              // ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        buildRegisterLink(context),
                        const SizedBox(height: 15),

                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: () {
                              NavUtil.navigateToPushScreen(
                                  context, ForgetPasswordScreen());
                            },
                            child: Text(
                              "Back",
                              style: AppStyles.forgotPasswordText(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /**
   * This widget method is used to show Register message in the Ui
   * */
  Widget buildRegisterLink(context) {
    final tapGestureRecognizer = TapGestureRecognizer()
      ..onTap = () {
        // NavUtil.navigateToPushScreen(context, const EmailVerificationScreen());
      };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_25),
      alignment: Alignment.center,
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
                text: "Didn't receive the OTP? ",
                style: AppStyles.textStyle(context)),
            TextSpan(
              text: "Resend OTP",
              style: AppStyles.forgotPasswordText(context),
              recognizer: tapGestureRecognizer,
            ),
          ],
        ),
      ),
    );
  }
}
