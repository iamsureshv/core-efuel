


// import 'dart:convert';
// import 'package:efuelsoft/Screens/admin/density_register_screen/edit_density_register.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/flutter_svg.dart';


// class DensityDetailsScreen extends ConsumerStatefulWidget {
//   final String? date;
//   final String? createdby;

//   DensityDetailsScreen({Key? key, this.date, this.createdby}) : super(key: key);

//   @override
//   DensityDetailsState createState() => DensityDetailsState();
// }




// class DensityDetailsState extends ConsumerState<DensityDetailsScreen> {
//   String selectedFuelType = "MS"; 
// @override
// initState(){
//   // void Super();
//  super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//      final params = jsonEncode({
//       'partUrl':
//           "efuel/densityDetails/density-details?date=${widget.date}&fuelType=$selectedFuelType",
//     });

//     final densityResponse = ref.invalidate(getDensityDetails(params));
//   });
// }
//   // Builds the fuel type tab bar with selection
//   Widget _buildSelectedTabBarPreview(BuildContext context) {
//     final List<String> tabOptions = ['MS', 'XP 95', 'HSD', 'XG'];

//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       padding: const EdgeInsets.symmetric(horizontal: 8.0),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: Row(
//           children: tabOptions.map((section) {
//             final bool isSelected = section == selectedFuelType;

//             return GestureDetector(
//               onTap: () {
//                 if (!isSelected) {
//                   setState(() {
//                     selectedFuelType = section;
//                   });
//                 }
//               },
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 3),
//                 child: Container(
//                   height: Constant.CONTAINER_SIZE_40,
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? Constant.BLACK_SECONDARY
//                         : Colors.transparent,
//                     border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Center(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                       child: Text(
//                         section,
//                         style: AppStyles.customTextStyle(
//                           context,
//                           isSelected ? Colors.white : Constant.BLACK_SECONDARY,
//                           Constant.FONT_WEIGHT_500,
//                           Constant.CONTAINER_SIZE_16,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final params = jsonEncode({
//       'partUrl':
//           "efuel/densityDetails/density-details?date=${widget.date}&fuelType=$selectedFuelType",
//     });

//     final densityResponse = ref.watch(getDensityDetails(params));

//     return densityResponse.when(
//       data: (response) {
//         final data = response?.data;
//         if (data == null) {
//           return Scaffold(
//             appBar: CustomAppBar(title: "Density Register Details"),
//             body: const Center(child: Text("No Data Found")),
//           );
//         }

