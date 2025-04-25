// import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_fuel_purchase_screen.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class FuelPurchaseScreen extends ConsumerStatefulWidget {
  const FuelPurchaseScreen({super.key, required this.isEdit, this.fuelData});

  final bool isEdit;
  final ViewNonFuelPurchase? fuelData;

  @override
  ConsumerState<FuelPurchaseScreen> createState() => _FuelPurchaseScreenState();
}

class _FuelPurchaseScreenState extends ConsumerState<FuelPurchaseScreen> {
  bool _isLoading = false;

  bool isFuelSelected = true;
  final TextEditingController vendorNameController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController delivaryDateController = TextEditingController();
  final TextEditingController roundOffController = TextEditingController();
  final TextEditingController inVoiceAmountController = TextEditingController();

  String? invoiceDate;
  String? deliveryDate;

  List<Map<String, dynamic>> selectedFuelTypes = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dropdownProvider.notifier).fetchDropdownData();

      final invoiceNotifier = ref.read(invoiceProvider.notifier);

      if (widget.isEdit) {
        final data = widget.fuelData!.fuelData!;

        // Invoice text fields
        vendorNameController.text = data.vendorName ?? '';
        invoiceNoController.text = data.invoiceNo ?? '';
        invoiceDateController.text = data.invoiceDate ?? '';
        delivaryDateController.text = data.deliveryDate ?? '';
        roundOffController.text = data.roundOff?.toString() ?? '';

        // Provider values
        invoiceNotifier.setId(data.purchaseId!);
        invoiceNotifier.setVendorName(data.vendorName ?? '');
        invoiceNotifier.setInvoiceNo(data.invoiceNo ?? '');
        invoiceNotifier.setInvoiceDate(data.invoiceDate ?? '');
        invoiceNotifier.setDeliveryDate(data.deliveryDate ?? '');
        invoiceNotifier.setRoundOff((data.roundOff ?? 0.0).toString());

        // Prefill Fuel Entries
        final productDetails = widget.fuelData?.fuelTypes ?? [];

        final fuelNotifier = ref.read(fuelListProvider.notifier);

        for (final product in productDetails) {
          final entry = FuelEntry(
            id: product.id ?? DateTime.now().millisecondsSinceEpoch,
            fuelType: product.fuelType ?? '',
            litres: product.litres ?? 0.0,
            baseValue: product.baseValue ?? 0.0,
            vat: product.vat ?? 0.0,
            tcs: product.tcs ?? 0.0,
            amount: product.amount ?? 0.0,
          );
          fuelNotifier.addOrUpdate(entry);
        }
      }
    });
  }

  // final List<String> fuelTypes = ["MS", "XP 95", "HSD", "XG"];

  @override
  Widget build(BuildContext context) {
    return _buildFuelTab(context, ref);
  }

  Widget _buildFuelTab(BuildContext context, WidgetRef ref) {
    final dropdownData = ref.watch(dropdownProvider);

    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "CNG" && item != "Others")
        .toList();
    final selectedImage = ref.watch(selectedImageProvider);

    final invoice = ref.watch(invoiceProvider);
    Utils.printLog("${invoice.vendorNameError}");
    return Scaffold(
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            // onPressed: () {
            //   final invoiceNotifier = ref.watch(invoiceProvider.notifier);

            //   final isValid = invoiceNotifier.validate(
            //       vendorNameController.text,
            //       invoiceNoController.text,
            //       roundOffController.text);
            //   if (isValid) {
            //     NavUtil.navigateToPushScreen(
            //         context,
            //         PreviewFuelPurchaseScreen(
            //           isEdit: widget.isEdit,
            //           jsonInvoiceData: ref.read(invoiceProvider).toJson(),
            //           fuelTypeData: addFuelTypeJsonData(),
            //         ));
            //   } else {
            //     Utils.showToasts("Please fill all mandatory fields", context,
            //         ToastGravity.CENTER);
            //   }
            // },
            onPressed: () {
              final invoiceNotifier = ref.watch(invoiceProvider.notifier);
              final fuelList = ref.watch(fuelListProvider);

              Utils.printLog("Fuel  type List $fuelList");

              if (vendorNameController.text.isEmpty ||
                  invoiceNoController.text.isEmpty ||
                  roundOffController.text.isEmpty) {
                Utils.showToasts("Please fill all mandatory fields", context,
                    ToastGravity.CENTER);
                return;
              }

              if (fuelList.isEmpty) {
                Utils.showToasts("Please add at least one fuel type", context,
                    ToastGravity.CENTER);
                return;
              }

              if (selectedImage == null) {
                Utils.showToasts(
                    "Please upload invoice PDF ", context, ToastGravity.CENTER);
                return;
              }

              // If all validations pass
              final jsonInvoiceData = ref.read(invoiceProvider).toJson();
              final fuelTypeData =
                  fuelList.map((entry) => entry.toJson()).toList();

              NavUtil.navigateToPushScreen(
                context,
                PreviewFuelPurchaseScreen(
                  isEdit: widget.isEdit,
                  jsonInvoiceData: jsonInvoiceData,
                  fuelTypeData: fuelTypeData,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_12,
              ),
            ),
            child: Text(
              "Continue",
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Invoice Pdf",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const DottedBoxCaptureButton(),
                  const SizedBox(height: 10),
                  if (selectedImage != null)
                    Container(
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
                              selectedImage.path.split('/').last,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                            ),
                          ),
                          // PopupMenuButton
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'remove') {
                                ref.invalidate(selectedImageProvider);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem<String>(
                                value: 'remove',
                                child: Text('Remove'),
                              ),
                            ],
                            icon: const Icon(Icons.more_vert),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Invoice Details",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_18),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          context,
                          "Vendor Name*",
                          "Enter Name",
                          vendorNameController,
                          invoice.vendorNameError,
                          isNumKeyboard: false,
                          onChanged: (value) => ref
                              .watch(invoiceProvider.notifier)
                              .setVendorName(value),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDateField(
                            "Invoice Date*", invoiceDateController),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          context,
                          "Invoice No.*",
                          "Enter Number",
                          invoiceNoController,
                          invoice.invoiceNumberError,
                          isNumKeyboard: true,
                          onChanged: (value) => ref
                              .watch(invoiceProvider.notifier)
                              .setInvoiceNo(value),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDateField(
                            "Delivery Date", delivaryDateController),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          context,
                          "Round Off*",
                          "Enter Number",
                          roundOffController,
                          invoice.roundOffError,
                          isNumKeyboard: true,
                          onChanged: (value) => ref
                              .watch(invoiceProvider.notifier)
                              .setRoundOff(value),
                        ),
                      ),
                      const SizedBox(width: 8),

                      Expanded(
                        child: buildTextField(
                          context,
                          "Invoice Amount*",
                          "Enter Number",
                          inVoiceAmountController,
                          invoice.roundOffError,
                          isNumKeyboard: true,
                          onChanged: (value) => ref
                              .watch(invoiceProvider.notifier)
                              .setRoundOff(value),
                        ),
                      ),
                      // Expanded(child: Container()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Column(
              children: fuelTypes.map((type) => _fuelTile(type)).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> addFuelTypeJsonData() {
    final fuelList = ref.watch(fuelListProvider);
    Utils.printLog("Adding fuel type unit");
    final list = fuelList.map((entry) => entry.toJson()).toList();
    Utils.printLog("Adding fuel type unit $list");

    return list;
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
        TextFormField(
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
                color: Color(0xFF007A4D),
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
                color: Colors.red,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  DateTime? invoiceDateTime;
  DateTime? deliveryDateTime;

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        String formattedDate = DateFormat('dd-MM-yyyy').format(date);

        setState(() {
          if (label == "Invoice Date*") {
            if (deliveryDateTime != null && date.isAfter(deliveryDateTime!)) {
              Fluttertoast.showToast(
                msg: "Invoice Date cannot be after Delivery Date",
              );
              invoiceDateController.clear();
              invoiceDateTime = null;
              invoiceDate = '';
              ref.read(invoiceProvider.notifier).setInvoiceDate('');
            } else {
              invoiceDateController.text = formattedDate;
              invoiceDateTime = date;
              invoiceDate = formattedDate;
              ref.read(invoiceProvider.notifier).setInvoiceDate(formattedDate);
            }
          } else {
            if (invoiceDateTime != null && date.isBefore(invoiceDateTime!)) {
              Fluttertoast.showToast(
                msg: "Delivery Date cannot be before Invoice Date",
              );
              delivaryDateController.clear();
              deliveryDateTime = null;
              deliveryDate = '';
              ref.read(invoiceProvider.notifier).setDeliveryDate('');
            } else {
              delivaryDateController.text = formattedDate;
              deliveryDateTime = date;
              deliveryDate = formattedDate;
              ref.read(invoiceProvider.notifier).setDeliveryDate(formattedDate);
            }
          }
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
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
    bool isNumKeyboard = true,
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

            inputFormatters: isNumKeyboard
                ? [FilteringTextInputFormatter.digitsOnly] // Allow only numbers
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX) // Default filter
                  ],
            keyboardType: isNumKeyboard
                ? TextInputType.number // Number keyboard for numeric input
                : TextInputType.text, // Default keyboard for other inputs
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

  Widget _fuelTile(String name) {
    final fuelList = ref.watch(fuelListProvider);
    final isSubmitted = fuelList.any((entry) => entry.fuelType == name);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        title: Text(
          name,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w500, Constant.CONTAINER_SIZE_18),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSubmitted)
              const Icon(
                Icons.check_circle,
                color: Constant.GREEN_PRIMARY,
                size: 30,
              ),
            const SizedBox(width: 5),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
        onTap: () => _showFuelInputBottomSheet(
          context,
          name,
        ),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String name) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(fuelType: name),
    );
  }
}
