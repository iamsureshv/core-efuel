import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class CreditPendingApproval extends ConsumerStatefulWidget {

   final String name;
  final String date;
  
  final String company;

  const CreditPendingApproval({
    required this.name,
    
    required this.date,
    required this.company,
    super.key,
  });
  @override
  CreditPendingApprovalState createState() => CreditPendingApprovalState();
}

class CreditPendingApprovalState extends ConsumerState<CreditPendingApproval> {
  final Map<String, dynamic> creditData = {
    "name": "Kiran Kumar",
    "date": "10/10/2024",
    "totalAmount": "2000",
    "driver": {
      "fullName": "Lorem Ipsum",
      "vehicleNumber": "TN-24-BA1232"
    },
    "lubricants": [
      {
        "name": "Motul",
        "quantity": 2,
        "description": "7100 4T Synthetic Oil"
      },
      {
        "name": "Castrol",
        "quantity": 2,
        "description": "Magnetic 5W-30 Oil Full Synthetic"
      }
    ]
  };
  @override
  void initState() {
   
    super.initState();
    Utils.printLog("${widget.name}  ${widget.date}");
  }

 String _formatDate(String date) {
  try {
    final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date); 
    return DateFormat("dd-MM-yyyy").format(parsedDate); 
  } catch (e) {
    return date; 
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: CustomAppBar(
        title:"Credit Pending Approval",
        backgroundColor: Constant.WHITE_SECONDARY,
       leading: IconButton(
          onPressed: () {
              NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          
        ),
        actions: [IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
            onPressed: () {
              Utils.showCustomDialogueBox(context: context, title: "Confirm Deletion?", message: "Are you sure you want to delete this? This action cannot be undone.", onConfirm: (){
Utils.printLog("Delete button clicked");
              });
            },
          ),],
      ),
//       appBar: AppBar(
//         title: const Text("Credit Pending Approval"),
//         actions: [
//           IconButton(
//             icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
//             onPressed: () {
//               Utils.showCustomDialogueBox(context: context, title: "Confirm Deletion?", message: "Are you sure want to sent request to ${widget.company}?", onConfirm: (){
// Utils.printLog("Delete button clicked");
//               });
//             },
//           ),
//         ],
//       ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.name,
              style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24),
            ),
            Text(
                _formatDate(widget.date),
              style:AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_16),
            ),
            const SizedBox(height: 16),
            _buildTotalAmountCard(),
            const SizedBox(height: 16),
            _buildVehicleDetailsCard(),
            const SizedBox(height: 16),
            Expanded(child: _buildLubricantsList()),
            // _buildEditButton(),
          ],
        ),
      ),
    bottomNavigationBar: Padding(
  padding:  EdgeInsets.symmetric(horizontal: 16 ,vertical: Constant.CONTAINER_SIZE_10),
  child: Row(
    children: [
      Expanded( 
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.WHITE_PRIMARY,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(
        color: Constant.GREEN_PRIMARY, 
        width: 2.0,
      ),
    ),
          ),
          
          child:  Text("Edit", style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        ),
      ),
    ],
  ),
)


    );
  }

  Widget _buildTotalAmountCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.GREEN_SECONDARY,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
           Expanded(child: Text("Total Amount:", style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16))),
           Text(":", style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                "₹ ${creditData["totalAmount"] as String}",
                style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsCard() {
    final Map<String, dynamic> driver = creditData["driver"] as Map<String, dynamic>;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Vechicle Details" ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
          _buildDetailRow("Driver Full Name", driver["fullName"] as String),

          _buildDetailRow("Vehicle Number", driver["vehicleNumber"] as String),
        ],
      ),
    );
  }

  Widget _buildLubricantsList() {
    final List<dynamic> lubricants = creditData["lubricants"] as List<dynamic>;
    return Padding(
      padding:  EdgeInsets.symmetric(vertical:    8.0),
      child: ListView.builder(
        itemCount: lubricants.length,
        itemBuilder: (context, index) {
          final Map<String, dynamic> item = lubricants[index] as Map<String, dynamic>;
          return Padding(
            padding: const EdgeInsets.symmetric( vertical:  8.0),
            child: Card(
              color: Constant.WHITE_PRIMARY,
              child: ListTile(
                title: Column(
                  children: [
                    Align(  alignment: Alignment.centerLeft,  child: Text("Lubricant" ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),)),
                    Align(  alignment: Alignment.centerLeft,
                      child: Text(
                        item["name"] as String,
                        style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(item["description"] as String  , style:  AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
                trailing: Text(
                  (item["quantity"] as int).toString(),
                   style:  AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Center(
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.BLACK_SECONDARY,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          ),
          child:  Row(
            children: [
              Expanded(child: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG)),
              Expanded(child: Text("Edit", style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style:AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14))),
          Text(":",  style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
          Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(value,  style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)))),
        ],
      ),
    );
  }
}
