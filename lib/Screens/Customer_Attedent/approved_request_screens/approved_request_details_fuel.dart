import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';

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

  bool _isLoading = false;
  Map<String, List<String>> vehicleImages = {};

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

      // Convert to File object
      File imageFile = File(pickedFile.path);

      // Store the File in the correct field
      if (imageIndex == 0) {
        vehicleData[vehicleNumber]!['driverImage'] = imageFile;
      } else {
        vehicleData[vehicleNumber]!['receiptImage'] = imageFile;
      }

      setState(() {});
    }
  }

  Widget _buildCaptureBox(
      String title, String subtitle, String vehicleNumber, int index) {
    // Determine the key for storing the image
    String imageKey = index == 0 ? 'driverImage' : 'receiptImage';

    return Column(
      children: [
        SizedBox(
          height: Constant.CONTAINER_SIZE_150,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
            ),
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
                              vehicleData[vehicleNumber]![imageKey]
                                  as File, // ✅ Cast to File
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

  @override
  void initState() {
    super.initState();
    Utils.printLog(
        "${widget.name} ${widget.role} ${widget.date} ${widget.category}");
  }

  String? selectedVehicle;

  String _formatApiDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  Map<String, bool> isGivenLitersSubmitted = {};

  bool isEdit = false;
  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'createdDate': _formatApiDate(widget.date),
      'id': widget.customerId.toString(),
      'partUrl': "efuel/credit/getcreditdetailsafterapprove?",
      'creditReqType': "FUEL"
    });
    Utils.printLog("Params : $params");

    final fuelCreditDetails = ref.watch(getFuelCreditDetailsProvider(params));
    return Scaffold(
      appBar: CustomAppBar(
        title: isEdit
            ? StringsUtil.EDIT_APPROVED_REQUEST_TEXT
            : StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            Utils.showCustomDialogueBox(
              context: context,
              title: StringsUtil.UNDO_HEADER,
              message: StringsUtil.UNDO_MESSAGE,
              onConfirm: () {
                NavUtil.onBackPressed(context);
              },
            );
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          if (!isEdit)
            IconButton(
              onPressed: () {
                setState(() {
                  for (var controller in requestedLitersControllers.values) {
                    controller.clear();
                  }
                  isEdit = true;
                });
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            ),
        ],
      ),
      body: Container(
        width: double.infinity,
        color: Constant.WHITE_SECONDARY,
        child: Stack(children: [
          fuelCreditDetails.when(
            data: (data) {
              if (data == null ||
                  data.isEmpty ||
                  (data.first.vehicleDetails?.isEmpty ?? true)) {
                debugPrint("No Data Available condition met!");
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

              return Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16,
                    vertical: Constant.SIZE_05),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        data.first.customerName ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_24),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            data.first.approvedBy ?? "",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_18),
                          ),
                        ),
                        Text(
                          widget.date,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_16),
                        )
                      ],
                    ),
                    SizedBox(
                      height: Constant.SIZE_10,
                    ),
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
                                var request = data.first.vehicleDetails![index];

                                givenLitersControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(),
                                );
                                driverFullNameControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(
                                      text: request.vehicleNumber!.isNotEmpty
                                          ? request.vehicleNumber
                                          : request.recipientName),
                                );
                                fuelTypeControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(
                                      text: request.fuelType ?? ""),
                                );
                                fillTypeControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(
                                      text: request.fillType ?? ""),
                                );
                                requestedLitersControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(
                                      text:
                                          request.requestedLitres.toString() ??
                                              ""),
                                );
                                approvedLitersControllers.putIfAbsent(
                                  request.creditId.toString(),
                                  () => TextEditingController(
                                      text: request.approvedLitres.toString() ??
                                          ""),
                                );

                                return Container(
                                  decoration: AppStyles.cardContainerDecoration(
                                      context),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  padding: const EdgeInsets.only(
                                    top: 10,
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                        dividerColor: Colors.transparent),
                                    child: ExpansionTile(
                                      key: Key(request.vehicleNumber ?? ""),
                                      initiallyExpanded: selectedVehicle ==
                                          request.vehicleNumber,
                                      onExpansionChanged: (isExpanded) {
                                        setState(() {
                                          selectedVehicle = isExpanded
                                              ? request.vehicleNumber
                                              : null;
                                        });
                                      },
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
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
                                          if (isGivenLitersSubmitted[request
                                                  .creditId
                                                  .toString()] ==
                                              true)
                                            const Icon(
                                              Icons.check_circle,
                                              color: Constant.GREEN_PRIMARY,
                                              size: 30,
                                            )
                                        ],
                                      ),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(5.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        Constant.SIZE_10),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child:
                                                          CommonTextFieldWidget(
                                                        header: request
                                                                    .fillType!
                                                                    .trim() ==
                                                                "JAR"
                                                            ? "Recipient Name"
                                                            : "Driver Full Name",
                                                        placeholder:
                                                            "Enter Text",
                                                        errorText: null,
                                                        controller: driverFullNameControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        onChanged: (value) =>
                                                            {},
                                                        isReadOnly: true,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child:
                                                          CommonTextFieldWidget(
                                                        header: "Fuel Type",
                                                        placeholder:
                                                            "Enter Text",
                                                        errorText: null,
                                                        controller: fuelTypeControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        onChanged: (value) =>
                                                            {},
                                                        isReadOnly: true,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                  height: Constant.SIZE_10),
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        Constant.SIZE_10),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child:
                                                          CommonTextFieldWidget(
                                                        header: "Fill Type",
                                                        placeholder:
                                                            "Enter Text",
                                                        errorText: null,
                                                        controller: fillTypeControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        onChanged: (value) =>
                                                            {},
                                                        isReadOnly: true,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child:
                                                          CommonTextFieldWidget(
                                                        header:
                                                            "Requested Litres",
                                                        placeholder:
                                                            "Enter Number",
                                                        errorText: null,
                                                        controller: requestedLitersControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        onChanged: (value) =>
                                                            {},
                                                        isReadOnly: !isEdit
                                                            ? true
                                                            : false,
                                                        isDecimalEnable: true,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                  height: Constant.SIZE_10),
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        Constant.SIZE_10),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child:
                                                          CommonTextFieldWidget(
                                                        header:
                                                            "Approved Litres",
                                                        placeholder:
                                                            "Enter Number",
                                                        errorText: null,
                                                        controller: approvedLitersControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        onChanged: (value) =>
                                                            {},
                                                        isReadOnly: true,
                                                        isDecimalEnable: true,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    !isEdit
                                                        ? Expanded(
                                                            child:
                                                                CommonTextFieldWidget(
                                                              header:
                                                                  "Given Litres*",
                                                              placeholder:
                                                                  "Enter Number",
                                                              errorText: null,
                                                              controller: givenLitersControllers
                                                                  .putIfAbsent(
                                                                      request
                                                                          .creditId
                                                                          .toString(),
                                                                      () =>
                                                                          TextEditingController()),
                                                              onChanged:
                                                                  (value) {
                                                                final creditId =
                                                                    request
                                                                        .creditId
                                                                        .toString();
                                                                final approvedText =
                                                                    approvedLitersControllers[creditId]
                                                                            ?.text ??
                                                                        "0";

                                                                final approved =
                                                                    double.tryParse(
                                                                            approvedText) ??
                                                                        0;
                                                                final requested =
                                                                    double.tryParse(
                                                                            value.trim()) ??
                                                                        0;
                                                                if (!isEdit) {
                                                                  if (requested >
                                                                      approved) {
                                                                    Utils
                                                                        .showToasts(
                                                                      "Given Litres must be less than Approved Litres",
                                                                      context,
                                                                      ToastGravity
                                                                          .CENTER,
                                                                    );
                                                                    givenLitersControllers
                                                                        .putIfAbsent(
                                                                            request.creditId
                                                                                .toString(),
                                                                            () =>
                                                                                TextEditingController())
                                                                        .clear();
                                                                  }
                                                                }
                                                              },
                                                              isDecimalEnable:
                                                                  true,
                                                            ),
                                                          )
                                                        : Expanded(
                                                            child: Container(),
                                                          )
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                  height: Constant
                                                      .CONTAINER_SIZE_16),
                                              if (!isEdit)
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: _buildCaptureBox(
                                                          "Capture Driver ",
                                                          "Photo",
                                                          request.creditId
                                                                  .toString() ??
                                                              "",
                                                          0),
                                                    ),
                                                    Expanded(
                                                      child: _buildCaptureBox(
                                                          "Capture Receipt",
                                                          "Photo",
                                                          request.creditId
                                                                  .toString() ??
                                                              "",
                                                          1),
                                                    ),
                                                  ],
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(
                              height: Constant.SIZE_10,
                            ),
                            Container(
                              decoration:
                                  AppStyles.cardContainerDecoration(context),
                              child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Text(
                                        "Remarks",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_600,
                                            Constant.CONTAINER_SIZE_20),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextField(
                                      controller: _remark,
                                      maxLines: Constant.MAX_LINE_3,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.deny(
                                            StringsUtil.EMOJI_DENY_REGEX)
                                      ],
                                      keyboardType:
                                          TextInputType.visiblePassword,
                                      maxLength: 500,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 10),
                                        hintText: StringsUtil.ENTER_TEXT,
                                        hintStyle: AppStyles.customTextStyle(
                                          context,
                                          Constant.GREYISH_BLUE,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                        filled: true,
                                        fillColor: Constant.WHITE_PRIMARY,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width: 0.3,
                                          ),
                                        ),

                                        // Focused Border (When clicked)
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Constant.GREEN_PRIMARY,
                                            width: 1.5,
                                          ),
                                        ),

                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width: 0.2,
                                          ),
                                        ),

                                        // Error Border
                                        errorBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Colors.red,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: Constant.SIZE_10,
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (err, stack) => Center(child: Text("$err")),
          ),
          if (_isLoading)
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SizedBox(child: Center(child: ColorLoader3())),
            ),
        ]),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16, vertical: 4),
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
                        Constant.CONTAINER_SIZE_16),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, child) {
                          return fuelCreditDetails.when(
                            data: (data) {
                              final vehicleAmountMap =
                                  calculateTotalAmountPerVehicle(data);
                              double totalAmount = vehicleAmountMap.values
                                  .fold(0.0, (sum, amount) => sum + amount);

                              Utils.printLog("Calculated Amount $totalAmount");

                              return Text(
                                'Total Amount: ₹${totalAmount.toStringAsFixed(2)}',
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16),
                              );
                            },
                            loading: () => Container(),
                            error: (err, stack) => Text(
                              "0.0",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16),
                            ),
                          );
                        },
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () =>
                          _onSubmit(context, ref, fuelCreditDetails),
                      style: AppStyles.alertBoxButtonStyle(),
                      child: Text(
                        StringsUtil.SUBMIT_TEXT,
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.WHITE_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Map<int, double> calculateTotalAmountPerVehicle(
      List<ViewFuelCreditPendingApprovalModel> models) {
    Map<int, double> vehicleAmountMap = {};

    for (var model in models) {
      for (var vehicle in model.vehicleDetails ?? []) {
        int id = vehicle.vehicleId ?? 0;
        double amount = vehicle.price ?? 0.0;

        if (vehicleAmountMap.containsKey(id)) {
          vehicleAmountMap[id] = vehicleAmountMap[id]! + amount;
        } else {
          vehicleAmountMap[id] = amount;
        }
      }
    }

    return vehicleAmountMap;
  }

  double getFuelPrice(
      AsyncValue<List<PriceDetailsModel>> productPrices, fuelType) {
    return productPrices.maybeWhen(
      data: (prices) {
        if (prices.isEmpty) return 0.0;

        final fuelData = prices.firstWhere(
          (element) => element.fuelType == fuelType,
          orElse: () =>
              PriceDetailsModel(quantity: "1L", fuelType: "", price: 0.0),
        );

        return double.tryParse(fuelData.price.toString()) ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  void _onSubmit(BuildContext context, WidgetRef ref,
      AsyncValue<List<ViewFuelCreditPendingApprovalModel>> fuelCreditDetails) {
    fuelCreditDetails.when(
      data: (data) async {
        if (data == null || data.first.vehicleDetails == null) return;

        bool hasValidationError = false;
        List<Map<String, dynamic>> requestData = [];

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

          String driverPhotoBase64 = await encodeImageToBase64(driverImageFile);
          String receiptPhotoBase64 =
              await encodeImageToBase64(receiptImageFile);

          String givenLitresText =
              givenLitersControllers[creditId]?.text.trim() ?? "";

          String fuelType = fuelTypeControllers[creditId]?.text.trim() ?? "";
          String approvedLitresText =
              approvedLitersControllers[creditId]?.text.trim() ?? "";
          String? requestedLitresText = isEdit
              ? requestedLitersControllers[creditId]?.text.trim() ?? ""
              : null;

          double? approvedLitres = double.tryParse(approvedLitresText);

          double? givenLitres = double.tryParse(givenLitresText);
          double? requestedLitres =
              isEdit ? double.tryParse(requestedLitresText ?? "") : null;

          // ✅ VALIDATION
          if (!isEdit && (givenLitres == null || givenLitres < 0)) {
            hasValidationError = true;
            Utils.showToasts(
                "Given litres cannot be empty",
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            break;
          }

          if (isEdit && (requestedLitres == null || requestedLitres <= 0)) {
            hasValidationError = true;
            Utils.showToasts(
                "Requested litres cannot be empty",
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            break;
          }

          // ✅ Check if image is selected
          if (!isEdit && (driverImage == null || receiptImage == null)) {
            hasValidationError = true;
            Utils.showToasts("Please select both driver and receipt images",
                context, ToastGravity.CENTER);
            break;
          }
          if (isEdit) {
            final productPrices =
                ref.watch(getProductPriceListProvider("Fuel"));
            final pricePerLitre = getFuelPrice(productPrices, fuelType);

            final totalAmount =
                (double.tryParse(requestedLitresText!)! * pricePerLitre)
                    .toStringAsFixed(2);

            requestData.add({
              "creditId": request.creditId,
              "vehicleId": request.vehicleId,
              "totalAmount": totalAmount,
              "requestedLitres": requestedLitres,
            });
          } else {
            requestData.add({
              "creditId": request.creditId,
              "vehicleId": request.vehicleId,
              "givenLitres": givenLitres,
              "driverPhoto": driverPhotoBase64,
              "receiptPhoto": receiptPhotoBase64,
            });
          }
        }

        if (hasValidationError) {
          setState(() {
            _isLoading = false;
          });
          return;
        }

        Utils.showCustomDialogueBox(
          // ignore: use_build_context_synchronously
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
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text("$err")),
    );
  }

  Future<void> _submitFuelCreditData(BuildContext context, WidgetRef ref,
      fuelCreditDetails, List<Map<String, dynamic>> requestData) async {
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
    };

    String formattedParams = const JsonEncoder.withIndent("  ").convert(params);
    Utils.printLog("Json Params: $formattedParams");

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
        await Utils.showSuccessDialogueBox(
          // ignore: use_build_context_synchronously
          context: context,
          title: ImageAndSvgUtils.SUCESS,
          message: message,
          buttonLabel: "Non_Fuel",
        );
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
        NavUtil.navigateToWithReplacement(
          // ignore: use_build_context_synchronously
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

  Future<String> encodeImageToBase64(File? file) async {
    if (file == null || !file.existsSync()) return "";

    Uint8List imageBytes = await file.readAsBytes();
    String base64String = base64Encode(imageBytes);

    return base64String;
  }
}
//1126