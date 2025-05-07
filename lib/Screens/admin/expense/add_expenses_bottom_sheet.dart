import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_expanse_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class AddDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ViewExpensesModel? data;

  AddDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddDGFuellingBottomSheet> createState() =>
      _AddDGFuellingBottomSheetState();
}

class _AddDGFuellingBottomSheetState
    extends ConsumerState<AddDGFuellingBottomSheet> {
  final TextEditingController volumeController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  File? receiptImage;
  String? receiptImageFile;
  String? fuelVideoFile;

  File? fuelVideo;
  int expanceId = 0;
  bool isModift = true;
  final ImagePicker picker = ImagePicker();
  bool _isLoading = false;
  Future<void> captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      setState(() {
        isModift = false;
        receiptImage = File(croppedImage.path);
        ref
            .read(selectedImageProvider.notifier)
            .setImage(File(croppedImage.path));
      });
    });
  }

  Future<void> chooseVideo() async {
    final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        fuelVideo = File(pickedFile.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.data != null) {
      // volumeController.addListener(() {
      //   final amount = calculateAmount();
      //   amountController.text = amount.toStringAsFixed(2);
      // });
      final data = widget.data!;
      amountController.text = data.totalAmount?.toString() ?? '';
      volumeController.text = data.volume?.toString() ?? '';
      expanceId = data.expenseId ?? 0;
      // Base64 Image
      receiptImageFile = data.dgFuelReceipt ?? "";
      if (receiptImageFile != null && receiptImageFile!.isNotEmpty) {
        _base64ToFile(receiptImageFile!, data.dgFuelReceipt ?? "Receipt.png")
            .then((file) {
          setState(() {
            receiptImage = file;
          });
          ref.read(selectedImageProvider.notifier).setImage(file);
        });
      }

      // Base64 Video
      fuelVideoFile = data.dgFuelVideo ?? "";
      if (fuelVideoFile != null && fuelVideoFile!.isNotEmpty) {
        _base64ToFile(fuelVideoFile!, 'fuel_video.mp4').then((file) {
          setState(() {
            fuelVideo = file;
          });
        });
      }
    }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  double getFuelPrice(AsyncValue<List<PriceDetailsModel>> productPrices) {
    return productPrices.maybeWhen(
      data: (prices) {
        if (prices.isEmpty) return 0.0;

        final fuelData = prices.firstWhere(
          (element) => element.fuelType == "HSD",
          orElse: () =>
              PriceDetailsModel(quantity: "1L", fuelType: "", price: "0.0"),
        );

        return double.tryParse(fuelData.price.toString()) ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    final productPrices = ref.watch(getProductPriceListProvider("Fuel"));
    final pricePerLitre = getFuelPrice(productPrices);

    final volume = double.tryParse(volumeController.text) ?? 0.0;
    final totalAmount = (volume * pricePerLitre).toStringAsFixed(2);
    amountController.text = totalAmount;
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
                        "Volume*",
                        "Enter Number",
                        volumeController,
                        validationState.volumeError,
                        onChanged: (value) {
                          final volume = double.tryParse(value) ?? 0.0;

                          if (volume > 500) {
                            volumeController.clear();

                            ref
                                .read(addExpensesProvider.notifier)
                                .setVolume("");
                            Utils.showToasts(
                                "Volume must be less than or equal to 500 litres",
                                context,
                                ToastGravity.CENTER);
                          } else {
                            ref
                                .read(addExpensesProvider.notifier)
                                .setVolume(value);
                          }
                        },
                        // onChanged: (value) => ref
                        //     .watch(addExpensesProvider.notifier)
                        //     .setVolume(value),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: buildTextField(
                          context,
                          "Total Amount*",
                          "Enter Number",
                          amountController,
                          enabled: false,
                          validationState.totalAmountError, onChanged: (value) {
                        ref
                            .watch(addExpensesProvider.notifier)
                            .setTotalAmount(value);
                      }),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                receiptImage != null
                    ? GestureDetector(
                        onTap: () async {
                          if (widget.isEdit) {
                            showImagePopup(context, receiptImage);
                          } else {
                            showImagePopup(context, receiptImage);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              // Show only the file name
                              if (receiptImage != null)
                                Expanded(
                                  child: Text(
                                    receiptImage!.path.split('/').last,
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
                                    receiptImage = null;
                                  });
                                  ref.invalidate(selectedImageProvider);
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                    : DottedBoxCaptureButton(
                        onPressed: captureReceipt,
                        title: 'Please capture and upload the DG fuel receipt',
                        buttonText: 'Capture Receipt',
                      ),
                SizedBox(height: 24),
                fuelVideo != null
                    ? GestureDetector(
                        onTap: () async {
                          if (widget.isEdit) {
                            showVideoPopup(context, fuelVideo!);
                          } else {
                            showVideoPopup(context, fuelVideo!);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              // Show only the file name
                              if (fuelVideo != null)
                                Expanded(
                                  child: Text(
                                    fuelVideo!.path.split('/').last,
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
                                    fuelVideo = null;
                                  });
                                  ref.invalidate(selectedImageProvider);
                                },
                              ),
                            ],
                          ),
                        ),
                      )
                    : DottedBoxCaptureButton(
                        onPressed: chooseVideo,
                        title:
                            'Please record and upload a video of the DG fuel filling.\nEnsure your video file does not exceed 10 MB.',
                        buttonText: 'Choose',
                      ),
                SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          style: AppStyles.outlineButtonStyle(),
                          onPressed: () {},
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
                                .login(context, volumeController.text,
                                    amountController.text);
                            if (isValid) {
                              if (fuelVideo == null && receiptImage == null) {
                                Utils.showToasts("Please upload documents",
                                    context, ToastGravity.CENTER);
                              } else {
                                Utils.showCustomDialogueBox(
                                    context: context,
                                    title: "Confirm Submission?",
                                    message:
                                        "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                                    onConfirm: () async {
                                      if (receiptImage != null) {
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = true;
                                          });
                                        }

                                        try {
                                          final params = {
                                            'jsonKey1': "dgFuellingInput",
                                            'jsonData': widget.isEdit
                                                ? getDespensingUnitJsonData()
                                                : getDespensingUnitJsonData(),
                                            'filekeyname1': "receiptImage",
                                            "image1": receiptImage,
                                            'filekeyname2': "fillingVideo",
                                            "image2": fuelVideo,
                                            'url': widget.isEdit
                                                ? "${NetworkUrl.updateExpensesUrl}?expenseId=$expanceId"
                                                : NetworkUrl.addExpensesUrl,
                                          };
                                          Utils.printLog("Json Params $params");

                                          final SuccessErrorMessageModel
                                              responseData;
                                          if (widget.isEdit) {
                                            responseData = await ref.read(
                                                updateDgFuelProvider(params)
                                                    .future);
                                          } else {
                                            responseData = await ref.read(
                                                addExpensesToAPiProvider(params)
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
                                                Utils.showToasts(
                                                    message,
                                                    context,
                                                    ToastGravity.CENTER);
                                                ref.invalidate(
                                                    getExpansesListProvider);

                                                NavUtil.onBackPressed(context);
                                                if (mounted) {
                                                  setState(() {
                                                    _isLoading = false;
                                                  });
                                                }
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
                                      } else {
                                        Utils.showToasts("please take selfie",
                                            context, ToastGravity.CENTER);
                                      }

                                      // efuel/adddgfuel
                                    });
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

  Map<String, dynamic> getDespensingUnitJsonData() {
    Utils.printLog("Adding dispensing unit");

    final data = {
      "userId": 2,
      "petrolPumpId": 2,
      "litre": volumeController.text,
      "totalAmount": amountController.text
    };
    return data;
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
              FilteringTextInputFormatter.digitsOnly,
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType: TextInputType.number,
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
  void showImagePopup(BuildContext context, var profile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: Constant.CONATAINER_SIZE_400,
                color: Constant.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {},
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: Constant.CONTAINER_SIZE_20,
                                top: Constant.CONTAINER_SIZE_40,
                                bottom: Constant.CONTAINER_SIZE_20,
                                right: Constant.CONTAINER_SIZE_20),
                            child: Container(
                              height: double.infinity,
                              width: double.infinity,
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(Constant.SIZE_10),
                                child: _buildImageWidget(profile),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: Constant.SIZE_07,
                right: Constant.SIZE_05,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageWidget(dynamic profile) {
    if (profile is File) {
      Utils.printLog("Image Is File $profile");
      return Image.file(
        profile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
      );
    } else if (profile is String) {
      try {
        if (profile.contains(',') && profile.contains('base64')) {
          // Handle prefixed base64 string (e.g., data:image/png;base64,...)
          Utils.printLog("Image Is Prefixed Base64 $profile");
          final base64Str = profile.split(',').last;
          return Image.memory(
            base64Decode(base64Str),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        } else if (_isBase64(profile)) {
          // Handle raw base64 string
          Utils.printLog("Image Is Raw Base64 $profile");
          return Image.memory(
            base64Decode(profile),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        } else {
          // Treat as asset path
          Utils.printLog("Image Is Asset $profile");
          return Image.asset(
            profile,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        }
      } catch (_) {
        return _buildFallbackImage();
      }
    } else {
      return _buildFallbackImage();
    }
  }

  /// Optional: A helper to loosely validate base64 strings
  bool _isBase64(String str) {
    final base64RegExp = RegExp(r'^[A-Za-z0-9+/=]+\s*$');
    return base64RegExp.hasMatch(str) &&
        str.length > 100; // add length to reduce false positives
  }

  // Widget _buildImageWidget(dynamic profile) {
  //   if (profile is File) {
  //     Utils.printLog("Image Is File $profile");
  //     return Image.file(
  //       profile,
  //       fit: BoxFit.cover,
  //       errorBuilder: (context, error, stackTrace) {
  //         return _buildFallbackImage();
  //       },
  //     );
  //   } else if (profile is String && profile.contains(',')) {

  //     try {
  //             Utils.printLog("Image Is Base64 $profile");

  //       return Image.memory(
  //         base64Decode(
  //             profile.split(',').last), // support for data:image/png;base64,...
  //         fit: BoxFit.cover,
  //         errorBuilder: (context, error, stackTrace) {
  //           return _buildFallbackImage();
  //         },
  //       );
  //     } catch (_) {
  //       return _buildFallbackImage();
  //     }
  //   } else if (profile is String) {
  //           Utils.printLog("Image Is String $profile");

  //     return Image.asset(
  //       profile,
  //       fit: BoxFit.cover,
  //       errorBuilder: (context, error, stackTrace) {
  //         return _buildFallbackImage();
  //       },
  //     );
  //   } else {
  //     return _buildFallbackImage();
  //   }
  // }

  Widget _buildFallbackImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(
          Icons.broken_image,
          color: Colors.grey,
          size: 50,
        ),
      ),
    );
  }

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
