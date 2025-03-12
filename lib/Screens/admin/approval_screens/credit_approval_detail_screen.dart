import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/provider/provider.dart';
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
import 'package:image_picker/image_picker.dart';

class CreditApprovalDetailScreen extends ConsumerStatefulWidget {
  final String name;
  final String role;
  final String date;
  final String category;

  const CreditApprovalDetailScreen({
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    super.key,
  });

  ApprovedRequestFuelDetailsState createState() => ApprovedRequestFuelDetailsState();
}

class ApprovedRequestFuelDetailsState extends ConsumerState<CreditApprovalDetailScreen> {
  Map<String, Map<String, dynamic>> vehicleData = {};
           bool formValid = false;
  // Text controllers for input fields
  TextEditingController _driverFullName = TextEditingController();
  TextEditingController _fuelType = TextEditingController();
  TextEditingController _fillType = TextEditingController();
  TextEditingController _requestedLitres = TextEditingController();
  TextEditingController _approvedLitres = TextEditingController();
  TextEditingController _givenLitres = TextEditingController();
    Map<String, List<String>> vehicleImages = {};



  Future<void> pickImageForVehicle(String vehicleNumber, int imageIndex) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // If vehicle doesn't exist, initialize its data
      if (!vehicleData.containsKey(vehicleNumber)) {
        vehicleData[vehicleNumber] = {
          'driverFullName': '',
          'fuelType': '',
          'fillType': '',
          'requestedLitres': '',
          'approvedLitres': '',
          'givenLitres': '',
          'driverImage': '',
          'receiptImage': '',
        };
      }

      // Store the image path in the corresponding index
      if (imageIndex == 0) {
        vehicleData[vehicleNumber]!['driverImage'] = pickedFile.path;
        Utils.showToast("${vehicleData[vehicleNumber]!['driverImage']}");
      } else {
        vehicleData[vehicleNumber]!['receiptImage'] = pickedFile.path;
      }

