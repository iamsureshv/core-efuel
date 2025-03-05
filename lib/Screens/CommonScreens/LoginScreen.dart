import 'package:efuelsoft/Screens/CommonScreens/ForgotPassword.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

/**
 * class LoginScreen

 * Copy right @Ksnalabs
 * This is the second screen after successful registration of user. Which will validate the credentials of registered user .
 */

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();

  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300), // Smooth transition
        curve: Curves.easeInOut, // Smooth animation curve

        height: screenHeight,
        child: Stack(
          children: [
            // Green Background Container (Takes Half Screen Height)
            Container(
              height: screenHeight * 0.5,
              padding: EdgeInsets.only(bottom: screenHeight * 0.23),
              decoration: const BoxDecoration(
                color: Constant.GREEN_PRIMARY,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 35, horizontal: 24),
                    decoration: AppStyles.loginContainer(context),
                    child: Column(
                      mainAxisSize: MainAxisSize.min, // Keep height minimal
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Text(
                                "Welcome",
                                style: AppStyles.textHeaderStyle(context),
                              ),
                              SizedBox(height: 5),
                              SizedBox(
                                width: 430,
                                child: Text(
                                  "Log in to complete the setup and explore the features.",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Color(0xFF666666),
                                    FontWeight.w400,
                                    14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mobile Number / Email Field
                        Text(
                          "Mobile Number / Email",
                          style: AppStyles.textStyle(context),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          controller: _phoneNumberController,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                                StringsUtil.EMOJI_DENY_REGEX)
                          ],
                          keyboardType: TextInputType
                              .visiblePassword, // Removes language switcher
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Mobile Number",
                            hintStyle: AppStyles.placeholder(context),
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
                        const SizedBox(height: 15),

                        // Password Field
                        Text(
                          "Password",
                          style: AppStyles.textStyle(context),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                                StringsUtil.EMOJI_DENY_REGEX)
                          ],
                          keyboardType: TextInputType
                              .visiblePassword, // Removes language switcher
                          enableSuggestions: false, // Disable suggestions
                          autocorrect: false, // Disable autocorrect
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Password",
                            hintStyle: AppStyles.placeholder(context),
                            filled: true,
                            fillColor: Colors.white,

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
                                width: 1.5, // Slightly thicker on focus
                              ),
                            ),

                            // Enabled Border (Normal state)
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

                            suffixIcon: IconButton(
                              icon: SvgPicture.asset(
                                _isPasswordVisible
                                    ? ImageAndSvgUtils.EYE_OPEN_SVG
                                    : ImageAndSvgUtils.EYE_CLOSE_SVG,
                                color: Color(0xFF666666),
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                          ),
                        ),

                        // Forgot Password Link
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              NavUtil.navigateToPushScreen(
                                  context, ForgetPasswordScreen());
                            },
                            child: Text(
                              "Forgot Password?",
                              style: AppStyles.forgotPasswordText(context),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Constant.GREEN_PRIMARY,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (_phoneNumberController.text == "123456") {
                                NavUtil.navigateToPushScreen(
                                    context, DashboardScreen());
                              } else {
                                NavUtil.navigateToPushScreen(context,
                                    CustomerAttendentDashboardScreen());
                              }
                            },
                            child: Text(
                              "Login",
                              style: AppStyles.whiteSubText(context),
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
