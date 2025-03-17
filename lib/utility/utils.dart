import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/non_fuel_sale_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:scroll_screenshot/scroll_screenshot.dart';

/**
 * class Util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * the method will are common for screens are stored here
 * reused every where not creating again and again.
 * */

class Utils {
  /**
   * it will display the alert box
   * */
  static void showAlertDialog(
      BuildContext context, WidgetRef ref, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(StringsUtil.ALERT_TEXT),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text(StringsUtil.OK_BUTTON_TEXT),
              onPressed: () {
                ref.read(alertMessageProvider.notifier).state = null;
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  static Widget cardDisplayContainers(
    BuildContext context,
    String title,
    String icon,
    screenName,
    Color cardColor,
  ) {
    return LayoutBuilder(builder: (context, constraints) {
      double screenWidth = MediaQuery.of(context).size.width;
      double screenHeight = MediaQuery.of(context).size.height;

      double containerWidth = screenWidth * 0.5;
      double containerHeight = screenHeight * 0.2;

      return Padding(
        padding: EdgeInsets.symmetric(
            vertical: Constant.SIZE_05, horizontal: Constant.SIZE_05),
        child: Container(
          height: containerHeight,
          width: containerWidth,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
          child: InkWell(
            onTap: () {
              NavUtil.navigateToPushScreen(context, screenName);
            },
            child: Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: SvgPicture.asset(
                      icon,
                      // color: Color(0xFF666666),
                    ),
                  ),
                  SizedBox(
                    height: 16.0,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.workSans(
                        fontSize: Constant.CONTAINER_SIZE_18,
                        color: Constant.BLACK_PRIMARY,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  static Future<String?> getDeviceToken() async {
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();
    final token = await fcm.getToken();
    if (token != null && token.isNotEmpty) {
      printLog("DEVICE TOKEN: $token");
      return token;
    }
    return null;
  }

  /**
   * it will used to print the log
   * */

  static void printLog(
    String message,
  ) {
    print(message);
  }

  /**
   * it will display the toast
   * */
  static showToast(String msg) {
    Fluttertoast.showToast(
        msg: msg,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
        timeInSecForIosWeb: Constant.MAX_LINE_1,
        backgroundColor: Constant.containerColor,
        textColor: Constant.WHITE_PRIMARY,
        fontSize: Constant.CONTAINER_SIZE_16);
  }

  /**
   * it will display one alert box where we can take picture from gallery and camera
   * */

  // static Future<ImageSource?> takePicture(BuildContext context,
  //     ImagePicker picker, Function(File) onImagePicked) async {
  //   return showModalBottomSheet<ImageSource>(
  //     context: context,
  //     isDismissible: true,
  //     shape: RoundedRectangleBorder(
  //       borderRadius:
  //           BorderRadius.vertical(top: Radius.circular(Constant.SIZE_10)),
  //     ),
  //     builder: (context) => Stack(
  //       children: [
  //         Container(
  //           height: Constant.CONTAINER_SIZE_170,
  //           child: Padding(
  //             padding: EdgeInsets.all(Constant.SIZE_08),
  //             child: Container(
  //               padding: EdgeInsets.symmetric(
  //                 horizontal: Constant.CONTAINER_SIZE_20,
  //               ),
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 crossAxisAlignment: CrossAxisAlignment.center,
  //                 children: <Widget>[
  //                   SizedBox(
  //                     height: Constant.CONTAINER_SIZE_30,
  //                     width: Constant.SIZE_05,
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //                     children: [
  //                       Column(
  //                         children: [
  //                           Container(
  //                             height: Constant.CONTAINER_SIZE_40,
  //                             decoration: BoxDecoration(
  //                               color: Constant.blue_logo_color,
  //                               borderRadius:
  //                                   BorderRadius.circular(Constant.SIZE_10),
  //                             ),
  //                             child: IconButton(
  //                               icon: const Icon(
  //                                 Icons.photo,
  //                                 color: Constant.WHITE_PRIMARY,
  //                               ),
  //                               onPressed: () {
  //                                 imgFromGallery(
  //                                     context, picker, onImagePicked);
  //                                 Navigator.pop(context);
  //                               },
  //                               color: Constant.black,
  //                               iconSize: Constant.CONTAINER_SIZE_30,
  //                               padding: EdgeInsets.all(Constant.SIZE_05),
  //                               constraints: BoxConstraints(),
  //                             ),
  //                           ),
  //                           SizedBox(
  //                             height: Constant.CONTAINER_SIZE_10,
  //                           ),
  //                           Text(
  //                             "Gallery",
  //                             style: AppStyles.textStyle(context),
  //                           )
  //                         ],
  //                       ),
  //                       Column(
  //                         children: [
  //                           Container(
  //                             height: Constant.CONTAINER_SIZE_40,
  //                             decoration: BoxDecoration(
  //                               color: Constant.blue_logo_color,
  //                               borderRadius:
  //                                   BorderRadius.circular(Constant.SIZE_10),
  //                             ),
  //                             child: IconButton(
  //                               icon: const Icon(
  //                                 Icons.camera,
  //                                 color: Constant.WHITE_PRIMARY,
  //                               ),
  //                               onPressed: () {
  //                                 imgFromCamera(context, picker, onImagePicked);
  //                                 Navigator.pop(context);
  //                               },
  //                               color: Constant.black,
  //                               iconSize: Constant.CONTAINER_SIZE_30,
  //                               padding: EdgeInsets.all(Constant.SIZE_05),
  //                               constraints: BoxConstraints(),
  //                             ),
  //                           ),
  //                           SizedBox(
  //                             height: Constant.CONTAINER_SIZE_10,
  //                           ),
  //                           Text("Camera")
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                   SizedBox(
  //                     height: Constant.CONTAINER_SIZE_15,
  //                     width: Constant.SIZE_05,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //         Positioned(
  //           right: Constant.SIZE_15,
  //           top: Constant.SIZE_10,
  //           child: GestureDetector(
  //             onTap: () {
  //               Navigator.pop(context);
  //             },
  //             child: Align(
  //               alignment: Alignment.topRight,
  //               child: Icon(Icons.close,
  //                   size: Constant.CONTAINER_SIZE_30, color: Constant.black),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

//
  // static void imgFromGallery(BuildContext context, ImagePicker picker,
  //     Function(File) onImagePicked) async {
  //   final pickedFile =
  //       await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
  //   if (pickedFile != null) {
  //     _cropImage(context, File(pickedFile.path), onImagePicked);
  //   }
  // }

  // static void imgFromCamera(BuildContext context, ImagePicker picker,
  //     Function(File) onImagePicked) async {
  static Future<XFile?> takePicture(BuildContext context, ImagePicker picker,
      Function(File) onImagePicked) async {
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (pickedFile != null) {
      _cropImage(context, File(pickedFile.path), onImagePicked);
    }
    return pickedFile;
  }

  /**
   * it will help to crop image 
   * */
  static void _cropImage(
      BuildContext context, File imgFile, Function(File) onImagePicked) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imgFile.path,
      aspectRatioPresets: Platform.isAndroid
          ? [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ]
          : [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio5x3,
              CropAspectRatioPreset.ratio5x4,
              CropAspectRatioPreset.ratio7x5,
              CropAspectRatioPreset.ratio16x9
            ],
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: Constant.GREEN_PRIMARY,
          statusBarColor: Constant.GREEN_PRIMARY,
          toolbarWidgetColor: Constant.WHITE_PRIMARY,
          cropFrameColor: Constant.GREEN_PRIMARY,
          activeControlsWidgetColor: Constant.GREEN_PRIMARY,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
          hideBottomControls: true,
          showCropGrid: false,
        ),
        IOSUiSettings(title: "Crop Image"),
      ],
    );
    if (croppedFile != null) {
      imageCache.clear();
      onImagePicked(File(croppedFile.path));
    }
  }

  /**
   * @Param response
   * it will take response status and check where it is in between 200 and 300
   * if between it will return false
   * or else true
   * */

  static isReqSuccess(var response) {
    if (response.statusCode <= Constant.STATUS_CODE_200 ||
        response.statusCode >= Constant.STATUS_CODE_300) {
      return false;
    } else {
      return true;
    }
  }

  /**
   * it used to show the loader
   * */

  static Widget showCircleProgressBar() {
    return Container(
      color: Constant.transparent,
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
              left: Constant.CONTAINER_SIZE_16,
              right: Constant.CONTAINER_SIZE_16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                backgroundColor: Constant.grey,
              ),
              SizedBox(height: Constant.SIZE_03),
              const Text(
                StringsUtil.LOADING_TEXT,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // static final Location _location = Location();
  // static LocationData? _locationData;

  // static Future<void> checkLocationService(BuildContext context) async {
  //   print("Location service check initiated");
  //   final parentContext = context;

  //   bool serviceEnabled = await _location.serviceEnabled();
  //   print("Service enabled: $serviceEnabled");

  //   if (!serviceEnabled) {
  //     serviceEnabled = await _location.requestService();
  //     print("Requested service enabled: $serviceEnabled");

  //     // if (!serviceEnabled) {
  //     // ignore: use_build_context_synchronously
  //     showLocationAlertBox(parentContext);
  //     return;
  //   }
  //   // }

  //   PermissionStatus permissionGranted = await _location.hasPermission();
  //   print("Permission status: $permissionGranted");

  //   if (permissionGranted == PermissionStatus.denied) {
  //     permissionGranted = await _location.requestPermission();
  //     print("Requested permission status: $permissionGranted");

  //     if (permissionGranted != PermissionStatus.granted) {
  //       // ignore: use_build_context_synchronously
  //       showLocationAlertBox(parentContext);
  //       return;
  //     }
  //   }

  //   await getLocationData();
  // }

  static final Location _location = Location();
  static LocationData? _locationData;

  static Future<void> checkLocationService(BuildContext context) async {
    print("Location service check initiated");
    final parentContext = context;

    bool serviceEnabled = await _location.serviceEnabled();
    print("Service enabled: $serviceEnabled");

    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      print("Requested service enabled: $serviceEnabled");

      if (!serviceEnabled) {
        showLocationAlertBox(parentContext);
        return;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    print("Permission status: $permissionGranted");

    if (permissionGranted == PermissionStatus.denied ||
        permissionGranted == PermissionStatus.deniedForever) {
      permissionGranted = await _location.requestPermission();
      print("Requested permission status: $permissionGranted");

      if (permissionGranted != PermissionStatus.granted) {
        showLocationAlertBox(parentContext);
        return;
      }
    }

    await getLocationData();
  }

  static Future<void> getLocationData() async {
    try {
      _locationData = await _location.getLocation();

      print("Location data fetched: $_locationData");
    } catch (e) {
      print("Error fetching location data: $e");
    }
  }

  /**
   * it will show location alert box . 
   * */

  static void showLocationAlertBox(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      // barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            return false;
          },
          child: Dialog(
            surfaceTintColor: Constant.WHITE_PRIMARY,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: Constant.transparent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(ImageAndSvgUtils.LOCATION_SVG),

                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: Text(
                            'Enable location',
                            style: AppStyles.customTextStyle(
                                context,
                                Colors.black,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_24),
                          ),
                        ),
                        // SizedBox(height: 20.0),
                        SizedBox(height: 20.0),
                        Text(
                            "To start your shift, please enable location service on your device. This helps us to verify your location for accurate shift tracking.",
                            textAlign: TextAlign.center,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_16)),
                        SizedBox(height: 20.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                },
                                label: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: Color(0xff06883E),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xff06883E),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        Constant.CONTAINER_SIZE_10),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: Constant.CONTAINER_SIZE_10),
                                ),
                              ),
                            ),
                            SizedBox(width: Constant.SIZE_08),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await checkLocationService(parentContext);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff06883E),
                                  foregroundColor: Constant.WHITE_PRIMARY,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        Constant.CONTAINER_SIZE_10),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: Constant.CONTAINER_SIZE_10),
                                ),
                                child: Text(
                                  'Enable Location',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.WHITE_PRIMARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static showToasts(String msg, BuildContext context, position,
      {int durationInSeconds = 4}) {
    FToast fToast = FToast();
    fToast.init(context);

    Widget toastContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Constant.BLACK_PRIMARY,
        borderRadius: BorderRadius.circular(Constant.SIZE_05),
      ),
      child: Text(msg,
          style: AppStyles.whiteNormalText(context),
          // GoogleFonts.workSans(
          //     color: Constant.WHITE_PRIMARY, fontSize: Constant.CONTAINER_SIZE_16),
          textAlign: TextAlign.center,
          overflow: TextOverflow.clip),
    );

    fToast.showToast(
      child: toastContent,
      gravity: position,
      fadeDuration: const Duration(milliseconds: 500),
      toastDuration: Duration(seconds: durationInSeconds),
    );
  }

  /**
   * Static method to build a buildBottomDrawer widget
   * bottom sheet will return
   * @params list of  options,list of  icons, context,ref
   * @copyright KSNALabs
   **/

  static Widget buildBottomDrawer(List<String> options, List<IconData> icons,
      BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(bottomDrawerProvider.notifier).state = false;
      },
      child: Container(
        color: Constant.transparent,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: options.length * Constant.CONTAINER_SIZE_80 +
                Constant.CONTAINER_SIZE_120,
            padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_20,
                horizontal: Constant.CONTAINER_SIZE_16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Constant.lightBlue.withOpacity(Constant.SIZE_008),
                  Constant.blue.withOpacity(Constant.SIZE_005)
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_20)),
              boxShadow: [
                BoxShadow(
                  color: Constant.grey.withOpacity(Constant.SIZE_005),
                  spreadRadius: Constant.SIZE_02,
                  blurRadius: Constant.SIZE_06,
                  offset: Offset(Constant.SIZE_00, Constant.SIZE_03),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = Constant.MAX_LINE_0; i < options.length; i++)
                  ListTile(
                    leading: Icon(icons[i], color: Constant.WHITE_PRIMARY),
                    title: Text(options[i],
                        style: const TextStyle(color: Constant.WHITE_PRIMARY)),
                    onTap: () {},
                  ),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                ElevatedButton(
                  onPressed: () {
                    ref.read(bottomDrawerProvider.notifier).state = false;
                  },
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_20)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: Constant.CONTAINER_SIZE_20,
                        vertical: Constant.CONTAINER_SIZE_12),
                    child: Text(StringsUtil.CLOSEDRAWER_TEXT,
                        style: TextStyle(fontSize: Constant.CONTAINER_SIZE_16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /**
   * @Param response
   * it will take context
   * it will return dialog box and in dailog box it will ask  permission to exit .
   * */
  static Future<bool> showExitConfirmationDialog(BuildContext context) async {
    bool? exitApp = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
          title: Text(
            StringsUtil.WARNING,
            style: TextStyle(
              color: Color(0xFFFFC107),
              fontWeight: FontWeight.bold,
              fontSize: Constant.CONTAINER_SIZE_20,
            ),
          ),
          content: Text(
            StringsUtil.CLOSEAPP_TEXT,
            style: TextStyle(
              fontSize: Constant.CONTAINER_SIZE_18,
            ),
          ),
          actions: <Widget>[
            Container(
              height: Constant.CONTAINER_SIZE_35,
              child: TextButton(
                onPressed: () {
                  NavUtil.onBackPressed(context);
                },
                style: ButtonStyle(
                  foregroundColor:
                      MaterialStateProperty.all<Color>(Constant.blue),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_18),
                      side: BorderSide(
                        color: Constant.blue,
                      ),
                    ),
                  ),
                  padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                      EdgeInsets.only(bottom: Constant.SIZE_01)),
                ),
                child: Text(
                  StringsUtil.NO,
                  style: TextStyle(
                    fontSize: Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
            Container(
              height: Constant.CONTAINER_SIZE_35,
              child: TextButton(
                onPressed: () {
                  NavUtil.onBackPressed(context);
                  SystemNavigator.pop();
                },
                style: ButtonStyle(
                  foregroundColor:
                      MaterialStateProperty.all<Color>(Constant.red),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_18),
                      side: BorderSide(color: Constant.red),
                    ),
                  ),
                  padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                      EdgeInsets.only(bottom: Constant.SIZE_01)),
                ),
                child: Text(
                  StringsUtil.YES,
                  style: TextStyle(
                    fontSize: Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    return exitApp ?? false;
  }

  static Future<bool?> showDeleteConfirmationDialog(BuildContext context,
      String tittle, String warn_msg, String endMsg) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Center(
            child: Text(
              tittle,
              style: TextStyle(
                color: Constant.containerColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          content: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: warn_msg,
                  style: TextStyle(
                    fontSize: Constant.CONTAINER_SIZE_16,
                    fontWeight: FontWeight.w500,
                    color: Constant.BLACK_PRIMARY,
                  ),
                ),
                TextSpan(
                  text: ' ${endMsg}?',
                  style: TextStyle(
                    color: Constant.containerColor,
                    fontSize: Constant.LABEL_TEXT_SIZE_16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                NavUtil.onBackPressed(context);
              },
              child: Text(
                StringsUtil.CANCEL,
                style: TextStyle(
                  color: Constant.containerColor,
                ),
              ),
              style: ButtonStyle(
                side: MaterialStateProperty.all<BorderSide>(
                  BorderSide(
                    color: Constant.containerColor,
                    width: Constant.SIZE_02,
                  ),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_15),
                  ),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(
                StringsUtil.DELETE,
                style: TextStyle(
                  color: Constant.red,
                ),
              ),
              style: ButtonStyle(
                side: MaterialStateProperty.all<BorderSide>(
                  BorderSide(
                    color: Constant.red,
                    width: Constant.SIZE_02,
                  ),
                ),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_15),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<List<T>> loadJsonData<T>(String fileName, String key,
      T Function(Map<String, dynamic>) fromJson) async {
    try {
      final jsonString = await rootBundle.loadString('assets/$fileName');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      final jsonList = jsonData[key] as List<dynamic>?;
      if (jsonList != null) {
        return jsonList.where((item) => item != null).map((json) {
          if (json is Map<String, dynamic>) {
            return fromJson(json);
          } else {
            Utils.printLog('Invalid item in list: $json');
            throw 'Invalid JSON format for item in list';
          }
        }).toList();
      } else {
        throw 'Key $key not found in JSON data';
      }
    } catch (e) {
      throw 'Failed to load data from local file: $e';
    }
  }

  static Future<T> loadJsonDataobject<T>(
      T Function(Map<String, dynamic>) fromJson) async {
    try {
      final jsonString = await rootBundle.loadString('assets/vault.json');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      return fromJson(jsonData);
    } catch (e) {
      throw 'Failed to load data from local file: $e';
    }
  }

  static Future<void> showNotification(
    String filePath,
    String fileName,
    FlutterLocalNotificationsPlugin localNotification,
  ) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'your_channel_id',
      'your_channel_name',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );
    Map<String, dynamic> listPayload = {
      'action': filePath,
    };
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await localNotification.show(
      0,
      'Download Complete',
      '$fileName has been downloaded.',
      platformChannelSpecifics,
      payload: json.encode(listPayload),
    );
  }

  static Future<Uint8List?> downloadFile(String filePath) async {
    try {
      final bytes = await File(filePath).readAsBytes();
      return bytes;
    } catch (e) {
      Utils.printLog('Error downloading file: $e');
      return null;
    }
  }

  static Column efuelLogo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(top: Constant.CONTAINER_SIZE_50),
          child: Image.asset(
            "assets/petrolpump.jpg",
            width: Constant.CONTAINER_SIZE_220,
            height: Constant.CONTAINER_SIZE_100,
          ),
        ),
        // Text(
        //   StringsUtil.EFUELSOFT,
        //   style: AppStyles.customStyle(
        //     Constant.CONTAINER_SIZE_28,
        //     Constant.black_colors,
        //     FontWeight.w600,
        //   ),
        // ),
        SizedBox(
          height: Constant.CONTAINER_SIZE_15,
        ),
      ],
    );
  }

  static Stack stackNikithaLogo(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            "assets/petrolpump.jpg",
            fit: BoxFit.cover, // Adjusts the image to cover the available space
          ),
        ),
        // Overlay Text
        Positioned(
          bottom: 20, // Adjust the position as needed
          left: 0,
          right: 0,
          child: Center(
            // Centers the text horizontally
            child: Text(
              StringsUtil.EFUELSOFT,
              style: AppStyles.customStyle(
                Constant.CONTAINER_SIZE_28,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Future<void> showCustomDialogueBox({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirm,
    
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          surfaceTintColor: Constant.WHITE_PRIMARY,
          insetPadding: EdgeInsets.all(Constant.SIZE_15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  title,
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                ),
                const SizedBox(height: 10.0),

                // Message
                Text(
                  message,
                  style: AppStyles.customTextStyle(
                      context, const Color(0xFF666666), FontWeight.w400, 16),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 20.0),

                // Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                        },
                        style: AppStyles.outlineButtonStyle(),
                        child: Text(
                          'No',
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF268F5D), FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20.0),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          onConfirm(); // Execute callback function
                        },
                        style:title =="Confirm Deletion?" ? AppStyles.alertDeleteBoxButtonStyle():AppStyles.alertBoxButtonStyle(),
                        child: title =="Confirm Deletion?" ?Text(
                          'Delete',
                          style: AppStyles.customTextStyle(context,
                              Constant.WHITE_PRIMARY, FontWeight.w500, 16),
                        ):Text(
                          'Yes',
                          style: AppStyles.customTextStyle(context,
                              Constant.WHITE_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                  ],
                ),
              
              ],
            ),
          ),
          
        );
      },
    );
  }


