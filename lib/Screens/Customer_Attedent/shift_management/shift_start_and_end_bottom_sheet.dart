import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ShiftStartBottomSheet extends ConsumerStatefulWidget {
  const ShiftStartBottomSheet({
    super.key,
    required this.status,
    required this.startDate,
  });

  final String status;
  final String startDate;
  @override
  _ShiftStartBottomSheetState createState() => _ShiftStartBottomSheetState();
}

class _ShiftStartBottomSheetState extends ConsumerState<ShiftStartBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_20)),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      widget.status == "Ongoing" ? 'Shift End' : 'Shift Start',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  SizedBox(
                    height: 300,
                    width: double.infinity,
                    child: DottedBorder(
                      color: const Color(0xFF59C290),
                      strokeWidth: 1,
                      dashPattern: [Constant.SIZE_10, Constant.SIZE_07],
                      borderType: BorderType.RRect,
                      radius: Radius.circular(Constant.CONTAINER_SIZE_12),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                        child: (selectedImage != null)
                            ? Stack(
                                children: [
                                  Positioned.fill(
                                    child: Image.file(
                                      selectedImage,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    left: 0,
                                    right: 0,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18.0),
                                      child: GestureDetector(
                                        onTap: () {
                                          ref
                                              .read(selectedImageProvider
                                                  .notifier)
                                              .removeImage();
                                        },
                                        child: Container(
                                          height: 35,
                                          width: Constant.CONTAINER_SIZE_100,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF3F3F3),
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(10)),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(ImageAndSvgUtils
                                                  .TRASH_BIN_SVG),
                                              const SizedBox(width: 8),
                                              Text(
                                                "Remove",
                                                textAlign: TextAlign.center,
                                                style:
                                                    AppStyles.customTextStyle(
                                                  context,
                                                  Constant.RED_PRIMARY,
                                                  FontWeight.w500,
                                                  Constant.CONTAINER_SIZE_16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    widget.status == "Ongoing"
                                        ? 'Shift End with Selfie Verification'
                                        : 'Shift Start with Selfie Verification',
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        takePicture(context);
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                              ImageAndSvgUtils.CAMERA_SVG),
                                          SizedBox(width: Constant.SIZE_05),
                                          Text(
                                            "Take Selfie",
                                            textAlign: TextAlign.center,
                                            style: AppStyles.customTextStyle(
                                              context,
                                              Constant.GREEN_PRIMARY,
                                              FontWeight.w500,
                                              Constant.CONTAINER_SIZE_16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          label: Text(
                            'Cancel',
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Constant.GREEN_PRIMARY,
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
                            if (selectedImage != null) {
                              getCurrerntDateAndMonth();

                              await showCustomDialogueBox(
                                  context, widget.status, () async {
                                final selectedImage =
                                    ref.watch(selectedImageProvider);

                                if (mounted) {
                                  setState(() {
                                    _isLoading = true;
                                  });
                                }

                                try {
                                  final params = {
                                    'jsonKeyName': "shift",
                                    'jsonData': getShiftStartAndEndJsonData(),
                                    'filekeyname': "shiftSelfie",
                                    "selectedImage": selectedImage,
                                    'url': NetworkUrl.shiftStartAndEndUrl,
                                  };
                                  Utils.printLog("Json Params $params");

                                  final responseData = await ref.read(
                                      addAndCloseShiftProvider(params).future);

                                  if (responseData != null) {
                                    String? message =
                                        responseData.message?.isNotEmpty == true
                                            ? responseData.message
                                            : responseData.error;

                                    Utils.printLog("Final Message: $message");

                                    if (message != null && message.isNotEmpty) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        Utils.showToasts(message, context,
                                            ToastGravity.CENTER);

                                        // Utils.showToast(message);
                                      });
                                    }

                                    ref.invalidate(getShiftLitProvider);

                                    if (mounted) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }

                                    // ignore: use_build_context_synchronously
                                    NavUtil.onBackPressed(context);
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }

                                  Utils.printLog(
                                      'Error in Deletion button onPressed: $e');
                                }
                              });
                            } else {
                              Utils.showToasts("Please take selfie first",
                                  context, ToastGravity.CENTER);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.GREEN_PRIMARY,
                            foregroundColor: Constant.WHITE_PRIMARY,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
                            ),
                            padding: EdgeInsets.symmetric(
                                vertical: Constant.CONTAINER_SIZE_10),
                          ),
                          child: Text(
                            widget.status == "Ongoing"
                                ? "Shift End"
                                : 'Shift Start',
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            SizedBox(
              height: Constant.CONTAINER_SIZE_350,
              child: Center(
                child: ColorLoader3(),
              ),
            ),
          Positioned(
            top: -Constant.CONTAINER_SIZE_50,
            right: Constant.CONTAINER_SIZE_12,
            child: GestureDetector(
              onTap: () {
                NavUtil.onBackPressed(context);
              },
              child: Container(
                padding: EdgeInsets.all(Constant.SIZE_08),
                decoration: const BoxDecoration(
                  color: Constant.WHITE_PRIMARY,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                    ),
                  ],
                ),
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
    );
  }

  void getCurrerntDateAndMonth() {
    DateTime now = DateTime.now();
    // Format for "shiftEnd": "20-02-2025 17:00"
    String shiftEnd = DateFormat("dd-MM-yyyy HH:mm").format(now);
    // Format for "month": "Feb-2025"
    String month = DateFormat("MMMM-yyyy").format(now);
    setState(() {
      currentDate = shiftEnd;
      currentMonth = month;
    });
  }

  void takePicture(BuildContext context) {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      setState(() {
        ref
            .read(selectedImageProvider.notifier)
            .setImage(File(croppedImage.path));
      });
    });
  }

  Future<void> showCustomDialogueBox(
    BuildContext context,
    String status,
    VoidCallback onConfirm, // Accept callback function
  ) async {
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
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: Constant.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: Text(
                          status == "Ongoing"
                              ? "Confirm Shift End?"
                              : "Confirm Shift Start?",
                          style: AppStyles.customTextStyle(context,
                              Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        status == "Ongoing"
                            ? "Are you sure you want to End the shift?"
                            : "Are you sure you want to start the shift?",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 16),
                        textAlign: TextAlign.left,
                      ),
                      const SizedBox(height: 20.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Container(
                              // width: 200,
                              child: OutlinedButton(
                                onPressed: () {
                                  NavUtil.onBackPressed(context);
                                },
                                style: AppStyles.outlineButtonStyle(),
                                child: Text(
                                  'No',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF268F5D),
                                      FontWeight.w500,
                                      16),
                                  // style: AppStyles.subHeadingBlueStyle()
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20.0),
                          Expanded(
                            child: SizedBox(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close the dialog
                                  onConfirm(); // Execute callback function
                                },
                                style: AppStyles.alertBoxButtonStyle(),
                                child: Text(
                                  'Yes',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.WHITE_PRIMARY,
                                      FontWeight.w500,
                                      16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 0,
                  right: -3,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic> getShiftStartAndEndJsonData() {
    final lat = ref.watch(latitudeProvider);
    final lang = ref.watch(longitudeProvider);

    final data = {
      "userId": NetworkUrl.USER_ID,
      "shiftStart":
          widget.status == "Starting" ? currentDate : widget.startDate,
      "shiftEnd": widget.status == "Ongoing" ? currentDate : null,
      "action": widget.status == "Starting" ? "START" : "END",
      "status": "PRESENT",
      "month": currentMonth,
      "location": {"latitude": lat.toString(), "longitude": lang.toString()},
    };
    return data;
  }
}