//         return Scaffold(
//           appBar: CustomAppBar(
//             title: "Density Register Details",
//             backgroundColor: Constant.WHITE_SECONDARY,
//             leading: IconButton(
//               onPressed: () => NavUtil.onBackPressed(context),
//               icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//             ),
//             actions: [
//               IconButton(
//                 onPressed: () {
//                   NavUtil.navigateToPushScreen(
//                     context,
//                     EditDensityRegisterPage(existingData: data , Date: widget.date,createdBy: widget.createdby,selctedTab:selectedFuelType ,), 
//                   );
//                 },
//                 icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
//               ),
//             ],
//           ),
//           backgroundColor: Constant.WHITE_SECONDARY,
//           body: Column(
//             children: [
//               SizedBox(height: Constant.SIZE_05),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     widget.date ?? "",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_600,
//                       Constant.CONTAINER_SIZE_24,
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     widget.createdby ?? "",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: Constant.CONTAINER_SIZE_10),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [_buildSelectedTabBarPreview(context)],
//               ),
//               Expanded(
//                 child: ListView(
//                   padding: const EdgeInsets.all(16),
//                   children: [
//                      _buildSectionCard(
//                       context,
//                       title: "Tanker Details",
//                       child: Column(
//                         children: data.tankerDetails?.map((tank) {
//                               return Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(tank.tankName ?? "-", style: Theme.of(context).textTheme.titleMedium),
//                                   _buildRow("Observed Density", tank.observedDensity, context),
//                                   _buildRow("Temperature", tank.observedTemp, context),
//                                   _buildRow("Density at 15°C", tank.densityAt15DegCel, context),
//                                   const Divider(),
//                                 ],
//                               );
//                             }).toList() ??
//                             [],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildSectionCard(
//                       context,
//                       title: "Receipt Details",
//                       child: Column(
//                         children: [
//                           _buildRow("Receipt Quantity", data.receiptDetails?.receiptQuantity, context),
//                           _buildRow("Chamber 1", data.receiptDetails?.chamber1, context),
//                           _buildRow("Chamber 2", data.receiptDetails?.chamber2, context),
//                           _buildRow("Chamber 3", data.receiptDetails?.chamber3, context),
//                           _buildRow("Chamber 4", data.receiptDetails?.chamber4, context),
//                           _buildRow("Density at 15°C (Challan)", data.receiptDetails?.density15DegCelPerChalan, context),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildSectionCard(
//                       context,
//                       title: "Pre-Decantation",
//                       child: Column(
//                         children: [
//                           _buildRow("Observed Density", data.preDecantation?.observedDensity, context),
//                           _buildRow("Temperature", data.preDecantation?.observedTempreture, context),
//                           _buildRow("Density at 15°C", data.preDecantation?.densityAt15DegCel, context),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _buildSectionCard(
//                       context,
//                       title: "Post-Decantation",
//                       child: Column(
//                         children: [
//                           _buildRow("Observed Density", data.postDecantation?.observedDensity, context),
//                           _buildRow("Temperature", data.postDecantation?.observedTempreture, context),
//                           _buildRow("Density at 15°C", data.postDecantation?.densityAt15DegCel, context),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
                   
//                     _buildSectionCard(
//                       context,
//                       title: "Remarks",
//                       child: Text(data.remark ?? "-", style: Theme.of(context).textTheme.bodyMedium),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//       loading: () =>   Center(child: ColorLoader3()),
//       error: (err, stack) =>  Center(child: Text("Error: $err")),
//     );
//   }

//   Widget _buildRow(String label, dynamic value, BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           Expanded(
//             flex: 3,
//             child: Text(
//               label,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//           const Text(" : "),
//           Expanded(
//             flex: 3,
//             child: Text(
//               value?.toString() ?? "-",
//               textAlign: TextAlign.right,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_500,
//                 Constant.CONTAINER_SIZE_16,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionCard(BuildContext context, {required String title, required Widget child}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Constant.WHITE_PRIMARY,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           const SizedBox(height: 8),
//           child,
//         ],
//       ),
//     );
//   }
// }



import 'dart:convert';
import 'package:efuelsoft/Screens/admin/density_register_screen/edit_density_register.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DensityDetailsScreen extends ConsumerStatefulWidget {
  final String? date;
  final String? createdby;

  DensityDetailsScreen({Key? key, this.date, this.createdby}) : super(key: key);

  @override
  DensityDetailsState createState() => DensityDetailsState();
}

