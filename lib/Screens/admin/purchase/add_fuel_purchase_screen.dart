import 'package:efuelsoft/Screens/admin/purchase/add_fuel_types_data_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_fuel_purchase_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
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

  Map<String, String> _initialValues = {};

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  String? receiptImageFile;
  @override
  void initState() {
    super.initState();

    fetchLoginUserDetails();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);

      final invoiceNotifier = ref.read(invoiceProvider.notifier);

      if (widget.isEdit) {
        final data = widget.fuelData!.fuelData!;

        final pdfBase64Image = widget.fuelData!.invoicePdfFileName;

        vendorNameController.text = data.vendorName ?? '';
        invoiceNoController.text = data.invoiceNo ?? '';
        invoiceDateController.text = data.invoiceDate ?? '';
        delivaryDateController.text = data.deliveryDate ?? '';
        roundOffController.text = data.roundOff?.toString() ?? '';
        inVoiceAmountController.text = data.invoiceAmount?.toString() ?? '';
        //
        // Provider values
        invoiceNotifier.setId(data.purchaseId!);
        invoiceNotifier.setVendorName(data.vendorName ?? '');
        invoiceNotifier.setInvoiceNo(data.invoiceNo ?? '');
        invoiceNotifier.setInvoiceDate(data.invoiceDate ?? '');
        invoiceNotifier.setDeliveryDate(data.deliveryDate ?? '');
        invoiceNotifier.setRoundOff((data.roundOff ?? 0.0).toString());
        invoiceNotifier.setAmount((data.invoiceAmount ?? 0.0).toString());

        receiptImageFile = pdfBase64Image;

        ref
            .read(selectedImageProvider.notifier)
            .setImage(File(receiptImageFile ?? ""));

        final productDetails = widget.fuelData?.fuelTypes ?? [];

        final fuelNotifier = ref.read(fuelListProvider.notifier);

        for (final product in productDetails) {
          final entry = FuelEntry(
            id: product.id ?? 0,
            fuelType: product.fuelType ?? '',
            litres: product.litres ?? 0.0,
            baseValue: product.baseValue ?? 0.0,
            vat: product.vat ?? 0.0,
            tcs: product.tcs ?? 0.0,
            amount: product.amount ?? 0.0,
          );
          fuelNotifier.addOrUpdate(entry);
        }

        setState(() {
          _initialValues = {
            "vendorName": vendorNameController.text,
            "invoiceNo": invoiceNoController.text,
            "invoiceDate": invoiceDateController.text,
            "deliveryDate": delivaryDateController.text,
            "roundOff": roundOffController.text,
            "invoiceAmount": inVoiceAmountController.text,
            "receiptImage": receiptImageFile ?? ""
          };
        });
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
                          // Utils.printLog("Delete Clicked");
                          // setState(() => receiptImageFile = null);
                        },
                      ),
                    ],
                  ),
                ),
              )
            : DottedBoxCaptureButton(
                onPressed: pickPdfFile,
                title: 'Please upload the invoice for this purchase',
                subtitle: "Supported formats: PDF maximum size 5MB",
                buttonText: 'Upload Invoice',
              );
  }

  @override
  Widget build(BuildContext context) {
    return _buildFuelTab(context, ref);
  }

  Widget _buildFuelTab(BuildContext context, WidgetRef ref) {
    final dropdownData = ref.watch(dropdownProvider);

    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "Others")
        .toList();
    final selectedImage = ref.watch(selectedImageProvider);
    final fuelList = ref.watch(fuelListProvider);
    final roundOff = double.tryParse(roundOffController.text) ?? 0.0;
    final fuelAmount =
        fuelList.fold(0.0, (sum, entry) => sum + (entry.amount ?? 0.0));
    final totalAmount = roundOff + fuelAmount;

    inVoiceAmountController.text = totalAmount.toStringAsFixed(2);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(invoiceProvider.notifier)
          .setAmount(inVoiceAmountController.text);
    });

    final invoice = ref.watch(invoiceProvider);
    return Scaffold(
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: () {
              bool hasChanges = !const MapEquality().equals(_initialValues, {
                "vendorName": vendorNameController.text,
                "invoiceNo": invoiceNoController.text,
                "invoiceDate": invoiceDateController.text,
                "deliveryDate": delivaryDateController.text,
                "roundOff": roundOffController.text,
                "invoiceAmount": inVoiceAmountController.text,
                "receiptImage": selectedImage?.path ?? ''
              });

              final fuelList = ref.watch(fuelListProvider);

              Utils.printLog("Fuel  type List $fuelList");

              if (widget.isEdit && !hasChanges) {
                Utils.showToasts(
                    "No changes detected", context, ToastGravity.CENTER);
                return;
              }
              final jsonInvoiceData = ref.read(invoiceProvider).toJson();

              final isValidate = ref.read(invoiceProvider.notifier).validateAll(
                    vendorName: vendorNameController.text,
                    invoiceDate: invoiceDateController.text,
                    // deliveryDate: deliveryDate,
                    invoiceNo: invoiceNoController.text,
                    roundOff: roundOffController.text,
                  );

              if (isValidate == false) {
                Utils.showToasts(StringsUtil.MANDATORY_FIELDS_TEXT, context,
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
                    "Please upload invoice ", context, ToastGravity.CENTER);
                return;
              }

              // If all validations pass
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
            style: AppStyles.alertBoxButtonStyle(),
            child: Text(
              widget.isEdit ? "Update Purchase" : StringsUtil.CONTINUE_LABEL,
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
                        child: CommonTextFieldWidget(
                          header: "Round Off*",
                          placeholder: "Enter Number",
                          errorText: invoice.roundOffError,
                          controller: roundOffController,
                          onChanged: (value) => ref
                              .watch(invoiceProvider.notifier)
                              .setRoundOff(value),
                          isDecimalEnable: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Invoice Amount*",
                          placeholder: "Enter Number",
                          errorText: invoice.invoiceAmountError,
                          controller: inVoiceAmountController,
                          onChanged: (value) {
                            if (value.isNotEmpty) {
                              ref
                                  .watch(invoiceProvider.notifier)
                                  .setAmount(value);
                            }
                          },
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
              children: fuelTypes.map((type) => _fuelTile(type)).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Future<void> pickPdfFile() async {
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
      minTime: DateTime(2000, 1, 1), // ✅ allow past dates
      maxTime: DateTime(2100, 12, 31), // ✅ allow far future dates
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
          height: 48,
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            // textCapitalization: TextCapitalization.sentences,
            enabled: enabled,

            inputFormatters: isNumKeyboard
                ? [FilteringTextInputFormatter.digitsOnly]
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX)
                  ],
            keyboardType: isNumKeyboard
                ? TextInputType.number // Number keyboard for numeric input
                : TextInputType.text, // Default keyboard for other inputs
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              hintText: hintText,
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
              errorText: errorText,
              errorStyle: const TextStyle(
                color: Colors.transparent,
                fontSize: 0,
              ),
              // Focused Border (When clicked)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Constant.GREEN_PRIMARY, // Green Border when focused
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
      decoration: AppStyles.cardContainerDecoration(context),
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
        onTap: () => _showFuelInputBottomSheet(context, name),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String fuelType) {
    final existing =
        ref.read(fuelListProvider.notifier).getByFuelType(fuelType);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: '',
        child: FuelInputBottomSheet(
          fuelType: fuelType,
          existingId: existing?.id,
        ),
      ),
    );
  }
}
