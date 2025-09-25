import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/common/app_imports.dart';

final totalPaymentAmountProvider = StateProvider<double>((ref) => 0.0);
final totalCarryForwardAmountProvider = StateProvider<double>((ref) => 0.0);

class SalesPaymentScreen extends ConsumerStatefulWidget {
  const SalesPaymentScreen(
      {super.key, required this.isEdit, required this.saleDate});

  final bool isEdit;
  final String? saleDate;

  @override
  ConsumerState<SalesPaymentScreen> createState() => _SalesPaymentScreenState();
}

class _SalesPaymentScreenState extends ConsumerState<SalesPaymentScreen> {
  final Map<String, File?> _images = {};
  final Map<String, TextEditingController> amountControllers = {};
  final Map<String, TextEditingController> carryForwardControllers = {};
  final Map<String, TextEditingController> utrControllers = {};
  final Map<String, String?> amountErrors = {};
  final Map<String, String?> utrErrors = {};

  bool _isLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _initializeControllersFromApi());
    } else {
      _initializeControllersFromDropdown();
    }
  }

  void _initializeControllersFromDropdown() {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      amountControllers.putIfAbsent(type, () => TextEditingController());
      if (type == "Online Payment") {
        utrControllers.putIfAbsent(type, () => TextEditingController());
      } else if (type == "ITPS") {
        carryForwardControllers.putIfAbsent(
            type, () => TextEditingController());
      }
    }
  }

  Future<void> _initializeControllersFromApi() async {
    setState(() => _isLoading = true);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/payment?petrolPumpId=$pumpId&date=${widget.saleDate}"
    });
    final apiData =
        await ref.read(getSaleCalculationPaymentDetail(tabParams).future);

    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      final payment = apiData.firstWhereOrNull((p) => p.paymentType == type);

      if (payment == null) continue;

      amountControllers.putIfAbsent(
          type,
          () => TextEditingController(
              text: payment.amount?.toStringAsFixed(2) ?? ''));
      if (type == "Online Payment") {
        utrControllers.putIfAbsent(
            type, () => TextEditingController(text: payment.utrNo ?? ''));
      }
      if (type == "ITPS") {
        carryForwardControllers.putIfAbsent(
            type,
            () => TextEditingController(
                text: payment.carryForward?.toStringAsFixed(2) ?? ''));
      }

      if (payment.paymentImage != null && payment.paymentImage!.isNotEmpty) {
        try {
          final bytes = base64Decode(payment.paymentImage!);
          final file = File('${Directory.systemTemp.path}/$type.jpg');
          await file.writeAsBytes(bytes);
          _images[type] = file;
          debugPrint("✅ Loaded image for $type from API");
        } catch (e) {
          debugPrint("❌ Error decoding image for $type: $e");
        }
      }
    }

    await _storeSalesPaymentData();
    if (mounted) setState(() => _isLoading = false);
  }

  void _onFieldChanged() {
    Utils.printLog("OnChanging Fields");
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(
        const Duration(milliseconds: 400), () => _storeSalesPaymentData());
  }

  bool validateInputs() {
    bool isValid = true;
    amountErrors.clear();
    utrErrors.clear();

    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      final amount = double.tryParse(amountControllers[type]?.text ?? '');
      final utr = utrControllers[type]?.text ?? '';

      if (amount == null || amount <= 0) {
        amountErrors[type] = "Enter valid amount";
        isValid = false;
      }
      if (type == "Online Payment" && (utr.isEmpty || utr.length < 5)) {
        utrErrors[type] = "Enter valid UTR number";
        isValid = false;
      }
    }

    setState(() {});
    return isValid;
  }

  Future<void> _storeSalesPaymentData() async {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    final payments = <SalePaymentInputs>[];
    double totalAmount = 0.0;
    double totalCarryForward = 0.0;

    for (final type in paymentTypes) {
      Utils.printLog("Payment Types $type");
      final amount =
          double.tryParse(amountControllers[type]?.text ?? '') ?? 0.0;
      final carryForward =
          double.tryParse(carryForwardControllers[type]?.text ?? '') ?? 0.0;
      final utr = utrControllers[type]?.text;
      final image = _images[type];
      final base64Image =
          image != null ? await Utils.encodeFileToBase64(image) : null;
      Utils.printLog("Entered Amount $amount");
      Utils.printLog("Entered Carry Forward $carryForward");
      Utils.printLog("Entered UTR Number $utr");

      if (base64Image != null) {
        payments.add(SalePaymentInputs(
          paymentType: type,
          amount: amount,
          utrNo: type == "Online Payment" ? utr : null,
          paymentImage: base64Image,
          carryForward: type == "ITPS" ? carryForward : null,
        ));
      }

      totalAmount += amount;
      totalCarryForward += carryForward;
    }

    final upiPayments =
        ref.read(salesCalculationProvider).upiPaymentInputs ?? [];
    for (final upi in upiPayments) {
      totalAmount += upi.amount ?? 0;
      totalCarryForward += upi.carryForward ?? 0;
    }

    ref.read(salesCalculationProvider.notifier).setSalePayments(payments);
    ref.read(totalPaymentAmountProvider.notifier).state =
        double.parse(totalAmount.toStringAsFixed(2));
    ref.read(totalCarryForwardAmountProvider.notifier).state =
        double.parse(totalCarryForward.toStringAsFixed(2));

    debugPrint(
        "💾 Saved Payment Data: ${payments.map((e) => e.toJson()).toList()}");
  }

  @override
  Widget build(BuildContext context) {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.watch(dropdownProvider));

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: paymentTypes.length,
            itemBuilder: (context, index) {
              final title = paymentTypes[index];
              final image = _images[title];

              if (title == "UPI Payments") {
                return UPIPaymentSection(
                  onChanged: (_) => _storeSalesPaymentData(),
                  onImageSelected: (file) {
                    _images[title] = file;
                    _storeSalesPaymentData();
                  },
                );
              }

              return PaymentCard(
                title: title,
                showTwoFields: title == "Online Payment",
                imageFile: image,
                amountController:
                    amountControllers[title] ?? TextEditingController(),
                utrController: utrControllers[title] ?? TextEditingController(),
                carryForwardController:
                    carryForwardControllers[title] ?? TextEditingController(),
                onImageSelected: (file) {
                  _images[title] = file;
                  _storeSalesPaymentData();
                },
                amountError: amountErrors[title],
                utrError: utrErrors[title],
                onChanged: (_) => _onFieldChanged(),
              );
            },
          ),
          if (_isLoading) Center(child: ColorLoader3()),
        ],
      ),
    );
  }
}

