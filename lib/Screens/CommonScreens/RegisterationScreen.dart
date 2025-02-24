// import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
// import 'package:efuelsoft/provider/common_Provider/LoginProvider/login_provider.dart';
// import 'package:efuelsoft/provider/common_Provider/RegisterProvider/register_provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/custom_scaffold.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// /**
//  * class RegisterationScreen

//  * Copy right @Ksnalabs

//  * */

// class RegisterationScreen extends ConsumerStatefulWidget {
//   @override
//   _RegistrationScreenState createState() => _RegistrationScreenState();
// }

// class _RegistrationScreenState extends ConsumerState<RegisterationScreen> {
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
//           // decoration: AppStyles.backgroundColor(),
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
//                         StringsUtil.CREATE_AN_ACCOUNT,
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
//                         StringsUtil.CREATE_AN_ACCOUNT_TEXT,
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
//                             // decoration: AppStyles.genericBoxDecoration(),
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
//                                             child: TextFormField(
//                                               scrollPadding: EdgeInsets.only(
//                                                   bottom: MediaQuery.of(context)
//                                                           .viewInsets
//                                                           .bottom *
//                                                       1.15),
//                                               controller: _mobileController,
//                                               maxLength: Constant.MAX_LINE_31,
//                                               style: AppStyles.style(context),
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter
//                                                     .deny(StringsUtil
//                                                         .EMOJI_DENY_REGEX),
//                                                 FilteringTextInputFormatter
//                                                     .digitsOnly
//                                               ],
//                                               textInputAction:
//                                                   TextInputAction.next,
//                                               keyboardType:
//                                                   TextInputType.number,
//                                               decoration: InputDecoration(
//                                                   border: AppStyles
//                                                       .textFieldOutlineDec(),
//                                                   hintText: StringsUtil
//                                                       .MOBILE_HINT_TEXT,
//                                                   fillColor: Constant.white,
//                                                   focusColor: Constant.white,
//                                                   counter: const Offstage(),
//                                                   focusedBorder: AppStyles
//                                                       .focusOnlineBorder(),
//                                                   labelText:
//                                                       StringsUtil.MOBILE_TITLE,
//                                                   hintStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   labelStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   errorText: registrationState
//                                                       .mobileError,
//                                                   errorStyle:
//                                                       AppStyles.errorTextStyle(
//                                                           context)),
//                                               onChanged: (value) {
//                                                 ref
//                                                     .read(loginNotifierProvider)
//                                                     .setName(value);
//                                               },
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(height: Constant.SIZE_10),
//                                         Padding(
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Constant.CONTAINER_SIZE_16),
//                                           child: Container(
//                                             child: TextFormField(
//                                               scrollPadding: EdgeInsets.only(
//                                                   bottom: MediaQuery.of(context)
//                                                           .viewInsets
//                                                           .bottom *
//                                                       1.15),
//                                               controller: _emailController,
//                                               maxLength: Constant.MAX_LINE_31,
//                                               style: AppStyles.style(context),
//                                               inputFormatters: [
//                                                 FilteringTextInputFormatter
//                                                     .deny(StringsUtil
//                                                         .EMOJI_DENY_REGEX)
//                                               ],
//                                               textInputAction:
//                                                   TextInputAction.next,
//                                               keyboardType: TextInputType.text,
//                                               decoration: InputDecoration(
//                                                   border: AppStyles
//                                                       .textFieldOutlineDec(),
//                                                   hintText: StringsUtil
//                                                       .EMAIL_HINT_TEXT,
//                                                   fillColor: Constant.white,
//                                                   focusColor: Constant.white,
//                                                   counter: const Offstage(),
//                                                   focusedBorder: AppStyles
//                                                       .focusOnlineBorder(),
//                                                   labelText: StringsUtil
//                                                       .EMAIL_LABEL_TEXT,
//                                                   hintStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   labelStyle:
//                                                       AppStyles.textStyle(
//                                                           context),
//                                                   errorText: registrationState
//                                                       .emailError,
//                                                   errorStyle:
//                                                       AppStyles.errorTextStyle(
//                                                           context)),
//                                               onChanged: (value) {
//                                                 ref
//                                                     .read(loginNotifierProvider)
//                                                     .setName(value);
//                                               },
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(height: Constant.SIZE_10),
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
//                                                   errorMaxLines: 3,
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
//                                                   errorMaxLines: 3,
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
//                                             height: Constant.CONTAINER_SIZE_15),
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
//                                                 Text(StringsUtil.SIGN_UP,
//                                                     // style: AppStyles
//                                                     //     .buttonTextStyle()
//                                                         ),
//                                                 SizedBox(
//                                                     width: Constant
//                                                         .CONTAINER_SIZE_10),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                         TextButton(
//                                           onPressed: () {
//                                             NavUtil.navigateToPushScreen(
//                                                 context, LoginScreen());
//                                           },
//                                           child: Text(
//                                               "${StringsUtil.HAVE_ACCOUNT} ${StringsUtil.LOGIN}",
//                                             ),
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
