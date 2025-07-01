import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class AddCertificateBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  AddCertificateBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddCertificateBottomSheet> createState() =>
      _AddCertificateBottomSheetState();
}

class _AddCertificateBottomSheetState
    extends ConsumerState<AddCertificateBottomSheet> {
  final TextEditingController certificateController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  int certificateId = 0;
  List<File> receiptImages = [];
  bool _isLoading = false;
  Future<void> captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      setState(() {
        receiptImages.add(File(croppedImage.path));
      });
    });
  }

  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit) {
      final certificateDate = widget.data;
      certificateId = certificateDate?.id ?? 0;
      certificateController.text = certificateDate?.certificateName ?? "";
      dateController.text = certificateDate?.expireDate ?? "";

      if (certificateDate?.imageDetails != null &&
          certificateDate!.imageDetails!.isNotEmpty) {
        _loadAllBase64Images(certificateDate.imageDetails!);
      }

      _initialValues = {
        "certificateName": certificateController.text,
        "date": dateController.text,
      };
    }
  }

  Future<void> _loadAllBase64Images(List<ImageDetails> imageDetails) async {
    List<File> tempFiles = [];

    for (var detail in imageDetails) {
      final base64Str = detail.certificateImages;
      final fileName = detail.imageName ?? 'Receipt.png';

      if (base64Str != null && base64Str.isNotEmpty) {
        try {
          final file = await _base64ToFile(base64Str, fileName);
          tempFiles.add(file);
        } catch (e) {
          debugPrint("Error decoding base64 image: $e");
        }
      }
    }

    if (mounted) {
      setState(() {
        receiptImages = tempFiles;
      });
    }
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 10,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: buildTextField(
                          context,
                          "Certificate Name*",
                          "Enter Number",
                          certificateController,
                          validationState.totalAmountError, onChanged: (value) {
                        ref
                            .watch(addExpensesProvider.notifier)
                            .setTotalAmount(value);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildDateField("Expiry Date*", dateController),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                if (receiptImages.length < 2)
                  DottedBoxCaptureButton(
                    onPressed: captureReceipt,
                    title: 'Please capture and upload the certificate',
                    buttonText: 'Capture Receipt',
                  ),
                const SizedBox(height: 12),
                if (receiptImages.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: receiptImages.map((image) {
                      final fileName = image.path.split('/').last;

                      return GestureDetector(
                        onTap: () async {
                          if (fileName.isNotEmpty) {
                            NavUtil.navigateToPushScreen(
                              context,
                              ImagePreviewPage(
                                imageUrls: [image],
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Image not available')),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.only(left: 12),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                ImageAndSvgUtils.IMG_PLACEHOLDER,
                                color: Constant.BLACK_SECONDARY,
                              ),
                              const SizedBox(width: 10),
                              if (fileName.isNotEmpty)
                                Expanded(
                                  child: Text(
                                    fileName,
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                                ),
                              Utils.buildPopupMenu(
                                context: context,
                                onRemove: () {
                                  setState(() {
                                    receiptImages.remove(image);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          style: AppStyles.outlineButtonStyle(),
                          onPressed: () {
                            NavUtil.onBackPressed(context);
                          },
                          child: Text(
                            'Cancel',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.GREEN_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff06883E),
                            foregroundColor: Constant.WHITE_PRIMARY,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_12,
                            ),
                          ),
                          onPressed: () {
                            bool isValid = ref
                                .watch(addExpensesProvider.notifier)
                                .validateCertificates(
                                    context, certificateController.text);
                            if (isValid) {
                              bool hasChanges =
                                  !MapEquality().equals(_initialValues, {
                                "certificateName": certificateController.text,
                                "date": dateController.text,
                                // "fuelVideo": fuelVideoFile ?? "",
                              });
                              if (widget.isEdit && !hasChanges) {
                                Utils.showToasts("No changes detected", context,
                                    ToastGravity.CENTER);
                                return;
                              }
                              if (receiptImages.isNotEmpty) {
                                Utils.showCustomDialogueBox(
                                    context: context,
                                    title: "Confirm Submission?",
                                    message:
                                        "You have uploaded the image. Do you want to submit it now?",
                                    onConfirm: () async {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = true;
                                        });
                                      }

                                      try {
                                        final params = {
                                          'jsonKey1': "certificateData",
                                          'jsonData': widget.isEdit
                                              ? getUpdateCertificateJsonData()
                                              : getCreateCertificateJsonData(),
                                          'filekeyname3': "files",
                                          "image3": receiptImages,
                                          'url': widget.isEdit
                                              ? NetworkUrl.updateCertificateUrl
                                              : NetworkUrl.addCertificateUrl,
                                        };
                                        Utils.printLog("Json Params $params");

                                        final SuccessErrorMessageModel
                                            responseData;
                                        if (widget.isEdit) {
                                          responseData = await ref.read(
                                              updateCertificateProvider(params)
                                                  .future);
                                        } else {
                                          responseData = await ref.read(
                                              addCertificateAPiProvider(params)
                                                  .future);
                                        }
                                        if (responseData != null) {
                                          String? message = responseData
                                                      .message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error;

                                          Utils.printLog(
                                              "Final Message: $message");

                                          if (message != null &&
                                              message.isNotEmpty) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                              Utils.showToasts(message, context,
                                                  ToastGravity.CENTER);
                                              ref.invalidate(
                                                  getAllCertificateProvider);

                                              if (mounted) {
                                                setState(() {
                                                  _isLoading = false;
                                                });
                                              }

                                              NavUtil.navigateToPushScreen(
                                                  context, CertificateList());
                                            });
                                          }
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      }
                                    });
                              } else {
                                Utils.showToasts("please upload certificate",
                                    context, ToastGravity.CENTER);
                              }
                            } else {
                              Utils.showToasts(
                                  "Please fill all mandatory fields",
                                  context,
                                  ToastGravity.CENTER);
                            }
                          },
                          child: Text(
                            'Submit',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          )
      ],
    );
  }

  Map<String, dynamic> getUpdateCertificateJsonData() {
    Utils.printLog("Adding dispensing unit");

    final data = {
      "id": certificateId,
      "petrolPumpId": petrolPumpId,
      "certificateName": certificateController.text,
      "expireDate": dateController.text
    };
    return data;
  }

  Map<String, dynamic> getCreateCertificateJsonData() {
    Utils.printLog("Adding dispensing unit");

    final data = {
      "petrolPumpId": petrolPumpId,
      "certificateName": certificateController.text,
      "expireDate": dateController.text
    };
    return data;
  }

  Widget _buildDateField(
      String label, TextEditingController selectedController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 45,
          child: TextFormField(
            readOnly: true,
            controller: selectedController,
            onTap: () => _selectDate(label),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CALENDAR_SVG,
                  color: const Color(0xFF666666),
                  height: 18.8,
                  width: 15,
                ),
                onPressed: () => _selectDate(label),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              hintText: "DD/MM/YYYY",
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
                  color: Color(0xFF007A4D), // Green Border when focused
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
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(const Duration(days: 0)),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        String formattedDate = DateFormat('dd-MM-yyyy').format(date);
        setState(() {
          dateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Future<File?> writeBase64VideoToFile(String base64Video) async {
    try {
      final bytes = base64Decode(base64Video);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_video.mp4');
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      print('Error writing video to file: $e');
      return null;
    }
  }

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool enabled = true,
    bool autoCaptialTrue = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            textCapitalization: TextCapitalization.characters,
            enabled: enabled,
            inputFormatters: [
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType: TextInputType.name,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              hintText: hintText,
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
              errorText: errorText,
              errorStyle: const TextStyle(
                color: Colors.transparent,
                fontSize: 0,
              ),
              // Focused Border (When clicked)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF007A4D), // Green Border when focused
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
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

/**
   * This method is used to show  profile image , 
   * */
  // void showImagePopup(BuildContext context, var profile) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape:
  //             RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
  //         child: Stack(
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               height: Constant.CONATAINER_SIZE_400,
  //               color: Constant.transparent,
  //               child: Column(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   Expanded(
  //                     child: GestureDetector(
  //                       onTap: () {},
  //                       child: Center(
  //                         child: Padding(
  //                           padding: EdgeInsets.only(
  //                               left: Constant.CONTAINER_SIZE_20,
  //                               top: Constant.CONTAINER_SIZE_40,
  //                               bottom: Constant.CONTAINER_SIZE_20,
  //                               right: Constant.CONTAINER_SIZE_20),
  //                           child: Container(
  //                             height: double.infinity,
  //                             width: double.infinity,
  //                             child: ClipRRect(
  //                               borderRadius:
  //                                   BorderRadius.circular(Constant.SIZE_10),
  //                               child: _buildImageWidget(profile),
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             Positioned(
  //               top: Constant.SIZE_07,
  //               right: Constant.SIZE_05,
  //               child: GestureDetector(
  //                 onTap: () {
  //                   Navigator.pop(context);
  //                 },
  //                 child: const Icon(Icons.close),
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _buildImageWidget(dynamic profile) {
  //   if (profile is File) {
  //     Utils.printLog("Image Is File $profile");
  //     return Image.file(
  //       profile,
  //       fit: BoxFit.cover,
  //       errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
  //     );
  //   } else if (profile is String) {
  //     try {
  //       if (profile.contains(',') && profile.contains('base64')) {
  //         // Handle prefixed base64 string (e.g., data:image/png;base64,...)
  //         Utils.printLog("Image Is Prefixed Base64 $profile");
  //         final base64Str = profile.split(',').last;
  //         return Image.memory(
  //           base64Decode(base64Str),
  //           fit: BoxFit.cover,
  //           errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
  //         );
  //       } else if (_isBase64(profile)) {
  //         // Handle raw base64 string
  //         Utils.printLog("Image Is Raw Base64 $profile");
  //         return Image.memory(
  //           base64Decode(profile),
  //           fit: BoxFit.cover,
  //           errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
  //         );
  //       } else {
  //         // Treat as asset path
  //         Utils.printLog("Image Is Asset $profile");
  //         return Image.asset(
  //           profile,
  //           fit: BoxFit.cover,
  //           errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
  //         );
  //       }
  //     } catch (_) {
  //       return _buildFallbackImage();
  //     }
  //   } else {
  //     return _buildFallbackImage();
  //   }
  // }

  // /// Optional: A helper to loosely validate base64 strings
  // bool _isBase64(String str) {
  //   final base64RegExp = RegExp(r'^[A-Za-z0-9+/=]+\s*$');
  //   return base64RegExp.hasMatch(str) &&
  //       str.length > 100; // add length to reduce false positives
  // }

  // Widget _buildFallbackImage() {
  //   return Container(
  //     color: Colors.grey[200],
  //     child: const Center(
  //       child: Icon(
  //         Icons.broken_image,
  //         color: Colors.grey,
  //         size: 50,
  //       ),
  //     ),
  //   );
  // }

  void showVideoPopup(BuildContext context, File videoFile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VideoDialog(file: videoFile),
    );
  }
}

class _VideoDialog extends StatefulWidget {
  final File file;

  const _VideoDialog({required this.file});

  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            // width: 300,
            height: 300,
            padding: const EdgeInsets.all(16),
            child: _controller.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, size: 24),
            ),
          ),
        ],
      ),
    );
  }
}

class DottedContainer extends StatelessWidget {
  final VoidCallback onPressed;
  final String title;
  final String buttonText;

  const DottedContainer({
    required this.onPressed,
    required this.title,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey,
          style: BorderStyle
              .solid, // For solid dotted style you can replace with dashed
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.upload_file, size: 40, color: Colors.grey),
          SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[700]),
          ),
          SizedBox(height: 16),
          TextButton(
            onPressed: onPressed,
            child: Text(
              buttonText,
              style:
                  TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
