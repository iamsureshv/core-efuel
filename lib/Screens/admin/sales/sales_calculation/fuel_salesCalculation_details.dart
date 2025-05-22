// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/src/widgets/framework.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/flutter_svg.dart';

// class FuelSalescalculationDetails extends ConsumerStatefulWidget{

//   FuelSalescalculationDetailsState createState( )  => FuelSalescalculationDetailsState();
// }

// class FuelSalescalculationDetailsState extends ConsumerState<FuelSalescalculationDetails>with TickerProviderStateMixin {
//    late TabController _subTabController;

// final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];
//     @override
//   void initState() {
//     super.initState();
  
//     _subTabController = TabController(length: subTabs.length, vsync: this);
//   }

//   @override
//   void dispose() {
  
//     _subTabController.dispose();
//     super.dispose();
//   }


  
//   Widget _buildSalesVolume() {
//     return SingleChildScrollView(
//       padding: EdgeInsets.all(16),
//       child: Column(
//         children: [
//           _buildImageSection(),
//           SizedBox(height: 16),
//           _buildVolumeCard(1, 1000, 2000, 1000, 10000),
//           _buildVolumeCard(2, 1000, 500, 500, 4500),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageSection() {
//     return SizedBox(
//       width: double.infinity,
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
//         // child: ListTile(
//         //   leading: Icon(Icons.image),
//         //   title: Text('MG202492432_23322'),
//         //   trailing: Icon(Icons.upload),
//         // ),
//         color: Constant.WHITE_PRIMARY,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Align( alignment: Alignment.centerLeft, child: Text("Images" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),)),
//             ),
//             SizedBox(height: Constant.CONTAINER_SIZE_10,),
//       Padding(
//         padding:  EdgeInsets.symmetric(horizontal: 8.0),
//         child: Card( color: Constant.WHITE_SECONDARY,  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),   child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Row(
//             children: [
//               SvgPicture.asset("assets/svgs/img_default.svg"),
//               SizedBox(width: Constant.SIZE_05,),
//               Text('MG202492432_23322'),
//             ],
//           ),
//         )),
//       ),
//       SizedBox(height:Constant.SIZE_05)
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildVolumeCard(int nozzle, int opening, int closing, int volume, int amount) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8),
//       color: Constant.WHITE_PRIMARY,
//       child: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Sales Volume", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
        
           
//               _buildKeyValueRow('Nozzle', nozzle.toString()),
//              Divider(),
//             _buildKeyValueRow('Opening Nozzle Reading', opening.toString()),
//                 Divider(),
//             _buildKeyValueRow('Closing Nozzle Reading', closing.toString()),
//                 Divider(),
//             _buildKeyValueRow('Calculated Sales Volume', volume.toString()),
//                 Divider(),
//             _buildKeyValueRow('Total Sales Amount', '₹ $amount'),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildKeyValueRow(String key, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(child: Align( alignment: Alignment.centerLeft,  child: Text(key, style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)))),
//              Align( alignment: Alignment.centerRight, child: Text(":", style: TextStyle(fontSize: 14))),
//           Expanded(child: Align ( alignment: Alignment.centerRight,   child: Text(value, style: TextStyle(fontWeight: FontWeight.bold)))),
//         ],
//       ),
//     );
//   }

