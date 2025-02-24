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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ShiftStartBottomSheet extends ConsumerStatefulWidget {
  const ShiftStartBottomSheet({
    super.key,
  });

  @override
  _ShiftStartBottomSheetState createState() => _ShiftStartBottomSheetState();
}

class _ShiftStartBottomSheetState extends ConsumerState<ShiftStartBottomSheet> {
  String currentMonth = '';
  String currentDate = '';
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
                      'Shift Start',
                      style: AppStyles.customTextStyle(
                        context,
                        const Color(0xFF333333),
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
                      child: (selectedImage != null)
                          ? Stack(
                              children: [
                                Image.file(
                                  selectedImage,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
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
                                            .read(
                                                selectedImageProvider.notifier)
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
                                            SvgPicture.asset(
                                                ImageAndSvgUtils.TRASH_BIN_SVG),
                                            const SizedBox(width: 8),
                                            Text(
                                              "Remove",
                                              textAlign: TextAlign.center,
                                              style: AppStyles.customTextStyle(
                                                context,
                                                const Color(0xFFF44336),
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
                                  'Shift Start with Selfie Verification',
                                  style: AppStyles.customTextStyle(
                                    context,
                                    const Color(0xFF333333),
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
                                            const Color(0xFF268F5D),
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
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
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
                                vertical: Constant.CONTAINER_SIZE_15),
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.SIZE_08),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            getCurrerntDateAndMonth();

                            showCustomDialogueBox(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff06883E),
                            foregroundColor: Constant.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
                            ),
                            padding: EdgeInsets.symmetric(
                                vertical: Constant.CONTAINER_SIZE_15),
                          ),
                          child: Text(
                            'Shift Start',
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.white,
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
          Positioned(
            top: -50,
            right: 12,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close,
                  size: 24,
                  color: Colors.black,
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
    String month = DateFormat("MMM-yyyy").format(now);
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

  void showCustomDialogueBox(
    BuildContext context,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          surfaceTintColor: Constant.white,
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
                          "Confirm Shift Start?",
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF333333), FontWeight.w600, 20),
                        ),
                      ),
                      SizedBox(height: 10.0),
                      // (icon != StringsUtil.EMPTY)
                      //     ? SvgPicture.asset(
                      //         icon,
                      //        )
                      //     : Container(),
                      // SizedBox(height: 20.0),
                      Text(
                        "Are you sure you want to start the shift?",
                        style: AppStyles.customTextStyle(context,
                            const Color(0xFF666666), FontWeight.w400, 16),
                        textAlign: TextAlign.left,
                      ),
                      SizedBox(height: 20.0),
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
                              // width: 200,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final selectedImage =
                                      ref.watch(selectedImageProvider);

                                  Navigator.pop(context);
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
                                        addAndCloseShiftProvider(params)
                                            .future);

                                    if (responseData != null) {
                                      Utils.printLog(responseData.status!);
                                    }
                                  } catch (e) {
                                    Utils.printLog(
                                        'Error in Deletion button onPressed: $e');
                                  }
                                },
                                style: AppStyles.alertBoxButtonStyle(),
                                child: Text(
                                  'Yes',
                                  style: AppStyles.customTextStyle(context,
                                      Constant.white, FontWeight.w500, 16),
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
                    child: Icon(Icons.close),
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
      "shiftStart": currentDate,
      "shiftEnd": currentDate,
      "action": "START",
      "status": "PRESENT",
      "month": currentMonth,
      "location": {"latitude": "12.9716", "longitude": "77.5946"},
      // "location": {"latitude": lat, "longitude": lang},
      "leave": null
    };
    return data;
  }
}
