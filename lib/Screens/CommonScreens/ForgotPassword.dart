import 'package:efuelsoft/Screens/CommonScreens/ForgotPasswordOtpValidateScreen.dart';
import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**


 * Copy right @Ksnalabs

 * */

class ForgetPasswordScreen extends ConsumerStatefulWidget {
  @override
  ForgetPasswordScreenState createState() => ForgetPasswordScreenState();
}

class ForgetPasswordScreenState extends ConsumerState<ForgetPasswordScreen> {
  bool _isPasswordVisible = false;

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
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    FontWeight.w700,
                    Constant.CONTAINER_SIZE_18,
                  ),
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
                                "Forgot password",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  FontWeight.w700,
                                  Constant.CONTAINER_SIZE_24,
                                ),
                                //  TextStyle(
                                //   fontFamily: 'Outfit',
                                //   fontSize: 24,
                                //   color: Constant.BLACK_PRIMARY,
                                //   fontWeight: FontWeight.w700,
                                // ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                "Sends an OTP to the company email entered for password recovery",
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
                        ),
                        const SizedBox(height: 20),

                        // Mobile Number / Email Field
                        Text(
                          "Email",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                                StringsUtil.EMOJI_DENY_REGEX)
                          ],
                          keyboardType: TextInputType
                              .visiblePassword, // Removes language switcher
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Your Email ID",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            // Default Border
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.3, // Reduce border width here
                              ),
                            ),

                            // Focused Border (When clicked)
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(
                                    0xFF007A4D), // Green Border when focused
                                width: 1.5,
                              ),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.2, // Reduced width
                              ),
                            ),

                            // Error Border
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red, // Error color
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),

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
                                  context, ForgetPasswordOtpValidationScreen());
                              // Login Logic
                            },
                            child: Text(
                              "Send Otp",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_16,
                              ),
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

                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: () {
                              NavUtil.navigateToPushScreen(
                                  context, LoginScreen());
                            },
                            child: Text(
                              "Back",
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF007A4D),
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_14),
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
}
