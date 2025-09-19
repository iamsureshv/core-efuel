import 'package:efuelsoft/Screens/admin/purchase/preview_non_fuel_purchase_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class NonFuelPurchaseScreen extends ConsumerStatefulWidget {
  const NonFuelPurchaseScreen(
      {super.key, required this.isEdit, this.nonFuelEditData});

  final bool isEdit;
  final ViewNonFuelPurchaseModel? nonFuelEditData;

  @override
  ConsumerState<NonFuelPurchaseScreen> createState() =>
      _NonFuelPurchaseScreenState();
}

class _NonFuelPurchaseScreenState extends ConsumerState<NonFuelPurchaseScreen> {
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

  String? receiptImageFile;

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      petrolPumpId = pumpId;
    });
  }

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
    fetchLoginUserDetails();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);

      final invoiceNotifier = ref.read(invoiceFormProvider.notifier);

      if (widget.isEdit) {
        final data = widget.nonFuelEditData!.nonFuelData!;

        final pdfBase64Image = widget.nonFuelEditData!.invoicePdfFileName;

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

        receiptImageFile = pdfBase64Image;

        ref
            .read(selectedImageProvider.notifier)
            .setImage(File(receiptImageFile ?? ""));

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

          setState(() {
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
              "receiptImage": receiptImageFile ?? ""
            };
          });
        }
      }
    });
  }

  Widget _buildImageSection(selectedImage) {
    return selectedImage != null
        ? GestureDetector(
            onTap: () => NavUtil.navigateToPushScreen(
              context,
              ImagePreviewPage(imageUrls: [selectedImage!.path]),
            ),
            child: Container(
              padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
              decoration: BoxDecoration(
                color: Constant.WHITE_SECONDARY,
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                  SizedBox(width: Constant.SIZE_10),
                  Expanded(
                    child: Text(
                      selectedImage!.path.split('/').last,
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
                        selectedImage = null;
                        ref.invalidate(selectedImageProvider);
                        receiptImageFile = null;
                      });
                    },
                  ),
                ],
              ),
            ),
          )
        : receiptImageFile != null
            ? GestureDetector(
                onTap: () => NavUtil.navigateToPushScreen(
                  context,
                  ImagePreviewPage(imageUrls: [receiptImageFile]),
                ),
                child: Container(
                  padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                      SizedBox(width: Constant.SIZE_10),
                      Expanded(
                        child: Text(
                          receiptImageFile ?? "",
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
                            selectedImage = null;
                            ref.invalidate(selectedImageProvider);

                            receiptImageFile = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              )
            : DottedBoxCaptureButton(
                onPressed: captureReceipt,
                title: 'Please upload the invoice for this purchase',
                subtitle: "Supported formats: PDF maximum size 5MB",
                buttonText: 'Upload Invoice',
              );
  }

  void _calculateTotalAmount() {
    final invoiceNotifier = ref.read(invoiceFormProvider.notifier);

    final net = double.tryParse(netTotalController.text) ?? 0.0;
    final round = double.tryParse(roundOffController.text) ?? 0.0;

    if (net == 0.0 && round == 0.0) {
      invoiceAmountController.text = "0.00";
      invoiceNotifier.setInvoiceAmount("0.00");
      return;
    }
    final total = net + round;
    invoiceAmountController.text = total.toStringAsFixed(2);
    invoiceNotifier.setInvoiceAmount(invoiceAmountController.text);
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
                "receiptImage": selectedImage?.path ?? ''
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
                Utils.showToasts(StringsUtil.MANDATORY_FIELDS_TEXT, context,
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
                    "Please upload invoice", context, ToastGravity.CENTER);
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
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.SIZE_10,
              ),
            ),
            child: Text(
              StringsUtil.CONTINUE_LABEL,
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
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Invoice",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildImageSection(selectedImage),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: AppStyles.cardContainerDecoration(context),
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
                        child: CommonTextFieldWidget(
                            header: "Vendor Name*",
                            placeholder: "Enter Number",
                            errorText: validationState.vendorNameError,
                            controller: vendorNameController,
                            onChanged: (value) => {
                                  invoiceNotifier.setVendorName(value),
                                }),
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
                        child: CommonTextFieldWidget(
                          header: "Invoice No.*",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: invoiceNoController,
                          onChanged: (value) => {
                            invoiceNotifier.setInvoiceNo(value),
                          },
                          // onChanged: (value) => invoiceNotifier.setInvoiceNo,
                          isNumberEnable: true,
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
                        child: CommonTextFieldWidget(
                          header: "Gross Amount",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: grossAmountController,
                          onChanged: (value) {
                            invoiceNotifier.setGrossAmount(value);
                            _calculateTaxableAndTaxes();
                            setState(() {});
                          },
                          isDecimalEnable: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Scheme Discount*",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: schemeDiscountController,
                          onChanged: (value) {
                            invoiceNotifier.setSchemeDiscount(value);
                            _calculateTaxableAndTaxes();
                          },
                          isReadOnly: grossAmountController.text.isEmpty,
                          isDecimalEnable: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Taxable Amount*",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: taxableAmountController,
                          onChanged: (value) {
                            invoiceNotifier.setTaxableAmount(value);
                          },
                          isDecimalEnable: true,
                          isReadOnly: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "CGST",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: cgstController,
                          onChanged: (value) {
                            invoiceNotifier.setCgst;
                          },
                          isDecimalEnable: true,
                          isReadOnly: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "SGST",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: sgstController,
                          onChanged: (value) {
                            invoiceNotifier.setSgst;
                          },
                          isDecimalEnable: true,
                          isReadOnly: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Net Total",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: netTotalController,
                          onChanged: (value) {
                            invoiceNotifier.setNetTotal;
                            _calculateTotalAmount();
                          },
                          isDecimalEnable: true,
                          isReadOnly: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Round Off",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: roundOffController,
                          onChanged: (value) {
                            invoiceNotifier.setRoundOff(value);
                            _calculateTotalAmount();
                          },
                          isDecimalEnable: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Invoice Amount",
                          placeholder: "Enter Number",
                          errorText: validationState.invoiceNumberError,
                          controller: invoiceAmountController,
                          onChanged: (value) =>
                              invoiceNotifier.setInvoiceAmount,
                          isDecimalEnable: true,
                          isReadOnly: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Column(
              children: [
                for (int i = 0; i < nozzleInputs.length; i++)
                  Column(
                    children: [
                      Container(
                        decoration: AppStyles.cardContainerDecoration(context),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: Stack(
                          children: [
                            if (nozzleInputs.length > 1 && i >= 1)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: IconButton(
                                  icon: SvgPicture.asset(
                                      ImageAndSvgUtils.CLOSE_SVG,
                                      color: Constant.BLACK_PRIMARY),
                                  onPressed: () => _removeNozzleInput(i),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  if (nozzleInputs.length > 1 && i >= 1)
                                    const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: buildDropdownField(
                                          context,
                                          label: "Product Category*",
                                          selectedValue:
                                              nozzleInputs[i].productCategory ??
                                                  "",
                                          selecedType: "product_category",
                                          errorText: formState
                                                      .categoryTypeErrors
                                                      .length >
                                                  i
                                              ? formState.categoryTypeErrors[i]
                                              : null,
                                          onSelected: (value) {
                                            ref
                                                .read(dropdownProvider.notifier)
                                                .updateDropdowns(
                                                    value, petrolPumpId);

                                            setState(() {
                                              nozzleInputs[i].productCategory =
                                                  value;

                                              nozzleInputs[i].fuelType = '';
                                              nozzleInputs[i].brand = '';
                                            });

                                            ref
                                                .read(addNonFuelPurchaseProvider
                                                    .notifier)
                                                .updateProductFieldAt(
                                                  index: i,
                                                  field: 'productCategory',
                                                  value: value,
                                                );

                                            // Also update cleared fields
                                            ref
                                                .read(addNonFuelPurchaseProvider
                                                    .notifier)
                                                .updateProductFieldAt(
                                                  index: i,
                                                  field: 'productType',
                                                  value: '',
                                                );
                                            ref
                                                .read(addNonFuelPurchaseProvider
                                                    .notifier)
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
                                          selectedValue:
                                              nozzleInputs[i].fuelType ?? "",
                                          selecedType: "product_type",
                                          errorText:
                                              formState.fuelTypeErrors.length >
                                                      i
                                                  ? formState.fuelTypeErrors[i]
                                                  : null,
                                          isDisabled:
                                              nozzleInputs[i].productCategory ==
                                                      null ||
                                                  nozzleInputs[i]
                                                      .productCategory!
                                                      .isEmpty,
                                          onSelected: (value) {
                                            setState(() {
                                              nozzleInputs[i].fuelType = value;
                                            });
                                            ref
                                                .read(addNonFuelPurchaseProvider
                                                    .notifier)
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
                                      Expanded(
                                        child: buildDropdownField(
                                          context,
                                          label: "Product Name*",
                                          selectedValue:
                                              nozzleInputs[i].brand ?? "",
                                          selecedType: "product_name",
                                          errorText:
                                              formState.brandErrors.length > i
                                                  ? formState.brandErrors[i]
                                                  : null,
                                          isDisabled:
                                              nozzleInputs[i].productCategory ==
                                                      null ||
                                                  nozzleInputs[i]
                                                      .productCategory!
                                                      .isEmpty,
                                          onSelected: (value) {
                                            setState(() {
                                              nozzleInputs[i].brand = value;
                                            });
                                            ref
                                                .read(addNonFuelPurchaseProvider
                                                    .notifier)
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
                                        child: CommonTextFieldWidget(
                                          header: "UOM/Quantity*",
                                          placeholder: "Enter Number",
                                          errorText: formState
                                                      .nozzleNumberErrors
                                                      .length >
                                                  i
                                              ? formState.nozzleNumberErrors[i]
                                              : null,
                                          controller:
                                              nozzleInputs[i].uomController,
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
                                          isNumberEnable: true,
                                          isLastField: false,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CommonTextFieldWidget(
                                          header: "Price*",
                                          placeholder: "Enter Number",
                                          errorText: formState
                                                      .nozzleNumberErrors
                                                      .length >
                                                  i
                                              ? formState.nozzleNumberErrors[i]
                                              : null,
                                          controller:
                                              nozzleInputs[i].priceController,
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
                                          isDecimalEnable: true,
                                          isLastField: true,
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
                      ),
                    ],
                  ),
              ],
            ),
            Container(
              decoration: AppStyles.cardContainerDecoration(context),
              padding: const EdgeInsets.all(5),
              margin: const EdgeInsets.symmetric(vertical: 5),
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
                        borderRadius: BorderRadius.circular(Constant.SIZE_10),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.SIZE_10,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  void _calculateTaxableAndTaxes() {
    final invoiceNotifier = ref.read(invoiceFormProvider.notifier);

    final grossAmount = double.tryParse(grossAmountController.text) ?? 0.0;
    final schemeDiscount =
        double.tryParse(schemeDiscountController.text) ?? 0.0;

    // Validation: Scheme Discount should not exceed Gross Amount
    if (schemeDiscount > grossAmount) {
      // Show error (optional: set a validation error in state)
      taxableAmountController.text = '';
      cgstController.text = '';
      sgstController.text = '';
      netTotalController.text = '';
      schemeDiscountController.text = '';
      Utils.showToasts("Scheme Discount cannot be greater than Gross Amount",
          context, ToastGravity.CENTER);

      return;
    }

    final taxableAmount = grossAmount - schemeDiscount;
    taxableAmountController.text = taxableAmount.toStringAsFixed(2);
    invoiceNotifier.setTaxableAmount(taxableAmount.toStringAsFixed(2));

    final cgst = taxableAmount * 0.09;
    final sgst = taxableAmount * 0.09;
    final netTotal = taxableAmount + cgst + sgst;

    cgstController.text = cgst.toStringAsFixed(2);
    sgstController.text = sgst.toStringAsFixed(2);
    netTotalController.text = netTotal.toStringAsFixed(2);

    invoiceNotifier.setCgst(cgst.toStringAsFixed(2));
    invoiceNotifier.setSgst(sgst.toStringAsFixed(2));
    invoiceNotifier.setNetTotal(netTotal.toStringAsFixed(2));
  }

  void _removeNozzleInput(int index) =>
      setState(() => nozzleInputs.removeAt(index));

  Future<void> captureReceipt() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File pdfFile = File(result.files.single.path!);
      int fileSizeInBytes = pdfFile.lengthSync();
      double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB <= 5) {
        ref.read(selectedImageProvider.notifier).setImage(pdfFile);
      } else {
        Utils.showToasts(
            "File size should not exceed 5MB.",
            // ignore: use_build_context_synchronously
            context,
            ToastGravity.CENTER);
      }
    } else {
      // ignore: use_build_context_synchronously
      Utils.showToasts("No PDF file selected..", context, ToastGravity.CENTER);
    }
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
                color: Constant.BLACK_SECONDARY,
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
              Constant.GREYISH_BLUE,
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
                color: Constant.GREEN_PRIMARY,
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
      minTime: DateTime(2000, 1, 1), // ✅ allows selecting past dates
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
      bool isDisabled = false,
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
          onTap: isDisabled
              ? () {
                  Utils.showToasts("Please select Product Category first.",
                      context, ToastGravity.CENTER);
                }
              : () {
                  ref.invalidate(searchQueryProvider);

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "",
                    child: CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      initialSelectedValue: selectedValue,
                      onSelected: onSelected,
                      isAddShow: true,
                    ),
                  );
                },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled
                    ? Colors.grey
                    : errorText != null
                        ? Colors.red
                        : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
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
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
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
//1296
