import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_list.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class ApprovedRequestDetails extends ConsumerStatefulWidget {
  final String name;
  final String role;
  final String date;
  final String category;

  const ApprovedRequestDetails({
    required this.name,
    required this.role,
    required this.date,
    required this.category,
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
  List<Map<String, dynamic>> lubricantData = [
    {
      "category": "Lubricant",
      "brand": "Motul",
      "product": "7100 4T Synthetic Oil",
      "driverFullName": "",
      "vehicleNumber": "",
    },
    {
      "category": "Lubricant",
      "brand": "Castrol",
      "product": "Magnetic 5W-30 Oil Full Synthetic",
      "driverFullName": "",
      "vehicleNumber": "",
    },
  ];

  @override
  void initState() {
    super.initState();
    Utils.printLog(
        "${widget.name} ${widget.role} ${widget.date} ${widget.category}");
  }

  String? selectedVehicle; // Track expanded vehicle using its unique number

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: CustomAppBar(
        title: StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
       leading: IconButton(
          onPressed: () {
           Utils.showCustomDialogueBox(context: context, title: "Unsaved Changes Detected", message: "You have unsaved data on this page. If you go back, all changes will be lost. Do you want to continue?", onConfirm: (){
            NavUtil.onBackPressed(context);
           });
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      body: Container(
        width: double.infinity,
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.CONTAINER_SIZE_24),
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
                  )),
              Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.role,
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
                  child: Container(
                    child: Column(
                      children: [
                        Card(
                          color: Constant.WHITE_PRIMARY,
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.0),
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
                                padding: const EdgeInsets.all(8.0),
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
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 10),
                                              hintText: "Enter Driver Name",
                                              hintStyle: AppStyles.placeholder(
                                                  context),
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
                                      width: Constant.CONTAINER_SIZE_10,
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          children: [
                                            Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  "Vehicle Number",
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
                                              controller: _vehiclenum,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.deny(
                                                    StringsUtil.EMOJI_DENY_REGEX)
                                              ],
                                              keyboardType:
                                                  TextInputType.visiblePassword,
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10,
                                                        horizontal: 10),
                                                hintText: "Enter Vehicle number",
                                                hintStyle: AppStyles.placeholder(
                                                    context),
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
                                                focusedBorder: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  borderSide: const BorderSide(
                                                    color: Color(
                                                        0xFF007A4D), // Green Border when focused
                                                    width: 1.5,
                                                  ),
                                                ),
                                        
                                                enabledBorder: OutlineInputBorder(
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
                                                    color:
                                                        Colors.red, // Error color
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
                        Card(
                          color: Constant.WHITE_PRIMARY,
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.0 ,vertical: 8),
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
                                padding:  EdgeInsets.all(8.0),
                                child: Row(children: [
                                  Expanded(
                                    child: SizedBox(
                                     height: Constant.CONTAINER_SIZE_200,
                                      child: Padding(
                                         padding: const EdgeInsets.symmetric( vertical:  18.0 ,horizontal: 5),
                                        child: DottedBorder(
                                          borderType: BorderType.RRect,
                                          radius: Radius.circular(
                                              Constant.CONTAINER_SIZE_20),
                                          dashPattern: [
                                            Constant.SIZE_08,
                                            Constant.CONTAINER_SIZE_12
                                          ],
                                          strokeCap: StrokeCap.round,
                                          color: Constant.BLACK_PRIMARY,
                                          child: Container(
                                            height: Constant.CONTAINER_SIZE_330,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(
                                                  Constant.CONTAINER_SIZE_12),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0 , ) ,
                                                  child: Text(
                                                    "Capture Driver Photo",
                                                    style:
                                                        AppStyles.customTextStyle(
                                                            context,
                                                            Constant.BLACK_PRIMARY,
                                                            Constant
                                                                .FONT_WEIGHT_500,
                                                            Constant
                                                                .CONTAINER_SIZE_14),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0 , vertical: 5) ,
                                                  child: Text(
                                                    "Photo",
                                                    style:
                                                        AppStyles.customTextStyle(
                                                            context,
                                                            Constant.BLACK_PRIMARY,
                                                            Constant
                                                                .FONT_WEIGHT_500,
                                                            Constant
                                                                .CONTAINER_SIZE_14),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                // SizedBox(
                                                //     height: Constant
                                                //         .SIZE_08),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only( top:  8.0 ,left: 8,right: 8),
                                                  child: SizedBox(
                                                    width: Constant
                                                        .CONTAINER_SIZE_230,
                                                    child: OutlinedButton(
                                                      onPressed: () {},
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        side: BorderSide(
                                                            color: Constant
                                                                .GREEN_PRIMARY),
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius
                                                                .circular(Constant
                                                                    .CONTAINER_SIZE_12)),
                                                      ),
                                                      child:
                                                           Row(
                                                             children: [
                                                              SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                                                              SizedBox(width: Constant.SIZE_05,),
                                                               Text("Capture" ,style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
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
                                        padding: const EdgeInsets.symmetric( vertical:  18.0 ,horizontal: 5),
                                        child: DottedBorder(
                                          borderType: BorderType.RRect,
                                          radius: Radius.circular(
                                              Constant.CONTAINER_SIZE_20),
                                          dashPattern: [
                                            Constant.CONTAINER_SIZE_10,
                                            Constant.CONTAINER_SIZE_15
                                          ],
                                          strokeCap: StrokeCap.round,
                                          color: Constant.BLACK_PRIMARY,
                                          child: Container(
                                            height: Constant.CONTAINER_SIZE_330,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(
                                                  Constant.CONTAINER_SIZE_12),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0 ,) ,
                                                  child: Text(
                                                    "Capture Receipt",
                                                    style:
                                                        AppStyles.customTextStyle(
                                                            context,
                                                            Constant.BLACK_PRIMARY,
                                                            Constant
                                                                .FONT_WEIGHT_500,
                                                            Constant
                                                                .CONTAINER_SIZE_14),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8.0 , vertical: 5) ,
                                                  child: Text(
                                                    "Photo",
                                                    style:
                                                        AppStyles.customTextStyle(
                                                            context,
                                                            Constant.BLACK_PRIMARY,
                                                            Constant
                                                                .FONT_WEIGHT_500,
                                                            Constant
                                                                .CONTAINER_SIZE_14),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                                // SizedBox(
                                                //     height: Constant
                                                //         .CONTAINER_SIZE_16),
                                                Padding(
                                           
                                                            padding:
                                                      const EdgeInsets.only( top:  8.0 ,left: 8,right: 8),
                                                  child: SizedBox(
                                                    width: Constant
                                                        .CONTAINER_SIZE_230,
                                                    child: OutlinedButton(
                                                      onPressed: () {},
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        side: BorderSide(
                                                            color: Constant
                                                                .GREEN_PRIMARY),
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius
                                                                .circular(Constant
                                                                    .CONTAINER_SIZE_12)),
                                                      ),
                                                      child:
                                                           Row(
                                                             children: [
                                                                    SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                                                              SizedBox(width: Constant.SIZE_05,),
                                                               Text("Capture",style:AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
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
                          itemCount: lubricantData.length,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final data = lubricantData[index];

                            return Card(
                              color: Constant.WHITE_PRIMARY,
                              child: Theme(
                                  data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  key: Key(data['brand']),
                                  initiallyExpanded:
                                      selectedVehicle == data['brand'],
                                  onExpansionChanged: (isExpanded) {
                                    setState(() {
                                      selectedVehicle =
                                          isExpanded ? data['brand'] : null;
                                    });
                                  },
                                  title: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data["category"],
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_18),
                                      ),
                                      Text(
                                        data["brand"],
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          FontWeight.w500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
                                      ),
                                      Text(
                                        data["product"],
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
                                                        height: Constant.SIZE_05,
                                                      ),
                                                      TextField(
                                                        controller:
                                                            Requested_Quantity,
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .deny(StringsUtil
                                                                  .EMOJI_DENY_REGEX)
                                                        ],
                                                        keyboardType:
                                                            TextInputType
                                                                .visiblePassword,
                                                        decoration:
                                                            InputDecoration(
                                                          contentPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 10,
                                                                  horizontal: 10),
                                                          hintText:
                                                              "Enter Requested Quantity",
                                                          hintStyle: AppStyles
                                                              .placeholder(
                                                                  context),
                                                          filled: true,
                                                          fillColor: Constant
                                                              .WHITE_SECONDARY,
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                  width:
                                                      Constant.CONTAINER_SIZE_10,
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
                                                        height: Constant.SIZE_05,
                                                      ),
                                                      TextField(
                                                        controller:
                                                            Approved_Quantity,
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .deny(StringsUtil
                                                                  .EMOJI_DENY_REGEX)
                                                        ],
                                                        keyboardType:
                                                            TextInputType
                                                                .visiblePassword,
                                                        decoration:
                                                            InputDecoration(
                                                          contentPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 10,
                                                                  horizontal: 10),
                                                          hintText:
                                                              "Enter Approved Quantity*",
                                                          hintStyle: AppStyles
                                                              .placeholder(
                                                                  context),
                                                          filled: true,
                                                          fillColor: Constant
                                                              .WHITE_SECONDARY,
                                                          // Default Border
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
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
                                                                    .circular(10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF007A4D), // Green Border when focused
                                                              width: 1.5,
                                                            ),
                                                          ),
                                
                                                          enabledBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
                                                            borderSide:
                                                                const BorderSide(
                                                              color: Color(
                                                                  0xFF666666),
                                                              width:
                                                                  0.2, // Reduced width
                                                            ),
                                                          ),
                                
                                                          // Error Border
                                                          errorBorder:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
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
                                                            "Given Quantity",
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
                                                        height: Constant.SIZE_05,
                                                      ),
                                                      TextField(
                                                        controller:
                                                            Given_Quantity,
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .deny(StringsUtil
                                                                  .EMOJI_DENY_REGEX)
                                                        ],
                                                        keyboardType:
                                                            TextInputType
                                                                .visiblePassword,
                                                        decoration:
                                                            InputDecoration(
                                                          contentPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 10,
                                                                  horizontal: 10),
                                                          hintText:
                                                              "Enter Given Quantity",
                                                          hintStyle: AppStyles
                                                              .placeholder(
                                                                  context),
                                                          filled: true,
                                                          fillColor: Constant
                                                              .WHITE_SECONDARY,
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                                    .circular(10),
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
                                                  width:
                                                      Constant.CONTAINER_SIZE_10,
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
                        Card(
                          color: Constant.WHITE_PRIMARY,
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
                                  keyboardType: TextInputType.visiblePassword,
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 10),
                                    hintText: "Enter Text",
                                    hintStyle: AppStyles.placeholder(context),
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
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_80,
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.circular(Constant.SIZE_00),
        // ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    // final totalPrice = ref.watch(totalPriceProvider);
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
                onPressed: () {
                  Utils.showCustomDialogueBox(context: context, title: "Confirm Submission?", message: "Do you want to submit this data? Make sure all fields are filled accurately before proceeding", onConfirm: (){
                    Utils.printLog("Yes pressed");
                   Utils. showSuccessDialogueBox(context: context ,title: ImageAndSvgUtils.SUCESS ,message:"Non-fuel has been successfully delivered to the customer" );
                    //  NavUtil.navigateToWithReplacement(context, ApprovedRequestList());
                  });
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
        ),
      ),
    );
  }
}
