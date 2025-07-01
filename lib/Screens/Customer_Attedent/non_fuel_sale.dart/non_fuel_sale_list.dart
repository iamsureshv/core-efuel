import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/add_fuelSale_data.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/sales_details_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class NonFuelSaleList extends ConsumerStatefulWidget {
  const NonFuelSaleList({super.key});

  NonFuelSaleListState createState() => NonFuelSaleListState();
}

class NonFuelSaleListState extends ConsumerState<NonFuelSaleList> {
  String selectedMonth = "All";

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'year': "2025",
      'id': loginUserId,
      'partUrl': "efuel/nonfuelsale/dates",
    });

    final nonFuelSaleDetails = ref.watch(getNonFuelSaleListProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(
                context, const CustomerAttendentDashboardScreen());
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
                      itemCount: ListUtil.monthList.length + 1,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        bool isAllSelected =
                            index == 0 && selectedMonth == "All";
                        bool isSelected = index > 0 &&
                            selectedMonth == ListUtil.monthList[index - 1];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMonth = index == 0
                                  ? "All"
                                  : ListUtil.monthList[index - 1];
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
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.transparent,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                index == 0
                                    ? "All"
                                    : ListUtil.monthList[index - 1],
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
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("fuelCreditDetails data: $data");

                  Map<String, List<Map<String, String>>> fullList = {};

                  if (data.dateList != null && data.month != null) {
                    fullList[data.month!] = data.dateList!.map((dateObj) {
                      return {"date": dateObj.date ?? ""};
                    }).toList();
                  }
                  // if (data.dateList != null) {
                  //   var monthItem = data.dateList!;
                  //   if (monthItem != null && monthItem != null) {
                  //     fullList[monthItem] =
                  //         monthItem!.map((dateObj) {
                  //       return {"date": dateObj.date ?? ""};
                  //     }).toList();
                  //   }
                  // }

                  Map<String, List<Map<String, String>>> filteredData = {};
                  if (selectedMonth == "All") {
                    filteredData = fullList;
                  } else {
                    String formattedMonth = "$selectedMonth-2025";
                    if (fullList.containsKey(formattedMonth)) {
                      filteredData[formattedMonth] = fullList[formattedMonth]!;
                    }
                  }

                  if (filteredData.isEmpty) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_18),
                      ),
                    );
                  }

                  return ListView.builder(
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
                            padding: const EdgeInsets.all(12),
                            margin: EdgeInsets.symmetric(
                                vertical: Constant.SIZE_05, horizontal: 8),
                            child: Text(
                              month,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_18,
                              ),
                            ),
                          ),
                          ...salesList.map((sale) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: Constant.SIZE_08),
                              child: GestureDetector(
                                onTap: () {
                                  ref.invalidate(getNonFuelSaleProvider);
                                  NavUtil.navigateToPushScreen(context,
                                      SalesDetailsScreen(date: sale['date']!));
                                },
                                child: Container(
                                  decoration:
                                      AppStyles.listCardContainerDecoration(
                                          context),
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
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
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
              context, const NonFuelSaleScreen(isEdit: false));
        },
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
    );
  }
}
