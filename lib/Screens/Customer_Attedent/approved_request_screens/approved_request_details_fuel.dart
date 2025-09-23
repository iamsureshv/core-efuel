import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';
import 'package:efuelsoft/provider/boolean_approved_notifier.dart';

class ApprovedRequestFuelDetails extends ConsumerStatefulWidget {
  final int creditId;
  final int customerId;
  final String name;
  final String role;
  final String date;
  final String category;

  const ApprovedRequestFuelDetails({
    required this.creditId,
    required this.customerId,
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    super.key,
  });

  @override
  ApprovedRequestFuelDetailsState createState() =>
      ApprovedRequestFuelDetailsState();
}

class ApprovedRequestFuelDetailsState
    extends ConsumerState<ApprovedRequestFuelDetails> {
  Map<String, Map<String, dynamic>> vehicleData = {};
  bool formValid = false;
  final TextEditingController _remark = TextEditingController();
  Map<String, TextEditingController> givenLitersControllers = {};
  Map<String, TextEditingController> driverFullNameControllers = {};
  Map<String, TextEditingController> fuelTypeControllers = {};
  Map<String, TextEditingController> fillTypeControllers = {};
  Map<String, TextEditingController> requestedLitersControllers = {};
  Map<String, TextEditingController> approvedLitersControllers = {};
  double totalPrice = 0.0;
  bool _isLoading = false;
  Map<String, List<String>> vehicleImages = {};
  Map<String, String> originalRequestedLiters = {};

  String? selectedVehicle;
  Map<String, double> _fuelPriceMap = {}; // fuelType (UPPER) -> price

  bool isEdit = false;

  // Build a map once from the price list for fast lookups
  Map<String, double> _buildFuelPriceMap(
      AsyncValue<List<PriceDetailsModel>> productPrices) {
    final map = <String, double>{};
    productPrices.maybeWhen(
      data: (prices) {
        for (final p in prices) {
          final key = _normFuel(p.fuelType);
          map[key] = _toDouble(p.price);
        }
      },
      orElse: () {},
    );
    // LOG: Built price map
    Utils.printLog("LOG: [PRICE_MAP] $map");
    return map;
  }

  double calculateTotalAmount(
    List<ViewFuelCreditPendingApprovalModel> models,
    bool isEdit,
    Map<String, TextEditingController> givenControllers,
    Map<String, TextEditingController> requestedControllers,
    Map<String, double> priceMap,
  ) {
    double total = 0.0;

    for (var model in models) {
      for (var vehicle in model.vehicleDetails ?? []) {
        final creditId = vehicle.creditId.toString();
        final fuelKey = _normFuel(vehicle.fuelType);
        final pricePerLitre = priceMap[fuelKey] ?? 0.0;

        double litres = 0.0;
        String usedSource = "";

        if (!isEdit) {
          // CASE 1: Initial load → Approved litres
          litres = _toDouble(vehicle.approvedLitres);
          usedSource = "APPROVED";

          // CASE 2: If user typed Given litres → override
          final txt = givenControllers[creditId]?.text ?? "";
          if (txt.trim().isNotEmpty) {
            litres = _toDouble(txt);
            usedSource = "GIVEN_TYPED";
          }
        } else {
          // CASE 3: Edit → Requested litres
          final txt = requestedControllers[creditId]?.text ?? "";
          if (txt.trim().isNotEmpty) {
            litres = _toDouble(txt);
            usedSource = "REQUESTED_TYPED";
          } else {
            litres = _toDouble(vehicle.requestedLitres);
            usedSource = "REQUESTED_API";
          }
        }

        final subTotal = litres * pricePerLitre;

        // 🔎 Detailed log per vehicle
        Utils.printLog(
            "LOG: [CALC] creditId=$creditId fuelType=$fuelKey price=$pricePerLitre "
            "source=$usedSource litres=$litres subtotal=${subTotal.toStringAsFixed(2)}");

        if (pricePerLitre == 0.0) {
          Utils.printLog(
              "LOG: [WARN] No price found for fuelType=$fuelKey. Using 0.0");
        }

        total += subTotal;
      }
    }

    Utils.printLog("LOG: [TOTAL] Grand Total = ${total.toStringAsFixed(2)}");

    totalPrice = total;
    return total;
  }

  /// Safe parse double with logging
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    final str = value.toString().trim();
    final parsed = double.tryParse(str) ?? 0.0;
    Utils.printLog("LOG: [PARSE] input='$value' -> parsed=$parsed");
    return parsed;
  }

  /// Normalize fuel key (e.g., trim, uppercase)
  String _normFuel(String? fuel) {
    return fuel?.trim().toUpperCase() ?? "";
  }

  // ---------- Image Picker ----------
  Future<void> pickImageForVehicle(String vehicleNumber, int imageIndex) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      if (!vehicleData.containsKey(vehicleNumber)) {
        vehicleData[vehicleNumber] = {
          'driverFullName': '',
          'fuelType': '',
          'fillType': '',
          'requestedLitres': '',
          'approvedLitres': '',
          'givenLitres': '',
          'driverImage': null,
          'receiptImage': null,
        };
      }

      File imageFile = File(pickedFile.path);
      String imageKey = imageIndex == 0 ? 'driverImage' : 'receiptImage';
      vehicleData[vehicleNumber]![imageKey] = imageFile;

      // LOG: Image selected
      Utils.printLog("LOG: [IMG] $imageKey set for creditId=$vehicleNumber");

      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    Utils.printLog(
        "LOG: [INIT] name=${widget.name} role=${widget.role} date=${widget.date} category=${widget.category}");
  }

  String _formatApiDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  Map<String, bool> isGivenLitersSubmitted = {};

  @override
  Widget build(BuildContext context) {
    // Prepare API params
    final params = jsonEncode({
      'createdDate': _formatApiDate(widget.date),
      'id': widget.customerId.toString(),
      'partUrl': "efuel/credit/getcreditdetailsafterapprove?",
      'creditReqType': "FUEL",
    });
    Utils.printLog("LOG: [PARAMS] $params");

    final fuelCreditDetails = ref.watch(getFuelCreditDetailsProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: isEdit
            ? StringsUtil.EDIT_APPROVED_REQUEST_TEXT
            : StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            if (isEdit) {
              setState(() {
                isEdit = false;
              });
              return;
            }

            bool imagesEmpty = vehicleImages.isEmpty;
            bool remarkEmpty = _remark.text.trim().isEmpty;

            if (!imagesEmpty || !remarkEmpty) {
              Utils.showCustomDialogueBox(
                context: context,
                title: StringsUtil.UNDO_HEADER,
                message: StringsUtil.UNDO_MESSAGE,
                onConfirm: () => NavUtil.onBackPressed(context),
              );
            } else {
              NavUtil.onBackPressed(context);
            }
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          if (!isEdit)
            IconButton(
              onPressed: () {
                // Switch to edit mode
                setState(() {
                  for (var c in requestedLitersControllers.values) {
                    c.clear();
                  }
                  for (var c in givenLitersControllers.values) {
                    c.clear();
                  }
                  isEdit = true;
                });
                // LOG: switched mode
                Utils.printLog(
                    "LOG: [MODE] Switched to EDIT. Cleared Given & Requested inputs.");
              },
              icon: SvgPicture.asset(
                ImageAndSvgUtils.EDIT_SVG,
                height: Constant.CONTAINER_SIZE_20,
                color: Constant.BLACK_PRIMARY,
              ),
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            fuelCreditDetails.when(
              data: (data) {
                if (data == null ||
                    data.isEmpty ||
                    (data.first.vehicleDetails?.isEmpty ?? true)) {
                  return _buildNoDataWidget(context);
                }

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16,
                    vertical: Constant.SIZE_05,
                  ),
                  child: Column(
                    children: [
                      _buildHeaderRow(
                        context,
                        data.first.customerName,
                        data.first.approvedBy,
                        widget.date,
                      ),
                      SizedBox(height: Constant.SIZE_10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              ListView.builder(
                                key: Key(selectedVehicle.toString()),
                                itemCount: data.first.vehicleDetails!.length,
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  final request =
                                      data.first.vehicleDetails![index];
                                  _initializeControllers(request);
                                  return _buildExpansionTile(
                                      context, request, index);
                                },
                              ),
                              SizedBox(height: Constant.SIZE_10),
                              _buildRemarksBox(context),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(child: Text("Error: $err\n$stack")),
            ),
            if (_isLoading)
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Center(child: ColorLoader3()),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(
          context, ref, fuelCreditDetails), // uses price map + live updates
    );
  }

  void _handleBackNavigation() {
    bool hasData = requestedLitersControllers.values.any(
      (controller) => controller.text.trim().isNotEmpty,
    );

    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.UNDO_HEADER,
      message: StringsUtil.UNDO_MESSAGE,
      onConfirm: () {
        setState(() {
          isEdit = false;
        });
      },
    );
  }

  Widget _buildExpansionTile(BuildContext context, dynamic request, int index) {
    final creditId = request.creditId.toString();
    final selected = selectedVehicle == request.vehicleNumber;

    return Container(
      decoration: selected
          ? AppStyles.cardContainerDecoration(context)
          : AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key(request.vehicleNumber ?? ""),
          initiallyExpanded: selectedVehicle == request.vehicleNumber,
          onExpansionChanged: (isExpanded) {
            setState(() {
              selectedVehicle = isExpanded ? request.vehicleNumber : null;
            });
          },
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "${index + 1}. ${request.vehicleNumber!.isNotEmpty ? request.vehicleNumber : request.recipientName}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              ),
              if (isGivenLitersSubmitted[creditId] == true)
                const Icon(Icons.check_circle,
                    color: Constant.GREEN_PRIMARY, size: 30),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(5.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Driver / Fuel Type
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
                    child: Row(
                      children: [
                        Expanded(
                          child: CommonTextFieldWidget(
                            header: request.fillType!.trim() == "JAR"
                                ? "Recipient Name"
                                : "Driver Full Name",
                            placeholder: "Enter Text",
                            controller: driverFullNameControllers[creditId] ??
                                TextEditingController(),
                            isReadOnly: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CommonTextFieldWidget(
                            header: "Fuel Type",
                            placeholder: "Enter Text",
                            controller: fuelTypeControllers[creditId] ??
                                TextEditingController(),
                            isReadOnly: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),

                  // Fill Type / Requested Litres
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
                    child: Row(
                      children: [
                        Expanded(
                          child: CommonTextFieldWidget(
                            header: "Fill Type",
                            placeholder: "Enter Text",
                            controller: fillTypeControllers[creditId] ??
                                TextEditingController(),
                            isReadOnly: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CommonTextFieldWidget(
                            header: "Requested Litres",
                            placeholder: "Enter Number",
                            controller: requestedLitersControllers[creditId] ??
                                TextEditingController(),
                            isReadOnly: !isEdit,
                            isDecimalEnable: true,
                            onChanged: isEdit
                                ? (v) {
                                    // LOG: requested changed
                                    Utils.printLog(
                                        "LOG: [INPUT] creditId=$creditId RequestedLitres changed -> '$v'");
                                    setState(() {}); // trigger total recompute
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),

                  // Approved / Given Litres
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
                    child: Row(
                      children: [
                        Expanded(
                          child: CommonTextFieldWidget(
                            header: "Approved Litres",
                            placeholder: "Enter Number",
                            controller: approvedLitersControllers[creditId] ??
                                TextEditingController(),
                            isReadOnly: true,
                            isDecimalEnable: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        !isEdit
                            ? Expanded(
                                child: CommonTextFieldWidget(
                                  header: "Given Litres*",
                                  placeholder: "Enter Number",
                                  controller:
                                      givenLitersControllers[creditId] ??
                                          TextEditingController(),
                                  onChanged: (value) {
                                    final approvedText =
                                        approvedLitersControllers[creditId]
                                                ?.text ??
                                            "0";
                                    final approved = _toDouble(approvedText);
                                    final given = _toDouble(value);

                                    // LOG: given changed
                                    // Utils.printLog(
                                    //     "LOG: [INPUT] creditId=$creditId GivenLitres changed -> '$value' (approved=$approved)");

                                    if (given > approved) {
                                      Utils.showToasts(
                                        "Given Litres must be less than Approved Litres",
                                        context,
                                        ToastGravity.CENTER,
                                      );
                                      givenLitersControllers[creditId]?.clear();
                                      // LOG: invalid cleared
                                      // Utils.printLog(
                                      //     "LOG: [INPUT] creditId=$creditId Given > Approved. Cleared.");
                                    }

                                    setState(() {}); // trigger total recompute
                                  },
                                  isDecimalEnable: true,
                                ),
                              )
                            : const Expanded(child: SizedBox.shrink()),
                      ],
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_16),

                  if (!isEdit)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildCaptureBox(
                                "Capture Driver ", "Photo", creditId, 0),
                          ),
                          Expanded(
                            child: _buildCaptureBox(
                                "Capture Receipt", "Photo", creditId, 1),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: Constant.CONTAINER_SIZE_16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureBox(
      String title, String subtitle, String vehicleNumber, int index) {
    String imageKey = index == 0 ? 'driverImage' : 'receiptImage';

    return Column(
      children: [
        SizedBox(
          height: Constant.CONTAINER_SIZE_150,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: DottedBorder(
              borderType: BorderType.RRect,
              radius: Radius.circular(Constant.CONTAINER_SIZE_20),
              dashPattern: [Constant.SIZE_10, Constant.SIZE_10],
              strokeCap: StrokeCap.round,
              color: Constant.BLACK_PRIMARY,
              child: Container(
                height: Constant.CONTAINER_SIZE_330,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                ),
                child: (vehicleData.containsKey(vehicleNumber) &&
                        vehicleData[vehicleNumber]![imageKey] != null &&
                        vehicleData[vehicleNumber]![imageKey] is File &&
                        (vehicleData[vehicleNumber]![imageKey] as File)
                            .path
                            .isNotEmpty)
                    ? ClipRRect(
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_20),
                        child: Stack(
                          children: [
                            Image.file(
                              vehicleData[vehicleNumber]![imageKey] as File,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                            Positioned(
                              top: 5,
                              right: 5,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    vehicleData[vehicleNumber]![imageKey] =
                                        null;
                                  });
                                  // LOG: image cleared
                                  Utils.printLog(
                                      "LOG: [IMG] $imageKey cleared for creditId=$vehicleNumber");
                                },
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 24,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4.0, vertical: 5),
                            child: Column(
                              children: [
                                Text(
                                  title,
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_14),
                                  textAlign: TextAlign.center,
                                ),
                                Text(
                                  subtitle,
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_14),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 10, right: 10),
                            child: SizedBox(
                              child: OutlinedButton(
                                onPressed: () {
                                  pickImageForVehicle(vehicleNumber, index);
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                      color: Constant.GREEN_PRIMARY),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          Constant.CONTAINER_SIZE_12)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                        ImageAndSvgUtils.CAMERA_SVG),
                                    const SizedBox(width: 10),
                                    Text(
                                      "Capture",
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.GREEN_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRemarksBox(BuildContext context) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(
              "Remarks",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CommonTextFieldWidget(
              placeholder: StringsUtil.ENTER_TEXT,
              controller: _remark,
              maxLines: Constant.MAX_LINE_3,
              maxLength: 500,
              isLastField: true,
            ),
          ),
          SizedBox(height: Constant.SIZE_10),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<ViewFuelCreditPendingApprovalModel>> fuelCreditDetails,
  ) {
    return Container(
      // color: Constant.WHITE_SECONDARY,/
       decoration: BoxDecoration(
    color: Constant.WHITE_SECONDARY,
    borderRadius: BorderRadius.circular(0),
    boxShadow: [
      BoxShadow(
        color: Constant.BLACK_PRIMARY.withOpacity(0.1),
        spreadRadius: 3,
        blurRadius: 8,
        offset: Offset(0, -4),
      ),
    ],
  ),
      height: Constant.CONTAINER_SIZE_60,
      padding: EdgeInsets.symmetric(
        horizontal: Constant.CONTAINER_SIZE_16,
        vertical: 4,
      ),
      child: isEdit
          ? ElevatedButton(
              onPressed: () => _onSubmit(context, ref, fuelCreditDetails),
              style: AppStyles.alertBoxButtonStyle(),
              child: Text(
                StringsUtil.UPDATE_TEXT,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final productPrices =
                          ref.watch(getProductPriceListProvider("Fuel"));

                      // Rebuild price map whenever prices change
                      _fuelPriceMap = _buildFuelPriceMap(productPrices);

                      return fuelCreditDetails.when(
                        data: (data) {
                          final totalAmount = calculateTotalAmount(
                            data,
                            isEdit,
                            givenLitersControllers,
                            requestedLitersControllers,
                            _fuelPriceMap,
                          );
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Total \nAmount",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16),
                              ),
                              const Padding(
                                padding: EdgeInsets.all(5.0),
                                child: Text(" : "),
                              ),
                              SvgPicture.asset(
                                ImageAndSvgUtils.RUPEE_SVG,
                                height: 14,
                                width: 14,
                                color: Constant.BLACK_PRIMARY,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                totalAmount.toStringAsFixed(2),
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_24),
                              ),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (err, stack) => Text(
                          "Total Amount: ₹0.00",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _onSubmit(context, ref, fuelCreditDetails),
                  style: AppStyles.alertBoxButtonStyle(),
                  child: Text(
                    StringsUtil.SUBMIT_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNoDataWidget(BuildContext context) {
    return Center(
      child: Text(
        "No Approved Request Available",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildHeaderRow(BuildContext context, String? customerName,
      String? approvedBy, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          customerName ?? "",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_24,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                approvedBy ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ),
            Text(
              Utils.toSlashDateFormat(date),
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _initializeControllers(request) {
    givenLitersControllers.putIfAbsent(
        request.creditId.toString(), () => TextEditingController());
    driverFullNameControllers.putIfAbsent(
        request.creditId.toString(),
        () => TextEditingController(
            text: request.vehicleNumber!.isNotEmpty
                ? request.vehicleNumber
                : request.recipientName));
    fuelTypeControllers.putIfAbsent(request.creditId.toString(),
        () => TextEditingController(text: request.fuelType ?? ""));
    fillTypeControllers.putIfAbsent(request.creditId.toString(),
        () => TextEditingController(text: request.fillType ?? ""));
    requestedLitersControllers.putIfAbsent(
        request.creditId.toString(),
        () => TextEditingController(
            text: request.requestedLitres?.toString() ?? ""));

    originalRequestedLiters = requestedLitersControllers.map(
      (key, controller) => MapEntry(key, controller.text),
    );
    approvedLitersControllers.putIfAbsent(
        request.creditId.toString(),
        () => TextEditingController(
            text: request.approvedLitres?.toString() ?? ""));

    // LOG: Controllers initialized for vehicle
    Utils.printLog(
        "LOG: [INIT_CTRL] creditId=${request.creditId} fuelType=${_normFuel(request.fuelType)} approved=${request.approvedLitres} requested=${request.requestedLitres}");
  }

  // void _onSubmit(BuildContext context, WidgetRef ref,
  //     AsyncValue<List<ViewFuelCreditPendingApprovalModel>> fuelCreditDetails) {
  //   Utils.printLog("LOG: [SUBMIT] Button pressed $totalPrice");
  //   fuelCreditDetails.when(
  //     data: (data) async {
  //       if (data == null || data.first.vehicleDetails == null) return;

  //       bool hasValidationError = false;
  //       List<Map<String, dynamic>> requestData = [];

  //       for (var request in data.first.vehicleDetails!) {
  //         var creditId = request.creditId.toString();
  //         var driverImage = vehicleData[creditId]?['driverImage'];
  //         var receiptImage = vehicleData[creditId]?['receiptImage'];

  //         File? driverImageFile = (driverImage is String)
  //             ? File(driverImage)
  //             : driverImage as File?;
  //         File? receiptImageFile = (receiptImage is String)
  //             ? File(receiptImage)
  //             : receiptImage as File?;

  //         // String driverPhotoBase64 =
  //         //     await Utils.encodeImageToBase64(driverImageFile);
  //         // String receiptPhotoBase64 =
  //         //     await Utils.encodeImageToBase64(receiptImageFile);

  //         String givenLitresText =
  //             givenLitersControllers[creditId]?.text.trim() ?? "";

  //         String? requestedLitresText = isEdit
  //             ? requestedLitersControllers[creditId]?.text.trim() ?? ""
  //             : null;

  //         double? givenLitres = double.tryParse(givenLitresText);
  //         double? requestedLitres =
  //             isEdit ? double.tryParse(requestedLitresText ?? "") : null;

  //         // Validation
  //         if (!isEdit && (givenLitres == null || givenLitres < 0)) {
  //           hasValidationError = true;
  //           Utils.showToasts(
  //               "Given litres cannot be empty", context, ToastGravity.CENTER);
  //           Utils.printLog(
  //               "LOG: [SUBMIT_ERR] Given litres empty/invalid for creditId=$creditId");
  //           break;
  //         }
  //         if (isEdit && (requestedLitres == null || requestedLitres <= 0)) {
  //           hasValidationError = true;
  //           Utils.showToasts("Requested litres cannot be empty", context,
  //               ToastGravity.CENTER);
  //           Utils.printLog(
  //               "LOG: [SUBMIT_ERR] Requested litres empty/invalid for creditId=$creditId");
  //           break;
  //         }
  //         if (!isEdit && (driverImage == null || receiptImage == null)) {
  //           hasValidationError = true;
  //           Utils.showToasts("Please select both driver and receipt images",
  //               context, ToastGravity.CENTER);
  //           Utils.printLog(
  //               "LOG: [SUBMIT_ERR] Missing images for creditId=$creditId");
  //           break;
  //         }

  //         if (isEdit) {
  //           final totalAmount = calculateTotalAmount(
  //             data,
  //             isEdit,
  //             givenLitersControllers,
  //             requestedLitersControllers,
  //             _fuelPriceMap,
  //           );

  //           requestData.add({
  //             "creditId": request.creditId,
  //             "vehicleId": request.vehicleId,
  //             "totalAmount": totalAmount,
  //             "requestedLitres": requestedLitres,
  //           });
  //         } else {
  //           requestData.add({
  //             "creditId": request.creditId,
  //             "vehicleId": request.vehicleId,
  //             "givenLitres": givenLitres,
  //             "driverPhoto": driverImageFile?.path.split('/').last,
  //             "receiptPhoto": receiptImageFile?.path.split('/').last,
  //           });
  //         }
  //       }

  //       if (hasValidationError) {
  //         setState(() {
  //           _isLoading = false;
  //         });
  //         return;
  //       }

  //       Utils.printLog("Paramd $requestData");

  //       Utils.showCustomDialogueBox(
  //         // ignore: use_build_context_synchronously
  //         context: context,
  //         title: isEdit
  //             ? StringsUtil.CONFIRM_UPDATION
  //             : StringsUtil.CONFIRM_SUBMISSION,
  //         message: isEdit
  //             ? StringsUtil.UPDATE_SUBMISSION_MSG
  //             : StringsUtil.CONFIRM_SUBMISSION_MSG,
  //         onConfirm: () => _submitFuelCreditData(
  //           context,
  //           ref,
  //           fuelCreditDetails,
  //           requestData,
  //         ),
  //       );
  //     },
  //     loading: () => const Center(child: CircularProgressIndicator()),
  //     error: (err, stack) => Center(child: Text("$err")),
  //   );
  // }

  // Future<void> _submitFuelCreditData(BuildContext context, WidgetRef ref,
  //     fuelCreditDetails, List<Map<String, dynamic>> requestData) async {
  //   Utils.printLog("Yes pressed");

  //   setState(() {
  //     _isLoading = true;
  //   });

  //   final params = {
  //     'jsonData': requestData,
  //     'jsonKeyName': 'creditData',
  //     'customerId': widget.customerId,
  //     'remarks': _remark.text.trim(),
  //     'url': NetworkUrl.creditCompleteUrl,
  //   };

  //   String formattedParams = const JsonEncoder.withIndent("  ").convert(params);
  //   Utils.printLog("Json Params: $formattedParams");

  //   final responseData =
  //       await ref.read(updatePendingFuelCreditProvider(params).future);

  //   if (responseData != null) {
  //     String? message = responseData.message?.isNotEmpty == true
  //         ? responseData.message
  //         : responseData.error ?? "Unknown error";

  //     Utils.printLog("Final Message: $message");

  //     if (message!.isNotEmpty && mounted) {
  //       setState(() {
  //         _isLoading = false;
  //       });
  //       ref.invalidate(getApprovedRequestProvider);
  //       ref.invalidate(booleanApprovedReuestProvider);
  //       await Utils.showSuccessDialogueBox(
  //         // ignore: use_build_context_synchronously
  //         context: context,
  //         title: ImageAndSvgUtils.SUCESS,
  //         message: message,
  //         buttonLabel: "Non_Fuel",
  //       );
  //       // ignore: use_build_context_synchronously
  //       NavUtil.onBackPressed(context);
  //       NavUtil.navigateToWithReplacement(
  //         // ignore: use_build_context_synchronously
  //         context,
  //         const ApprovedRequestList(),
  //       );
  //     }
  //   } else {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }


  void _onSubmit(BuildContext context, WidgetRef ref,
    AsyncValue<List<ViewFuelCreditPendingApprovalModel>> fuelCreditDetails) {
  Utils.printLog("LOG: [SUBMIT] Button pressed $totalPrice");
  fuelCreditDetails.when(
    data: (data) async {
      if (data == null || data.first.vehicleDetails == null) return;

      bool hasValidationError = false;
      List<Map<String, dynamic>> requestData = [];

      // ✅ Collect image files separately
      List<File> driverImages = [];
      List<File> receiptImages = [];

      for (var request in data.first.vehicleDetails!) {
        var creditId = request.creditId.toString();
        var driverImage = vehicleData[creditId]?['driverImage'];
        var receiptImage = vehicleData[creditId]?['receiptImage'];

        File? driverImageFile = (driverImage is String)
            ? File(driverImage)
            : driverImage as File?;
        File? receiptImageFile = (receiptImage is String)
            ? File(receiptImage)
            : receiptImage as File?;

        String givenLitresText =
            givenLitersControllers[creditId]?.text.trim() ?? "";

        String? requestedLitresText = isEdit
            ? requestedLitersControllers[creditId]?.text.trim() ?? ""
            : null;

        double? givenLitres = double.tryParse(givenLitresText);
        double? requestedLitres =
            isEdit ? double.tryParse(requestedLitresText ?? "") : null;

        // Validation
        if (!isEdit && (givenLitres == null || givenLitres < 0)) {
          hasValidationError = true;
          Utils.showToasts(
              "Given litres cannot be empty", context, ToastGravity.CENTER);
          break;
        }
        if (isEdit && (requestedLitres == null || requestedLitres <= 0)) {
          hasValidationError = true;
          Utils.showToasts(
              "Requested litres cannot be empty", context, ToastGravity.CENTER);
          break;
        }
        if (!isEdit && (driverImage == null || receiptImage == null)) {
          hasValidationError = true;
          Utils.showToasts("Please select both driver and receipt images",
              context, ToastGravity.CENTER);
          break;
        }

        if (isEdit) {
          final totalAmount = calculateTotalAmount(
            data,
            isEdit,
            givenLitersControllers,
            requestedLitersControllers,
            _fuelPriceMap,
          );

          requestData.add({
            "creditId": request.creditId,
            "vehicleId": request.vehicleId,
            "totalAmount": totalAmount,
            "requestedLitres": requestedLitres,
          });
        } else {
          // ✅ Only send file names in JSON
          requestData.add({
            "creditId": request.creditId,
            "vehicleId": request.vehicleId,
            "givenLitres": givenLitres,
            "driverPhoto": driverImageFile?.path.split('/').last,
            "receiptPhoto": receiptImageFile?.path.split('/').last,
          });

          // ✅ Add to file lists
          if (driverImageFile != null) driverImages.add(driverImageFile);
          if (receiptImageFile != null) receiptImages.add(receiptImageFile);
          Utils.printLog("driver image file :::$driverImages");
          Utils.printLog("receiptImages image file :::$receiptImages");
        }
      }

      if (hasValidationError) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      Utils.printLog("Paramd $requestData");

      Utils.showCustomDialogueBox(
        context: context,
        title: isEdit
            ? StringsUtil.CONFIRM_UPDATION
            : StringsUtil.CONFIRM_SUBMISSION,
        message: isEdit
            ? StringsUtil.UPDATE_SUBMISSION_MSG
            : StringsUtil.CONFIRM_SUBMISSION_MSG,
        onConfirm: () => _submitFuelCreditData(
          context,
          ref,
          fuelCreditDetails,
          requestData,
          driverImages,
          receiptImages,
        ),
      );
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, stack) => Center(child: Text("$err")),
  );
}


Future<void> _submitFuelCreditData(
    BuildContext context,
    WidgetRef ref,
    fuelCreditDetails,
    List<Map<String, dynamic>> requestData,
    List<File> driverImages,
    List<File> receiptImages,
  ) async {
  Utils.printLog("Yes pressed");

  setState(() {
    _isLoading = true;
  });

  final params = {
    'jsonData': requestData,
    'jsonKeyName': 'creditData',
    'customerId': widget.customerId,
    'remarks': _remark.text.trim(),
    'url': NetworkUrl.creditCompleteUrl,
    'driverImages': driverImages,      
    'receiptImages': receiptImages,    
  };

  Utils.printLog("Json Params: ${const JsonEncoder.withIndent("  ").convert(requestData)}");
  Utils.printLog("Json Params in screen : ${const JsonEncoder.withIndent("  ").convert(requestData)}");

  final responseData =
      await ref.read(updatePendingFuelCreditProvider(params).future);

  if (responseData != null) {
    String? message = responseData.message?.isNotEmpty == true
        ? responseData.message
        : responseData.error ?? "Unknown error";

    Utils.printLog("Final Message: $message");

    if (message!.isNotEmpty && mounted) {
      setState(() {
        _isLoading = false;
      });
      ref.invalidate(getApprovedRequestProvider);
      ref.invalidate(booleanApprovedReuestProvider);
      await Utils.showSuccessDialogueBox(
        context: context,
        title: ImageAndSvgUtils.SUCESS,
        message: message,
        buttonLabel: "Non_Fuel",
      );
      NavUtil.onBackPressed(context);
      NavUtil.navigateToWithReplacement(
        context,
        const ApprovedRequestList(),
      );
    }
  } else {
    setState(() {
      _isLoading = false;
    });
  }
}

}
