// import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_non_fuel_purchase_screen.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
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
import 'package:collection/collection.dart';

class NonFuelPurchaseScreen extends ConsumerStatefulWidget {
  const NonFuelPurchaseScreen(
      {super.key, required this.isEdit, required this.nonFuelEditData});

  final bool isEdit;
  final ViewNonFuelPurchaseModel? nonFuelEditData;

  @override
  ConsumerState<NonFuelPurchaseScreen> createState() =>
      _NonFuelPurchaseScreenState();
}

class _NonFuelPurchaseScreenState extends ConsumerState<NonFuelPurchaseScreen> {
  bool _isLoading = false;

  bool isFuelSelected = true;
  final TextEditingController vendorNameController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController delivaryDateController = TextEditingController();
  final TextEditingController grossAmountController = TextEditingController();
  final TextEditingController schemeDiscountController =
      TextEditingController();
  final TextEditingController taxableAmountController = TextEditingController();
  final TextEditingController cgstController = TextEditingController();
  final TextEditingController sgstController = TextEditingController();
  final TextEditingController netTotalController = TextEditingController();
  final TextEditingController invoiceAmountController = TextEditingController();
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;

  final List<NozzleInput> nozzleInputs = [
    NozzleInput(),
  ];

  String? fuelType;
  void addNozzleInput() {
    setState(() {
      nozzleInputs.add(NozzleInput());
    });
  }

  void removeNozzleInput(int index) {
    setState(() {
      nozzleInputs.removeAt(index);
    });
  }

  int? unitId = 0;

