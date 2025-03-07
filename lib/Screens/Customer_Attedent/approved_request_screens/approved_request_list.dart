// import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_details_fuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_details_fuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/approved_request_screens/approved_request_details_nonfuel.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ApprovedRequestList extends ConsumerStatefulWidget {
  @override
  ApprovedRequestListState createState() => ApprovedRequestListState();
}

class ApprovedRequestListState extends ConsumerState<ApprovedRequestList> {
  final List<Map<String, dynamic>> monthWiseRequests = [
    {
      "month": "October-2024",
      "requests": [
        {
          "name": "Kiran Kumar",
          "role": "Manager Name",
          "date": "2024/10/10",
          "category": "Fuel"
        },
         {
          "name": "Kiran Kumar",
          "role": "Manager Name",
          "date": "2024/10/10",
          "category": "Non-fuel"
        },
        {
          "name": "Shreedhar",
          "role": "Admin Name",
          "date": "2024/10/15",
          "category": "Fuel"
        }
      ]
    },
    {
      "month": "November-2024",
      "requests": [
        {
          "name": "Arun Sharma",
          "role": "Manager Name",
          "date": "2024/11/05",
          "category": "Non-fuel"
        },
        {
          "name": "Pooja Patel",
          "role": "Manager Name",
          "date": "2024/11/12",
          "category": "Fuel"
        }
      ]
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: StringsUtil.APPROVED_REQUEST_TEXT,
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding:  EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: ListView.builder(
            itemCount: monthWiseRequests.length,
            itemBuilder: (context, monthIndex) {
              final monthData = monthWiseRequests[monthIndex];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Constant.GREEN_SECONDARY,
                    child: Text(
                      monthData["month"],
                      style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_18),
                    ),
                  ),
                  // Display Requests for the Month
                  ...monthData["requests"].map<Widget>((request) {
                    return RequestCard(
                      name: request["name"],
                      role: request["role"],
                      date: request["date"],
                      category: request["category"],
                    );
                  }).toList(),
                  SizedBox(height: Constant.SIZE_08,)
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// Widget for Each Request Card
class RequestCard extends StatelessWidget {
  final String name;
  final String role;
  final String date;
  final String category;

  const RequestCard({
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.symmetric(  vertical: Constant.CONTAINER_SIZE_10),
      child: Container(
        // margin: const EdgeInsets.symmetric( vertical: 10),
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            name,
            style:AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role ,  style:AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
              Text(date,style:AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
            ],
          ),
         trailing: SizedBox(
  width: 100.0,
  child: Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(
        category,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
      ),
      SizedBox(width: Constant.CONTAINER_SIZE_20,),
      SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
    ],
  ),
),

          onTap: () {
            if(category=="Non-fuel"){
                    NavUtil.navigateToPushScreen(context, ApprovedRequestDetails(name: name,role: role,date: date,category: category,));
            }else{
              NavUtil.navigateToPushScreen(context, ApprovedRequestFuelDetails(name: name,role: role,date: date,category: category,));
            }
       
          },
        ),
      ),
    );
  }
}
