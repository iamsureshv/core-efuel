import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/expense/add_expenses_bottom_sheet.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:path_provider/path_provider.dart';

class ViewDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int id;

  const ViewDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.id,
  });

  @override
  ConsumerState<ViewDGFuellingBottomSheet> createState() =>
      _ViewDGFuellingBottomSheetState();
}

class _ViewDGFuellingBottomSheetState
    extends ConsumerState<ViewDGFuellingBottomSheet> {
  final TextEditingController litresController = TextEditingController();
  final TextEditingController baseValueController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController volumeController = TextEditingController();
  File? receiptImage;
  File? fuelVideo;

  final ImagePicker picker = ImagePicker();

  Future<void> captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      setState(() {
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

  bool _isLoading = false;

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'id': widget.id.toString(),
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.viewExpensesUrl
    });
    Utils.printLog("Params : $params");
    final expensData = ref.watch(viewExpansesListProvider(params));

    // get
    final validationState = ref.watch(addExpensesProvider);
    final selectedImage = ref.watch(selectedImageProvider);

    return Stack(
      children: [
        expensData.when(
          data: (data) {
            litresController.text = data.volume.toString();
            baseValueController.text = data.totalAmount.toString();

            // if (data != null) {
            //   return SizedBox(
            //     height: 200,
            //     child: Center(
            //       child: Text(
            //         "No Data Found",
            //         style: AppStyles.customTextStyle(
            //           context,
            //           Constant.BLACK_PRIMARY,
            //           FontWeight.w500,
            //           Constant.CONTAINER_SIZE_16,
            //         ),
            //       ),
            //     ),
            //   );
            // }

            return Padding(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.header,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ),
                        if (data.expenseId != null)
                          Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              onPressed: () {
                                Utils.showCustomDialogueBox(
                                    context: context,
                                    title: "Confirm Deletion?",
                                    message:
                                        "Are you sure you want to delete this? This action cannot be undone.",
                                    onConfirm: () async {
                                      Utils.printLog("Delete button clicked");

                                      if (mounted) {
                                        setState(() {
                                          _isLoading = true;
                                        });
                                      }
                                      final params = {
                                        'selectedId': data.expenseId,
                                        'partUrl': NetworkUrl.deleteExpensesUrl
                                      };
                                      Utils.printLog("Json Params $params");

                                      final responseData = await ref.read(
                                          deleteExpansesProvider(params)
                                              .future);

                                      if (responseData != null) {
                                        String? message =
                                            responseData.message?.isNotEmpty ==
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
                                                getExpansesListProvider);
                                          });
                                        }

                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                        // ignore: use_build_context_synchronously
                                        NavUtil.onBackPressed(context);
                                      } else {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                    });
                              },
                              icon: SvgPicture.asset(
                                ImageAndSvgUtils.TRASH_BIN_SVG,
                                color: Constant.RED_PRIMARY,
                                width: 20,
                                height: 20,
                              ),
                            ),
                          )
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildTextField(
                            context,
                            "Volume*",
                            "Enter Number",
                            litresController,
                            validationState.volumeError,
                            enabled: false,
                            onChanged: (value) => ref
                                .watch(addExpensesProvider.notifier)
                                .setVolume(value),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildTextField(
                              context,
                              "Total Amount*",
                              "Enter Number",
                              baseValueController,
                              validationState.totalAmountError,
                              enabled: false, onChanged: (value) {
                            ref
                                .watch(addExpensesProvider.notifier)
                                .setTotalAmount(value);
                          }),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    if (data.dgFuelReceiptFile != null)
                      GestureDetector(
                        onTap: () {
                          showImagePopup(context, data.dgFuelReceipt);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              // Show only the file name
                              Expanded(
                                child: Text(
                                  data.dgFuelReceiptFile ?? "",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    SizedBox(height: 24),
                    if (data.dgFuelVideoFile != null)
                      GestureDetector(
                        // onTap: () {
                        //   showImagePopup(context, data.dgFuelVideo);
                        // },

                        onTap: () async {
                          Utils.printLog("Video File ${data.dgFuelVideo}");

                          if (data.dgFuelVideo != null &&
                              data.dgFuelVideo!.isNotEmpty) {
                            final file =
                                await writeBase64VideoToFile(data.dgFuelVideo!);
                            if (file != null) {
                              Utils.printLog("Video File $file");
                              // ignore: use_build_context_synchronously
                              showVideoPopup(context, file);
                            }
                          }
                        },

                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              // Show only the file name
                              Expanded(
                                child: Text(
                                  data.dgFuelVideoFile ?? "",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
                                onPressed: () {
                                  NavUtil.onBackPressed(context);
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    barrierColor: Colors.black54,
                                    builder: (context) => FuelInputDialog(
                                      fuelType: 'Ravi',
                                      child: AddDGFuellingBottomSheet(
                                          data: data,
                                          header: "Update Expense",
                                          isEdit: true),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Edit',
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
                        ]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => SizedBox(
            height: 220,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
          error: (error, stack) => SizedBox(
            height: 200,
            child: Center(
              child: Text(
                "$error",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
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
        // false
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

  void showVideoPopup(BuildContext context, File videoFile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _VideoDialog(file: videoFile),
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
                                  child: (profile != null && profile.isNotEmpty)
                                      ? Image.memory(
                                          base64Decode(profile),
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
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
                                          },
                                        )
                                      : Image.asset(
                                          ImageAndSvgUtils.NO_IMAGE_JPG,
                                          fit: BoxFit.cover,
                                        )),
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