      // Trigger state update
      setState(() {});
    }
  }

  final List<Map<String, dynamic>> requests = [
    {
      "vehicleNumber": "TN-24-AH1222",
      "driver": "Suresh",
      "fuelType": "MS",
      "fillType": "Vehicle",
      "requestedLitres": 5,
      "approvedLitres": 5,
      "givenLitres": "",
    },
    {
      "vehicleNumber": "TN-24-AH1223",
      "driver": "Rajesh",
      "fuelType": "Diesel",
      "fillType": "Can",
      "requestedLitres": 10,
      "approvedLitres": 10,
      "givenLitres": "",
    }
  ];

 Widget _buildTextField(
  BuildContext context,
  TextEditingController controller,
  String label, {
  bool isInput = false,
  TextInputType keyboardType = TextInputType.text,
  String hintText = '',
  List<TextInputFormatter>? inputFormatters,
}) {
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
        SizedBox(height: 5), // Space between label and text field
        TextField(
          controller: controller,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          obscureText: isInput,  // To handle password type if needed
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: hintText.isEmpty ? 'Enter $label' : hintText,
            hintStyle: AppStyles.placeholder(context),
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


  Widget _buildCaptureBox(String title , String vehicleNumber , int index) {
    return Column(
      children: [
       SizedBox(
                                    height: Constant.CONTAINER_SIZE_200,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric( horizontal:   4.0 ,vertical: 10.0),
                                      child: DottedBorder(
                                        borderType: BorderType.RRect,
                                        radius: Radius.circular(
                                            Constant.CONTAINER_SIZE_10),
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
                                               padding: const EdgeInsets.symmetric(horizontal: 4.0 , vertical: 5) ,
                                                child: Text(
                                                  title,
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
                                                padding:
                                                  const EdgeInsets.only( top:  8.0 ,left: 8,right: 8),
                                                child: SizedBox(
                                                  // width: Constant
                                                  //     .CONTAINER_SIZE_230,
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
                                                          SizedBox(width: Constant.SIZE_06,),
                                                             GestureDetector(
                                                              onTap: () {
                                                                
                                                              },
                                                              child: GestureDetector(
                                                                onTap: () {
                                                                  if(index==0){
                                                                     pickImageForVehicle(vehicleNumber, 0); 
                                                                  }else{
                                                                    pickImageForVehicle(vehicleNumber, 1);   
                                                                  }
                                                                },
                                                                child: Text("Capture",style:AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),))),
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

  String? selectedVehicle; // Track expanded vehicle using its unique number

  @override
  Widget build(BuildContext context) {
    String params = jsonEncode({
  'startDate': '2025-03-01',
  'endDate': '2025-03-07',
  'creditId': '12345', 
  'creditType': 'Fuel'  
});

final creditDetailsAsync = ref.watch(getCreditDetailsProvider(params));
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    Utils.printLog(" params :: $params");
      // final getCreditDetails = ref.watch(getCreditDetailsProvider(params));
      // Utils.printLog("getCreditDetails ::$creditDetailsAsync");
      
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
             Row(
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,  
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
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.role,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18),
            ),
          ),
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
            ),
          ),
        ],
      ),
    ),
    
    TextButton(
      onPressed: () {},
      child: Text(StringsUtil.VIEW_DETAILS  ,style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
    ),
  ],
),

              SizedBox(
                height: Constant.CONTAINER_SIZE_10,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    child: Column(
                      children: [
                        Column(
                          children: [
                            ListView.builder(
                                key: Key(selectedVehicle.toString()),
                              itemCount: requests.length,
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                var request = requests[index];

                                return Card(
                                  color: Constant.WHITE_PRIMARY,
                                  child: Theme(
                                     data: Theme.of(context)
                                  .copyWith(dividerColor: Constant.transparent),
                                    child: Padding(
                                      padding:  EdgeInsets.all(Constant.SIZE_08),
                                      child: ExpansionTile(
                                              key: Key(request['vehicleNumber']),
                                              initiallyExpanded:
                                        selectedVehicle == request['vehicleNumber'],
                                                                        onExpansionChanged: (isExpanded) {
                                      setState(() {
                                        selectedVehicle =
                                            isExpanded ? request['vehicleNumber'] : null;
                                      });
                                                                        },
                                        title: Text("${index + 1}. ${request['vehicleNumber']}", style: TextStyle(fontWeight: FontWeight.bold)),
                                        children: [
                                          Align( alignment: Alignment.centerLeft,  child: Text("Fuel Type :")),
                                          SizedBox(height: Constant.SIZE_05,),
                                          Align(alignment: Alignment.centerLeft, child: Text("Fill Type :"  ,style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),  SizedBox(height: Constant.SIZE_05,),
                                          Align( alignment: Alignment.centerLeft, child: Text("Request Litres :",style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),  SizedBox(height: Constant.SIZE_05,),
                                          Align( alignment: Alignment.centerLeft,  child: Text("Amount :",style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),  SizedBox(height: Constant.SIZE_05,),
                                          TextField(
                                                          controller:
                                                              _driverFullName,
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
                                                                 EdgeInsets
                                                                    .symmetric(
                                                                    vertical: Constant.CONTAINER_SIZE_10,
                                                                    horizontal: Constant.CONTAINER_SIZE_10),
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
                                                                      .circular(Constant.CONTAINER_SIZE_10),
                                                              borderSide:
                                                                   BorderSide(
                                                                color:Constant.BLACK_SECONDARY ,
                                                                width: 0.3,
                                                              ),
                                                            ),
                                                                      
                                                            // Focused Border (When clicked)
                                                            focusedBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(Constant.CONTAINER_SIZE_10),
                                                              borderSide:
                                                                  const BorderSide(
                                                                color: Constant.GREEN_PRIMARY,
                                                                width: 1.5,
                                                              ),
                                                            ),
                                                                      
                                                            enabledBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(Constant.CONTAINER_SIZE_10),
                                                              borderSide:
                                                                   BorderSide(
                                                                color:Constant.BLACK_SECONDARY ,
                                                                width: 0.2,
                                                              ),
                                                            ),
                                                                      
                                                            // Error Border
                                                            errorBorder:
                                                                OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(Constant.CONTAINER_SIZE_10),
                                                              borderSide:
                                                                   BorderSide(
                                                                color: Constant.red,
                                                                width: 1.5,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: Constant.CONTAINER_SIZE_10,),
                             Card(
                          color: Constant.WHITE_PRIMARY,
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_12),
                                  child: Text(
                                   StringsUtil.REMARKS_TEXT,
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:  EdgeInsets.all(Constant.SIZE_08),
                                child: TextField(
                                  controller: _driverFullName,
                                  maxLines: Constant.MAX_LINE_3,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                        StringsUtil.EMOJI_DENY_REGEX)
                                  ],
                                  keyboardType: TextInputType.visiblePassword,
                                  maxLength:500,
                                  decoration: InputDecoration(
                                    contentPadding:  EdgeInsets.symmetric(
                                        vertical: Constant.CONTAINER_SIZE_10, horizontal: Constant.CONTAINER_SIZE_10),
                                    hintText: StringsUtil.ENTER_TEXT,
                                    hintStyle: AppStyles.placeholder(context),
                                    filled: true,
                                    fillColor: Constant.WHITE_PRIMARY,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                                      borderSide: const BorderSide(
                                        color: Constant.BLACK_SECONDARY,
                                        width: 0.3,
                                      ),
                                    ),

                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                                      borderSide:  BorderSide(
                                        color: Constant.GREEN_PRIMARY,
                                        width: 1.5,
                                      ),
                                    ),

                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                                      borderSide: const BorderSide(
                                        color: Constant.BLACK_SECONDARY,
                                        width: 0.2,
                                      ),
                                    ),

                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                                      borderSide: const BorderSide(
                                        color: Constant.red,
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    return Text('${StringsUtil.TOTAL_AMOUNT}:₹',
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
       

                vehicleData.forEach((vehicleNumber, data) {
                  if (data['driverFullName'].isEmpty ||
                      data['fuelType'].isEmpty ||
                      data['fillType'].isEmpty ||
                      data['requestedLitres'].isEmpty ||
                      data['approvedLitres'].isEmpty ||
                      data['givenLitres'].isEmpty ||
                      data['driverImage'].isEmpty ||
                      data['receiptImage'].isEmpty) {
                    formValid = false;
                  }
                });

                if (!formValid) {
               
                  Utils.showToast("Incomplete Form, Please fill in all fields and upload all images before submitting.");
                } else {
                
                      Utils.showToast("Confirm Submission, Do you want to submit this data?");
                }
                  // Utils.showCustomDialogueBox(context: context, title: "Confirm Submission", message: "Do you want to submit this data? Make sure all fields are filled accurately before proceeding", onConfirm: () {
                  //   Utils.printLog("Yes pressed");
                  //   Utils.showSuccessDialogueBox(context: context, title: ImageAndSvgUtils.SUCESS , message:"The fuel has been successfully dispensed on credit");
                  // });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  foregroundColor: Constant.WHITE_PRIMARY,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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
