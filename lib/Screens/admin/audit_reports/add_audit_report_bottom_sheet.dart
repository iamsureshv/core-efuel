import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_audit_details_report_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class AddAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final AuditData? data;

  const AddAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<AddAuditReportBottomSheet> createState() =>
      _AddAuditReportBottomSheetState();
}

class _AddAuditReportBottomSheetState
    extends ConsumerState<AddAuditReportBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  Map<String, String> _initialValues = {};

  File? receiptImage;
  String? receiptImageFile;
  bool _isLoading = false;
  int auditId = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.data != null) _populateInitialData();
  }

  void _populateInitialData() {
    final data = widget.data!;
    auditId = data.id ?? 0;
    descriptionController.text = data.auditRemark ?? "";
    receiptImageFile = data.base64Image;

    if (receiptImageFile?.isNotEmpty == true) {
      _base64ToFile(receiptImageFile!, data.auditDocName ?? "audit.png")
          .then((file) {
        setState(() {
          receiptImage = file;
        });
      });
    }

    _initialValues = {
      "description": descriptionController.text,
      "receiptImage": receiptImageFile ?? "",
    };

    // _initialValues["description"] = descriptionController.text;
    // _initialValues["receiptImage"] = receiptImageFile ?? "";
  }

  Future<File> _base64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  // Future<void> _captureReceipt() async {
  //   final picker = ImagePicker();
  //   Utils.takePicture(context, picker, (croppedImage) {
  //     setState(() {
  //       receiptImage = File(croppedImage.path);
  //       receiptImageFile = base64String; // ✅ Update base64 string

  //       ref.read(selectedImageProvider.notifier).setImage(receiptImage!);
  //     });
  //   });
  // }

  Future<void> _captureReceipt() async {
    final picker = ImagePicker();
    Utils.takePicture(context, picker, (croppedImage) async {
      final file = File(croppedImage.path);
      final base64String = base64Encode(await file.readAsBytes());

      setState(() {
        receiptImage = file;
        receiptImageFile = base64String; // ✅ Update base64 string
        ref.read(selectedImageProvider.notifier).setImage(file);
      });
    });
  }

  void _handleSubmit() {
    final hasChanges = !const MapEquality().equals(_initialValues, {
      "description": descriptionController.text,
      "receiptImage": receiptImageFile ?? "",
    });

    if (receiptImage == null) {
      Utils.showToasts("Please upload report", context, ToastGravity.CENTER);
      return;
    }
    if (descriptionController.text.isEmpty) {
      Utils.showToasts("Please enter remarks", context, ToastGravity.CENTER);
      return;
    }

    if (widget.isEdit && !hasChanges) {
      Utils.showToasts(
          StringsUtil.NO_CHANGES_DETECTED, context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_SUBMISSION,
      message: StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: _submitAuditData,
    );
  }

  Future<void> _submitAuditData() async {
    setState(() => _isLoading = true);

    final params = {
      'jsonKey1': "auditDetails",
      'jsonData': widget.isEdit ? _getUpdateJson() : _getCreateJson(),
      'filekeyname1': "file",
      "image1": receiptImage,
      'url': widget.isEdit
          ? NetworkUrl.updateAuditReportUrl
          : NetworkUrl.addAuditReportUrl,
    };

    try {
      final provider = widget.isEdit
          ? updateOtherExpensesProvider
          : addAuditReportAPiProvider;
      final SuccessErrorMessageModel response =
          await ref.read(provider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Utils.showToasts(message, context, ToastGravity.CENTER);
          ref.invalidate(getAuditByDateReportProvider);
          NavUtil.onBackPressed(context);
        });
      }
    } catch (_) {
      Utils.showToasts(
        StringsUtil.SOMETHING_WENT_WRONG,
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _getCreateJson() => {
        "auditRemark": descriptionController.text,
        "petrolPumpId": 2,
        "auditReportType": widget.header,
      };

  Map<String, dynamic> _getUpdateJson() => {
        "id": auditId,
        "auditRemark": descriptionController.text,
      };

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_16,
            vertical: Constant.CONTAINER_SIZE_16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: Constant.CONTAINER_SIZE_40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              Text(
                widget.isEdit
                    ? "Update ${widget.header}"
                    : "Add ${widget.header}",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildImageSection(context),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              CommonTextFieldWidget(
                header: "Audit Remarks",
                placeholder: "Enter Name",
                errorText: validationState.descriptionError,
                controller: descriptionController,
                onChanged: (val) =>
                    ref.read(addExpensesProvider.notifier).setDescription(val),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_24),
              _buildButtons(),
              SizedBox(height: Constant.CONTAINER_SIZE_10),
            ],
          ),
        ),
        if (_isLoading)
          SizedBox(
              height: Constant.CONTAINER_SIZE_320,
              child: Center(child: ColorLoader3())),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context) {
    if (receiptImage != null) {
      return GestureDetector(
        onTap: () => NavUtil.navigateToPushScreen(
          context,
          ImagePreviewPage(imageUrls: [receiptImage]),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
          decoration: BoxDecoration(
            color: Constant.WHITE_SECONDARY,
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
          ),
          child: Row(
            children: [
              const Icon(Icons.image, color: Constant.BLACK_PRIMARY),
              SizedBox(width: Constant.CONTAINER_SIZE_10),
              Expanded(
                child: Text(
                  receiptImage!.path.split('/').last,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
              Utils.buildPopupMenu(
                context: context,
                onRemove: () {
                  setState(() => receiptImage = null);
                  ref.invalidate(selectedImageProvider);
                },
              ),
            ],
          ),
        ),
      );
    }
    return DottedBoxCaptureButton(
      onPressed: _captureReceipt,
      title: 'Please upload the report (PDF/JPG format, max 5 MB)',
      buttonText: 'Upload',
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () => NavUtil.onBackPressed(context),
              child: Text(
                'Cancel',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_10),
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_48,
            child: ElevatedButton(
              style: AppStyles.alertBoxButtonStyle(),
              onPressed: _handleSubmit,
              child: Text(
                widget.isEdit ? 'Update' : 'Submit',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