class DensityDetailsState extends ConsumerState<DensityDetailsScreen> {
  String selectedFuelType = "MS";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final params = jsonEncode({
        'partUrl':
            "efuel/densityDetails/density-details?date=${widget.date}&fuelType=$selectedFuelType",
      });
      ref.invalidate(getDensityDetails(params));
    });
  }

  Widget _buildSelectedTabBarPreview(BuildContext context) {
    final List<String> tabOptions = ['MS', 'XP 95', 'HSD', 'XG'];

    return Container(
      color: Constant.WHITE_SECONDARY,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabOptions.map((section) {
            final bool isSelected = section == selectedFuelType;

            return GestureDetector(
              onTap: () {
                if (!isSelected) {
                  setState(() {
                    selectedFuelType = section;
                  });
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  height: Constant.CONTAINER_SIZE_40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Constant.BLACK_PRIMARY
                        : Colors.transparent,
                    border:
                        Border.all(width: 1, color: Constant.BLACK_SECONDARY),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        section,
                        style: AppStyles.customTextStyle(
                          context,
                          isSelected
                              ? Colors.white
                              : Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/density-details?date=${widget.date}&fuelType=$selectedFuelType",
    });

    final densityResponse = ref.watch(getDensityDetails(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Density Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
       actions: [
  if (densityResponse.hasValue && densityResponse.value?.data != null)
    IconButton(
      onPressed: () {
        final data = densityResponse.value!.data!;
        NavUtil.navigateToPushScreen(
          context,
          EditDensityRegisterPage(
            existingData: data,
            Date: widget.date,
            createdBy: widget.createdby,
            selctedTab: selectedFuelType,
          ),
        );
      },
      icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
    ),
],

      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        children: [
          SizedBox(height: Constant.SIZE_05),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.date ?? "",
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
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.createdby ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [_buildSelectedTabBarPreview(context)],
          ),
          Expanded(
            child: densityResponse.when(
              data: (response) {
                final data = response?.data;
                if (data == null) {
                  return const Center(child: Text("No Data Found"));
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSectionCard(
                      context,
                      title: "Morning Density Check",
                      child: Column(
                        children: data.tankerDetails?.map((tank) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tank.tankName ?? "-",
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),

                                  _buildRow(
                                      "Observed Density",
                                      tank.observedDensity,
                                      context),
                                      Divider(),
                                  _buildRow("Temperature", tank.observedTemp,
                                      context),
                                        Divider(),
                                  _buildRow("Density at 15°C",
                                      tank.densityAt15DegCel, context),
                                  // const Divider(),
                                  SizedBox(height: Constant.CONTAINER_SIZE_16,)
                                ],
                              );
                            }).toList() ??
                            [],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Receipt Details",
                      child: Column(
                        children: [
                          _buildRow("Receipt Quantity",
                              data.receiptDetails?.receiptQuantity, context),
                                const Divider(),
                          _buildRow("Chamber 1", data.receiptDetails?.chamber1,
                              context),
                                const Divider(),
                          _buildRow("Chamber 2", data.receiptDetails?.chamber2,
                              context),
                                const Divider(),
                          _buildRow("Chamber 3", data.receiptDetails?.chamber3,
                              context),
                                const Divider(),
                          _buildRow("Chamber 4", data.receiptDetails?.chamber4,
                              context),
                                const Divider(),
                          _buildRow(
                              "Density at 15°C (Challan)",
                              data.receiptDetails?.density15DegCelPerChalan,
                              context),
                              SizedBox(height: Constant.CONTAINER_SIZE_16,)
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Pre-Decantation",
                      child: Column(
                        children: [
                          _buildRow("Observed Density",
                              data.preDecantation?.observedDensity, context),
                                const Divider(),
                          _buildRow("Temperature",
                              data.preDecantation?.observedTempreture, context),
                                const Divider(),
                          _buildRow("Density at 15°C",
                              data.preDecantation?.densityAt15DegCel, context),
                              SizedBox(height:  Constant.CONTAINER_SIZE_16)
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Post-Decantation",
                      child: Column(
                        children: [
                          _buildRow("Observed Density",
                              data.postDecantation?.observedDensity, context),
                                const Divider(),
                          _buildRow("Temperature",
                              data.postDecantation?.observedTempreture, context),
                                const Divider(),
                          _buildRow("Density at 15°C",
                              data.postDecantation?.densityAt15DegCel, context),
                              SizedBox(height: Constant.CONTAINER_SIZE_16,)
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Remarks",
                      child: Text(data.remark ?? "-",
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  ],
                );
              },
              loading: () =>  Center(child: ColorLoader3()),
              error: (err, stack) => Center(child: Text("Error: $err")),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, dynamic value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(" : "),
          Expanded(
            flex: 3,
            child: Text(
              value?.toString() ?? "-",
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