//   Widget _buildClosingVolume() {
//     return ListView(
//       padding: EdgeInsets.all(16),
//       children: [
//         _buildKeyValueRow('MS', '1,2132'),
//             Divider(),
//         _buildKeyValueRow('XP 95', '1,1232'),
//             Divider(),
//         _buildKeyValueRow('HSD', '1,2323'),
//             Divider(),
//         _buildKeyValueRow('XG', '1,6565'),
//       ],
//     );
//   }
//   @override
//   Widget build(BuildContext context) {
//    return Column(
//     children: [
//        Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               TabBar(
//                 controller: _subTabController,
//                 tabAlignment: TabAlignment.start,
//                 isScrollable: true,
//                 indicatorColor: Constant.GREEN_PRIMARY,
//                 dividerHeight: 0,
//                 indicatorWeight: 2.5,
//                 labelPadding: EdgeInsets.symmetric(horizontal: 10),
//                 tabs: List.generate(subTabs.length, (index) {
//                   final isSelected = _subTabController.index == index;
//                   return Tab(
//                     child: Text(
//                       subTabs[index],
//                       style: AppStyles.customTextStyle(
//                           context,
//                           isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_SECONDARY,
//                           Constant.FONT_WEIGHT_500,
//                           Constant.CONTAINER_SIZE_14),
//                     ),
//                   );
//                 }),
//                 onTap: (index) {
//                   setState(() {}); // Refresh when tab changes
//                 },
//               ),
//             ],
//           ),
//           SizedBox(height: 10),

//           // ======== Content based on selected Sub Tab ========
//           Expanded(
//             child: TabBarView(
//               controller: _subTabController,
//               children: [
//                 _buildSalesVolume(),
//                 _buildSalesVolume(),
//                 _buildClosingVolume(),
//               ],
//             ),
//           ),
//     ],
    
//    );
   
//   }
  
// }

