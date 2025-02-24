import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * class RegisterationScreen

 * Copy right @Ksnalabs

 * */

class ForgetPasswordResetScreen extends ConsumerStatefulWidget {
  @override
  _ForgetPasswordResetScreenState createState() =>
      _ForgetPasswordResetScreenState();
}

class _ForgetPasswordResetScreenState
    extends ConsumerState<ForgetPasswordResetScreen> {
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
                                "Reset Password",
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
                                "Submits the new password",
                                style: AppStyles.placeholder(context),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Mobile Number / Email Field
                        Text(
                          "Enter Password",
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
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter New Password",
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
                          "Confirm Password",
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
                            hintText: "Repeat Password Again",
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
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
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
                                  context, LoginScreen());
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
 
//   final TextEditingController _confirmpasswordController =
//       TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();

//   String deviceID = "";

//   bool _validation = false;

//   bool networkAvailable = false;

//   final _formKey = GlobalKey<FormState>();

//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();

//     getDeviceToken();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final loginstate = ref.watch(loginNotifierProvider);
//     final registrationState = ref.watch(registerProvider);
//     final roleState = ref.watch(registerProvider);
//     var height = MediaQuery.of(context).size.height;
//     return CustomScaffold(
//       child: Form(
//         key: _formKey,
//         child: Container(
//           decoration: AppStyles.backgroundColor(),
//           height: MediaQuery.of(context).size.height,
//           child: Stack(
//             children: [
//               Column(
//                 children: [
//                   Utils.efuelLogo(context),
//                   Padding(
//                     padding: EdgeInsets.only(
//                         left: Constant.LABEL_TEXT_SIZE_24,
//                         bottom: Constant.SIZE_08),
//                     child: Align(
//                       alignment: Alignment.topLeft,
//                       child: Text(
//                         StringsUtil.RESET_PASSWORD,
//                         style: AppStyles.customStyle(
//                           Constant.CONTAINER_SIZE_28,
//                           Constant.black_colors,
//                           FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding: EdgeInsets.only(
//                         left: Constant.LABEL_TEXT_SIZE_24,
//                         bottom: Constant.SIZE_08),
//                     child: Align(
//                       alignment: Alignment.topLeft,
//                       child: Text(
//                         "Submit the new password",
//                         style: AppStyles.customStyle(
//                           Constant.CONTAINER_SIZE_14,
//                           Constant.black_colors,
//                           FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: Padding(
//                       padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//                       child: Stack(
//                         children: [
//                           Container(
//                             height:
//                                 MediaQuery.of(context).size.height * (3 / 4),
//                             decoration: AppStyles.genericBoxDecoration(),
//                             child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.center,
//                                 children: <Widget>[
//                                   SizedBox(
//                                     height: Constant.SIZE_HEIGHT_20,
//                                   ),
//                                   // Text(StringsUtil.LOGIN,
//                                   //     style: AppStyles.headingStyle(
//                                   //         Constant.LABEL_TEXT_SIZE_24)),
//                                   // SizedBox(
//                                   //   height: Constant.SIZE_10,
//                                   // ),
//                                   // Padding(
//                                   //   padding: EdgeInsets.only(
//                                   //       left: Constant.CONTAINER_SIZE_10),
//                                   //   child: Text(
//                                   //     StringsUtil.LOGINCONTINUE_TEXT,
//                                   //     style: GoogleFonts.workSans(
//                                   //       fontSize: Constant.CONTAINER_SIZE_16,
//                                   //       fontWeight: FontWeight.w400,
//                                   //       color: Constant.text_color,
//                                   //     ),
//                                   //   ),
//                                   // ),
//                                   SizedBox(
//                                     height: Constant.CONTAINER_SIZE_10,
//                                   ),
//                                   Padding(
//                                     padding: EdgeInsets.symmetric(
//                                         horizontal: Constant.SIZE_08),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.center,
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         SizedBox(
//                                             height: Constant.CONTAINER_SIZE_15),
                                        
                                        
//                                         Padding(
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Constant.CONTAINER_SIZE_16),
//                                           child: Container(
//                                             child: TextField(
//                                               scrollPadding: EdgeInsets.only(
//                                                   bottom: MediaQuery.of(context)
//                                                           .viewInsets
//                                                           .bottom *
//                                                       1.15),
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter
//                                                     .deny(StringsUtil
//                                                         .EMOJI_DENY_REGEX)
//                                               ],
//                                               controller: _passwordController,
//                                               textInputAction:
//                                                   TextInputAction.done,
//                                               keyboardType: TextInputType.text,
//                                               decoration: InputDecoration(
//                                                   suffixIcon: IconButton(
//                                                     icon: Icon(
//                                                       loginstate
//                                                               .isPasswordVisible
//                                                           ? Icons.visibility_off
//                                                           : Icons.visibility,
//                                                       color: Constant.grey,
//                                                     ),
//                                                     onPressed: () {
//                                                       ref
//                                                           .read(
//                                                               loginNotifierProvider)
//                                                           .togglePasswordVisibility();
//                                                     },
//                                                   ),
//                                                   border: AppStyles
//                                                       .textFieldOutlineDec(),
//                                                   hintText: StringsUtil
//                                                       .PASSWORD_HINT_TEXT,
//                                                   hintStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   labelText: StringsUtil
//                                                       .PASSWORD_LABEL_TEXT,
//                                                   labelStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   focusedBorder: AppStyles
//                                                       .focusOnlineBorder(),
//                                                   errorText:
//                                                       loginstate.passwordError,
//                                                   errorMaxLines: Constant.MAX_LINE_3,
//                                                   errorStyle:
//                                                       AppStyles.errorTextStyle(
//                                                           context)),
//                                               style: AppStyles.style(context),
//                                               obscureText:
//                                                   loginstate.isPasswordVisible
//                                                       ? false
//                                                       : true,
//                                               onChanged: (value) {
//                                                 ref
//                                                     .read(loginNotifierProvider)
//                                                     .setPassword(value);
//                                               },
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(
//                                             height: Constant.CONTAINER_SIZE_15),
//                                         Padding(
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Constant.CONTAINER_SIZE_16),
//                                           child: Container(
//                                             child: TextField(
//                                               scrollPadding: EdgeInsets.only(
//                                                   bottom: MediaQuery.of(context)
//                                                           .viewInsets
//                                                           .bottom *
//                                                       1.15),
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter
//                                                     .deny(StringsUtil
//                                                         .EMOJI_DENY_REGEX)
//                                               ],
//                                               controller:
//                                                   _confirmpasswordController,
//                                               textInputAction:
//                                                   TextInputAction.done,
//                                               keyboardType: TextInputType.text,
//                                               decoration: InputDecoration(
//                                                   // suffixIcon: IconButton(
//                                                   //   icon: Icon(
//                                                   //     loginstate
//                                                   //             .isPasswordVisible
//                                                   //         ? Icons.visibility_off
//                                                   //         : Icons.visibility,
//                                                   //     color: Constant.grey,
//                                                   //   ),
//                                                   //   onPressed: () {
//                                                   //     ref
//                                                   //         .read(
//                                                   //             loginNotifierProvider)
//                                                   //         .togglePasswordVisibility();
//                                                   //   },
//                                                   // ),
//                                                   border: AppStyles
//                                                       .textFieldOutlineDec(),
//                                                   hintText: StringsUtil
//                                                       .PASSWORD_CONFIRM_HINT_TEXT,
//                                                   hintStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   labelText: StringsUtil
//                                                       .CONFIRM_PASSWORD_LABEL_TEXT,
//                                                   labelStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   focusedBorder: AppStyles
//                                                       .focusOnlineBorder(),
//                                                   errorText:
//                                                       loginstate.passwordError,
//                                                   errorMaxLines: Constant.MAX_LINE_3,
//                                                   errorStyle:
//                                                       AppStyles.errorTextStyle(
//                                                           context)),
//                                               style: AppStyles.style(context),
//                                               obscureText: true,
//                                               onChanged: (value) {
//                                                 ref
//                                                     .read(loginNotifierProvider)
//                                                     .setPassword(value);
//                                               },
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(
//                                             height: height*0.04),
//                                         Padding(
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Constant.CONTAINER_SIZE_16),
//                                           child: ElevatedButton(
//                                             onPressed: () async {
//                                               _loginNetwork();
//                                             },
//                                             style: ElevatedButton.styleFrom(
//                                                 minimumSize: Size(
//                                                     double.infinity,
//                                                     Constant.CONTAINER_SIZE_45),
//                                                 padding: EdgeInsets.symmetric(
//                                                     vertical: Constant
//                                                         .CONTAINER_SIZE_10),
//                                                 shape: RoundedRectangleBorder(
//                                                   borderRadius:
//                                                       BorderRadius.circular(
//                                                           Constant.SIZE_08),
//                                                 ),
//                                                 backgroundColor: Constant.grey),
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 Text(StringsUtil.SUBMIT_TEXT,
//                                                     style: AppStyles
//                                                         .buttonTextStyle()),
//                                                 SizedBox(
//                                                     width: Constant
//                                                         .CONTAINER_SIZE_10),
                                                        
//                                               ],
//                                             ),
//                                           ),
//                                         ),
                                          
//                                       ],
//                                     ),
//                                   ),
//                                 ]),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               if (_isLoading) Utils.showCircleProgressBar()
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   /**
//    * This method is used to get the device id of the current device
//    * */

//   getDeviceToken() async {
//     final token = await Utils.getDeviceToken();
//     if (token != null) {
//       setState(() {
//         deviceID = token;
//       });
//     }
//   }

//   clearText() {
//     _passwordController.text = "";
//     _emailController.text = "";
//     _mobileController.text = '';
//     _confirmpasswordController.text = "";
//   }

//   _loginNetwork() async {
//     Utils.printLog(" ::: hello i am clicking on login button");
//     Utils.printLog("networkAvailable :::::::::::::: ${networkAvailable}");
//   }

//   void saveDataInSP(key, value) {
//     SharedPreferenceUtils.saveDataInSF(key, value);
//   }
// }
