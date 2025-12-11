import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:efuelsoft/Screens/CommonScreens/login_screen.dart';
import 'package:efuelsoft/Screens/admin/credits_manage_by_admin/admin_credit_list.dart';
import 'package:efuelsoft/Screens/admin/dashboard_reports/dashboard_reports.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employees_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/main.dart';
import 'package:efuelsoft/model/common_dropdown_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart' as ps;
import 'package:shared_preferences/shared_preferences.dart';

enum _PickOption { camera, gallery, document }

/**
 * class Util
 * Created On 12th June 2024
 * Copy right @Ksnalabs
 * the method will are common for screens are stored here
 * reused every where not creating again and again.
 * */

class Utils {
  static Future<String?> getDeviceToken() async {
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();
    final token = await fcm.getToken();
    if (token != null && token.isNotEmpty) {
      printLog("DEVICE TOKEN: $token");
      return token;
    }
    printLog("DEVICE TOKEN NOT FOUND");

    return null;
  }

  static String formattedText(String type) {
    Utils.printLog("Value $type");
    return {
          "HALF_DAY": "Half Day",
          "FULL_DAY": "Full Day",
          "FIRST_HALF": "First Half",
          "SECOND_HALF": "Second Half",
          "MANAGER": "Manager",
          "FUEL": "Fuel",
          "NON-FUEL": "Non-fuel",
          "NON_FUEL": "Non-fuel",
          "CUSTOMER_ATTENDANT": "Customer Attendant"
        }[type] ??
        type;
  }

