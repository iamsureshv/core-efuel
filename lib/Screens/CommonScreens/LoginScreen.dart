import 'package:efuelsoft/Screens/CommonScreens/ForgotPassword.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/Screens/setup/initials_setup.dart';
import 'package:efuelsoft/provider/LoginProvider/login_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

/**
 * class LoginScreen

 * Copy right @Ksnalabs
 * This is the second screen after successful registration of user. Which will validate the credentials of registered user .
 */

class LoginScreen extends ConsumerStatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  bool _isloading = false;
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight,
        child: Stack(
          children: [
            Container(
              height: screenHeight * 0.5,
              width: double.infinity,
              padding: EdgeInsets.only(top: screenHeight * 0.08),
              decoration: const BoxDecoration(
                color: Constant.GREEN_PRIMARY,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Text(
                "Logo",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w700,
                  Constant.CONTAINER_SIZE_18,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  // Prevents overflow
                  // keyboardDismissBehavior:
                  //     ScrollViewKeyboardDismissBehavior.,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 24),
                    decoration: AppStyles.loginContainer(context),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Text(
                                "Welcome",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  FontWeight.w700,
                                  Constant.CONTAINER_SIZE_24,
                                ),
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
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          controller: _phoneNumberController,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(
                                StringsUtil.EMOJI_DENY_REGEX)
                          ],
                          keyboardType: TextInputType.visiblePassword,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Mobile Number",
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
                        const SizedBox(height: 15),

                        // Password Field
                        Text(
                          "Password",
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
                          controller: _passwordController,
                          keyboardType: TextInputType
                              .visiblePassword, // Removes language switcher
                          enableSuggestions: false, // Disable suggestions
                          autocorrect: false, // Disable autocorrect
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Password",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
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
                              style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF007A4D),
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_14),
                              // style: AppStyles.forgotPasswordText(context),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Login Button
                        _isloading
                            ? Center(child: ColorLoader3())
                            : SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Constant.GREEN_PRIMARY,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () async {
                                    // showModalBottomSheet(
                                    //   context: context,
                                    //   backgroundColor: Constant.WHITE_PRIMARY,
                                    //   isScrollControlled: true,
                                    //   shape: const RoundedRectangleBorder(
                                    //     borderRadius: BorderRadius.vertical(
                                    //         top: Radius.circular(24)),
                                    //   ),
                                    //   builder: (context) =>
                                    // //       const PasswordResetSheet(),
                                    // // );

                                    // if (_phoneNumberController.text == "123456") {
                                    //     await SharedPreferenceUtils.saveDataInSF('ROLE', StringsUtil.ADMIN);
                                    //   NavUtil.navigateToPushScreen(
                                    //       context, DashboardScreen());
                                    // } else {
                                    //      await SharedPreferenceUtils.saveDataInSF('ROLE',"CUSTOMERATTEDANT");
                                    //   NavUtil.navigateToPushScreen(context,
                                    //       CustomerAttendentDashboardScreen());
                                    // }

                                    _handleLogin();
                                  },
                                  child: Text(
                                    "Login",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.WHITE_PRIMARY,
                                      Constant.FONT_WEIGHT_600,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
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

  Future<void> _handleLogin() async {
    // setState({
    //   _isloading=true;
    // });
    FocusScope.of(context).unfocus();
    try {
      setState(() {
        _isloading = true;
      });
      final responseData = await ref.read(loginDetailProvider(LoginUser(
        email: _phoneNumberController.text,
        password: _passwordController.text,
      )).future);
      Utils.printLog("responseData: $responseData");
      if (responseData != null &&
          responseData.token != null &&
          responseData.token!.isNotEmpty) {
        // await _saveUserData(responseData);
        // for (String role in responseData.roles!) {
        //   Utils.navigateToDashboard(role, context);
        // }
        await SharedPreferenceUtils.saveDataInSF(
            'PETROLPUMPID', responseData.petrolpumpId);
        await SharedPreferenceUtils.saveDataInSF('USERID', responseData.userId);
        if (responseData.role == "ADMIN" || responseData.role == "MANAGER") {
          NavUtil.navigateToPushScreen(context, DashboardScreen());
        } else if (responseData.role == "CUSTOMER_ATTENDANT") {
          NavUtil.navigateToPushScreen(
              context, CustomerAttendentDashboardScreen());
        }
        setState(() {
          _isloading = false;
        });
        Utils.showToast(responseData.message!);
      } else {
        setState(() {
          _isloading = false;
        });
        Utils.showToast(responseData?.message ?? "Login failed");
      }
    } catch (e) {
      FocusScope.of(context).unfocus();
      Utils.printLog('Error in Login: $e');
      Utils.showToast(e.toString());
    } finally {
      setState(() {
        _isloading = false;
      });
    }
  }
}

class PasswordResetSheet extends StatefulWidget {
  const PasswordResetSheet({super.key});

  @override
  State<PasswordResetSheet> createState() => _PasswordResetSheetState();
}

class _PasswordResetSheetState extends State<PasswordResetSheet> {
  bool _obscurePassword = true;
  bool _isPasswordVisible = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You've successfully logged in. Now set a new password to secure your account",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            const SizedBox(height: 20),

            // Enter Password

            Text(
              "Enter Password",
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
                FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
              ],
              keyboardType:
                  TextInputType.visiblePassword, // Removes language switcher
              enableSuggestions: false, // Disable suggestions
              autocorrect: false, // Disable autocorrect
              obscureText: !_obscurePassword,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                hintText: "Enter New Password",
                hintStyle: AppStyles.customTextStyle(
                  context,
                  const Color(0xFFC6C6C6),
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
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
                    color: Color(0xFF007A4D), // Green Border when focused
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
                    _obscurePassword
                        ? ImageAndSvgUtils.EYE_OPEN_SVG
                        : ImageAndSvgUtils.EYE_CLOSE_SVG,
                    color: Color(0xFF666666),
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Confirm Password",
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
                FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
              ],
              keyboardType:
                  TextInputType.visiblePassword, // Removes language switcher
              enableSuggestions: false, // Disable suggestions
              autocorrect: false, // Disable autocorrect
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                hintText: "Repeat Password Again",
                hintStyle: AppStyles.customTextStyle(
                  context,
                  const Color(0xFFC6C6C6),
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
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
                    color: Color(0xFF007A4D), // Green Border when focused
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
            const SizedBox(height: 24),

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
                  NavUtil.navigateToPushScreen(context, InitialSetupScreen());
                },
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
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
