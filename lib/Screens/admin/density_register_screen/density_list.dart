// import 'dart:convert';
// import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/add_fuelSale_data.dart';
// import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/sales_details_screen.dart';
// import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register.dart';
// import 'package:efuelsoft/model/densityList_model.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/flutter_svg.dart';

// class RegisteredDensityList extends ConsumerStatefulWidget {
//   const RegisteredDensityList({super.key});

//   RegisteredDensityListState createState() => RegisteredDensityListState();
// }

// class RegisteredDensityListState extends ConsumerState<RegisteredDensityList> {
//   String selectedMonth = "All";
//   int? petrolpumpID;
//   DensityList? densityList;
//   final List<String> months = [
//     "January",
//     "February",
//     "March",
//     "April",
//     "May",
//     "June",
//     "July",
//     "August",
//     "September",
//     "October",
//     "November",
//     "December"
//   ];

//   @override
//   void initState() {
//     super.initState();
//     FetchpetrolPumpID();
//   }

//   FetchpetrolPumpID() async {
//     await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
//         .then((petrolpumpId) {
//       Utils.printLog("petrolpumpId   ::: $petrolpumpId");
//       setState(() {
//         petrolpumpID = petrolpumpId;
//         Utils.printLog("petrolpumpID   ::: $petrolpumpID");
//       });
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     var params = jsonEncode({
//       'partUrl':
//           "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
//     });

//     final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));

//     return Scaffold(
//       appBar: CustomAppBar(
//         leading: IconButton(
//           onPressed: () => NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         title: "Density Register",
//         backgroundColor: Constant.WHITE_SECONDARY,
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: Constant.CONTAINER_SIZE_50,
//                     child: ListView.builder(
//                       shrinkWrap: true,
//                       scrollDirection: Axis.horizontal,
//                       itemCount: months.length + 1,
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       itemBuilder: (context, index) {
//                         bool isAllSelected =
//                             index == 0 && selectedMonth == "All";
//                         bool isSelected =
//                             index > 0 && selectedMonth == months[index - 1];

//                         return GestureDetector(
//                           onTap: () {
//                             setState(() {
//                               selectedMonth =
//                                   index == 0 ? "All" : months[index - 1];
//                             });
//                           },
//                           child: Container(
//                             height: Constant.CONTAINER_SIZE_40,
//                             margin: const EdgeInsets.symmetric(
//                                 vertical: 8, horizontal: 10),
//                             decoration: BoxDecoration(
//                               border: Border(
//                                 bottom: BorderSide(
//                                   color: isAllSelected || isSelected
//                                       ? Constant.GREEN_PRIMARY
//                                       : Constant.transparent,
//                                   width: 1,
//                                 ),
//                               ),
//                             ),
//                             child: Center(
//                               child: Text(
//                                 index == 0 ? "All" : months[index - 1],
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   (isAllSelected || isSelected)
//                                       ? Constant.GREEN_PRIMARY
//                                       : Constant.BLACK_PRIMARY,
//                                   Constant.FONT_WEIGHT_400,
//                                   Constant.CONTAINER_SIZE_13,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             Expanded(
//               child: nonFuelSaleDetails.when(
//                 data: (data) {
//                   debugPrint("fuelCreditDetails data: $data");

//                   // Parse the data into fullList
//                   Map<String, List<Map<String, String>>> fullList = {};
//                   data.dataByMonth.forEach((month, entries) {
//                     fullList[month] = entries.map((entry) {
//                       return {
//                         'date': entry.date ?? '',
//                         'status': entry.status ?? '',
//                         'user': entry.user ?? '',
//                       };
//                     }).toList();
//                   });

//                   // Filter the data based on selected month
//                   Map<String, List<Map<String, String>>> filteredData = {};
//                   if (selectedMonth == "All") {
//                     filteredData = fullList;
//                   } else {
//                     String formattedMonth = "$selectedMonth 2025".toUpperCase();
//                     if (fullList.containsKey(formattedMonth)) {
//                       filteredData[formattedMonth] = fullList[formattedMonth]!;
//                     }
//                   }

//                   // If no data is found, show "No Data Found"
//                   if (filteredData.isEmpty) {
//                     return Center(
//                       child: Text(
//                         "No Data Found",
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_18),
//                       ),
//                     );
//                   }

//                   // Display the filtered data in a ListView
//                   return ListView.builder(
//                     itemCount: filteredData.keys.length,
//                     padding: const EdgeInsets.only(top: 8, left: 5, right: 5),
//                     itemBuilder: (context, monthIndex) {
//                       String month = filteredData.keys.elementAt(monthIndex);
//                       List<Map<String, String>> salesList =
//                           filteredData[month]!;

//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Container(
//                             width: double.infinity,
//                             decoration:
//                                 AppStyles.listCardHeaderContainerDecoration(
//                                     context),
//                             padding: const EdgeInsets.all(12),
//                             margin: const EdgeInsets.symmetric(
//                                 vertical: 5, horizontal: 8),
//                             child: Text(
//                               month,
//                               style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_PRIMARY,
//                                 Constant.FONT_WEIGHT_600,
//                                 Constant.CONTAINER_SIZE_18,
//                               ),
//                             ),
//                           ),
//                           ...salesList.map((sale) {
//                             return Padding(
//                               padding:
//                                   const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8),
//                               child: GestureDetector(
//                                 onTap: () {
//                                   NavUtil.navigateToPushScreen(
//                                       context, SalesDetailsScreen(date: sale['date']!));
//                                 },
//                                 child: Container(
//                                   decoration:
//                                       AppStyles.listCardContainerDecoration(
//                                           context),
//                                   child: ListTile(
//                                     title: Text(
//                                       sale['date']!,
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                       sale['status']=="Not Submitted" ?Constant.RED_PRIMARY:  Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_16,
//                                       ),
//                                     ),
//                                     subtitle:sale['status']=="Not Submitted" ?null: Text(
//                                         " ${sale['user']}" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),) ,
//                               trailing:     sale['status']=="Not Submitted" ? Text("${sale['status']}" , style: AppStyles.customTextStyle(context, Constant.RED_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),):
//                                         SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                         ],
//                       );
//                     },
//                   );
//                 },
//                 loading: () => Center(child: ColorLoader3()),
//                 error: (error, stackTrace) => Center(
//                   child: Text(
//                     "Error loading data",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: Constant.GREEN_PRIMARY,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
//         ),
//         foregroundColor: Constant.WHITE_PRIMARY,
//         onPressed: () {
//           NavUtil.navigateToPushScreen(context, CreateDensityRegisterPage());
//         },
//         child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/add_fuelSale_data.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/sales_details_screen.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_details_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/downoad_bottom_sheet.dart';
import 'package:efuelsoft/model/densityList_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class RegisteredDensityList extends ConsumerStatefulWidget {
  const RegisteredDensityList({super.key});

  RegisteredDensityListState createState() => RegisteredDensityListState();
}

class RegisteredDensityListState extends ConsumerState<RegisteredDensityList> {
  String selectedMonth = "All";
  int? petrolpumpID;
  DensityList? densityList;
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  // var? nonFuelSaleDetails ;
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

  @override
  void initState() {
    super.initState();
    FetchpetrolPumpID();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var params = jsonEncode({
        'partUrl':
            "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
      });
      ref.invalidate(getDensityListProvider(params));
    });
  }

  FetchpetrolPumpID() async {
    //  var params = jsonEncode({
    //   'partUrl':
    //       "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
    // });
    //   ref.invalidate(getDensityListProvider(params));
    await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
        .then((petrolpumpId) {
      Utils.printLog("petrolpumpId   ::: $petrolpumpId");
      setState(() {
        petrolpumpID = petrolpumpId;
        Utils.printLog("petrolpumpID   ::: $petrolpumpID");
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    var params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
    });
    ref.invalidate(getDensityListProvider(params));
  }

  void showDateRangeDownloadDialog(BuildContext context) {
    Future<void> _pickDate(TextEditingController controller) async {
      final pickedDate = await showDatePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        initialDate: DateTime.now(),
      );

      if (pickedDate != null) {
        controller.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      }
    }

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFFEAEAEA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: StatefulBuilder(builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Select date range for report download',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildDateField(
                        context,
                        label: "Start Date",
                        controller: _startDateController,
                        onTap: () => _pickDate(_startDateController),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateField(
                        context,
                        label: "End Date",
                        controller: _endDateController,
                        onTap: () => _pickDate(_endDateController),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF008000)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("Cancel",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.GREEN_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Download or handle logic
                          // Navigator.pop(context);
                          if (_startDateController.text.isNotEmpty &&
                              _endDateController.text.isNotEmpty) {
                            final params = {
                              "startDate": _startDateController.text,
                              "endDate": _endDateController.text,
                              "petrolPumpId": petrolpumpID,
                              "url":
                                  "efuel/densityDetails/export-density-details",
                            };

                            try {
                              await ref.read(
                                  downloadPurchaseListProvider(params).future);

                              Utils.showToasts("Download complete", context,
                                  ToastGravity.CENTER);

                              if (mounted) setState(() {});
                              ref.invalidate(getDespensingUnitListProvider);
                            } catch (e) {
                              Utils.showToasts(
                                  e.toString(), context, ToastGravity.CENTER);
                            }
                          } else {
                            Utils.showToasts("Please select both dates",
                                context, ToastGravity.CENTER);
                          }
                          //                     var params = jsonEncode({
                          //   'partUrl':
                          //       "efuel/densityDetails/export-density-details?startDate=${_startDateController.text}&endDate=${_endDateController.text}&petrolPumpId=$petrolpumpID",
                          // });

                          // final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF008000),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("Download",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                Constant.FONT_WEIGHT_500,
                                Constant.CONTAINER_SIZE_16)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDateField(BuildContext context,
      {required String label,
      required TextEditingController controller,
      required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: 'DD/MM/YYYY',
            prefixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
    });

    final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Density Register",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  isScrollControlled: true,
                  builder: (context) =>
                      const DateRangeBottomSheet(screenFrom: "density"),
                );
                // showDateRangeDownloadDialog(context);
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS))
        ],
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
                                      ? Constant.GREEN_PRIMARY
                                      : Constant.transparent,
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
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("fuelCreditDetails data: $data");

                  // Parse the data into fullList
                  Map<String, List<Map<String, String>>> fullList = {};
                  data.dataByMonth.forEach((month, entries) {
                    fullList[month] = entries.map((entry) {
                      return {
                        'date': entry.date ?? '',
                        'status': entry.status ?? '',
                        'user': entry.user ?? '',
                      };
                    }).toList();
                  });

                  // Filter the data based on selected month
                  Map<String, List<Map<String, String>>> filteredData = {};
                  if (selectedMonth == "All") {
                    filteredData = fullList;
                  } else {
                    String formattedMonth = "$selectedMonth 2025".toUpperCase();
                    if (fullList.containsKey(formattedMonth)) {
                      filteredData[formattedMonth] = fullList[formattedMonth]!;
                    }
                  }

                  // If no data is found, show "No Data Found"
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

                  // Display the filtered data in a ListView
                  return ListView.builder(
                    itemCount: filteredData.keys.length,
                    padding: const EdgeInsets.only(top: 8, left: 5, right: 5),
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
                            margin: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 8),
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
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 8),
                              child: GestureDetector(
                                onTap: () {
                                  sale['status'] == "Not Submitted"
                                      ? null
                                      : NavUtil.navigateToPushScreen(
                                          context,
                                          DensityDetailsScreen(
                                            date: sale['date'] ?? "",
                                            createdby: sale['user'],
                                          ));
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: sale['status'] == "Not Submitted"
                                        ? Color(0xFFF3F3F3)
                                        : AppStyles.listCardContainerDecoration(
                                                context)
                                            .color,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow:
                                        AppStyles.listCardContainerDecoration(
                                                context)
                                            .boxShadow,
                                  ),
                                  child: ListTile(
                                    title: Text(
                                      sale['date'] ?? "",
                                      style: AppStyles.customTextStyle(
                                        context,
                                        sale['status'] == "Not Submitted"
                                            ? Constant.RED_PRIMARY
                                            : Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_16,
                                      ),
                                    ),
                                    subtitle: sale['status'] == "Not Submitted"
                                        ? null
                                        : Text(
                                            " ${sale['user'] ?? ""}",
                                            style: AppStyles.customTextStyle(
                                                context,
                                                Constant.BLACK_SECONDARY,
                                                Constant.FONT_WEIGHT_500,
                                                Constant.CONTAINER_SIZE_14),
                                          ),
                                    trailing: sale['status'] == "Not Submitted"
                                        ? Text(
                                            "${sale['status'] ?? ""}",
                                            style: AppStyles.customTextStyle(
                                                context,
                                                Constant.RED_PRIMARY,
                                                Constant.FONT_WEIGHT_400,
                                                Constant.CONTAINER_SIZE_14),
                                          )
                                        : SvgPicture.asset(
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
          NavUtil.navigateToPushScreen(context, CreateDensityRegisterPage());
        },
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
    );
  }
}
