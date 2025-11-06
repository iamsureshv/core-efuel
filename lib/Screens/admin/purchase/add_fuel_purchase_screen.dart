import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class FuelPurchaseScreen extends ConsumerStatefulWidget {
  const FuelPurchaseScreen({
    super.key,
    required this.isEdit,
    this.fuelData,
  });

  final bool isEdit;
  final ViewNonFuelPurchase? fuelData;

  @override
  ConsumerState<FuelPurchaseScreen> createState() => _FuelPurchaseScreenState();
}

class _FuelPurchaseScreenState extends ConsumerState<FuelPurchaseScreen> {
  // Controllers
  final TextEditingController vendorNameController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController deliveryDateController = TextEditingController();
  final TextEditingController roundOffController = TextEditingController();
  final TextEditingController invoiceAmountController = TextEditingController();

  // Local date objects
  DateTime? invoiceDateTime;
  DateTime? deliveryDateTime;

  // Edit mode snapshot to detect changes
  Map<String, String> _initialValues = {};

  // local cached values
  String? receiptImageFile;
  int petrolPumpId = 0;

  // equality comparator for initial value check
  final DeepCollectionEquality _deepEq = const DeepCollectionEquality();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    // Listen to controllers where we need to update provider (debounced if necessary)
    vendorNameController.addListener(_onVendorNameChanged);
    invoiceNoController.addListener(_onInvoiceNoChanged);
    roundOffController.addListener(_onRoundOffChanged);
  }

  @override
  void dispose() {
    vendorNameController.removeListener(_onVendorNameChanged);
    invoiceNoController.removeListener(_onInvoiceNoChanged);
    roundOffController.removeListener(_onRoundOffChanged);

    vendorNameController.dispose();
    invoiceNoController.dispose();
    invoiceDateController.dispose();
    deliveryDateController.dispose();
    roundOffController.dispose();
    invoiceAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    // fetch login/pump id
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    // fetch dropdowns & pre-populate when in edit mode after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);

      final invoiceNotifier = ref.read(invoiceProvider.notifier);

      if (widget.isEdit && widget.fuelData != null) {
        final data = widget.fuelData!.fuelData!;
        final pdfBase64 = widget.fuelData!.invoicePdfFileName;

        // populate text fields
        vendorNameController.text = data.vendorName ?? '';
        invoiceNoController.text = data.invoiceNo ?? '';
        invoiceDateController.text = data.invoiceDate ?? '';
        deliveryDateController.text = data.deliveryDate ?? '';
        roundOffController.text = (data.roundOff ?? 0.0).toString();
        invoiceAmountController.text = (data.invoiceAmount ?? 0.0).toString();

        // set provider state
        invoiceNotifier.setId(data.purchaseId ?? 0);
        invoiceNotifier.setVendorName(data.vendorName ?? '');
        invoiceNotifier.setInvoiceNo(data.invoiceNo ?? '');
        invoiceNotifier.setInvoiceDate(data.invoiceDate ?? '');
        invoiceNotifier.setDeliveryDate(data.deliveryDate ?? '');
        invoiceNotifier.setRoundOff((data.roundOff ?? 0.0).toString());
        invoiceNotifier.setAmount((data.invoiceAmount ?? 0.0).toString());

        // set receipt image if exists
        receiptImageFile = pdfBase64;
        if (receiptImageFile?.isNotEmpty == true) {
          // attempt to set provider's selected image - safe check
          try {
            ref
                .read(selectedImageProvider.notifier)
                .setImage(File(receiptImageFile!));
          } catch (_) {
            // swallow if can't set file (e.g., path invalid)
          }
        }

        // populate fuel entries into provider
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

        // store initial snapshot
        _initialValues = {
          "vendorName": vendorNameController.text,
          "invoiceNo": invoiceNoController.text,
          "invoiceDate": invoiceDateController.text,
          "deliveryDate": deliveryDateController.text,
          "roundOff": roundOffController.text,
          "invoiceAmount": invoiceAmountController.text,
          "receiptImage": receiptImageFile ?? "",
        };
      }
    });
  }

  // ---------- Controller Listeners ----------
  void _onVendorNameChanged() {
    ref.read(invoiceProvider.notifier).setVendorName(vendorNameController.text);
  }

  void _onInvoiceNoChanged() {
    ref.read(invoiceProvider.notifier).setInvoiceNo(invoiceNoController.text);
  }

  void _onRoundOffChanged() {
    ref.read(invoiceProvider.notifier).setRoundOff(roundOffController.text);
  }

  // ---------- Helpers ----------
  bool get _hasEditChanges {
    final current = {
      "vendorName": vendorNameController.text,
      "invoiceNo": invoiceNoController.text,
      "invoiceDate": invoiceDateController.text,
      "deliveryDate": deliveryDateController.text,
      "roundOff": roundOffController.text,
      "invoiceAmount": invoiceAmountController.text,
      "receiptImage":
          ref.watch(selectedImageProvider)?.path ?? receiptImageFile ?? ""
    };
    return !_deepEq.equals(_initialValues, current);
  }

  double _computeFuelTotal(List<FuelEntry> entries) =>
      entries.fold(0.0, (sum, e) => sum + (e.amount));

  // ---------- UI & Actions ----------
  @override
  Widget build(BuildContext context) {
    // watch providers used in UI
    final dropdownData = ref.watch(dropdownProvider);
    final fuelList = ref.watch(fuelListProvider);
    final selectedImage = ref.watch(selectedImageProvider);
    final invoiceState = ref.watch(invoiceProvider);

    // compute totals
    final fuelAmount = _computeFuelTotal(fuelList);
    final roundOff = double.tryParse(roundOffController.text) ?? 0.0;
    final totalAmount = (fuelAmount + roundOff);

    // update invoice amount controller only if different to avoid endless loop
    final formattedTotal = totalAmount.toStringAsFixed(2);
    if (invoiceAmountController.text != formattedTotal) {
      invoiceAmountController.text = formattedTotal;
      // update provider as well
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(invoiceProvider.notifier).setAmount(formattedTotal);
      });
    }

    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "Others")
        .toList();

    return Scaffold(
      bottomNavigationBar:
          _buildBottomBar(context, invoiceState, fuelList, selectedImage),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: ListView(
          padding: EdgeInsets.all(Constant.SIZE_10),
          children: [
            _buildInvoiceCard(context, selectedImage),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            _buildInvoiceDetailsCard(context, invoiceState),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            // fuel types list
            Column(
                children: fuelTypes.map((t) => _fuelTile(context, t)).toList()),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceCard(BuildContext context, File? selectedImage) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: Constant.SIZE_08),
            child: Text(
              "Invoice",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ImageSection(
            selectedImage: selectedImage,
            receiptImageFile: receiptImageFile,
            onRemove: _removeReceiptImage,
            onPickFile: pickPdfFile,
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildInvoiceDetailsCard(BuildContext context, dynamic invoiceState) {
    // invoiceState is your provider state. we use its errors for UI if any.
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Invoice Details",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_18),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Vendor Name*",
                  placeholder: "Enter Name",
                  errorText: invoiceState.vendorNameError,
                  controller: vendorNameController,
                  onChanged: (_) {}, // handled by controller listener
                ),
              ),
              SizedBox(width: Constant.SIZE_08),
              Expanded(
                child: CommonDateFieldWidget(
                  header: "Invoice Date*",
                  controller: invoiceDateController,
                  errorText: invoiceState.invoiceDateError,
                  onTaped: (label) => _selectDate(label),
                ),
              ),
            ],
          ),
          SizedBox(height: Constant.SIZE_08),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Invoice No*",
                  placeholder: StringsUtil.ENTER_NUMBER,
                  errorText: invoiceState.invoiceNumberError,
                  controller: invoiceNoController,
                  onChanged: (_) {},
                ),
              ),
              SizedBox(width: Constant.SIZE_08),
              Expanded(
                child: CommonDateFieldWidget(
                  header: "Delivery Date",
                  controller: deliveryDateController,
                  errorText: null,
                  onTaped: (label) => _selectDate(label),
                ),
              ),
            ],
          ),
          SizedBox(height: Constant.SIZE_08),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Round Off*",
                  placeholder: StringsUtil.ENTER_NUMBER,
                  errorText: invoiceState.roundOffError,
                  controller: roundOffController,
                  onChanged: (_) {},
                  isDecimalEnable: true,
                ),
              ),
              SizedBox(width: Constant.SIZE_08),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Invoice Amount*",
                  placeholder: StringsUtil.ENTER_NUMBER,
                  errorText: invoiceState.invoiceAmountError,
                  controller: invoiceAmountController,
                  onChanged: (value) {
                    // readonly in your original code — keep readonly behaviour
                  },
                  isDecimalEnable: true,
                  isReadOnly: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fuelTile(BuildContext context, String name) {
    final fuelList = ref.watch(fuelListProvider);
    final isSubmitted = fuelList.any((entry) => entry.fuelType == name);

    return Container(
      margin: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        title: Text(
          name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSubmitted)
              Icon(Icons.check_circle,
                  color: Constant.GREEN_PRIMARY,
                  size: Constant.CONTAINER_SIZE_30),
            SizedBox(width: Constant.SIZE_05),
            Icon(Icons.arrow_forward_ios, size: Constant.CONTAINER_SIZE_16),
          ],
        ),
        onTap: () => _showFuelInputBottomSheet(context, name),
      ),
    );
  }

  void _removeReceiptImage() {
    ref.invalidate(selectedImageProvider);
    setState(() => receiptImageFile = null);
  }

  Future<void> pickPdfFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (!mounted) return;

      if (result != null && result.files.single.path != null) {
        File pdfFile = File(result.files.single.path!);
        final fileSizeInBytes = pdfFile.lengthSync();
        final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

        if (fileSizeInMB <= 5) {
          ref.read(selectedImageProvider.notifier).setImage(pdfFile);
          setState(() => receiptImageFile = pdfFile.path);
        } else {
          Utils.showToasts(
              "File size should not exceed 5MB.", context, ToastGravity.CENTER);
        }
      } else {
        Utils.showToasts("No PDF file selected.", context, ToastGravity.CENTER);
      }
    } catch (e) {
      Utils.printLog("pickPdfFile error: $e");

      if (!mounted) return;
      Utils.showToasts("Error picking file", context, ToastGravity.CENTER);
    }
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      minTime: DateTime(2000, 1, 1),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        final formattedDate = DateFormat('dd-MM-yyyy').format(date);

        setState(() {
          if (label == "Invoice Date*") {
            // Invoice date should not be after delivery date
            if (deliveryDateTime != null && date.isAfter(deliveryDateTime!)) {
              Fluttertoast.showToast(
                  msg: "Invoice Date cannot be after Delivery Date");
              invoiceDateController.clear();
              invoiceDateTime = null;
              ref.read(invoiceProvider.notifier).setInvoiceDate('');
            } else {
              invoiceDateController.text = formattedDate;
              invoiceDateTime = date;
              ref.read(invoiceProvider.notifier).setInvoiceDate(formattedDate);
            }
          } else {
            // Delivery date should not be before invoice date
            if (invoiceDateTime != null && date.isBefore(invoiceDateTime!)) {
              Fluttertoast.showToast(
                  msg: "Delivery Date cannot be before Invoice Date");
              deliveryDateController.clear();
              deliveryDateTime = null;
              ref.read(invoiceProvider.notifier).setDeliveryDate('');
            } else {
              deliveryDateController.text = formattedDate;
              deliveryDateTime = date;
              ref.read(invoiceProvider.notifier).setDeliveryDate(formattedDate);
            }
          }
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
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

  Widget _buildBottomBar(BuildContext context, dynamic invoiceState,
      List<FuelEntry> fuelList, File? selectedImage) {
    return Container(
      margin: const EdgeInsets.all(0),
      color: Constant.WHITE_PRIMARY,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_15, vertical: Constant.SIZE_05),
        child: ElevatedButton(
          onPressed: () {
            // On continue/update pressed
            if (widget.isEdit && !_hasEditChanges) {
              Utils.showToasts(
                  "No changes detected", context, ToastGravity.CENTER);
              return;
            }

            final jsonInvoiceData = ref.read(invoiceProvider).toJson();

            // validate using notifier (keeps validation centralized)
            final isValidate = ref.read(invoiceProvider.notifier).validateAll(
                  vendorName: vendorNameController.text,
                  invoiceDate: invoiceDateController.text,
                  invoiceNo: invoiceNoController.text,
                  roundOff: roundOffController.text,
                );

            if (!isValidate) {
              Utils.showToasts(StringsUtil.MANDATORY_FIELDS_TEXT, context,
                  ToastGravity.CENTER);
              return;
            }

            if (fuelList.isEmpty) {
              Utils.showToasts(StringsUtil.ADD_FUEL_TYPE_WARNING_LABEL, context,
                  ToastGravity.CENTER);
              return;
            }

            if (selectedImage == null) {
              Utils.showToasts(StringsUtil.UPLOAD_INVOICE_WARNING_LABEL,
                  context, ToastGravity.CENTER);
              return;
            }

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
            widget.isEdit
                ? StringsUtil.UPDATE_PURCHASE_BUTTON_LABEL
                : StringsUtil.CONTINUE_LABEL,
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      ),
    );
  }
}

class _ImageSection extends StatelessWidget {
  final File? selectedImage;
  final String? receiptImageFile;
  final VoidCallback onRemove;
  final Future<void> Function() onPickFile;

  const _ImageSection({
    required this.selectedImage,
    required this.receiptImageFile,
    required this.onRemove,
    required this.onPickFile,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedImage != null) {
      return _buildImageRow(context, selectedImage!.path.split('/').last,
          onRemove, selectedImage!.path);
    } else if (receiptImageFile != null && receiptImageFile!.isNotEmpty) {
      return _buildImageRow(context, receiptImageFile!.split('/').last,
          onRemove, receiptImageFile!);
    } else {
      return DottedBoxCaptureButton(
          onPressed: onPickFile,
          title: StringsUtil.UPLOAD_INVOICE_TITLE_LABEL,
          subtitle: StringsUtil.UPLOAD_INVOICE_MESSAGE_LABEL,
          buttonText: StringsUtil.UPLOAD_INVOICE_LABEL);
    }
  }

  Widget _buildImageRow(BuildContext context, String filename,
      VoidCallback onRemove, String filePath) {
    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(
          context, ImagePreviewPage(imageUrls: [filePath])),
      child: Container(
        padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
        decoration: BoxDecoration(
            color: Constant.WHITE_SECONDARY,
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12)),
        child: Row(
          children: [
            SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
                child: Text(filename,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14))),
            Utils.buildPopupMenu(context: context, onRemove: onRemove),
          ],
        ),
      ),
    );
  }
}