import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class FuelSalescalculationDetails extends ConsumerStatefulWidget{

  FuelSalescalculationDetailsState createState( )  => FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState extends ConsumerState<FuelSalescalculationDetails>with TickerProviderStateMixin {
  late TabController _subTabController;
  final List<String> subTabs = [];
  bool isDataLoaded = false;
  bool isNozzle = false;

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  Widget _buildSalesVolume(AsyncValue<dynamic> dispensingUnitListDetails) {
    final selectedImage = ref.watch(selectedImageProvider);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Sales Volume Section
          dispensingUnitListDetails.when(
            data: (response) {
              final data = response.data ?? [];

              if (data.isEmpty) {
                setState(() {
                  isNozzle = false;
                });
                return Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      "No nozzle data available.",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ),
                );
              }

              if (data.isNotEmpty) {
                setState(() {
                  isNozzle = true;
                });
              }

              return Column(
                children: [
                  // Image Capture Section (only shown if data is not empty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      color: Constant.WHITE_PRIMARY,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text("Image",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w600,
                                      20)),
                            ),
                            const SizedBox(height: 16),
                            // DottedBoxCaptureButton(),
                            const SizedBox(height: 10),
                            if (selectedImage != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Constant.WHITE_SECONDARY,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.image,
                                        color: Colors.black54),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        selectedImage.path.split('/').last,
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_400,
                                          14,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'remove') {
                                          ref.invalidate(selectedImageProvider);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem<String>( 
                                          value: 'remove',
                                          child: Text('Remove'),
                                        ),
                                      ],
                                      icon: const Icon(Icons.more_vert),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sales Volume Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Card(
                      color: Constant.WHITE_PRIMARY,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text("Sales Volume",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...data.map<Widget>((item) {
                              return Column(
                                children: [
                                  _buildNozzleSection(
                                    nozzle: item.nozzleNumber?.toString() ?? "",
                                    opening:
                                        item.closingReading?.toString() ?? "",
                                    dispensingUnit:
                                        item.dispensingUnitId.toString() ?? "",
                                    pricePerLiter:
                                        double.tryParse(item.perLiterPrice) ?? 0.0,
                                  ),
                                  const SizedBox(height: 20),
                                  Divider()
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Text('Error loading nozzle data: $err'),
          ),
        ],
      ),
    );
  }

  Widget _buildNozzleSection({
    required String nozzle,
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
  }) {
    final openingController = TextEditingController(text: opening);
    final closingController = TextEditingController();
    final volumeController = TextEditingController();
    final amountController = TextEditingController();

    bool isError = false;

    void calculateVolumeAndAmount(String closingValue) {
      final open = double.tryParse(openingController.text) ?? 0;
      final close = double.tryParse(closingValue) ?? 0;

      if (close < open) {
        isError = true;
        volumeController.text = '';
        amountController.text = '';
      } else {
        isError = false;
        final volume = close - open;
        volumeController.text = volume.toStringAsFixed(2);
        final amount = volume * pricePerLiter;
        amountController.text = amount.toStringAsFixed(2);
      }
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField("Dispensing Unit SNo*",
                controller: TextEditingController(text: dispensingUnit),
                readOnly: true),
            Row(
              children: [
                Expanded(
                    child: _buildTextField("Nozzle*",
                        controller: TextEditingController(text: nozzle))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildTextField("Opening Nozzle Reading",
                        controller: openingController, readOnly: true)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    "Closing Nozzle Reading*",
                    controller: closingController,
                    onChanged: (value) {
                      setState(() {
                        calculateVolumeAndAmount(value);
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildTextField("Calculated sales Volume",
                        controller: volumeController, readOnly: true)),
              ],
            ),
            if (isError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "Closing reading must be greater than opening reading",
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            _buildTextField("Sales Amount",
                controller: amountController, readOnly: true),
          ],
        );
      },
    );
  }

  Widget _buildTextField(
    String label, {
    TextEditingController? controller,
    bool readOnly = false,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Constant.SIZE_05),
        Text(label,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: readOnly ? '' : 'Enter number',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl': "efuel/salesCalculation/dispensing-units?petrolPumpId=2",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return dispensingUnitList.when(
      data: (response) {
        if (!isDataLoaded && response.data != null) {
          subTabs.clear();
          subTabs.addAll(response.data!);
          subTabs.add("Closing Volume"); // Add Closing Volume Tab

          _subTabController =
              TabController(length: subTabs.length, vsync: this);
          isDataLoaded = true;
        }

        return Scaffold(
          body: subTabs.isEmpty
              ? const Center(child: Text("No dispensing units found."))
              : Column(
                  children: [
                    // Tab Bar
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          TabBar(
                            controller: _subTabController,
                            isScrollable: true,
                            indicatorColor: Constant.GREEN_PRIMARY,
                            dividerHeight: 0,
                            indicatorWeight: 2.5,
                            labelPadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            tabs: List.generate(subTabs.length, (index) {
                              final isSelected =
                                  _subTabController.index == index;
                              return Tab(
                                child: Text(
                                  subTabs[index],
                                  style: AppStyles.customTextStyle(
                                    context,
                                    isSelected
                                        ? Constant.GREEN_PRIMARY
                                        : Constant.BLACK_SECONDARY,
                                    Constant.FONT_WEIGHT_500,
                                    14,
                                  ),
                                ),
                              );
                            }),
                            onTap: (index) {
                              setState(() {
                                _subTabController.index = index;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tab View
                    Expanded(
                      child: TabBarView(
                        controller: _subTabController,
                        children: List.generate(subTabs.length, (index) {
                          final selectedTab = subTabs[index];

                          if (selectedTab == 'Closing Volume') {
                            return _buildClosingVolumeTab();
                          } else {
                            final now = DateTime.now();
                            final formattedDate = getFormattedDate(now);

                            final params = jsonEncode({
                              'partUrl':
                                  "efuel/salesCalculation/listOfNozzles?petrolpumpId=2&dispensingUnit=$selectedTab&date=$formattedDate",
                            });

                            final dispensingUnitListDetails =
                                ref.watch(getdispensingUnitDetail(params));
                            return _buildSalesVolume(dispensingUnitListDetails);
                          }
                        }),
                      ),
                    ),
                  ],
                ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }

  // Placeholder for the "Closing Volume" Tab
  Widget _buildClosingVolumeTab() {
    return Center(
      child: Text(
        "Closing Volume Data Coming Soon...",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.bold,
          18,
        ),
      ),
    );
  }
}