  Map<String, String> _initialValues = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dropdownProvider.notifier).fetchDropdownData();

      final invoiceNotifier = ref.read(invoiceFormProvider.notifier);

      if (widget.isEdit) {
        final data = widget.nonFuelEditData!.nonFuelData!;

        ref
            .read(selectedImageProvider.notifier)
            .setImage(File(widget.nonFuelEditData!.invoicePdfFileName!));

        // Invoice text fields
        vendorNameController.text = data.vendorName ?? '';
        invoiceNoController.text = data.invoiceNo ?? '';
        invoiceDateController.text = data.invoiceDate ?? '';
        delivaryDateController.text = data.deliveryDate ?? '';
        grossAmountController.text = data.grossAmount?.toString() ?? '';
        schemeDiscountController.text = data.schemaDiscount?.toString() ?? '';
        taxableAmountController.text = data.taxableAmount?.toString() ?? '';
        cgstController.text = data.cgst?.toString() ?? '';
        sgstController.text = data.sgst?.toString() ?? '';
        netTotalController.text = data.netTotal?.toString() ?? '';
        roundOffController.text = data.roundOff?.toString() ?? '';
        invoiceAmountController.text = data.invoiceAmount?.toString() ?? '';

        // Provider values
        invoiceNotifier.setPurchaseId(data.purchaseId.toString());
        invoiceNotifier.setVendorName(data.vendorName ?? '');
        invoiceNotifier.setInvoiceNo(data.invoiceNo ?? '');
        invoiceNotifier.setInvoiceDate(data.invoiceDate ?? '');
        invoiceNotifier.setDeliveryDate(data.deliveryDate ?? '');
        invoiceNotifier.setGrossAmount((data.grossAmount ?? 0.0).toString());
        invoiceNotifier
            .setSchemeDiscount((data.schemaDiscount ?? 0.0).toString());
        invoiceNotifier
            .setTaxableAmount((data.taxableAmount ?? 0.0).toString());
        invoiceNotifier.setCgst((data.cgst ?? 0.0).toString());
        invoiceNotifier.setSgst((data.sgst ?? 0.0).toString());
        invoiceNotifier.setNetTotal((data.netTotal ?? 0.0).toString());
        invoiceNotifier.setRoundOff((data.roundOff ?? 0.0).toString());
        invoiceNotifier
            .setInvoiceAmount((data.invoiceAmount ?? 0.0).toString());

        final productDetails = widget.nonFuelEditData!.productDetails ?? [];

        setState(() {
          nozzleInputs.clear();
        });

        final addedProductsNotifier = ref.read(addedProductsProvider.notifier);

        for (int i = 0; i < productDetails.length; i++) {
          final product = productDetails[i];

          // Prefill nozzleInputs
          final nozzleInput = NozzleInput(
            uomController: TextEditingController(
                text: product.uomQuantity?.toString() ?? ''),
            priceController:
                TextEditingController(text: product.price?.toString() ?? ''),
            fuelType: product.productType ?? '',
            brand: product.productName ?? '',
            productCategory: product.productCategory ?? '',
            nozzleId: product.id,
          );

          setState(() {
            nozzleInputs.add(nozzleInput);
          });

          // Convert and add to provider
          addedProductsNotifier.updateProductAt(
            i,
            Product(
              id: product.id,
              productName: product.productName ?? '',
              productType: product.productType ?? '',
              productCategory: product.productCategory ?? '',
              price: product.price ?? 0.0,
              uomQuantity: product.uomQuantity ?? 0.0,
            ),
          );
        }

        _initialValues = {
          "vendorName": vendorNameController.text,
          "invoiceNo": invoiceNoController.text,
          "invoiceDate": invoiceDateController.text,
          "deliveryDate": delivaryDateController.text,
          "grossAmount": grossAmountController.text,
          "schemeDiscount": schemeDiscountController.text,
          "taxableAmount": taxableAmountController.text,
          "cgst": cgstController.text,
          "sgst": sgstController.text,
          "netTotal": netTotalController.text,
          "roundOff": roundOffController.text,
          "invoiceAmount": invoiceAmountController.text,
        };
      }
    });
  }

  List<Map<String, dynamic>> selectedFuelTypes = [];
  @override
  Widget build(BuildContext context) {
    return _buildFuelTab(context, ref);
  }

  Widget _buildFuelTab(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(addNonFuelPurchaseProvider);

    final invoiceNotifier = ref.read(invoiceFormProvider.notifier);

    final selectedImage = ref.watch(selectedImageProvider);
    final validationState = ref.watch(addPurchaseProvider);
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
            onPressed: () async {
              bool hasChanges = !const MapEquality().equals(_initialValues, {
                "vendorName": vendorNameController.text,
                "invoiceNo": invoiceNoController.text,
                "invoiceDate": invoiceDateController.text,
                "deliveryDate": delivaryDateController.text,
                "grossAmount": grossAmountController.text,
                "schemeDiscount": schemeDiscountController.text,
                "taxableAmount": taxableAmountController.text,
                "cgst": cgstController.text,
                "sgst": sgstController.text,
                "netTotal": netTotalController.text,
                "roundOff": roundOffController.text,
                "invoiceAmount": invoiceAmountController.text,
              });

              if (widget.isEdit && !hasChanges) {
                Utils.showToasts(
                    "No changes detected", context, ToastGravity.CENTER);
                return;
              }
              final notifier = ref.read(invoiceFormProvider.notifier);
              final isValid = notifier.validateAllFields();

              final productList = ref.read(addedProductsProvider);
              if (!isValid) {
                Utils.showToasts("Please fill all mandatory fields", context,
                    ToastGravity.CENTER);
                return;
              }

              if (productList.isEmpty) {
                Utils.showToasts("Please add at least one product type",
                    context, ToastGravity.CENTER);
                return;
              }

              if (selectedImage == null) {
                Utils.showToasts(
                    "Please upload invoice PDF", context, ToastGravity.CENTER);
                return;
              }

              NavUtil.navigateToPushScreen(
                  context,
                  PreviewNonFuelPurchaseScreen(
                    isEdit: widget.isEdit,
                    jsonInvoiceData: ref.read(invoiceFormProvider).toJson(),
                    fuelTypeData: addNonFuelTypeJsonData(),
                  ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_10,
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

                          Utils.buildPopupMenu(
                            context: context,
                            onRemove: () {
                              ref.invalidate(selectedImageProvider);
                            },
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
                    "Invoice Information",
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
                          isNumKeyboard: false,
                          vendorNameController,
                          validationState.vendorNameError,
                          onChanged: invoiceNotifier.setVendorName,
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
                          isNumKeyboard: true,
                          validationState.invoiceNumberError,
                          onChanged: invoiceNotifier.setInvoiceNo,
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
                            "Gross  Amount*",
                            "Enter Number",
                            grossAmountController,
                            isNumKeyboard: true,
                            validationState.invoiceNumberError,
                            onChanged: invoiceNotifier.setGrossAmount),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: buildTextField(
                            context,
                            "Scheme  Discount*",
                            "Enter Number",
                            isNumKeyboard: true,
                            schemeDiscountController,
                            validationState.invoiceNumberError,
                            onChanged: invoiceNotifier.setSchemeDiscount),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          context,
                          "Taxable Amount*",
                          "Enter Number",
                          taxableAmountController,
                          isNumKeyboard: true,
                          validationState.invoiceNumberError,
                          // onChanged:(value){

                          onChanged: (value) {
                            invoiceNotifier.setTaxableAmount(value);

                            final amount = double.tryParse(value) ?? 0.0;

                            final cgst = amount * 0.045;
                            final sgst = amount * 0.045;
                            final netTotal = amount + cgst + sgst;

                            // Update the respective controllers
                            cgstController.text = cgst.toStringAsFixed(2);
                            sgstController.text = sgst.toStringAsFixed(2);
                            netTotalController.text =
                                netTotal.toStringAsFixed(2);

                            // Optionally notify the provider as well
                            invoiceNotifier.setCgst(cgst.toStringAsFixed(2));
                            invoiceNotifier.setSgst(sgst.toStringAsFixed(2));
                            invoiceNotifier
                                .setNetTotal(netTotal.toStringAsFixed(2));
                            // invoiceNotifier.setTaxableAmount(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: buildTextField(context, "CGST*", "Enter Number",
                            cgstController, validationState.invoiceNumberError,
                            isNumKeyboard: true,
                            enabled: false,
                            onChanged: invoiceNotifier.setCgst),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(context, "SGST", "Enter Number",
                            sgstController, validationState.invoiceNumberError,
                            isNumKeyboard: true,
                            enabled: false,
                            onChanged: invoiceNotifier.setSgst),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: buildTextField(
                            context,
                            "Net Total",
                            "Enter Number",
                            netTotalController,
                            validationState.invoiceNumberError,
                            isNumKeyboard: true,
                            enabled: false,
                            onChanged: invoiceNotifier.setNetTotal),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                            context,
                            "Round Off",
                            "Enter Number",
                            roundOffController,
                            validationState.invoiceNumberError,
                            isNumKeyboard: true,
                            onChanged: invoiceNotifier.setRoundOff),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                          child: buildTextField(
                              context,
                              "Invoice Amount",
                              "Enter Number",
                              invoiceAmountController,
                              isNumKeyboard: true,
                              validationState.invoiceNumberError,
                              onChanged: invoiceNotifier.setInvoiceAmount)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Column(
              children: [
                for (int i = 0; i < nozzleInputs.length; i++)
                  Container(
                    decoration: AppStyles.listCardContainerDecoration(context),
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: buildDropdownField(
                                context,
                                label: "Product Category*",
                                selectedValue:
                                    nozzleInputs[i].productCategory ?? "",
                                selecedType: "product_category",
                                errorText:
                                    formState.categoryTypeErrors.length > i
                                        ? formState.categoryTypeErrors[i]
                                        : null,
                                onSelected: (value) {
                                  ref
                                      .read(dropdownProvider.notifier)
                                      .updateDropdowns(value);

                                  setState(() {
                                    nozzleInputs[i].productCategory = value;

                                    nozzleInputs[i].fuelType = '';
                                    nozzleInputs[i].brand = '';
                                  });

                                  ref
                                      .read(addNonFuelPurchaseProvider.notifier)
                                      .updateProductFieldAt(
                                        index: i,
                                        field: 'productCategory',
                                        value: value,
                                      );

                                  // Also update cleared fields
                                  ref
                                      .read(addNonFuelPurchaseProvider.notifier)
                                      .updateProductFieldAt(
                                        index: i,
                                        field: 'productType',
                                        value: '',
                                      );
                                  ref
                                      .read(addNonFuelPurchaseProvider.notifier)
                                      .updateProductFieldAt(
                                        index: i,
                                        field: 'productName',
                                        value: '',
                                      );

                                  updateProduct(i);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: buildDropdownField(
                                context,
                                label: "Product Type*",
                                selectedValue: nozzleInputs[i].fuelType ?? "",
                                selecedType: "product_type",
                                errorText: formState.fuelTypeErrors.length > i
                                    ? formState.fuelTypeErrors[i]
                                    : null,
                                onSelected: (value) {
                                  setState(() {
                                    nozzleInputs[i].fuelType = value;
                                  });
                                  ref
                                      .read(addNonFuelPurchaseProvider.notifier)
                                      .updateProductFieldAt(
                                          index: i,
                                          field: 'productType',
                                          value: value);
                                  updateProduct(i);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            //

                            Expanded(
                              child: buildDropdownField(
                                context,
                                label: "Product Name*",
                                selectedValue: nozzleInputs[i].brand ?? "",
                                selecedType: "product_name",
                                errorText: formState.brandErrors.length > i
                                    ? formState.brandErrors[i]
                                    : null,
                                onSelected: (value) {
                                  setState(() {
                                    nozzleInputs[i].brand = value;
                                  });
                                  ref
                                      .read(addNonFuelPurchaseProvider.notifier)
                                      .updateProductFieldAt(
                                          index: i,
                                          field: 'productName',
                                          value: value);
                                  updateProduct(i);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "UOM/Quantity*",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        FontWeight.w400,
                                        Constant.CONTAINER_SIZE_14),
                                  ),
                                  const SizedBox(height: 5),
                                  TextField(
                                    controller: nozzleInputs[i].uomController,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.deny(
                                          StringsUtil.EMOJI_DENY_REGEX),
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                    onChanged: (value) {
                                      ref
                                          .read(addNonFuelPurchaseProvider
                                              .notifier)
                                          .updateProductFieldAt(
                                              index: i,
                                              field: 'productQuantity',
                                              value: value);
                                      updateProduct(i);
                                    },
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 10),
                                      hintText: "Enter Number",
                                      hintStyle: AppStyles.customTextStyle(
                                        context,
                                        const Color(0xFFC6C6C6),
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                      errorText:
                                          formState.nozzleNumberErrors.length >
                                                  i
                                              ? formState.nozzleNumberErrors[i]
                                              : null,
                                      errorStyle: const TextStyle(
                                        color: Colors.transparent,
                                        fontSize: 0,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF666666),
                                          width: 0.3,
                                        ),
                                      ),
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
                                          width: 0.2,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Colors.red,
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Price*",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        FontWeight.w400,
                                        Constant.CONTAINER_SIZE_14),
                                  ),
                                  const SizedBox(height: 5),
                                  TextField(
                                    controller: nozzleInputs[i].priceController,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.deny(
                                          StringsUtil.EMOJI_DENY_REGEX),
                                      FilteringTextInputFormatter.digitsOnly
                                    ],
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                    onChanged: (value) {
                                      ref
                                          .read(addNonFuelPurchaseProvider
                                              .notifier)
                                          .updateProductFieldAt(
                                              index: i,
                                              field: 'productPrice',
                                              value: value);
                                      updateProduct(i);
                                    },
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 10),
                                      hintText: "Enter Number",
                                      hintStyle: AppStyles.customTextStyle(
                                        context,
                                        const Color(0xFFC6C6C6),
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                      errorText:
                                          formState.nozzleNumberErrors.length >
                                                  i
                                              ? formState.nozzleNumberErrors[i]
                                              : null,
                                      errorStyle: const TextStyle(
                                        color: Colors.transparent,
                                        fontSize: 0,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF666666),
                                          width: 0.3,
                                        ),
                                      ),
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
                                          width: 0.2,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Colors.red,
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Container()),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.symmetric(vertical: 5),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      addNozzleInput();
                    },
                    icon: const Icon(
                      Icons.add,
                      color: Constant.BLACK_SECONDARY,
                    ),
                    label: Text(
                      'Add',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Constant.BLACK_SECONDARY, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.CONTAINER_SIZE_10,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void updateProduct(int index) {
    final category = nozzleInputs[index].productCategory ?? "";
    final type = nozzleInputs[index].fuelType ?? "";
    final name = nozzleInputs[index].brand ?? "";
    final uom = double.tryParse(nozzleInputs[index].uomController.text) ?? 0;
    final price =
        double.tryParse(nozzleInputs[index].priceController.text) ?? 0;

    final newProduct = Product(
      productCategory: category,
      productType: type,
      productName: name,
      price: price,
      uomQuantity: uom,
    );

    Utils.printLog("New Value ${newProduct.toJson()}");

    ref.read(addedProductsProvider.notifier).updateProductAt(index, newProduct);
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
                color: Colors.red, // Error color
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
              ref.read(invoiceFormProvider.notifier).setInvoiceDate('');
            } else {
              invoiceDateController.text = formattedDate;
              invoiceDateTime = date;
              invoiceDate = formattedDate;
              ref
                  .read(invoiceFormProvider.notifier)
                  .setInvoiceDate(formattedDate);
            }
          } else {
            if (invoiceDateTime != null && date.isBefore(invoiceDateTime!)) {
              Fluttertoast.showToast(
                msg: "Delivery Date cannot be before Invoice Date",
              );
              delivaryDateController.clear();
              deliveryDateTime = null;
              deliveryDate = '';
              ref.read(invoiceFormProvider.notifier).setDeliveryDate('');
            } else {
              delivaryDateController.text = formattedDate;
              deliveryDateTime = date;
              deliveryDate = formattedDate;
              ref
                  .read(invoiceFormProvider.notifier)
                  .setDeliveryDate(formattedDate);
            }
          }
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required String? errorText,
      required Function(String) onSelected}) {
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
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: false,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: errorText != null ? Colors.red : const Color(0xFF666666),
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> addNonFuelTypeJsonData() {
    final fuelList = ref.watch(addedProductsProvider);
    Utils.printLog("Adding non fuel type unit");
    final list = fuelList.map((entry) => entry.toJson()).toList();
    Utils.printLog("Adding non fuel type unit $list");

    return list;
  }

  List<Map<String, dynamic>> updateNonFuelTypeJsonData() {
    final fuelList = ref.watch(addedProductsProvider);
    Utils.printLog("Adding non fuel type unit");
    final list = fuelList.map((entry) => entry.toUpdateJson()).toList();
    Utils.printLog("Adding non fuel type unit $list");

    return list;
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
  bool isNumKeyboard = true,
  bool autoCaptialTrue = true,
}) {
  // bool isNumericField = label == "Litres *";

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
// }

class NozzleInput {
  TextEditingController uomController;
  TextEditingController priceController;
  String? fuelType;
  String? brand;
  String? productCategory;
  int? nozzleId;

  NozzleInput({
    // this.id,
    TextEditingController? uomController,
    TextEditingController? priceController,
    this.fuelType,
    this.brand,
    this.productCategory,
    this.nozzleId,
  })  : uomController = uomController ?? TextEditingController(),
        priceController = priceController ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) {
    return {
      if (isEdit && nozzleId != null) 'id': nozzleId,
      'fuelType': fuelType ?? '',
      'brand': brand ?? '',
      'productCategory': productCategory ?? '',
      'uom': uomController.text.trim(),
      'price': double.tryParse(priceController.text.trim()) ?? 0.0,
    };
  }
}

class Product {
  final int? id;
  final String productCategory;
  final String productType;
  final String productName;
  final double price;
  final double uomQuantity;

  Product({
    this.id,
    required this.productCategory,
    required this.productType,
    required this.productName,
    required this.price,
    required this.uomQuantity,
  });

  Map<String, dynamic> toJson() {
    return {
      "productCategory": productCategory,
      "productType": productType,
      "productName": productName,
      "price": price,
      "uomQuantity": uomQuantity,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      "id": id,
      "productCategory": productCategory,
      "productType": productType,
      "productName": productName,
      "price": price,
      "uomQuantity": uomQuantity,
    };
  }
}

final addedProductsProvider =
    StateNotifierProvider<AddedProductsNotifier, List<Product>>(
  (ref) => AddedProductsNotifier(),
);

class AddedProductsNotifier extends StateNotifier<List<Product>> {
  AddedProductsNotifier() : super([]);

  void updateProductAt(int index, Product product) {
    if (index < state.length) {
      final updatedList = [...state];
      updatedList[index] = product;
      state = updatedList;
    } else {
      // Add if index doesn't exist
      final updatedList = [...state];
      updatedList.add(product);
      state = updatedList;
    }
  }
}
