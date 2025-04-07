import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/add_fuelSale_data.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/sales_details_screen.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class NonFuelSaleList extends ConsumerStatefulWidget {
  const NonFuelSaleList({super.key});

  NonFuelSaleListState createState() => NonFuelSaleListState();
}

class NonFuelSaleListState extends ConsumerState<NonFuelSaleList> {
  String selectedMonth = "All";

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  final Map<String, List<Map<String, String>>> nonFuelSalesData = {
    "October": [
      {"date": "10/10/2024", "details": "Sale details for 10th October"},
      {"date": "09/10/2024", "details": "Sale details for 9th October"},
    ],
    "September": [
      {"date": "25/09/2024", "details": "Sale details for 25th September"},
      {"date": "20/09/2024", "details": "Sale details for 20th September"},
    ],
    "August": [
      {"date": "15/08/2024", "details": "Sale details for 15th August"},
    ]
  };

  @override
  Widget build(BuildContext context) {
    // Filter sales data based on selected month
    Map<String, List<Map<String, String>>> filteredData = {};
    if (selectedMonth == "All") {
      filteredData = nonFuelSalesData;
    } else {
      if (nonFuelSalesData.containsKey(selectedMonth)) {
        filteredData[selectedMonth] = nonFuelSalesData[selectedMonth]!;
      }
    }

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Non-fuel Sale",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: Constant.CONTAINER_SIZE_50,
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: months.length + 1,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        bool isAllSelected =
                            index == 0 && selectedMonth == "All";
                        bool isSelected =
                            index > 0 && selectedMonth == months[index - 1];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMonth =
                                  index == 0 ? "All" : months[index - 1];
                            });
                          },
                          child: Container(
                            height: Constant.CONTAINER_SIZE_40,
                            margin: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: isAllSelected || isSelected
                                      ? Colors.green
                                      : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                index == 0 ? "All" : months[index - 1],
                                style: AppStyles.customTextStyle(
                                  context,
                                  (isAllSelected || isSelected)
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_13,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: (filteredData.isEmpty)
                  ? const Center(
                      child: Text("No Data Found"),
                    )
                  : ListView.builder(
                      itemCount: filteredData.keys.length,
                      padding: EdgeInsets.only(
                          top: Constant.SIZE_08, left: 5, right: 5),
                      itemBuilder: (context, monthIndex) {
                        String month = filteredData.keys.elementAt(monthIndex);
                        List<Map<String, String>> salesList =
                            filteredData[month]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              decoration:
                                  AppStyles.listCardHeaderContainerDecoration(
                                      context),
                              margin: EdgeInsets.symmetric(
                                  vertical: Constant.SIZE_05, horizontal: 8),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: Constant.CONTAINER_SIZE_10,
                                    horizontal: Constant.CONTAINER_SIZE_20),
                                child: Text(
                                  "$month",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_600,
                                    Constant.CONTAINER_SIZE_18,
                                  ),
                                ),
                              ),
                            ),

                            // ✅ **Sales List**
                            ...salesList.map((sale) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 4.0,
                                    horizontal: Constant.SIZE_08),
                                child: GestureDetector(
                                  onTap: () {
                                    NavUtil.navigateToPushScreen(
                                        context, SalesDetailsScreen());
                                  },
                                  child: Container(
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    // color: Constant.WHITE_PRIMARY,
                                    child: ListTile(
                                      title: Text(
                                        sale['date']!,
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_16,
                                        ),
                                      ),
                                      trailing: SvgPicture.asset(
                                          ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
        ),
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {
          NavUtil.navigateToPushScreen(
              context, NonFuelSaleScreen(isEdit: false));
        },
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
    );
  }
}