  static String toCamelCase(String input) {
    if (input.isEmpty) return input;

    // Replace `_` and `-` with space
    input = input.replaceAll(RegExp(r'[_-]+'), ' ').toLowerCase();

    // Split by space and capitalize first letter
    return input.split(' ').map((word) {
      if (word.isEmpty) return "";
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  static Future<String?> getBearerToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(StringsUtil.TOKEN);

    if (token != null && token.isNotEmpty) {
      printLog("BEARER TOKEN: $token");
      return token;
    }
    printLog("BEARER TOKEN NOT FOUND");
    return "";
  }

  static Future<void> sessionExpired() async {
    Utils.printLog("Session expired. Please login again");
    showToast("Session expired. Please login again!");
    await SharedPreferenceUtils.deleteValueFromSF();

    // Post-frame ensures the widget tree is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;

      if (navigator != null) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        Utils.printLog("Navigation failed: navigatorKey.currentState is null");
      }
    });
  }

  /**
   * it will used to print the log
   * */

  static void printLog(String message) {
    print(message);
  }

  /**
 * this methos used to store file in local storage
 */

  static Future<void> downloadPdf(
      context, Uint8List byteArray, String screenFrom) async {
    var now = DateTime.now();
    var formatter = DateFormat('yyyy-MM-dd_hh-mm-ss');
    String formattedDate = formatter.format(now);

    final String fileExtension =
        screenFrom == "Monthly Proof of Expense" || screenFrom == "AuditReport"
            ? "pdf"
            : "xlsx";
    final String baseFileName = screenFrom;

    try {
      if (Utils.isiOSDevice) {
        // iOS: Save in app document directory
        final directory = await getApplicationDocumentsDirectory();
        final savePath =
            '${directory.path}/$baseFileName-$formattedDate.$fileExtension';

        final file = File(savePath);
        await file.writeAsBytes(byteArray);

        Utils.printLog("iOS file saved at: $savePath");

        Utils.showToasts(
          "File downloaded successfully",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );

        await OpenFile.open(savePath);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      } else {
        // Android: Save in public Downloads directory
        final hasPermission = await Utils.requestStoragePermission();

        if (!hasPermission) {
          Utils.printLog("Storage permission denied");
          return;
        }

        final Directory downloadsDir =
            Directory('/storage/emulated/0/Download');

        if (!downloadsDir.existsSync()) {
          downloadsDir.createSync(recursive: true);
        }

        String filePath =
            '${downloadsDir.path}/$baseFileName-$formattedDate.$fileExtension';

        int count = 1;
        while (File(filePath).existsSync()) {
          filePath =
              '${downloadsDir.path}/$baseFileName-$formattedDate($count).$fileExtension';
          count++;
        }

        final file = File(filePath);
        await file.writeAsBytes(byteArray);

        Utils.printLog("Android file saved at: $filePath");
        Utils.showToasts(
          "File downloaded successfully",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );

        await OpenFile.open(filePath);

        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);

        // Optional delay to avoid race condition before opening
        await Future.delayed(const Duration(milliseconds: 300));
      }
    } catch (e) {
      Utils.printLog("Error saving file: $e");
      Utils.showToasts("Failed to download file", context, ToastGravity.CENTER);
    }
  }

  static Future<String> preprocessImage(String imagePath) async {
    final bytes = File(imagePath).readAsBytesSync();
    img.Image original = img.decodeImage(bytes)!;

    img.Image gray = img.grayscale(original);
    img.Image contrast = img.adjustColor(gray, contrast: 2.0);
    img.Image sharpened = img.gaussianBlur(contrast, radius: 1);

    final tempPath = '${Directory.systemTemp.path}/cleaned_receipt.png';
    File(tempPath).writeAsBytesSync(img.encodePng(sharpened));

    return tempPath;
  }

  static String handleStatusCode(int statusCode) {
    switch (statusCode) {
      case 200:
      case 201:
        return "Success";
      case 400:
        return "Bad Request – Please check your input.";
      case 401:
        return "Unauthorized – Please log in again.";
      case 403:
        return "Forbidden – You don’t have permission.";
      case 404:
        return "Not Found – Resource doesn’t exist.";
      case 500:
        return "Server Error – Try again later.";
      case 503:
        return "Service Unavailable – Please try again later.";
      default:
        return "Unexpected error occurred (Status code: $statusCode)";
    }
  }

  static String getcurrentDateAndTime() {
    final now = DateTime.now();
    return DateFormat("dd-MM-yyyy_HH-mm").format(now);
  }

  // static Future<String?> getcurrentDateAndTime() async {
  //   final now = DateTime.now();
  //   final currentDate = DateFormat("dd-MM-yyyy HH:mm").format(now);
  //   return currentDate.toString();
  // }

  /**
   * it will return current platform devices
   * */
  static bool get isiOSDevice {
    if (Platform.isIOS) {
      return true;
    } else if (Platform.isAndroid) {
      return false;
    }
    return false;
  }

  /**
   * this method will request permission before download
   * */

  static Future<bool> requestStoragePermission() async {
    if (Platform.isIOS) return true;

    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    final androidInfo = await deviceInfoPlugin.androidInfo;
    // Utils.printLog("Android Info $androidInfo");

    final sdkInt = androidInfo.version.sdkInt;
    Utils.printLog("SdkVerison $sdkInt");

    if (sdkInt >= 30) {
      // Android 11+ (Scoped Storage)
      return await ps.Permission.manageExternalStorage.request().isGranted;
    } else {
      // Android < 11
      return await ps.Permission.storage.request().isGranted;
    }
  }

  static String toSlashDateFormat(String inputDate) {
    try {
      // Define possible formats you expect
      final List<DateFormat> formats = [
        DateFormat('dd-MM-yyyy'),
        DateFormat('dd-MM-yyyy HH:mm'),
        DateFormat('dd-MM-yyyy HH:mm:ss'),
        DateFormat('yyyy-MM-dd'),
        DateFormat("yyyy-MM-dd'T'HH:mm:ss"),
        DateFormat("yyyy-MM-dd HH:mm:ss"),
        DateFormat('dd/MM/yyyy'),
      ];

      DateTime? parsedDate;

      for (var format in formats) {
        try {
          parsedDate = format.parseStrict(inputDate);
          break; // Stop at first successful parse
        } catch (_) {
          // Continue to next format
        }
      }

      if (parsedDate != null) {
        return DateFormat('dd/MM/yyyy').format(parsedDate);
      } else {
        return "Invalid Date";
      }
    } catch (e) {
      return "Invalid Date";
    }
  }

  static String displayValue(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "-";
    }
    return value;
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
        backgroundColor: Constant.BLACK_SECONDARY,
        textColor: Constant.WHITE_PRIMARY,
        fontSize: Constant.CONTAINER_SIZE_16);
  }

  static Future<File> _resizeImage(Map<String, dynamic> args) async {
    final String path = args['path'];
    final String tempDir = args['tempDir'];

    final bytes = await File(path).readAsBytes();
    final decoded = img.decodeImage(bytes)!;

    // Only resize if image is large
    final resized = (decoded.width > 1024 || decoded.height > 1024)
        ? img.copyResize(decoded, width: 1024)
        : decoded;

    final resizedPath =
        '$tempDir/resized_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(resizedPath).writeAsBytes(img.encodeJpg(resized, quality: 85));

    return File(resizedPath);
  }

  static Future<void> takePicture(
    BuildContext context,
    ImagePicker picker,
    Function(File) onImagePicked, {
    bool showDocument = false,
    String? customFileName,
    bool isShowOnlyCamera = false,
    Function(File)? onDocumentPicked,
  }) async {
    Future<void> handlePickedFile(XFile pickedFile) async {
      try {
        // Get temp dir in main isolate
        final tempDir = (await getTemporaryDirectory()).path;

        // Resize in background isolate
        final resizedFile = await compute(
          _resizeImage,
          {'path': pickedFile.path, 'tempDir': tempDir},
        );

        // Open cropper directly after resizing
        await _cropImage(context, resizedFile, onImagePicked, customFileName);
      } catch (e) {
        debugPrint("Error handling picked file: $e");
      }
    }

    if (isShowOnlyCamera) {
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        await handlePickedFile(pickedFile);
      }
      return;
    }

    final _PickOption? selectedOption = await _showSourcePickerDialog(
      context,
      showDocument: showDocument,
    );

    if (selectedOption == null) return;

    if (selectedOption == _PickOption.camera ||
        selectedOption == _PickOption.gallery) {
      final pickedFile = await picker.pickImage(
        source: selectedOption == _PickOption.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 50,
      );
      if (pickedFile != null) {
        await handlePickedFile(pickedFile);
      }
    } else if (selectedOption == _PickOption.document) {
      if (onDocumentPicked != null) {
        _pickPdfFile(context, onDocumentPicked);
      } else {
        Utils.showToasts(
          "Document picker not supported here",
          context,
          ToastGravity.CENTER,
        );
      }
    }
  }

  static Future<_PickOption?> _showSourcePickerDialog(
    BuildContext context, {
    bool showDocument = false,
  }) async {
    return showModalBottomSheet<_PickOption>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Container(
          height: 150,
          padding: const EdgeInsets.all(16),
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildPickerOption(
                    context,
                    icon: Icons.photo,
                    label: "Gallery",
                    onTap: () => Navigator.pop(context, _PickOption.gallery),
                  ),
                  _buildPickerOption(
                    context,
                    icon: Icons.camera_alt,
                    label: "Camera",
                    onTap: () => Navigator.pop(context, _PickOption.camera),
                  ),
                  if (showDocument)
                    _buildPickerOption(
                      context,
                      icon: Icons.picture_as_pdf,
                      label: "Document",
                      onTap: () => Navigator.pop(context, _PickOption.document),
                    ),
                ],
              ),
              Positioned(
                top: -Constant.SIZE_10,
                right: -Constant.SIZE_10,
                child: GestureDetector(
                  onTap: () => NavUtil.onBackPressed(context),
                  child: Container(
                    padding: EdgeInsets.all(Constant.SIZE_05),
                    child: Icon(
                      Icons.close,
                      size: Constant.CONTAINER_SIZE_24,
                      color: Constant.BLACK_PRIMARY,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildPickerOption(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Column(
      children: [
        Container(
          height: Constant.CONTAINER_SIZE_70,
          width: Constant.CONTAINER_SIZE_70,
          decoration: BoxDecoration(
            color: Constant.GREEN_PRIMARY,
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
          child: IconButton(
            icon: Icon(icon, color: Constant.WHITE_PRIMARY),
            onPressed: onTap,
            iconSize: Constant.CONTAINER_SIZE_30,
            padding: EdgeInsets.all(Constant.SIZE_05),
          ),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ],
    );
  }

  static Future<void> _pickPdfFile(
      BuildContext context, Function(File) onPicked) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File pdfFile = File(result.files.single.path!);
      int fileSizeInBytes = pdfFile.lengthSync();
      double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB <= 5) {
        onPicked(pdfFile);
      } else {
        Utils.showToasts(
            "File size should not exceed 5MB.",
            // ignore: use_build_context_synchronously
            context,
            ToastGravity.CENTER);
      }
    } else {
      // ignore: use_build_context_synchronously
      Utils.showToasts("No PDF file selected.", context, ToastGravity.CENTER);
    }
  }

  static List<File> parseImagesFromString(
      String? imagesString, String basePath) {
    if (imagesString == null || imagesString.isEmpty) return [];
    return imagesString.split(",").map((fileName) => File(fileName)).toList();
  }

  /**
   * it will help to crop image 
   * */
  static Future<void> _cropImage(
    BuildContext context,
    File imgFile,
    Function(File) onImagePicked,
    String? customFileName,
  ) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imgFile.path,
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
          aspectRatioPresets: [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPresetCustom(),
          ],
        ),
        IOSUiSettings(title: "Crop Image"),
      ],
    );

    if (croppedFile != null) {
      final fileName = customFileName ??
          "receipt_${DateTime.now().millisecondsSinceEpoch}.jpg";

      final directory = await getTemporaryDirectory();
      final newPath = "${directory.path}/$fileName";
      final renamedFile = await File(croppedFile.path).copy(newPath);

      imageCache.clear();
      onImagePicked(renamedFile);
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

  static String toMonthYear(String dateString) {
    try {
      final dateTime = DateFormat("dd-MM-yyyy HH:mm").parse(dateString);
      return DateFormat("MMMM").format(dateTime); // e.g. July-2025
    } catch (e) {
      Utils.printLog("Invalid date format: $e");
      return '';
    }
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
                        const SizedBox(height: 20.0),
                        Text(
                            "To start your shift, please enable location service on your device. This helps us to verify your location for accurate shift tracking.",
                            textAlign: TextAlign.center,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_16)),
                        const SizedBox(height: 20.0),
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
                                    borderRadius:
                                        BorderRadius.circular(Constant.SIZE_10),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: Constant.SIZE_10),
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
                                  backgroundColor: Constant.GREEN_PRIMARY,
                                  foregroundColor: Constant.WHITE_PRIMARY,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(Constant.SIZE_10),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: Constant.SIZE_10),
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

  static void showAnimatedBottomDialog({
    required BuildContext context,
    required String header,
    required Widget child,
    String fuelType = '',
    bool dismissible = true,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 800),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, animation, secondaryAnimation, _) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.linear,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: Colors.transparent,
              child: FuelInputDialog(
                fuelType: fuelType,
                child: child,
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
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.clip),
    );

    fToast.showToast(
      child: toastContent,
      gravity: position,
      // gravity: ToastGravity.BOTTOM,

      fadeDuration: const Duration(milliseconds: 500),
      toastDuration: Duration(seconds: durationInSeconds),
    );
  }

  static double textScaleFactor(BuildContext context,
      {double maxTextScaleFactor = 2}) {
    final width = MediaQuery.of(context).size.width;
    double val = (width / 1400) * maxTextScaleFactor;
    return max(1, min(val, maxTextScaleFactor));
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
                  StringsUtil.WARNING,
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                ),
                const SizedBox(height: 10.0),

                // Message
                Text(
                  StringsUtil.CLOSEAPP_TEXT,
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_SECONDARY, FontWeight.w400, 16),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 20.0),

                // Buttons Row (Aligned to Right)
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end, // Align buttons to right
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        NavUtil.onBackPressed(context);
                      },
                      style: AppStyles.outlineButtonStyle(),
                      child: Text(
                        StringsUtil.NO,
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF268F5D), FontWeight.w500, 16),
                      ),
                    ),
                    const SizedBox(width: 12.0), // Spacing between buttons
                    ElevatedButton(
                      onPressed: () {
                        NavUtil.onBackPressed(context);
                        SystemNavigator.pop();
                      },
                      style: AppStyles.alertBoxButtonStyle(),
                      child: Text(
                        StringsUtil.YES,
                        style: AppStyles.customTextStyle(context,
                            Constant.WHITE_PRIMARY, FontWeight.w500, 16),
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
    return exitApp ?? false;
  }

  static Future<List<T>> loadJsonData<T>(String fileName, String key,
      T Function(Map<String, dynamic>) fromJson) async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/stub_data/$fileName');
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

  // static Future<List<T>> loadJsonDataList<T>(String fileName, String key,
  //     T Function(Map<String, dynamic>) fromJson) async {
  //   try {
  //     final jsonString =
  //         await rootBundle.loadString('assets/stub_data/$fileName');
  //     final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
  //     final List<dynamic> listData = jsonData[key] as List<dynamic>;
  //     return listData.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  //   } catch (e) {
  //     throw 'Failed to load data list from local file: $e';
  //   }
  // }

  // static Future<T> loadJsonDataobject<T>(String fileName, String key,
  //     T Function(Map<String, dynamic>) fromJson) async {
  //   try {
  //     final jsonString =
  //         await rootBundle.loadString('assets/stub_data/$fileName');
  //     final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
  //     return fromJson(jsonData);
  //   } catch (e) {
  //     throw 'Failed to load data from local file: $e';
  //   }
  // }

  static Future<T> loadJsonDataobject<T>(
    String fileName,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/stub_data/$fileName');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Use the key to extract the nested object
      final nestedJson = jsonData[key] as Map<String, dynamic>;

      return fromJson(nestedJson); // ✅ Correct nested JSON
    } catch (e) {
      throw 'Failed to load data from local file: $e';
    }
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

  static Future<File> base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  static Future<File> localFilenameToFile(String fileName) async {
    final dir =
        await getTemporaryDirectory(); // or getApplicationDocumentsDirectory()
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception("File not found at $filePath");
    }

    return file;
  }

  static Future<File> baseURLToFile(String baseURL, String fileName) async {
    final bytes = base64Decode(baseURL);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  static Future<String> encodeFileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  static Color handleStatusColor(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
      case "Approved":
      case "Approve":
        return const Color(0xFF268F5D);
      case "Pending":
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      case "Leave":
      case "Rejected":
        return const Color(0xFFF44336);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }

  static Future<void> showCustomDialogueBox({
    required BuildContext context,
    required String title,
    bool? isRemove,
    bool? isReject,
    bool? isYesbutton,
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
                  message.replaceAll('*', ''),
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_SECONDARY, FontWeight.w400, 16),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 20.0),

                // Buttons Row (Aligned to Right)
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end, // Align buttons to right
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        FocusScope.of(context).requestFocus(FocusNode());

                        NavUtil.onBackPressed(context);
                      },
                      style: AppStyles.outlineButtonStyle(),
                      child: Text(
                        'No',
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF268F5D), FontWeight.w500, 16),
                      ),
                    ),
                    const SizedBox(width: 12.0), // Spacing between buttons
                    ElevatedButton(
                      onPressed: () {
                        NavUtil.onBackPressed(context);
                        onConfirm();
                      },
                      style: title == "Confirm Deletion?" ||
                              title == "Confirm Deletion" ||
                              isRemove == true ||
                              isYesbutton == true
                          ? AppStyles.alertDeleteBoxButtonStyle()
                          : AppStyles.alertBoxButtonStyle(),
                      child: Text(
                        title == "Confirm Deletion?" ||
                                title == "Confirm Deletion" ||
                                isRemove == true
                            ? isRemove == true
                                ? isReject == true
                                    ? 'Reject'
                                    : 'Remove'
                                : 'Delete'
                            : '   Yes  ',
                        style: AppStyles.customTextStyle(context,
                            Constant.WHITE_PRIMARY, FontWeight.w500, 16),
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

  static Future<String> encodeImageToBase64(File? file) async {
    if (file == null || !file.existsSync()) return "";

    Uint8List imageBytes = await file.readAsBytes();
    String base64String = base64Encode(imageBytes);

    return base64String;
  }

  static String formatAmountWithComma(dynamic amount) {
    final formatter = NumberFormat('#,##0.##');
    return formatter.format(amount);
  }

  static String StockformatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";

    try {
      // Try ISO 8601 first
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd').format(dt);
    } catch (e) {
      try {
        // Try dd/MM/yyyy
        DateTime dt = DateFormat('dd/MM/yyyy').parse(dateStr);
        return DateFormat('yyyy-MM-dd').format(dt);
      } catch (e) {
        // If still fails, return raw string or ""
        return "";
      }
    }
  }

  static Widget buildPopupMenus({
    required BuildContext context,
    required List<PopupMenuEntryData> menuItems,
    required Color color,
    bool isShowIconVeritcal = false,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
      child: PopupMenuButton<String>(
        surfaceTintColor: Constant.WHITE_PRIMARY,
        offset: const Offset(-27, 25),
        onSelected: (value) {
          final selectedItem =
              menuItems.firstWhere((item) => item.value == value);
          selectedItem.onTap();
        },
        itemBuilder: (context) {
          List<PopupMenuEntry<String>> items = [];

          for (int i = 0; i < menuItems.length; i++) {
            final item = menuItems[i];

            // Determine text color
            Color textColor;
            if (item.label.toLowerCase().contains("remove") ||
                item.label.toLowerCase().contains("delete")) {
              textColor = Colors.red;
            } else if (item.label.toLowerCase().contains("edit")) {
              textColor = Colors.green;
            } else {
              textColor = Constant.BLACK_PRIMARY;
            }

            items.add(
              PopupMenuItem<String>(
                height: 25,
                value: item.value,
                child: Row(
                  children: [
                    SvgPicture.asset(item.iconAsset),
                    SizedBox(width: Constant.SIZE_10),
                    Text(
                      item.label,
                      style: AppStyles.customTextStyle(
                        context,
                        textColor,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
              ),
            );

            if (i < menuItems.length - 1) {
              items.add(const PopupMenuDivider(height: 5.5));
            }
          }

          return items;
        },
        icon: Icon(
          isShowIconVeritcal ? Icons.more_horiz : Icons.more_vert,
          color: color,
        ),
      ),
    );
  }

  static Widget buildPopupMenu({
    required BuildContext context,
    required VoidCallback onRemove,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
      child: PopupMenuButton<String>(
          surfaceTintColor: Constant.WHITE_PRIMARY,
          offset: const Offset(-27, 25),
          onSelected: (value) {
            if (value == 'remove') {
              onRemove();
            }
          },
          itemBuilder: (context) => [
                PopupMenuItem<String>(
                  height: 30,
                  value: 'remove',
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
                      SizedBox(width: Constant.SIZE_10),
                      Text(
                        'Remove',
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          icon: SvgPicture.asset(ImageAndSvgUtils.BACKGROUND_WITH_MENU_ICON)),
    );
  }

  static Future<void> showSuccessDialogueBox({
    required BuildContext context,
    required String title,
    required String message,
    int durationInSeconds = 2,
    required String buttonLabel,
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
            padding: const EdgeInsets.all(48.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                buttonLabel == "nonfuelsale"
                    ? SvgPicture.asset(title, color: Constant.BLACK_SECONDARY)
                    : SvgPicture.asset(title),
                const SizedBox(height: 10.0),

                // Message
                Text(
                  message,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_20),
                  textAlign: TextAlign.center,
                ),
                // const SizedBox(height: 20.0),
              ],
            ),
          ),
        );
      },
    );

    // Close the dialog after the specified duration
    await Future.delayed(Duration(seconds: durationInSeconds));

    // Close the dialog
    Utils.printLog("Im First");

    if (!context.mounted) {
      Utils.printLog("Im Second");
      // ignore: use_build_context_synchronously
      NavUtil.onBackPressed(context);
    }
  }

  static List<String> getDropdownItems(
      String selectedType, DropdownData? dropdownData) {
    if (dropdownData == null) return [];

    Utils.printLog("Selected Type: $selectedType");

    switch (selectedType) {
      case 'fill_type':
        return dropdownData.fillType;
      case 'fuel_type':
        return dropdownData.fuelType;
      case 'status':
        return dropdownData.status;
      case 'product_category':
        return dropdownData.productCategory;
      case 'product_type':
        return dropdownData.productType;
      case 'product_name':
        return dropdownData.productName;
      case 'paymentType':
        return dropdownData.paymentType;
      case 'upi_payment':
        return dropdownData.upiPayment;
      // case 'creditUpiPayment':
      //   return dropdownData.creditUpiPayment;
      case 'brand':
        return dropdownData.brand;
      case 'creditPaymentType':
        return dropdownData.creditUpiPayment;

      default:
        return [];
    }
  }

  static Color handleShiftColor(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
      case "Approve":
      case "Approved":
        return const Color(0xFF268F5D);
      case "Pending":
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      case "Leave":
      case "Rejected":
        return const Color(0xFFF44336);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }


  static Future<String?> getBase64(dynamic image) async {
  if (image == null) return null;

  // CASE 1: File object → convert to base64
  if (image is File) {
    final bytes = await image.readAsBytes();
    return base64Encode(bytes);
  }

  // CASE 2: Base64 string (check if it looks like base64)
  if (image is String && image.contains(RegExp(r'^[A-Za-z0-9+/]+=*$'))) {
    return image;
  }

  // CASE 3: Only filename from API → cannot open file
  if (image is String && image.endsWith(".jpg")) {
    print("⚠ Received only filename → no local file exists: $image");
    return null;
  }

  print("❌ Unknown image type: ${image.runtimeType}");
  return null;
}


  // ✅ Utility to check if a single file is valid
  static bool isValidFile(File? file) {
    if (file == null) return false;

    final path = file.path.trim();
    if (path.isEmpty) {
      Utils.printLog("⚠️ Path is empty → invalid file");
      return false;
    }

    // Check if path contains a directory separator
    if (!(path.contains("/") || path.contains("\\"))) {
      Utils.printLog(
          "⚠️ Path has no directory → just a filename [$path] → invalid file");
      return false;
    }

    // Check if file actually exists
    if (!File(path).existsSync()) {
      Utils.printLog("⚠️ File does not exist at path [$path] → invalid file");
      return false;
    }

    return true;
  }

//  Utility to remove invalid files from a list
  static List<File> removeInvalidFiles(List<File> files) {
    return files.where((file) => isValidFile(file)).toList();
  }

  // Utility method for safe file handling
  static File getValidFile(File? selectedImage) {
    if (selectedImage == null) {
      Utils.printLog(" selectedImage is null → returning empty File");
      return File("");
    }

    final path = selectedImage.path.trim();

    if (path.isEmpty) {
      Utils.printLog(" selectedImage path is empty → returning empty File");
      return File("");
    }

    // Check if path contains a directory separator
    if (!(path.contains("/") || path.contains("\\"))) {
      Utils.printLog(
          " selectedImage path has no directory → just a filename [$path] → returning empty File");
      return File("");
    }

    // Check if file actually exists
    final file = File(path);
    if (!file.existsSync()) {
      Utils.printLog(
          " File does not exist at path [$path] → returning empty File");
      return File("");
    }

    Utils.printLog(" Valid file found at path [$path]");
    return file;
  }

  static BottomNavigationBar buildBottomNavigationBar(
      int currentIndex, WidgetRef ref, BuildContext context) {
    Color selectedColor = Constant.GREEN_PRIMARY;
    Color unselectedColor = Constant.BLACK_SECONDARY;

    // Helper method for icon with top line
    Widget buildNavIcon(String asset, int index) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 2,
            width: 70,
            color: currentIndex == index ? selectedColor : Colors.transparent,
          ),
          const SizedBox(height: 4),
          SvgPicture.asset(
            asset,
            color: currentIndex == index ? selectedColor : unselectedColor,
          ),
        ],
      );
    }

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      backgroundColor: Constant.WHITE_SECONDARY,
      onTap: (index) {
        if (index == currentIndex) return;
        ref.read(bottomNavigationProvider.notifier).state = index;

        switch (index) {
          case 0:
            NavUtil.navigateToPushScreen(context, const DashboardScreen());
            break;
          case 1:
            ref.invalidate(dashboardSalesAndPurchaseFuelProvider);

            NavUtil.navigateToPushScreen(
                context, const DashboardReportsScreen());
            break;
          case 2:
            ref.invalidate(getEmployeeListProvider);
            NavUtil.navigateToPushScreen(context, const EmployeesScreen());
            break;
          case 3:
            ref.invalidate(getCreditCustomerListProvider);
            NavUtil.navigateToPushScreen(
                context, const AdminCreditListScreen());
            break;
          case 4:
            ref.invalidate(getPurchaseListProvider);

            NavUtil.navigateToPushScreen(context, const PurchaseListScreen());
            break;
        }
      },
      selectedItemColor: selectedColor,
      unselectedItemColor: unselectedColor,
      selectedLabelStyle: AppStyles.customTextStyle(
        context,
        selectedColor,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_12,
      ),
      unselectedLabelStyle: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_12,
      ),
      items: <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: buildNavIcon(ImageAndSvgUtils.HOME_ICON, 0),
          label: StringsUtil.HOME_TEXT,
        ),
        BottomNavigationBarItem(
          icon: buildNavIcon(ImageAndSvgUtils.DASHBOARD_ICON, 1),
          label: "Dashboard",
        ),
        BottomNavigationBarItem(
          icon: buildNavIcon(ImageAndSvgUtils.EMPLOYEES_ICON, 2),
          label: "Employee",
        ),
        BottomNavigationBarItem(
          icon: buildNavIcon(ImageAndSvgUtils.CREDIT_CUSTOMER_ICON, 3),
          label: "Credit",
        ),
        BottomNavigationBarItem(
          icon: buildNavIcon(ImageAndSvgUtils.PURCHASE_ICON, 4),
          label: "Purchase",
        ),
      ],
    );
  }

  static Widget buildErrorMessage(
    BuildContext context,
    String? message, {
    double? padding,
  }) {
    final safeMessage = (message == null || message.trim().isEmpty)
        ? StringsUtil.SOMETHING_WENT_WRONG
        : message;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding ?? Constant.CONTAINER_SIZE_16),
        child: Text(
          safeMessage,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class PopupMenuEntryData {
  final String label;
  final String iconAsset;
  final String value;
  final VoidCallback onTap;

  PopupMenuEntryData({
    required this.label,
    required this.iconAsset,
    required this.value,
    required this.onTap,
  });
}

class CropAspectRatioPresetCustom implements CropAspectRatioPresetData {
  @override
  (int, int)? get data => (2, 3);

  @override
  String get name => '2x3 (customized)';
}
