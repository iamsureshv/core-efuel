import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/model/create_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/create_sales_calculation_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';

class SalesPaymentScreen extends ConsumerStatefulWidget {
  const SalesPaymentScreen({super.key});

  @override
  ConsumerState<SalesPaymentScreen> createState() => _SalesPaymentScreenState();
}

class _SalesPaymentScreenState extends ConsumerState<SalesPaymentScreen> {
  final Map<String, File?> _images = {};
  final Map<String, TextEditingController> amountControllers = {};
  final Map<String, TextEditingController> utrControllers = {};

  @override
  void initState() {
    super.initState();
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      amountControllers[type] = TextEditingController();
      if (type == "Online Payment") {
        utrControllers[type] = TextEditingController();
      }
    }
  }

  Future<void> _storeSalesPaymentData() async {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    final payments = <SalePaymentInputs>[];

    for (final type in paymentTypes) {
      final amount = double.tryParse(amountControllers[type]?.text ?? '') ?? 0;
      final utr = utrControllers[type]?.text;
      final image = _images[type];
      final base64Image =
          image != null ? await Utils.encodeFileToBase64(image) : null;

      payments.add(SalePaymentInputs(
        paymentType: type,
        amount: amount,
        utrNo: utr,
        paymentImage: base64Image,
      ));
    }

    ref.read(salesCalculationProvider.notifier).setSalePayments(payments);
    debugPrint(
        '📲 Sales Payment Inputs as JSON:\n${payments.map((e) => e.toJson()).toList()}');
  }

  @override
  Widget build(BuildContext context) {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.watch(dropdownProvider));

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: paymentTypes.length,
        itemBuilder: (context, index) {
          final title = paymentTypes[index];
          final image = _images[title];

          if (title == "UPI Payments") {
            return UPIPaymentSection(
              onChanged: (val) async {
                await _storeSalesPaymentData();
              },
              onImageSelected: (file) => setState(() => _images[title] = file),
            );
          }

          return PaymentCard(
            title: title,
            showTwoFields: title == "Online Payment",
            imageFile: image,
            amountController: amountControllers[title]!,
            utrController: utrControllers[title],
            onImageSelected: (file) {
              setState(() => _images[title] = file);
              _storeSalesPaymentData();
            },
            onChanged: (_) async => await _storeSalesPaymentData(),
          );
        },
      ),
    );
  }
}

class PaymentCard extends StatelessWidget {
  final String title;
  final bool showTwoFields;
  final File? imageFile;
  final TextEditingController amountController;
  final TextEditingController? utrController;
  final Function(File?) onImageSelected;
  final Function(String) onChanged;

  const PaymentCard({
    super.key,
    required this.title,
    required this.showTwoFields,
    required this.imageFile,
    required this.amountController,
    this.utrController,
    required this.onImageSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
          const SizedBox(height: 12),
          if (showTwoFields)
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "UTR No",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: utrController ?? TextEditingController(),
                    onChanged: onChanged,
                    isNumberEnable: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Amount",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: amountController,
                    onChanged: onChanged,
                    isNumberEnable: true,
                  ),
                ),
              ],
            )
          else
            CommonTextFieldWidget(
              header: "Amount",
              placeholder: "Enter Number",
              errorText: null,
              controller: amountController,
              onChanged: onChanged,
              isNumberEnable: true,
            ),
          const SizedBox(height: 8),
          DottedBoxCaptureButton(
              initialFile: imageFile, onImageSelected: onImageSelected),
        ],
      ),
    );
  }
}

class UPIPaymentSection extends ConsumerStatefulWidget {
  final Function(String) onChanged;
  final Function(File?) onImageSelected;

  const UPIPaymentSection(
      {super.key, required this.onChanged, required this.onImageSelected});

  @override
  ConsumerState<UPIPaymentSection> createState() => _UPIPaymentSectionState();
}

class _UPIPaymentSectionState extends ConsumerState<UPIPaymentSection> {
  final List<Map<String, dynamic>> upiEntries = [];

  @override
  void initState() {
    super.initState();
    _addEntry();
  }

  void _addEntry() => setState(() {
        upiEntries.add({
          'phone': TextEditingController(),
          'amount': TextEditingController(),
          'carryForward': TextEditingController(),
          'image': null,
        });
      });

  void _storeData() async {
    final data = <UpiPaymentInputs>[];
    for (final entry in upiEntries) {
      final base64 = entry['image'] != null
          ? await Utils.encodeFileToBase64(entry['image'])
          : null;
      data.add(UpiPaymentInputs(
        paymentType: 'UPI',
        upi: entry['phone'].text.trim(),
        carryForward: double.tryParse(entry['carryForward'].text.trim()) ?? 0,
        paymentImage: base64,
      ));
    }
    ref.read(salesCalculationProvider.notifier).setUpiPayments(data);
    debugPrint(
        '📲 UPI Payment Inputs as JSON:\n${data.map((e) => e.toJson()).toList()}');
  }

  void _setImage(int index, File? file) {
    setState(() => upiEntries[index]['image'] = file);
    widget.onImageSelected(file);
    _storeData();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("UPI Payments",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                  icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                  onPressed: _addEntry)
            ],
          ),
          ListView.builder(
            itemCount: upiEntries.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (upiEntries.length > 1)
                    Text("Entry ${index + 1}",
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Phone Number",
                          placeholder: "Enter Number",
                          errorText: null,
                          controller: upiEntries[index]['phone'],
                          onChanged: (_) => _storeData(),
                          isNumberEnable: true,
                          maxLength: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Amount",
                          placeholder: "Enter Number",
                          errorText: null,
                          controller: upiEntries[index]['amount'],
                          onChanged: (_) => _storeData(),
                          isNumberEnable: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CommonTextFieldWidget(
                    header: "Carry Forward",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: upiEntries[index]['carryForward'],
                    onChanged: (_) => _storeData(),
                    isNumberEnable: true,
                  ),
                  const SizedBox(height: 8),
                  DottedBoxCaptureButton(
                    initialFile: upiEntries[index]['image'],
                    onImageSelected: (file) => _setImage(index, file),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class DottedBoxCaptureButton extends StatefulWidget {
  final File? initialFile;
  final Function(File?) onImageSelected;

  const DottedBoxCaptureButton(
      {super.key, this.initialFile, required this.onImageSelected});

  @override
  State<DottedBoxCaptureButton> createState() => _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState extends State<DottedBoxCaptureButton> {
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _imageFile = widget.initialFile;
  }

  Future<void> _takePicture() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final file = File(pickedFile.path);
      setState(() => _imageFile = file);
      widget.onImageSelected(file);
    }
  }

  void _deleteImage() {
    setState(() => _imageFile = null);
    widget.onImageSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        child: Column(
          children: [
            Text(
              "File upload field for screenshot. Upload files under 1MB.",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _takePicture,
                icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                label: Text(
                  "Capture",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
            ),
            const SizedBox(height: 12),
            if (_imageFile != null)
              GestureDetector(
                onTap: () => NavUtil.navigateToPushScreen(
                    context, ImagePreviewPage(imageUrls: [_imageFile])),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.image, color: Colors.black54),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _imageFile!.path.split('/').last,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                      ),
                      Utils.buildPopupMenu(
                          context: context, onRemove: _deleteImage),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
