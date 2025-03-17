import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class CreditPendingApprovedFuel extends ConsumerStatefulWidget {
  final String name;
  final String date;
  final String company;

  const CreditPendingApprovedFuel({
    required this.name,
    required this.date,
    required this.company,
    super.key,
  });

  CreditPendingApprovedFuelState createState() => CreditPendingApprovedFuelState();
}

class CreditPendingApprovedFuelState extends ConsumerState<CreditPendingApprovedFuel> {
  final List<Map<String, dynamic>> creditPendingList = [
    {
      "id": 1,
      "vehicleNumber": "TN-24-BA1232",
      "driverFullName": "Lorem Ipsum",
      "fuelType": "MS",
      "fillType": "Tank",
      "litres": 5,
      "date": "10/10/2024",
      "customerName": "Kiran Kumar"
    },
    {
      "id": 2,
      "vehicleNumber": "TN-24-BA4567",
      "driverFullName": "John Doe",
      "fuelType": "Diesel",
      "fillType": "Can",
      "litres": 10,
      "date": "11/10/2024",
      "customerName": "Rahul Sharma"
    }
  ];
 String? selectedVehicle;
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
        title: Text("Credit Pending Approval"),
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
            onPressed: () {
              Utils.showCustomDialogueBox(
                context: context,
                title: "Confirm Deletion?",
                message: "Are you sure you want to delete this? This action cannot be undone.",
                onConfirm: () {
                  Utils.printLog("Delete button clicked");
                },
              );
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.name,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_24,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Align(
                        alignment: Alignment.centerLeft,
                      child: Text(
                        _formatDate(widget.date),
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                   
                      SizedBox(height: 10),
                      ListView.builder(
                          key: Key(selectedVehicle.toString()),
                        itemCount: creditPendingList.length,
                        physics: NeverScrollableScrollPhysics(), // Disables inner scrolling
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          var item = creditPendingList[index];
                          return Card(
                            color: Constant.WHITE_PRIMARY,
                            child: Theme(
                                 data: Theme.of(context)
                                  .copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                         key: Key(creditPendingList[index].toString()),
                                            initiallyExpanded:
                                      selectedVehicle == creditPendingList[index].toString(),
                                  onExpansionChanged: (isExpanded) {
                                    setState(() {
                                      selectedVehicle =
                                          isExpanded ? creditPendingList[index].toString() : null;
                                    });
                                  },
                                title: Text("${index + 1}. ${item["vehicleNumber"]}" ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),),
                                children: [
                                  ListTile(
                                    title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child: Text("Driver Full Name"  ,style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
                                        Text(":"),
                                        Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(item["driverFullName"] ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),)))
                                      ],
                                    ),
                                    // trailing: Text(item["driverFullName"]),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric( horizontal:  8.0),
                                    child: Divider(),
                                  ),
                                  ListTile(
                                    // title: Text("Fuel Type"),
                                    // trailing: Text(item["fuelType"]),
                                    title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child:Text("Fuel Type" ,style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
                                        Text(":" ,style:  AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
                                        Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(item["fuelType"],style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),)))
                                      ],
                                    ),
                                  ),
                                      Padding(
                                     padding: const EdgeInsets.symmetric( horizontal:  8.0),
                                        child: Divider(),
                                      ),
                                  ListTile(
                                    // title: Text("Fill Type"),
                                    // trailing: Text(item["fillType"]),
                                     title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child:Text("Fill Type" ,style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
                                        Text(":" ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
                                        Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(item["fillType"],style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),)))
                                      ],
                                    ),
                                  ),
                                      Padding(
                                       padding: const EdgeInsets.symmetric( horizontal:  8.0),
                                        child: Divider(),
                                      ),
                                  ListTile(
                                    // title: Text("Litres"),
                                    // trailing: Text(item["litres"].toString()),
                                      title: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child:Text("Litres" ,style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
                                        Text(":",style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
                                        Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(item["litres"].toString() ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),))
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
  }
}