static Future<void> showSuccessDialogueBox({
  required BuildContext context,
  required String title,
  required String message,
  int durationInSeconds = 3, 
    String buttonLabel = 'Yes',
}) async {
  // Show the dialog
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        surfaceTintColor: Constant.WHITE_PRIMARY,
        insetPadding: EdgeInsets.all(Constant.SIZE_15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
             buttonLabel== "nonfuelsale"?SvgPicture.asset(title ,color: Constant.BLACK_SECONDARY): SvgPicture.asset(title),
              const SizedBox(height: 10.0),

              // Message
              Text(
                message,
                style: AppStyles.customTextStyle(
                    context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      );
    },
  );

  // Close the dialog after the specified duration
  await Future.delayed(Duration(seconds: durationInSeconds));

  // Close the dialog
  Navigator.of(context, rootNavigator: true).pop();
  if( buttonLabel == "nonfuelsale"){
NavUtil.navigateToWithReplacement(context, NonFuelSaleList());
  }else{
 NavUtil.navigateToWithReplacement(context, ApprovedRequestList());
  }
   
}

  static Future<bool> logoutDialog(
    BuildContext context,
    int currentIndex,
    WidgetRef ref,
  ) async {
    bool? exitApp = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
          content: Text(
            StringsUtil.LOG_OUT_TEXT,
            style: TextStyle(
              fontSize: Constant.CONTAINER_SIZE_18,
            ),
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(
                  height: Constant.CONTAINER_SIZE_35,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all<Color>(Constant.blue),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Constant.SIZE_10),
                        ),
                      ),
                      padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                          EdgeInsets.only(bottom: Constant.SIZE_01)),
                    ),
                    child: Text(
                      StringsUtil.CANCEL,
                      style: TextStyle(
                        color: Constant.WHITE_PRIMARY,
                        fontSize: Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: Constant.CONTAINER_SIZE_35,
                  child: TextButton(
                    onPressed: () async {},
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(
                        Color(0xFFFFC107),
                      ),
                      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Constant.SIZE_10),
                        ),
                      ),
                      padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                          EdgeInsets.only(bottom: Constant.SIZE_01)),
                    ),
                    child: Text(
                      StringsUtil.OK_BUTTON_TEXT,
                      style: TextStyle(
                        color: Constant.WHITE_PRIMARY,
                        fontSize: Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    return exitApp ?? false;
  }

  static Widget getContinuousMovingArrow({
    double width = 24.0,
    double height = 24.0,
    Color color = Colors.black,
    Duration duration = const Duration(seconds: 1),
  }) {
    return ContinuousMovingArrow(
      width: width,
      height: height,
      color: color,
      duration: duration,
    );
  }

  static double getHeightFromReference(
      BuildContext context, double desiredHeight) {
    return MediaQuery.of(context).size.height * (desiredHeight);
  }

  static double getWidthFromReference(
      BuildContext context, double desiredWidth) {
    return MediaQuery.of(context).size.width * (desiredWidth);
  }

  static Future<void> getPdf(
      Uint8List? imageBytes,
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
      Function(bool) onLoadingChanged,
      String Pdfname) async {
    if (imageBytes == null) {
      Utils.showToast("Captured image is null");
      onLoadingChanged(false);
      return;
    }

    onLoadingChanged(true);

    try {
      print("Starting PDF generation...");
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Center(
              child:
                  pw.Image(pw.MemoryImage(imageBytes), fit: pw.BoxFit.contain),
            );
          },
        ),
      );

      // Map<Permission, PermissionStatus> statuses = await [Permission.storage].request();
      // if (statuses[Permission.storage]?.isGranted ?? false) {
      var now = DateTime.now();
      var formatter = DateFormat('yyyy-MM-dd_hh-mm-ss');
      String formattedDate = formatter.format(now);
      Directory? dir = Directory('/storage/emulated/0/Download');
      if (await dir.exists()) {
        final file = File("${dir.path}/scorecard${formattedDate}.pdf");
        await file.writeAsBytes(await pdf.save());
        print("PDF saved at: ${file.path}");

        Utils.showNotification(
            file.path, Pdfname, flutterLocalNotificationsPlugin);
        Utils.showToast("Pdf downloaded successfully");
        onLoadingChanged(false);
      } else {
        Utils.showToast("Download directory does not exist");
      }
      // } else {
      //   Utils.showToast("Storage permission denied");
      // }
    } catch (e) {
      print("Error during PDF generation: $e");
      Utils.showToast("Error: $e");
    } finally {
      onLoadingChanged(false);
    }
  }

  static Future<void> captureAndSaveScreenshot(
      GlobalKey globalKey,
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
      Function(bool) onLoadingChanged,
      String Pdfname) async {
    String? base64String_CapturedImage =
        await ScrollScreenshot.captureAndSaveScreenshot(globalKey);
    if (base64String_CapturedImage != null) {
      Uint8List _decode_CapturedImage =
          base64.decode(base64String_CapturedImage);
      await getPdf(_decode_CapturedImage, flutterLocalNotificationsPlugin,
          onLoadingChanged, Pdfname);
    } else {
      Utils.showToast("Failed to capture screenshot");
    }
  }

  static Future<void> sendPushNotification(String token, String msg) async {
    final response = await http.post(
      Uri.parse(
          'https://fcm.googleapis.com/v1/projects/school-app-3f10a/messages:send'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization':
            'Bearer ya29.a0AcM612wz2L7vIERy4KAf3QcST8gOwqi1kWFZR1IWTP6lWufUAs87G8c1abFFrkgndpBpXyptbUlsO1FfWw0VLkg8Uj-Na-b46Z4vp4J6iyhfLx1oZrWlW2LU2oJ3HbpPHiP9v4ZmCJJYQLx1GjJoow0sQgv-pJh_8M8S_4p4aCgYKAUESARASFQHGX2MiHXd24HkbsQ2U7c3hzv26ng0175',
      },
      body: json.encode({
        "message": {
          "token": token,
          "notification": {
            "title": "School",
            "body": msg.trim(),
          },
        },
      }),
    );

    if (response.statusCode == 200) {
      print('Notification sent!');
    } else {
      print(
          'Failed to send notification: ${response.statusCode} - ${response.body}');
    }
  }

  static BottomNavigationBar buildBottomNavigationBar(
      int currentIndex, WidgetRef ref, BuildContext context) {
    String role = '';

    SharedPreferenceUtils.getStringValuesSF(StringsUtil.ROLE).then((value) {
      role = value;
    });

    return BottomNavigationBar(
       type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == currentIndex) {
          return;
        }
        switch (index) {
          case 0:
            ref.read(bottomNavigationProvider.notifier).state =
                Constant.MAX_LINE_0;
            Utils.printLog(" Util role  :$role");
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
            break;
          case 1:
            ref.read(bottomNavigationProvider.notifier).state =
                Constant.MAX_LINE_1;
            NavUtil.navigateToWithReplacement(context, CreditScreen());
            break;
              case 2:
            ref.read(bottomNavigationProvider.notifier).state =
                Constant.MAX_LINE_2;
            NavUtil.navigateToWithReplacement(context, CreditScreen());
            break;
              case 3:
            ref.read(bottomNavigationProvider.notifier).state =
                Constant.MAX_LINE_3;
            NavUtil.navigateToWithReplacement(context, CreditScreen());
            break;
              case 4:
            ref.read(bottomNavigationProvider.notifier).state =
                Constant.MAX_LINE_4;
            NavUtil.navigateToWithReplacement(context, CreditScreen());
            break;
        }
      },
      selectedItemColor: Constant.containerColor,
      selectedLabelStyle: const TextStyle(color: Constant.containerColor),
      items:  <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: SvgPicture.asset(ImageAndSvgUtils.HOME_ICON),
          label: StringsUtil.HOME_TEXT,
        ),
        BottomNavigationBarItem(
          icon:  SvgPicture.asset(ImageAndSvgUtils.DASHBOARD_ICON), 
          label: "Dashboard",
        ),
         BottomNavigationBarItem(
          icon:  SvgPicture.asset(ImageAndSvgUtils.EMPLOYEES_ICON),
          label: "Employee",
        ),
         BottomNavigationBarItem(
          icon: SvgPicture.asset(ImageAndSvgUtils.CREDIT_ICON),
          label: "Credit",
        ),
         BottomNavigationBarItem(
          icon: SvgPicture.asset(ImageAndSvgUtils.PURCHASE_ICON),
          label: "Purchase",
        ),
      ],
    );
  }
}

class ContinuousMovingArrow extends StatefulWidget {
  final double width;
  final double height;
  final Color color;
  final Duration duration;

  ContinuousMovingArrow({
    required this.width,
    required this.height,
    required this.color,
    required this.duration,
  });

  @override
  _ContinuousMovingArrowState createState() => _ContinuousMovingArrowState();
}

class _ContinuousMovingArrowState extends State<ContinuousMovingArrow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      lowerBound: 0,
      upperBound: 1.0,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -12.0, end: 12.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_animation.value, 0),
          child: Icon(
            Icons.arrow_back_ios_outlined,
            size: widget.width,
            color: widget.color,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
