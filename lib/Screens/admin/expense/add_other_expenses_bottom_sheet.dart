import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_other_expenses_model.dart';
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
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:collection/collection.dart';

class AddOtherDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final ViewOtherExpanseModel? data;

  AddOtherDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddOtherDGFuellingBottomSheet> createState() =>
      _AddOtherDGFuellingBottomSheetState();
}

class _AddOtherDGFuellingBottomSheetState
    extends ConsumerState<AddOtherDGFuellingBottomSheet> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  File? receiptImage;
  File? fuelVideo;
  String? receiptImageFile;

  bool _isLoading = false;
  int expanceId = 0;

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

  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    if (widget.isEdit && widget.data != null) {
      final data = widget.data!;
      amountController.text = data.amount?.toString() ?? '';
      dateController.text = data.expenseDate?.toString() ?? '';
      descriptionController.text = data.description ?? '';
      titleController.text = data.title ?? '';
      expanceId = data.id ?? 0;

      receiptImageFile = data.billImage ?? "";
      if (receiptImageFile != null && receiptImageFile!.isNotEmpty) {
        _base64ToFile(receiptImageFile!, 'receipt_image.jpg').then((file) {
          setState(() {
            receiptImage = file;
          });
          ref.read(selectedImageProvider.notifier).setImage(file);
        });
      }

      _initialValues = {
        "title": titleController.text,
        "date": dateController.text,
        "description": descriptionController.text,
        "amount": amountController.text,
      };
    }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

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
                buildTextField(
                  context,
                  "Title*",
                  "Enter Number",
                  titleController,
                  validationState.titleError,
                  isNumberEnable: false,
                  onChanged: (value) =>
                      ref.watch(addExpensesProvider.notifier).setTitle(value),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: buildTextField(
                        context,
                        "Amount*",
                        "Enter Number",
                        amountController,
                        validationState.totalAmountError,
                        onChanged: (value) => ref
                            .watch(addExpensesProvider.notifier)
                            .setTotalAmount(value),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildDateField("Date*", dateController),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                buildTextField(
                  context,
                  "Description*",
                  "Enter Number",
                  descriptionController,
                  validationState.descriptionError,
                  isNumberEnable: false,
                  onChanged: (value) => ref
                      .watch(addExpensesProvider.notifier)
                      .setDescription(value),
                ),
                SizedBox(height: 16),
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
                        title: 'Capture and upload physical Bill',
                        buttonText: 'Capture Receipt',
                      ),
                const SizedBox(height: 24),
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
                    const SizedBox(width: 10),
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
                            bool hasChanges =
                                !MapEquality().equals(_initialValues, {
                              "title": titleController.text,
                              "date": dateController.text,
                              "description": descriptionController.text,
                              "amount": amountController.text,
                            });

                            if (widget.isEdit && !hasChanges) {
                              Utils.showToasts("No changes detected", context,
                                  ToastGravity.CENTER);
                              return;
                            }
                            if (receiptImage == null) {
                              Utils.showToasts("Please upload documents",
                                  context, ToastGravity.CENTER);
                              return;
                            }

                            bool isValid = ref
                                .watch(addExpensesProvider.notifier)
                                .validateOtherExpenses(
                                    context,
                                    titleController.text,
                                    amountController.text,
                                    descriptionController.text);
                            Utils.printLog("$isValid");
                            if (isValid) {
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
                                          // 'id': widget.data!.id.toString(),
                                          'jsonKey1': "otherExpensesInput",
                                          'jsonData': widget.isEdit
                                              ? getDespensingUnitJsonData()
                                              : getDespensingUnitJsonData(),
                                          'filekeyname1': "billImage",
                                          "image1": receiptImage,

                                          'url': widget.isEdit
                                              ? "${NetworkUrl.updateOtherExpensesUrl}?expenseId=$expanceId"
                                              : NetworkUrl.addOtherExpensesUrl,
                                        };
                                        Utils.printLog("Json Params $params");

                                        final SuccessErrorMessageModel
                                            responseData;
                                        if (widget.isEdit) {
                                          responseData = await ref.read(
                                              updateOtherExpensesProvider(
                                                      params)
                                                  .future);
                                        } else {
                                          responseData = await ref.read(
                                              addOtherExpensesToAPiProvider(
                                                      params)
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
                            } else {
                              Utils.showToasts(
                                  "Please fill all mandatory fields",
                                  context,
                                  ToastGravity.CENTER);
                            }
                          },
                          child: Text(
                            widget.isEdit ? 'Update' : 'Submit',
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

  Map<String, dynamic> getDespensingUnitJsonData() {
    Utils.printLog("Adding dispensing unit");

    final data = {
      "title": titleController.text,
      "amount": amountController.text,
      "description": descriptionController.text,
      "expenseDate": dateController.text,
      "petrolPumpId": petrolPumpId,
      "userId": loginUserId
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

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool isNumberEnable = true,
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
              if (isNumberEnable) FilteringTextInputFormatter.digitsOnly,
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType:
                isNumberEnable ? TextInputType.number : TextInputType.name,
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
        print('Selected Date: $date');

        String formattedDate = DateFormat('dd-MM-yyyy').format(date);
        // if (label == "From Date") {
        setState(() {
          dateController.text = formattedDate;
        });
        // }
      },
      currentTime: now,
      locale: picker.LocaleType.en,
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
      return Image.file(
        profile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage();
        },
      );
    } else if (profile is String && profile.contains(',')) {
      try {
        return Image.memory(
          base64Decode(
              profile.split(',').last), // support for data:image/png;base64,...
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildFallbackImage();
          },
        );
      } catch (_) {
        return _buildFallbackImage();
      }
    } else if (profile is String) {
      return Image.asset(
        profile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage();
        },
      );
    } else {
      return _buildFallbackImage();
    }
  }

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

  // void showImagePopup(BuildContext context, File? receiptImage) {}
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
