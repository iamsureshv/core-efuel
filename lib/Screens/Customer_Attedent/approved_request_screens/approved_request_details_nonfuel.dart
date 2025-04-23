import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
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
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ApprovedRequestDetails extends ConsumerStatefulWidget {
  final int creditId;
  final int customerId;
  final String name;
  final String role;
  final String date;
  final String category;
  final String status;

  const ApprovedRequestDetails({
    required this.creditId,
    required this.customerId,
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    required this.status,
    super.key,
  });

  ApprovedRequestDetailsState createState() => ApprovedRequestDetailsState();
}

class ApprovedRequestDetailsState
    extends ConsumerState<ApprovedRequestDetails> {
  final TextEditingController _driverFullName = TextEditingController();
  final TextEditingController _remark = TextEditingController();
  final TextEditingController _vehiclenum = TextEditingController();
  final TextEditingController Requested_Quantity = TextEditingController();
  final TextEditingController Approved_Quantity = TextEditingController();
  final TextEditingController Given_Quantity = TextEditingController();
  bool _isLoading = false;
  Map<String, TextEditingController> givenLitersControllers = {};
  Map<String, TextEditingController> approvedLitersControllers = {};
  Map<String, TextEditingController> requestedLitersControllers = {};

// requestedLitersControllers

  File? selectedDriverImage;
  File? selectedReceptImage;

  Future<void> pickImageForVehicle(String type) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      // Store the image path in the correct field
      if (type == "Receipt") {
        selectedReceptImage = File(pickedFile.path);
      } else {
        selectedDriverImage = File(pickedFile.path);
      }

      setState(() {}); // 🔹 Trigger UI Update
    }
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

  String _formatonlyDate(String date) {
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
      'creditReqType': "NON_FUEL"
    });
    Utils.printLog("Params : $params");
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final fuelCreditDetails =
        ref.watch(getNonFuelApprovedCreditDetailsProvider(params));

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
                });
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
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.SIZE_05),
          child: Stack(
            children: [
              fuelCreditDetails.when(
                data: (data) {
                  debugPrint("fuelCreditDetails data: $data");

                  if (data == null ||
                      data.isEmpty ||
                      (data.first.productDetails?.isEmpty ?? true)) {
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
                    ));
                  }

                  debugPrint("Data found, displaying UI...");

                  _driverFullName.text = data.first.driverName ?? "";
                  _vehiclenum.text = data.first.vehicleNumber ?? "";

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.name,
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
                          height: Constant.SIZE_02,
                        ),
                        SizedBox(
                          height: Constant.CONTAINER_SIZE_10,
                        ),
                        Container(
                          padding: EdgeInsets.only(top: 10),
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "Driver Details",
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          FontWeight.w600,
                                          Constant.CONTAINER_SIZE_20),
                                    )),
                              ),
                              Padding(
                                padding: EdgeInsets.all(Constant.SIZE_08),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                "Drive Full Name",
                                                style:
                                                    AppStyles.customTextStyle(
                                                        context,
                                                        Constant.BLACK_PRIMARY,
                                                        Constant
                                                            .FONT_WEIGHT_400,
                                                        Constant
                                                            .CONTAINER_SIZE_14),
                                              )),
                                          SizedBox(
                                            height: Constant.SIZE_05,
                                          ),
                                          TextField(
                                            controller: _driverFullName,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.deny(
                                                  StringsUtil.EMOJI_DENY_REGEX)
                                            ],
                                            keyboardType:
                                                TextInputType.visiblePassword,
                                            readOnly: true,
                                            style: AppStyles.customTextStyle(
                                              context,
                                              Constant.BLACK_PRIMARY,
                                              FontWeight.w400,
                                              Constant.CONTAINER_SIZE_14,
                                            ),
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 10),
                                              hintText: "Enter Driver Name",
                                              hintStyle:
                                                  AppStyles.customTextStyle(
                                                context,
                                                const Color(0xFFC6C6C6),
                                                Constant.FONT_WEIGHT_400,
                                                Constant.CONTAINER_SIZE_14,
                                              ),
                                              filled: true,
                                              fillColor:
                                                  Constant.WHITE_SECONDARY,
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
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: Constant.SIZE_05,
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            EdgeInsets.all(Constant.SIZE_08),
                                        child: Column(
                                          children: [
                                            Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  "Vehicle Number",
                                                  style:
                                                      AppStyles.customTextStyle(
                                                          context,
                                                          Constant
                                                              .BLACK_PRIMARY,
                                                          Constant
                                                              .FONT_WEIGHT_400,
                                                          Constant
                                                              .CONTAINER_SIZE_14),
                                                )),
                                            SizedBox(
                                              height: Constant.SIZE_05,
                                            ),
                                            TextField(
                                              controller: _vehiclenum,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .deny(StringsUtil
                                                        .EMOJI_DENY_REGEX)
                                              ],
                                              readOnly: true,
                                              style: AppStyles.customTextStyle(
                                                context,
                                                Constant.BLACK_PRIMARY,
                                                FontWeight.w400,
                                                Constant.CONTAINER_SIZE_14,
                                              ),
                                              keyboardType:
                                                  TextInputType.visiblePassword,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10,
                                                        horizontal: 10),
                                                hintText:
                                                    "Enter Vehicle number",
                                                hintStyle:
                                                    AppStyles.customTextStyle(
                                                  context,
                                                  const Color(0xFFC6C6C6),
                                                  Constant.FONT_WEIGHT_400,
                                                  Constant.CONTAINER_SIZE_14,
                                                ),
                                                filled: true,
                                                fillColor:
                                                    Constant.WHITE_SECONDARY,
                                                // Default Border
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF666666),
                                                    width:
                                                        0.3, // Reduce border width here
                                                  ),
                                                ),

                                                // Focused Border (When clicked)
                                                focusedBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Color(
                                                        0xFF007A4D), // Green Border when focused
                                                    width: 1.5,
                                                  ),
                                                ),

                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Color(0xFF666666),
                                                    width: 0.2, // Reduced width
                                                  ),
                                                ),

                                                // Error Border
                                                errorBorder: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Colors
                                                        .red, // Error color
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        if (!isEdit)
                          Container(
                            decoration:
                                AppStyles.listCardContainerDecoration(context),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0, vertical: 8),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Photo ",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w600,
                                            Constant.CONTAINER_SIZE_20),
                                      )),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Row(children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: Constant.CONTAINER_SIZE_200,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 18.0, horizontal: 5),
                                          child: DottedBorder(
                                            borderType: BorderType.RRect,
                                            radius: Radius.circular(
                                                Constant.CONTAINER_SIZE_20),
                                            dashPattern: [
                                              Constant.CONTAINER_SIZE_10,
                                              Constant.CONTAINER_SIZE_10
                                            ],
                                            strokeCap: StrokeCap.round,
                                            color: Constant.BLACK_PRIMARY,
                                            child: Container(
                                              height:
                                                  Constant.CONTAINER_SIZE_330,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Constant
                                                            .CONTAINER_SIZE_12),
                                              ),
                                              child: selectedDriverImage != null
                                                  ? ClipRRect(
                                                      borderRadius: BorderRadius
                                                          .circular(Constant
                                                              .CONTAINER_SIZE_20),
                                                      child: Stack(
                                                        children: [
                                                          Image.file(
                                                            selectedDriverImage!,
                                                            fit: BoxFit.cover,
                                                            width:
                                                                double.infinity,
                                                          ),
                                                          Positioned(
                                                            top: 5,
                                                            right: 5,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  selectedDriverImage =
                                                                      null;
                                                                });

                                                                Utils.printLog(
                                                                    "Bottom sheet closed");
                                                              },
                                                              child: Container(
                                                                decoration:
                                                                    const BoxDecoration(
                                                                  color: Colors
                                                                      .white,
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: Colors
                                                                          .black26,
                                                                      blurRadius:
                                                                          5,
                                                                    ),
                                                                  ],
                                                                ),
                                                                child:
                                                                    const Icon(
                                                                  Icons.close,
                                                                  size: 24,
                                                                  color: Colors
                                                                      .black,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8.0,
                                                          ),
                                                          child: Text(
                                                            "Capture Driver",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_500,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      8.0,
                                                                  vertical: 5),
                                                          child: Text(
                                                            "Photo",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_500,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 8.0,
                                                                  left: 8,
                                                                  right: 8),
                                                          child: SizedBox(
                                                            width: Constant
                                                                .CONTAINER_SIZE_230,
                                                            child:
                                                                OutlinedButton(
                                                              onPressed: () {
                                                                pickImageForVehicle(
                                                                  "Driver",
                                                                );
                                                              },
                                                              style:
                                                                  OutlinedButton
                                                                      .styleFrom(
                                                                side: const BorderSide(
                                                                    color: Constant
                                                                        .GREEN_PRIMARY),
                                                                shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            Constant.CONTAINER_SIZE_12)),
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  SvgPicture.asset(
                                                                      ImageAndSvgUtils
                                                                          .CAMERA_SVG),
                                                                  SizedBox(
                                                                    width: Constant
                                                                        .SIZE_05,
                                                                  ),
                                                                  Text(
                                                                    "Capture",
                                                                    style: AppStyles.customTextStyle(
                                                                        context,
                                                                        Constant
                                                                            .GREEN_PRIMARY,
                                                                        Constant
                                                                            .FONT_WEIGHT_500,
                                                                        Constant
                                                                            .CONTAINER_SIZE_14),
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
                                    ),
                                    Expanded(
                                      child: SizedBox(
                                        height: Constant.CONTAINER_SIZE_200,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 18.0, horizontal: 5),
                                          child: DottedBorder(
                                            borderType: BorderType.RRect,
                                            radius: Radius.circular(
                                                Constant.CONTAINER_SIZE_20),
                                            dashPattern: [
                                              Constant.CONTAINER_SIZE_10,
                                              Constant.CONTAINER_SIZE_10
                                            ],
                                            strokeCap: StrokeCap.round,
                                            color: Constant.BLACK_PRIMARY,
                                            child: Container(
                                              height:
                                                  Constant.CONTAINER_SIZE_330,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        Constant
                                                            .CONTAINER_SIZE_12),
                                              ),
                                              child: selectedReceptImage != null
                                                  ? ClipRRect(
                                                      borderRadius: BorderRadius
                                                          .circular(Constant
                                                              .CONTAINER_SIZE_20),
                                                      child: Stack(
                                                        children: [
                                                          Image.file(
                                                            selectedReceptImage!,
                                                            fit: BoxFit.cover,
                                                            width:
                                                                double.infinity,
                                                          ),
                                                          Positioned(
                                                            top: 5,
                                                            right: 5,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  selectedReceptImage =
                                                                      null;
                                                                });

                                                                Utils.printLog(
                                                                    "Bottom sheet closed");
                                                              },
                                                              child: Container(
                                                                decoration:
                                                                    const BoxDecoration(
                                                                  color: Colors
                                                                      .white,
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: Colors
                                                                          .black26,
                                                                      blurRadius:
                                                                          5,
                                                                    ),
                                                                  ],
                                                                ),
                                                                child:
                                                                    const Icon(
                                                                  Icons.close,
                                                                  size: 24,
                                                                  color: Colors
                                                                      .black,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8.0,
                                                          ),
                                                          child: Text(
                                                            "Capture Receipt",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_500,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      8.0,
                                                                  vertical: 5),
                                                          child: Text(
                                                            "Photo",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_500,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 8.0,
                                                                  left: 8,
                                                                  right: 8),
                                                          child: SizedBox(
                                                            width: Constant
                                                                .CONTAINER_SIZE_230,
                                                            child:
                                                                OutlinedButton(
                                                              onPressed: () {
                                                                pickImageForVehicle(
                                                                  "Receipt",
                                                                );
                                                              },
                                                              style:
                                                                  OutlinedButton
                                                                      .styleFrom(
                                                                side: BorderSide(
                                                                    color: Constant
                                                                        .GREEN_PRIMARY),
                                                                shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            Constant.CONTAINER_SIZE_12)),
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  SvgPicture.asset(
                                                                      ImageAndSvgUtils
                                                                          .CAMERA_SVG),
                                                                  SizedBox(
                                                                    width: Constant
                                                                        .SIZE_05,
                                                                  ),
                                                                  Text(
                                                                    "Capture",
                                                                    style: AppStyles.customTextStyle(
                                                                        context,
                                                                        Constant
                                                                            .GREEN_PRIMARY,
                                                                        Constant
                                                                            .FONT_WEIGHT_500,
                                                                        Constant
                                                                            .CONTAINER_SIZE_14),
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
                                    ),
                                  ]),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(
                          height: Constant.CONTAINER_SIZE_10,
                        ),
                        ListView.builder(
                          key: Key(selectedVehicle.toString()),
                          itemCount: data.first.productDetails!.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final lubticantData =
                                data.first.productDetails![index];

                            givenLitersControllers.putIfAbsent(
                                lubticantData.creditId.toString(),
                                () => TextEditingController());

                            requestedLitersControllers.putIfAbsent(
                                lubticantData.creditId.toString(),
                                () => TextEditingController(
                                    text: lubticantData.requestedQuantity
                                            .toString() ??
                                        ""));
                            approvedLitersControllers.putIfAbsent(
                                lubticantData.creditId.toString(),
                                () => TextEditingController(
                                    text: lubticantData.approvedQuantity
                                            .toString() ??
                                        ""));
                            return Container(
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              child: Theme(
                                data: Theme.of(context)
                                    .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  key: Key(lubticantData.productName!),
                                  initiallyExpanded: selectedVehicle ==
                                      lubticantData.productName,
                                  onExpansionChanged: (isExpanded) {
                                    setState(() {
                                      selectedVehicle = isExpanded
                                          ? lubticantData.productName
                                          : null;
                                    });
                                  },
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lubticantData.productCategory ?? "",
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_18),
                                      ),
                                      Text(
                                        lubticantData.productName ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          FontWeight.w500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
                                      ),
                                      Text(
                                        lubticantData.productType ?? "",
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          FontWeight.w400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    children: [
                                                      Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                            "Requested Quantity*",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_400,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                          )),
                                                      SizedBox(
                                                        height:
                                                            Constant.SIZE_05,
                                                      ),
                                                      TextField(
                                                        // readOnly: true,
                                                        readOnly: !isEdit
                                                            ? true
                                                            : false,
                                                        controller:
                                                            requestedLitersControllers[
                                                                lubticantData
                                                                    .creditId
                                                                    .toString()],
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .digitsOnly,
                                                          FilteringTextInputFormatter
                                                              .deny(StringsUtil
                                                                  .EMOJI_DENY_REGEX)
                                                        ],
                                                        style: AppStyles
                                                            .customTextStyle(
                                                          context,
                                                          Constant
                                                              .BLACK_PRIMARY,
                                                          FontWeight.w400,
                                                          Constant
                                                              .CONTAINER_SIZE_14,
                                                        ),

                                                        keyboardType:
                                                            TextInputType
                                                                .visiblePassword,
                                                        decoration:
                                                            InputDecoration(
                                                          contentPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 10,
                                                                  horizontal:
                                                                      10),
                                                          hintText:
                                                              "Enter Requested Quantity",
                                                          hintStyle: AppStyles
                                                              .customTextStyle(
                                                            context,
                                                            const Color(
                                                                0xFFC6C6C6),
                                                            Constant
                                                                .FONT_WEIGHT_400,
                                                            Constant
                                                                .CONTAINER_SIZE_14,
                                                          ),
                                                          filled: true,
                                                          fillColor: Constant
                                                              .WHITE_SECONDARY,
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width: 0.3,
                                                            ),
                                                          ),

                                                          // Focused Border (When clicked)
                                                          focusedBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF007A4D),
                                                              width: 1.5,
                                                            ),
                                                          ),

                                                          enabledBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width: 0.2,
                                                            ),
                                                          ),

                                                          // Error Border
                                                          errorBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Colors.red,
                                                              width: 1.5,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: Constant
                                                      .CONTAINER_SIZE_10,
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    children: [
                                                      Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                            "Approved Quantity",
                                                            style: AppStyles.customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                Constant
                                                                    .FONT_WEIGHT_400,
                                                                Constant
                                                                    .CONTAINER_SIZE_14),
                                                          )),
                                                      SizedBox(
                                                        height:
                                                            Constant.SIZE_05,
                                                      ),
                                                      TextField(
                                                        readOnly: true,
                                                        controller:
                                                            approvedLitersControllers[
                                                                lubticantData
                                                                    .creditId
                                                                    .toString()],
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .deny(StringsUtil
                                                                  .EMOJI_DENY_REGEX)
                                                        ],
                                                        style: AppStyles
                                                            .customTextStyle(
                                                          context,
                                                          Constant
                                                              .BLACK_PRIMARY,
                                                          FontWeight.w400,
                                                          Constant
                                                              .CONTAINER_SIZE_14,
                                                        ),
                                                        keyboardType:
                                                            TextInputType
                                                                .visiblePassword,
                                                        decoration:
                                                            InputDecoration(
                                                          contentPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 10,
                                                                  horizontal:
                                                                      10),

                                                          hintStyle: AppStyles
                                                              .customTextStyle(
                                                            context,
                                                            const Color(
                                                                0xFFC6C6C6),
                                                            Constant
                                                                .FONT_WEIGHT_400,
                                                            Constant
                                                                .CONTAINER_SIZE_14,
                                                          ),
                                                          filled: true,
                                                          fillColor: Constant
                                                              .WHITE_SECONDARY,
                                                          // Default Border
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width:
                                                                  0.3, // Reduce border width here
                                                            ),
                                                          ),

                                                          // Focused Border (When clicked)
                                                          focusedBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width: 0.2,
                                                            ),
                                                          ),

                                                          enabledBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width: 0.2,
                                                            ),
                                                          ),

                                                          // Error Border
                                                          errorBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Colors
                                                                  .red, // Error color
                                                              width: 1.5,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (!isEdit)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      children: [
                                                        Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                            "Given Quantity",
                                                            style: AppStyles
                                                                .customTextStyle(
                                                              context,
                                                              Constant
                                                                  .BLACK_PRIMARY,
                                                              Constant
                                                                  .FONT_WEIGHT_400,
                                                              Constant
                                                                  .CONTAINER_SIZE_14,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            height: Constant
                                                                .SIZE_05),
                                                        ValueListenableBuilder<
                                                            TextEditingValue>(
                                                          valueListenable:
                                                              givenLitersControllers[
                                                                  lubticantData
                                                                      .creditId
                                                                      .toString()]!,
                                                          builder: (context,
                                                              value, child) {
                                                            double
                                                                givenQuantity =
                                                                double.tryParse(
                                                                        value
                                                                            .text) ??
                                                                    0.0;
                                                            double
                                                                approvedQuantity =
                                                                double.tryParse(
                                                                        approvedLitersControllers[lubticantData.creditId.toString()]?.text ??
                                                                            "0.0") ??
                                                                    0.0;

                                                            String? errorText;
                                                            if (givenQuantity >
                                                                approvedQuantity) {
                                                              errorText = "";
                                                              givenLitersControllers[
                                                                      lubticantData
                                                                          .creditId
                                                                          .toString()]!
                                                                  .clear();
                                                            }

                                                            return TextField(
                                                              controller: givenLitersControllers[
                                                                  lubticantData
                                                                      .creditId
                                                                      .toString()],
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .deny(StringsUtil
                                                                        .EMOJI_DENY_REGEX)
                                                              ],
                                                              style: AppStyles
                                                                  .customTextStyle(
                                                                context,
                                                                Constant
                                                                    .BLACK_PRIMARY,
                                                                FontWeight.w400,
                                                                Constant
                                                                    .CONTAINER_SIZE_14,
                                                              ),

                                                              keyboardType:
                                                                  TextInputType
                                                                      .number, // Restrict to numbers
                                                              decoration:
                                                                  InputDecoration(
                                                                contentPadding:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                        vertical:
                                                                            10,
                                                                        horizontal:
                                                                            10),
                                                                hintText:
                                                                    "Enter Given Quantity",
                                                                hintStyle: AppStyles
                                                                    .customTextStyle(
                                                                  context,
                                                                  const Color(
                                                                      0xFFC6C6C6),
                                                                  Constant
                                                                      .FONT_WEIGHT_400,
                                                                  Constant
                                                                      .CONTAINER_SIZE_14,
                                                                ),
                                                                filled: true,
                                                                fillColor: Constant
                                                                    .WHITE_SECONDARY,
                                                                border:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  borderSide:
                                                                      const BorderSide(
                                                                    color: Color(
                                                                        0xFF666666),
                                                                    width: 0.3,
                                                                  ),
                                                                ),
                                                                focusedBorder:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  borderSide:
                                                                      const BorderSide(
                                                                    color: Color(
                                                                        0xFF007A4D),
                                                                    width: 1.5,
                                                                  ),
                                                                ),
                                                                enabledBorder:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  borderSide:
                                                                      const BorderSide(
                                                                    color: Color(
                                                                        0xFF666666),
                                                                    width: 0.2,
                                                                  ),
                                                                ),
                                                                errorBorder:
                                                                    OutlineInputBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  borderSide:
                                                                      const BorderSide(
                                                                    color: Colors
                                                                        .red,
                                                                    width: 1.5,
                                                                  ),
                                                                ),
                                                                errorText:
                                                                    errorText,
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: Constant
                                                        .CONTAINER_SIZE_10,
                                                  ),
                                                  Expanded(child: Container())
                                                ],
                                              ),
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
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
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
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                  keyboardType: TextInputType.visiblePassword,
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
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
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF666666),
                                        width: 0.3,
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
                                        width: 0.2,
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
                              ),
                              SizedBox(
                                height: Constant.CONTAINER_SIZE_10,
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
                loading: () => Center(
                  child: ColorLoader3(),
                ),
                error: (err, stack) => Center(
                  child: Text("$err"),
                ),
              ),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SizedBox(
                    child: Center(
                      child: ColorLoader3(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: isEdit
              ? ElevatedButton(
                  onPressed: () => _onSubmit(context, ref, fuelCreditDetails),
                  style: _buttonStyle(),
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
                      style: _buttonStyle(),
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
      List<ViewNonFuelCreditPendingApprovalModel> models) {
    Map<int, double> vehicleAmountMap = {};

    for (var model in models) {
      for (var vehicle in model.productDetails ?? []) {
        int id = vehicle.productId ?? 0;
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

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color(0xff06883E),
      foregroundColor: Constant.WHITE_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
      ),
    );
  }

  void _onSubmit(
      BuildContext context,
      WidgetRef ref,
      AsyncValue<List<ViewNonFuelCreditPendingApprovalModel>>
          fuelCreditDetails) {
    fuelCreditDetails.when(
      data: (data) async {
        if (data == null || data.first.productDetails == null) return;

        bool hasValidationError = false;
        List<Map<String, dynamic>> requestData = [];

        for (var request in data.first.productDetails!) {
          var creditId = request.creditId.toString();

          String givenLitresText =
              givenLitersControllers[creditId]?.text.trim() ?? "";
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
          if (!isEdit && (givenLitres == null || givenLitres <= 0)) {
            hasValidationError = true;
            Utils.showToasts(
                "Given quantity cannot be empty ",
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            break;
          }

          if (isEdit && (requestedLitres == null || requestedLitres <= 0)) {
            hasValidationError = true;
            Utils.showToasts(
                "Requested quantity cannot be empty",
                // ignore: use_build_context_synchronously
                context,
                ToastGravity.CENTER);
            break;
          }

          if (!isEdit &&
              (selectedDriverImage == null || selectedReceptImage == null)) {
            hasValidationError = true;
            Utils.showToasts("Please select both driver and receipt images",
                context, ToastGravity.CENTER);
            break;
          }

          if (isEdit) {
            requestData.add({
              "creditId": request.creditId,
              "productId": request.productId,
              "requestedQuantity": requestedLitres,
            });
          } else {
            requestData.add({
              "creditId": request.creditId,
              "productId": request.productId,
              if (isEdit) "requestedQuantity": requestedLitres,
              "givenQuantity": givenLitres,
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
          title: "Confirm Submission?",
          message:
              "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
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

    final emptyFile = File("");

    Map<String, dynamic> params = {};
    if (isEdit) {
      params = {
        'jsonData': requestData,
        'jsonKeyName': 'creditData',
        'customerId': widget.customerId,
        'url': NetworkUrl.creditCompleteUrl,
      };
    } else {
      params = {
        'jsonData': requestData,
        'jsonKeyName': 'creditData',
        'customerId': widget.customerId,
        'selectedDriverImage': selectedDriverImage ?? emptyFile,
        'selectedReceptImage': selectedReceptImage ?? emptyFile,
        'url': NetworkUrl.creditCompleteUrl,
      };
    }

    Utils.printLog("Json Params: $params");

    final responseData =
        await ref.read(updatePendingCreditProvider(params).future);

    if (responseData != null) {
      String? message = responseData.message?.isNotEmpty == true
          ? responseData.message
          : responseData.error ?? "Unknown error";

      Utils.printLog("Final Message: $message");

      if (message!.isNotEmpty && mounted) {
        setState(() {
          _isLoading = false;
        });
        ref.invalidate(getApproved_request_list_Provider);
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
