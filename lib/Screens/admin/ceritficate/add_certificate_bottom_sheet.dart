import 'dart:io';
import 'dart:convert';

import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class AddCertificateBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const AddCertificateBottomSheet({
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
  final TextEditingController _certificateController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final List<File> _receiptImages = [];
  final Map<String, String> _initialValues = {};
  int _certificateId = 0;
  int _petrolPumpId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    if (widget.isEdit && widget.data != null) {
      _populateEditData(widget.data!);
    }
  }

  Future<void> _loadUserData() async {
    _petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  void _populateEditData(CertificateData data) {
    _certificateId = data.id ?? 0;
    _certificateController.text = data.certificateName ?? '';
    _dateController.text = data.expireDate ?? '';
    _initialValues["certificateName"] = _certificateController.text;
    _initialValues["date"] = _dateController.text;

    if (data.imageDetails != null && data.imageDetails!.isNotEmpty) {
      _decodeBase64Images(data.imageDetails!);
    }
  }

  Future<void> _decodeBase64Images(List<ImageDetails> details) async {
    List<File> images = [];
    for (var detail in details) {
      try {
        if (detail.certificateImages != null &&
            detail.certificateImages!.isNotEmpty) {
          final file = await _base64ToFile(
              detail.certificateImages!, detail.imageName ?? 'file.png');
          images.add(file);
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() => _receiptImages.addAll(images));
    }
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  Future<void> _captureReceipt() async {
    final picker = ImagePicker();
    Utils.takePicture(context, picker, (cropped) {
      setState(() {
        _receiptImages.add(File(cropped.path));
      });
    });
  }

  void _selectDate() {
    final now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      currentTime: now,
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210),
      onConfirm: (date) {
        _dateController.text = DateFormat('dd-MM-yyyy').format(date);
      },
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> _buildCertificateJson() {
    return {
      "id": widget.isEdit ? _certificateId : null,
      "petrolPumpId": _petrolPumpId,
      "certificateName": _certificateController.text,
      "expireDate": _dateController.text,
    }..removeWhere((_, value) => value == null);
  }

  Future<void> _submitForm() async {
    final provider = ref.read(addExpensesProvider.notifier);
    final isValid =
        provider.validateCertificates(context, _certificateController.text);

    if (!isValid) {
      Utils.showToasts(
          "Please fill all mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    final hasChanges = !const MapEquality().equals(_initialValues, {
      "certificateName": _certificateController.text,
      "date": _dateController.text,
    });

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    if (_receiptImages.isEmpty) {
      Utils.showToasts(
          "Please upload certificate", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Submission?",
      message: "You have uploaded the image. Do you want to submit it now?",
      onConfirm: () async {
        setState(() => _isLoading = true);
        try {
          final payload = {
            'jsonKey1': "certificateData",
            'jsonData': _buildCertificateJson(),
            'filekeyname3': "files",
            'image3': _receiptImages,
            'url': widget.isEdit
                ? NetworkUrl.updateCertificateUrl
                : NetworkUrl.addCertificateUrl,
          };

          final response = widget.isEdit
              ? await ref.read(updateCertificateProvider(payload).future)
              : await ref.read(addCertificateAPiProvider(payload).future);

          final msg = response.message?.isNotEmpty == true
              ? response.message
              : response.error;
          if (msg != null && msg.isNotEmpty) {
            // ignore: use_build_context_synchronously
            Utils.showToasts(msg, context, ToastGravity.CENTER);
            ref.invalidate(getAllCertificateProvider);
            if (mounted) {
              setState(() => _isLoading = false);
              NavUtil.navigateToPushScreen(context, const CertificateList());
            }
          }
        } catch (_) {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final validation = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                _buildHeader(context),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                CommonTextFieldWidget(
                  header: "Certificate Name*",
                  placeholder: "Enter Text",
                  errorText: validation.totalAmountError,
                  controller: _certificateController,
                  onChanged: (val) => ref
                      .read(addExpensesProvider.notifier)
                      .setTotalAmount(val),
                  isNumberEnable: true,
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                CommonDateFieldWidget(
                  header: "Expiry Date*",
                  controller: _dateController,
                  onTaped: (_) => _selectDate(),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                if (_receiptImages.length < 2)
                  DottedBoxCaptureButton(
                    onPressed: _captureReceipt,
                    title: 'Please capture and upload the certificate',
                    buttonText: 'Capture Receipt',
                  ),
                SizedBox(height: Constant.CONTAINER_SIZE_12),
                if (_receiptImages.isNotEmpty) _buildImageList(),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildActions(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Center(
            child: SizedBox(
                height: Constant.CONTAINER_SIZE_320, child: ColorLoader3()),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          Text(
            widget.header,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageList() {
    return Column(
      children: _receiptImages.map((image) {
        final name = image.path.split('/').last;
        return GestureDetector(
          onTap: () => NavUtil.navigateToPushScreen(
            context,
            ImagePreviewPage(imageUrls: [image]),
          ),
          child: Container(
            padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
            margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
            decoration: BoxDecoration(
              color: Constant.WHITE_SECONDARY,
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  ImageAndSvgUtils.IMG_PLACEHOLDER,
                  color: Constant.BLACK_SECONDARY,
                ),
                SizedBox(width: Constant.CONTAINER_SIZE_10),
                Expanded(
                  child: Text(
                    name,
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
                  onRemove: () => setState(() => _receiptImages.remove(image)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: AppStyles.outlineButtonStyle(),
            onPressed: () => NavUtil.onBackPressed(context),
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
        SizedBox(width: Constant.CONTAINER_SIZE_10),
        Expanded(
          child: ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
            ),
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
      ],
    );
  }
}


// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
// import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
//     as picker;

// class AddCertificateBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;
//   final CertificateData? data;

//   const AddCertificateBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//     this.data,
//   });

//   @override
//   ConsumerState<AddCertificateBottomSheet> createState() =>
//       _AddCertificateBottomSheetState();
// }

// class _AddCertificateBottomSheetState
//     extends ConsumerState<AddCertificateBottomSheet> {
//   final TextEditingController certificateController = TextEditingController();
//   final TextEditingController dateController = TextEditingController();
//   int certificateId = 0;
//   List<File> receiptImages = [];
//   bool _isLoading = false;
//   Future<void> captureReceipt() async {
//     final imagePicker = ImagePicker();
//     Utils.takePicture(context, imagePicker, (croppedImage) {
//       setState(() {
//         receiptImages.add(File(croppedImage.path));
//       });
//     });
//   }

//   Map<String, String> _initialValues = {};

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     if (widget.isEdit) {
//       final certificateDate = widget.data;
//       certificateId = certificateDate?.id ?? 0;
//       certificateController.text = certificateDate?.certificateName ?? "";
//       dateController.text = certificateDate?.expireDate ?? "";

//       if (certificateDate?.imageDetails != null &&
//           certificateDate!.imageDetails!.isNotEmpty) {
//         _loadAllBase64Images(certificateDate.imageDetails!);
//       }

//       _initialValues = {
//         "certificateName": certificateController.text,
//         "date": dateController.text,
//       };
//     }
//   }

//   Future<void> _loadAllBase64Images(List<ImageDetails> imageDetails) async {
//     List<File> tempFiles = [];

//     for (var detail in imageDetails) {
//       final base64Str = detail.certificateImages;
//       final fileName = detail.imageName ?? 'Receipt.png';

//       if (base64Str != null && base64Str.isNotEmpty) {
//         try {
//           final file = await _base64ToFile(base64Str, fileName);
//           tempFiles.add(file);
//         } catch (e) {
//           debugPrint("Error decoding base64 image: $e");
//         }
//       }
//     }

//     if (mounted) {
//       setState(() {
//         receiptImages = tempFiles;
//       });
//     }
//   }

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     Utils.printLog("Login User ID $userId");
//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   Future<File> _base64ToFile(String base64Str, String fileName) async {
//     final bytes = base64Decode(base64Str);
//     final dir = await getTemporaryDirectory();
//     final file = File('${dir.path}/$fileName');
//     return await file.writeAsBytes(bytes);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final validationState = ref.watch(addExpensesProvider);

//     return Stack(
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(
//             left: 16,
//             right: 16,
//             top: 10,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[400],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   widget.header,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w600,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         header: "Certificate Name*",
//                         placeholder: "Enter Text",
//                         errorText: validationState.totalAmountError,
//                         controller: certificateController,
//                         onChanged: (value) => ref
//                             .watch(addExpensesProvider.notifier)
//                             .setTotalAmount(value),
//                         isNumberEnable: true,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CommonDateFieldWidget(
//                         header: "Expiry Date*",
//                         controller: dateController,
//                         errorText: null,
//                         onTaped: (label) {
//                           _selectDate("Expiry Date*");
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 if (receiptImages.length < 2)
//                   DottedBoxCaptureButton(
//                     onPressed: captureReceipt,
//                     title: 'Please capture and upload the certificate',
//                     buttonText: 'Capture Receipt',
//                   ),
//                 const SizedBox(height: 12),
//                 if (receiptImages.isNotEmpty)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: receiptImages.map((image) {
//                       final fileName = image.path.split('/').last;

//                       return GestureDetector(
//                         onTap: () async {
//                           if (fileName.isNotEmpty) {
//                             NavUtil.navigateToPushScreen(
//                               context,
//                               ImagePreviewPage(
//                                 imageUrls: [image],
//                               ),
//                             );
//                           } else {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                   content: Text('Image not available')),
//                             );
//                           }
//                         },
//                         child: Container(
//                           padding: const EdgeInsets.only(left: 12),
//                           decoration: BoxDecoration(
//                             color: Constant.WHITE_SECONDARY,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           margin: const EdgeInsets.symmetric(vertical: 6),
//                           child: Row(
//                             children: [
//                               SvgPicture.asset(
//                                 ImageAndSvgUtils.IMG_PLACEHOLDER,
//                                 color: Constant.BLACK_SECONDARY,
//                               ),
//                               const SizedBox(width: 10),
//                               if (fileName.isNotEmpty)
//                                 Expanded(
//                                   child: Text(
//                                     fileName,
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_400,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                                 ),
//                               Utils.buildPopupMenu(
//                                 context: context,
//                                 onRemove: () {
//                                   setState(() {
//                                     receiptImages.remove(image);
//                                   });
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         height: 48,
//                         child: OutlinedButton(
//                           style: AppStyles.outlineButtonStyle(),
//                           onPressed: () {
//                             NavUtil.onBackPressed(context);
//                           },
//                           child: Text(
//                             'Cancel',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.GREEN_PRIMARY,
//                               FontWeight.w500,
//                               Constant.CONTAINER_SIZE_16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(
//                       width: 10,
//                     ),
//                     Expanded(
//                       child: SizedBox(
//                         height: 48,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xff06883E),
//                             foregroundColor: Constant.WHITE_PRIMARY,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.CONTAINER_SIZE_10),
//                             ),
//                             padding: EdgeInsets.symmetric(
//                               vertical: Constant.CONTAINER_SIZE_12,
//                             ),
//                           ),
//                           onPressed: () {
//                             bool isValid = ref
//                                 .watch(addExpensesProvider.notifier)
//                                 .validateCertificates(
//                                     context, certificateController.text);
//                             if (isValid) {
//                               bool hasChanges =
//                                   !MapEquality().equals(_initialValues, {
//                                 "certificateName": certificateController.text,
//                                 "date": dateController.text,
//                                 // "fuelVideo": fuelVideoFile ?? "",
//                               });
//                               if (widget.isEdit && !hasChanges) {
//                                 Utils.showToasts("No changes detected", context,
//                                     ToastGravity.CENTER);
//                                 return;
//                               }
//                               if (receiptImages.isNotEmpty) {
//                                 Utils.showCustomDialogueBox(
//                                     context: context,
//                                     title: "Confirm Submission?",
//                                     message:
//                                         "You have uploaded the image. Do you want to submit it now?",
//                                     onConfirm: () async {
//                                       if (mounted) {
//                                         setState(() {
//                                           _isLoading = true;
//                                         });
//                                       }

//                                       try {
//                                         final params = {
//                                           'jsonKey1': "certificateData",
//                                           'jsonData': widget.isEdit
//                                               ? getUpdateCertificateJsonData()
//                                               : getCreateCertificateJsonData(),
//                                           'filekeyname3': "files",
//                                           "image3": receiptImages,
//                                           'url': widget.isEdit
//                                               ? NetworkUrl.updateCertificateUrl
//                                               : NetworkUrl.addCertificateUrl,
//                                         };
//                                         Utils.printLog("Json Params $params");

//                                         final SuccessErrorMessageModel
//                                             responseData;
//                                         if (widget.isEdit) {
//                                           responseData = await ref.read(
//                                               updateCertificateProvider(params)
//                                                   .future);
//                                         } else {
//                                           responseData = await ref.read(
//                                               addCertificateAPiProvider(params)
//                                                   .future);
//                                         }
//                                         if (responseData != null) {
//                                           String? message = responseData
//                                                       .message?.isNotEmpty ==
//                                                   true
//                                               ? responseData.message
//                                               : responseData.error;

//                                           Utils.printLog(
//                                               "Final Message: $message");

//                                           if (message != null &&
//                                               message.isNotEmpty) {
//                                             WidgetsBinding.instance
//                                                 .addPostFrameCallback((_) {
//                                               Utils.showToasts(message, context,
//                                                   ToastGravity.CENTER);
//                                               ref.invalidate(
//                                                   getAllCertificateProvider);

//                                               if (mounted) {
//                                                 setState(() {
//                                                   _isLoading = false;
//                                                 });
//                                               }

//                                               NavUtil.navigateToPushScreen(
//                                                   context, CertificateList());
//                                             });
//                                           }
//                                         }
//                                       } catch (e) {
//                                         if (mounted) {
//                                           setState(() {
//                                             _isLoading = false;
//                                           });
//                                         }
//                                       }
//                                     });
//                               } else {
//                                 Utils.showToasts("please upload certificate",
//                                     context, ToastGravity.CENTER);
//                               }
//                             } else {
//                               Utils.showToasts(
//                                   "Please fill all mandatory fields",
//                                   context,
//                                   ToastGravity.CENTER);
//                             }
//                           },
//                           child: Text(
//                             'Submit',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.WHITE_PRIMARY,
//                               FontWeight.w500,
//                               Constant.CONTAINER_SIZE_16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           SizedBox(
//             height: 320,
//             child: Center(
//               child: ColorLoader3(),
//             ),
//           )
//       ],
//     );
//   }

//   Map<String, dynamic> getUpdateCertificateJsonData() {
//     Utils.printLog("Adding dispensing unit");

//     final data = {
//       "id": certificateId,
//       "petrolPumpId": petrolPumpId,
//       "certificateName": certificateController.text,
//       "expireDate": dateController.text
//     };
//     return data;
//   }

//   Map<String, dynamic> getCreateCertificateJsonData() {
//     Utils.printLog("Adding dispensing unit");

//     final data = {
//       "petrolPumpId": petrolPumpId,
//       "certificateName": certificateController.text,
//       "expireDate": dateController.text
//     };
//     return data;
//   }

//   Future<void> _selectDate(String label) async {
//     DateTime now = DateTime.now();
//     picker.DatePicker.showDatePicker(
//       context,
//       theme: const picker.DatePickerTheme(
//         containerHeight: 210.0,
//       ),
//       minTime: now.add(const Duration(days: 0)),
//       maxTime: DateTime(2100, 12, 31),
//       showTitleActions: true,
//       onConfirm: (date) {
//         String formattedDate = DateFormat('dd-MM-yyyy').format(date);
//         setState(() {
//           dateController.text = formattedDate;
//         });
//       },
//       currentTime: now,
//       locale: picker.LocaleType.en,
//     );
//   }
// }