class PaymentCard extends ConsumerWidget {
  final String title;
  final bool showTwoFields;
  final File? imageFile;
  final String? amountError;
  final String? utrError;

  final TextEditingController amountController;
  final TextEditingController? utrController;
  final TextEditingController? carryForwardController;

  final Function(File?) onImageSelected;
  final Function(String) onChanged;

  const PaymentCard({
    super.key,
    required this.title,
    required this.amountError,
    required this.utrError,
    required this.showTwoFields,
    required this.imageFile,
    required this.amountController,
    this.utrController,
    this.carryForwardController,
    required this.onImageSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showCarryForward = title == "ITPS";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 16),
          if (showTwoFields)
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "UTR No",
                    placeholder: "Enter Number",
                    errorText: utrError,
                    controller: utrController ?? TextEditingController(),
                    onChanged: onChanged,
                    isNumberEnable: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Amount",
                    placeholder: "Enter Number",
                    errorText: amountError,
                    controller: amountController,
                    onChanged: onChanged,
                    isNumberEnable: true,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Amount",
                    placeholder: "Enter Number",
                    errorText: amountError,
                    controller: amountController,
                    onChanged: onChanged,
                    isNumberEnable: true,
                  ),
                ),
                if (showCarryForward) ...[
                  const SizedBox(width: 10),
                  // Expanded(
                  //   child: CommonTextFieldWidget(
                  //     header: "Carry Forward",
                  //     placeholder: "Enter Number",
                  //     errorText: null,
                  //     controller:
                  //         carryForwardController ?? TextEditingController(),
                  //     onChanged: (val) {
                  //       ref.read(itpscarryForward.notifier).state =
                  //           carryForwardController?.text ?? "";
                  //       final state = context.findAncestorStateOfType<
                  //           _SalesPaymentScreenState>();
                  //       state?._storeSalesPaymentData();
                  //     },
                  //     isNumberEnable: true,
                  //   ),
                  // ),

                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Carry Forward",
                      placeholder: "Enter Number",
                      errorText: null,
                      controller: carryForwardController!,
                      onChanged: (val) {
                        final state = context.findAncestorStateOfType<
                            _SalesPaymentScreenState>();
                        state?._storeSalesPaymentData();
                      },
                      isNumberEnable: true,
                    ),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 16),
          if (title != "Cash Hand Over to the Owner")
            DottedBoxCaptureButton(
              initialFile: imageFile,
              onImageSelected: onImageSelected,
            ),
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
          'selectedUpi': null,
          'amount': TextEditingController(),
          'carryForward': TextEditingController(),
          'image': null,
        });
      });

  void _storeData() async {
    final data = <UpiPaymentInputs>[];

    for (final entry in upiEntries) {
      final amount = double.tryParse(entry['amount'].text.trim()) ?? 0;
      final carryForward =
          double.tryParse(entry['carryForward'].text.trim()) ?? 0;
      final base64 = entry['image'] != null
          ? await Utils.encodeFileToBase64(entry['image'])
          : null;

      if (amount > 0 || carryForward > 0) {
        data.add(UpiPaymentInputs(
          paymentType: entry['selectedUpi'] ?? '',
          amount: amount,
          carryForward: carryForward,
          paymentImage: base64,
        ));
      }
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
      child: Stack(
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("UPI Payments",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_20)),
                ],
              ),
              ListView.builder(
                itemCount: upiEntries.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      if (upiEntries.length > 1 && index >= 1)
                        Positioned(
                          top: 0,
                          right: -10,
                          child: IconButton(
                            icon: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                            onPressed: () {
                              setState(() {
                                upiEntries.removeAt(index);
                                _storeData();
                              });
                            },
                          ),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (upiEntries.length > 1 && index >= 1)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (upiEntries.length > 1 && index >= 1)
                                  const SizedBox(height: 24)
                              ],
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: buildDropdownField(
                                  context,
                                  label: "UPI",
                                  selectedValue:
                                      upiEntries[index]['selectedUpi'] ?? "",
                                  selecedType: "upi_payment",
                                  errorText: null,
                                  onSelected: (value) {
                                    setState(() {
                                      upiEntries[index]['selectedUpi'] = value;
                                      _storeData();
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CommonTextFieldWidget(
                                  header: "Amount",
                                  placeholder: "Enter Amount",
                                  controller: upiEntries[index]['amount'],
                                  errorText: null,
                                  onChanged: (_) => _storeData(),
                                  isNumberEnable: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CommonTextFieldWidget(
                            header: "Carry Forward",
                            placeholder: "Enter Number",
                            errorText: null,
                            controller: upiEntries[index]['carryForward'],
                            onChanged: (_) => _storeData(),
                            isNumberEnable: true,
                          ),
                          // const SizedBox(height: 8),
                          const SizedBox(height: 16),

                          DottedBoxCaptureButton(
                            initialFile: upiEntries[index]['image'],
                            onImageSelected: (file) => _setImage(index, file),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          Positioned(
            top: -10,
            right: -10,
            child: IconButton(
              icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
              onPressed: _addEntry,
            ),
          ),
        ],
      ),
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
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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

  @override
  void didUpdateWidget(covariant DottedBoxCaptureButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFile?.path != widget.initialFile?.path) {
      setState(() => _imageFile = widget.initialFile);
    }
  }

  Future<void> _takePicture() async {
    final picker = ImagePicker();

    Utils.takePicture(
      context,
      picker,
      showDocument: false,
      (pickedFile) async {
        if (pickedFile != null) {
          final file = File(pickedFile.path);
          setState(() => _imageFile = file);
          widget.onImageSelected(file);
        } else {
          Utils.showToasts(
            "No image captured.",
            context,
            ToastGravity.CENTER,
          );
        }
      },
    );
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
                  "Upload Image",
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
                  padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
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
