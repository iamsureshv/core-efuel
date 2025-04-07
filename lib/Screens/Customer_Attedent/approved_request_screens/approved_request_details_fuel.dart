import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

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

  ApprovedRequestFuelDetailsState createState() =>
      ApprovedRequestFuelDetailsState();
}

class ApprovedRequestFuelDetailsState
    extends ConsumerState<ApprovedRequestFuelDetails> {
  Map<String, Map<String, dynamic>> vehicleData = {};
  bool formValid = false;
  TextEditingController _remark = TextEditingController();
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
          'driverImage': null, // Change from "" to null
          'receiptImage': null, // Change from "" to null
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

      setState(() {}); // 🔹 Trigger UI Update
    }
  }

  Widget _buildTextField(
    BuildContext context,
    TextEditingController controller,
    String label, {
    bool isReadOnly = false,
    TextInputType keyboardType = TextInputType.text,
    String hintText = '',
    List<TextInputFormatter>? inputFormatters,
  }) {
    // Given Litres

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            readOnly: isReadOnly,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 1, horizontal: 10),
              hintText: hintText.isEmpty ? 'Enter $label' : hintText,
              hintStyle: AppStyles.customTextStyle(
                context,
                const Color(0xFFC6C6C6),
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
              filled: true,
              fillColor: Constant.WHITE_SECONDARY,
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
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
            child: DottedBorder(
              borderType: BorderType.RRect,
              radius: Radius.circular(Constant.CONTAINER_SIZE_20),
              dashPattern: [
                Constant.CONTAINER_SIZE_10,
                Constant.CONTAINER_SIZE_10
              ],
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
                                  Utils.printLog("Bottom sheet closed ");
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

  bool isEdit = false;
  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'createdDate': _formatApiDate(widget.date),
      'id': widget.customerId.toString(),
      'partUrl': "efuel/getcreditdetailsafterapprove?",
      'creditReqType': "FUEL"
    });
    Utils.printLog("Params : $params");

    final fuelCreditDetails = ref.watch(getFuelCreditDetailsProvider(params));
    return Scaffold(
      appBar: CustomAppBar(
        title: StringsUtil.APPROVED_REQUEST_TEXT,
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
                    "No Data Available",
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
                        )),
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          data.first.customerName ?? "",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_18),
                        )),
                    SizedBox(
                      height: Constant.SIZE_02,
                    ),
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.date,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_16),
                        )),
                    SizedBox(
                      height: Constant.CONTAINER_SIZE_10,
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
                                    () => TextEditingController());
                                driverFullNameControllers.putIfAbsent(
                                    request.creditId.toString(),
                                    () => TextEditingController(
                                        text: request.driverName ?? ""));
                                fuelTypeControllers.putIfAbsent(
                                    request.creditId.toString(),
                                    () => TextEditingController(
                                        text: request.fuelType ?? ""));

                                fillTypeControllers.putIfAbsent(
                                    request.creditId.toString(),
                                    () => TextEditingController(
                                        text: request.fillType ?? ""));

                                requestedLitersControllers.putIfAbsent(
                                    request.creditId.toString(),
                                    () => TextEditingController(
                                        text: request.requestedLitres
                                                .toString() ??
                                            ""));
                                approvedLitersControllers.putIfAbsent(
                                    request.creditId.toString(),
                                    () => TextEditingController(
                                        text:
                                            request.approvedLitres.toString() ??
                                                ""));

                                return Container(
                                  decoration:
                                      AppStyles.listCardContainerDecoration(
                                          context),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 5),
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
                                      title: Text(
                                        "${index + 1}. ${request.vehicleNumber}",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_600,
                                          Constant.CONTAINER_SIZE_18,
                                        ),
                                      ),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(5.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _buildTextField(
                                                        context,
                                                        driverFullNameControllers
                                                            .putIfAbsent(
                                                                request.creditId
                                                                    .toString(),
                                                                () =>
                                                                    TextEditingController()),
                                                        isReadOnly: true,
                                                        "Driver Full Name"),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _buildTextField(
                                                      context,
                                                      fuelTypeControllers
                                                          .putIfAbsent(
                                                              request.creditId
                                                                  .toString(),
                                                              () =>
                                                                  TextEditingController()),
                                                      isReadOnly: true,
                                                      "Fuel Type",
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                      child: _buildTextField(
                                                    context,
                                                    fillTypeControllers.putIfAbsent(
                                                        request.creditId
                                                            .toString(),
                                                        () =>
                                                            TextEditingController()),
                                                    isReadOnly: true,
                                                    "Fill Type",
                                                  )),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: _buildTextField(
                                                      context,
                                                      requestedLitersControllers
                                                          .putIfAbsent(
                                                              request.creditId
                                                                  .toString(),
                                                              () =>
                                                                  TextEditingController()),
                                                      isReadOnly: !isEdit
                                                          ? true
                                                          : false,
                                                      "Requested Litres",
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _buildTextField(
                                                      context,
                                                      approvedLitersControllers
                                                          .putIfAbsent(
                                                              request.creditId
                                                                  .toString(),
                                                              () =>
                                                                  TextEditingController()),
                                                      isReadOnly: true,
                                                      "Approved Litres",
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  !isEdit
                                                      ? Expanded(
                                                          child: _buildTextField(
                                                              context,
                                                              givenLitersControllers
                                                                  .putIfAbsent(
                                                                      request
                                                                          .creditId
                                                                          .toString(),
                                                                      () =>
                                                                          TextEditingController()),
                                                              "Given Litres",
                                                              keyboardType:
                                                                  TextInputType
                                                                      .number),
                                                        )
                                                      : Expanded(
                                                          child: Container(),
                                                        )
                                                ],
                                              ),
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
                              height: Constant.CONTAINER_SIZE_10,
                            ),
                            Container(
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              // color: Constant.WHITE_PRIMARY,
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
                                        hintText: "Enter Text",
                                        hintStyle: AppStyles.customTextStyle(
                                          context,
                                          const Color(0xFFC6C6C6),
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
                                            color: Color(0xFF007A4D),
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
                                    height: Constant.CONTAINER_SIZE_10,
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
        child: !isEdit
            ? Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, child) {
                          return Text('Total Amount:₹',
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16));
                        },
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        Utils.showCustomDialogueBox(
                          context: context,
                          title: "Confirm Submission?",
                          message:
                              "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                          onConfirm: () {
                            Utils.printLog("Yes pressed");

                            setState(() {
                              _isLoading = true;
                            });

                            fuelCreditDetails.when(
                              data: (data) async {
                                if (data == null ||
                                    data.first.vehicleDetails == null) {
                                  return;
                                }
                                List<Map<String, dynamic>> requestData =
                                    await Future.wait(
                                  data.first.vehicleDetails!
                                      .map((request) async {
                                    var driverImage =
                                        vehicleData[request.creditId.toString()]
                                            ?['driverImage'];
                                    var receiptImage =
                                        vehicleData[request.creditId.toString()]
                                            ?['receiptImage'];

                                    File? driverImageFile =
                                        (driverImage is String)
                                            ? File(driverImage)
                                            : driverImage as File?;
                                    File? receiptImageFile =
                                        (receiptImage is String)
                                            ? File(receiptImage)
                                            : receiptImage as File?;

                                    String driverPhotoBase64 =
                                        await encodeImageToBase64(
                                            driverImageFile);
                                    String receiptPhotoBase64 =
                                        await encodeImageToBase64(
                                            receiptImageFile);

                                    var givenLitresController =
                                        givenLitersControllers[
                                            request.creditId.toString()];
                                    String givenLitresText =
                                        givenLitresController?.text ?? "";

                                    return {
                                      "creditId": request.creditId,
                                      "vehicleId": request.vehicleId,
                                      "givenLitres":
                                          double.tryParse(givenLitresText),
                                      "driverPhoto": driverPhotoBase64,
                                      "receiptPhoto": receiptPhotoBase64,
                                    };
                                  }).toList(),
                                );

                                final params = {
                                  'jsonData': requestData,
                                  'jsonKeyName': 'creditData',
                                  'customerId': widget.customerId,
                                  'remarks': _remark.text,
                                  'url': NetworkUrl.creditCompleteUrl,
                                };

                                String formattedParams =
                                    const JsonEncoder.withIndent("  ")
                                        .convert(params);
                                writeLogToFile(formattedParams);

                                Utils.printLog("Json Params: $formattedParams");
//
                                final responseData = await ref.read(
                                    updatePendingFuelCreditProvider(params)
                                        .future);

                                if (responseData != null) {
                                  String? message =
                                      responseData.message?.isNotEmpty == true
                                          ? responseData.message
                                          : responseData.error ??
                                              "Unknown error";

                                  Utils.printLog("Final Message: $message");

                                  if (message != null && message.isNotEmpty) {
                                    if (mounted) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                      ref.invalidate(
                                          getApproved_request_list_Provider);
                                      ref.invalidate(
                                          getCreditApprovalListProvider);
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
                                          const ApprovedRequestList());
                                    }
                                  }
                                  // }
                                } else {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                              },
                              loading: () => const Center(
                                  child: CircularProgressIndicator()),
                              error: (err, stack) =>
                                  Center(child: Text("$err")),
                            );
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff06883E),
                        foregroundColor: Constant.WHITE_PRIMARY,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                        ),
                      ),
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
              )
            : Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16),
                child: ElevatedButton(
                  onPressed: () async {
                    Utils.showCustomDialogueBox(
                      context: context,
                      title: "Confirm Submission?",
                      message:
                          "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                      onConfirm: () {
                        Utils.printLog("Yes pressed");

                        setState(() {
                          _isLoading = true;
                        });

                        fuelCreditDetails.when(
                          data: (data) async {
                            if (data == null ||
                                data.first.vehicleDetails == null) {
                              return;
                            }
                            List<Map<String, dynamic>> requestData =
                                await Future.wait(
                              data.first.vehicleDetails!.map((request) async {
                                var driverImage =
                                    vehicleData[request.creditId.toString()]
                                        ?['driverImage'];
                                var receiptImage =
                                    vehicleData[request.creditId.toString()]
                                        ?['receiptImage'];

                                File? driverImageFile = (driverImage is String)
                                    ? File(driverImage)
                                    : driverImage as File?;
                                File? receiptImageFile =
                                    (receiptImage is String)
                                        ? File(receiptImage)
                                        : receiptImage as File?;

                                String driverPhotoBase64 =
                                    await encodeImageToBase64(driverImageFile);
                                String receiptPhotoBase64 =
                                    await encodeImageToBase64(receiptImageFile);

                                var givenLitresController =
                                    givenLitersControllers[
                                        request.creditId.toString()];
                                String givenLitresText =
                                    givenLitresController?.text ?? "";

                                return {
                                  "creditId": request.creditId,
                                  "vehicleId": request.vehicleId,
                                  "givenLitres":
                                      double.tryParse(givenLitresText),
                                  "driverPhoto": driverPhotoBase64,
                                  "receiptPhoto": receiptPhotoBase64,
                                };
                              }).toList(),
                            );

                            final params = {
                              'jsonData': requestData,
                              'jsonKeyName': 'creditData',
                              'customerId': widget.customerId,
                              'remarks': _remark.text,
                              'url': NetworkUrl.creditCompleteUrl,
                            };

                            String formattedParams =
                                const JsonEncoder.withIndent("  ")
                                    .convert(params);
                            writeLogToFile(formattedParams);

                            Utils.printLog("Json Params: $formattedParams");
                            //
                            final responseData = await ref.read(
                                updatePendingFuelCreditProvider(params).future);

                            if (responseData != null) {
                              String? message =
                                  responseData.message?.isNotEmpty == true
                                      ? responseData.message
                                      : responseData.error ?? "Unknown error";

                              Utils.printLog("Final Message: $message");

                              if (message != null && message.isNotEmpty) {
                                if (mounted) {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                  ref.invalidate(
                                      getApproved_request_list_Provider);
                                  ref.invalidate(getCreditApprovalListProvider);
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
                                      const ApprovedRequestList());
                                }
                              }
                              // }
                            } else {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Center(child: Text("$err")),
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff06883E),
                    foregroundColor: Constant.WHITE_PRIMARY,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    ),
                  ),
                  child: Text(
                    StringsUtil.UPDATE_TEXT,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                ),
              ),
      ),
    );
  }

  Future<String> encodeImageToBase64(File? file) async {
    if (file == null || !file.existsSync()) return "";

    Uint8List imageBytes = await file.readAsBytes();
    String base64String = base64Encode(imageBytes);

    print("Original Image Size: ${getFileSizeInKB(file)} KB");
    print(
        "Base64 Encoded Size: ${(base64String.length * 3 / 4 / 1024).round()} KB");

    return base64String; // Return correctly formatted string
  }

  int getFileSizeInKB(File file) {
    return file.existsSync() ? (file.lengthSync() ~/ 1024) : 0;
  }

  Future<void> writeLogToFile(String data) async {
    final directory = await getDownloadsDirectory();
    final file = File('${directory?.path}/debug_log.txt');

    await file.writeAsString(data, mode: FileMode.write);
    print("Log written to: ${file.path}");
  }

  void printLargeLog(String tag, String message, {int chunkSize = 1000}) {
    final pattern = RegExp('.{1,$chunkSize}'); // Splits message into chunks
    for (var match in pattern.allMatches(message)) {
      debugPrint("$tag: ${match.group(0)}");
    }
  }
}
