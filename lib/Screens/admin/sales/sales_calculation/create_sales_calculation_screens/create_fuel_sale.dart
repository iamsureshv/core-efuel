// import 'dart:math';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
// import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
// import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
//     as picker;
// import 'package:efuelsoft/model/dispensingUnitDetails.dart' as dispense;
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart'
//     as sales;

// final totalSaleAmountProvider = StateProvider<double>((ref) => 0.0);
// final openingBalanceProvider = StateProvider<double>((ref) => 0.0);
// final fuelSaleResponsesProvider =
//     StateProvider<List<FuelSaleResponses>>((ref) => []);

// class CreateFuelsaleData extends ConsumerStatefulWidget {
//   const CreateFuelsaleData(
//       {super.key,
//       required this.isEdit,
//       required this.openingBalance,
//       required this.saleDate});

//   final String? saleDate;
//   final bool isEdit;
//   final String openingBalance;

//   @override
//   FuelSalescalculationDetailsState createState() =>
//       FuelSalescalculationDetailsState();
// }

// class FuelSalescalculationDetailsState extends ConsumerState<CreateFuelsaleData>
//     with TickerProviderStateMixin {
//   late TabController _subTabController;
//   final Map<String, bool> ocrAppliedForNozzle = {};
//   final List<String> subTabs = [];
//   final Map<String, List<NozzleReadings>> readingsByUnit = {};

//   final Set<String> _prefilledTabs = {};

//   final Map<String, TextEditingController> _dateControllers = {};
//   final Map<String, TextEditingController> _timeControllers = {};
//   final Map<String, List<File>> _receiptImages = {};

//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   bool isDataLoaded = false;

//   @override
//   void initState() {
//     super.initState();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Future.microtask(() {
//         fetchLoginUserDetails();

//         if (widget.isEdit) {
//           final cachedData = ref.read(salesCalculationCacheProvider);
//           Utils.printLog("🛠️ Edit Mode - Cached Data: $cachedData");
//           Utils.printLog("🛠️ Edit Mode - Cached Data closingResponses: ${cachedData.closingResponses}");
//           ref.read(editfuelsaleCal.notifier).state = true;
//           subTabs.addAll(cachedData.unitTabs);

//           if (subTabs.isNotEmpty) {
//             _subTabController =
//                 TabController(length: subTabs.length, vsync: this);
//             isDataLoaded = true;

//             // ✅ Restore dispensing units
//             final cachedUnits = cachedData.unitTabs;
//             ref.read(dispensingUnitsProvider.notifier).state = [...cachedUnits];

//             Utils.printLog("♻️ Restored Dispensing Units: $cachedUnits");

//             // ✅ Restore nozzle IDs from cached unitResponses
//             final cachedNozzles = <int>{};


// // final cachedNozzles = <int>{};
// bool xgFound = false;

// for (var unit in cachedData.unitResponses) {
//   Utils.printLog("🔹 Unit: ${unit.dispensingUnit}");

//   for (var nozzle in unit.dispensingUnitSales ?? []) {
//     Utils.printLog(
//       "   ➜ NozzleId: ${nozzle.nozzleId}, "
//       "NozzleNo: ${nozzle.nozzleNumber}, "
//       "FuelType: ${nozzle.fuelType}",
//     );

//     if (nozzle.fuelType == "XG") {
//       xgFound = true;
//       Utils.printLog("✅ XG FOUND in Edit Cache (Nozzle ${nozzle.nozzleId})");
//     }

//     if (nozzle.nozzleId != null) {
//       cachedNozzles.add(nozzle.nozzleId!);
//     }
//   }
// }

// Utils.printLog(
//   xgFound
//       ? "🎉 CONFIRMED: XG exists in cachedData"
//       : "❌ XG NOT FOUND in cachedData",
// );

//             for (var unit in cachedData.unitResponses) {
//               for (var nozzle in unit.dispensingUnitSales ?? []) {
//                 if (nozzle.nozzleId != null) {
//                   final fuelType = nozzle.fuelType;
//                   cachedNozzles.add(nozzle.nozzleId!);
//                 }
//               }
//             }



//             ref.read(nozzleIdsProvider.notifier).state = cachedNozzles.toList();

//             Utils.printLog("♻️ Restored Nozzle IDs: ${cachedNozzles.toList()}");

//             setState(() {});
//           }
//         } else {
//           // New entry case — reset providers
//           ref.invalidate(nozzleIdsProvider);
//           ref.invalidate(dispensingUnitsProvider);
//         }
//       });
//     });
//   }

//   @override
//   void dispose() {
//     if (widget.isEdit && subTabs.isNotEmpty) {
//       _subTabController.dispose();
//     }
//     super.dispose();
//   }

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//       _isInitialized = true;
//     });
//   }

//   bool isNozzle = false;
//   final Map<String, List<File>> receiptImagesByTab = {};

//   void initControllersForTab(String tab) {
//     _dateControllers.putIfAbsent(tab, () => TextEditingController());
//     _timeControllers.putIfAbsent(tab, () => TextEditingController());
//     _receiptImages.putIfAbsent(tab, () => <File>[]);
//   }

//   bool isPrefilled = false;

//   final ImagePicker picker1 = ImagePicker();

//   Map<String, dynamic> finalData = {
//     'date': '',
//     'time': '',
//     'nozzles': [],
//   };

//   int nozzleCount = 1;
//   String scannedText = '';
//   List<Map<String, String>> parsedResults = [];

//   bool _isInitialized = false;

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }
//     final cachedData = ref.watch(salesCalculationCacheProvider);

//     Utils.printLog("🛠️cached data :::::::::::::: $cachedData");
//     Utils.printLog(
//         "🛠️ isEdit: ${widget.isEdit}, Cached Tabs: ${cachedData.unitTabs}, Cached Responses Count: ${cachedData.unitResponses.length}");

//     if (widget.isEdit) {
//       return _buildUIFromProvider(
//         context,
//         cachedData.unitTabs,
//         cachedData.unitResponses,
//       );
//     }
//     final tabParams = jsonEncode({
//       'partUrl':
//           "efuel/salesCalculation/dispensing-units?petrolPumpId=$petrolPumpId",
//     });

//     final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: dispensingUnitList.when(
//         data: (response) {
//           if (!isDataLoaded && response.data != null && !widget.isEdit) {
//             subTabs.addAll(response.data!);
//             _subTabController =
//                 TabController(length: subTabs.length, vsync: this);
//             isDataLoaded = true;

//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               final existingUnits = ref.read(dispensingUnitsProvider);
//               final updatedUnits = [...existingUnits];

//               for (var unit in response.data!) {
//                 if (!updatedUnits.contains(unit)) {
//                   updatedUnits.add(unit);
//                 }
//               }

//               ref.read(dispensingUnitsProvider.notifier).state = updatedUnits;
//               Utils.printLog("📦 Stored Dispensing Units: $updatedUnits");
//             });
//           }

//           return _buildAPIBasedUI(context);
//         },
//         loading: () => Center(child: ColorLoader3()),
//         error: (err, _) => Center(
//           child: Text(
//             "$err",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_SECONDARY,
//               FontWeight.w500,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildAPIBasedUI(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildTabBar(subTabs),
//           SizedBox(height: Constant.SIZE_05),
//           Expanded(
//             child: TabBarView(
//               controller: _subTabController,
//               children: List.generate(subTabs.length, (index) {
//                 final selectedDU = subTabs[index];
//                 final params = jsonEncode({
//                   'partUrl':
//                       "efuel/salesCalculation/listOfNozzles?petrolpumpId=$petrolPumpId&dispensingUnit=$selectedDU&date=${widget.saleDate}",
//                 });

//                 final dispensingUnitListDetails =
//                     ref.watch(getdispensingUnitDetail(params));

//                 return dispensingUnitListDetails.when(
//                   data: (response) {
//                     final nozzleIds = <int>[];
//                     final data = response.data ?? [];
//                     List<int>? nozzleList;

//                     final existingNozzleIds = ref.read(nozzleIdsProvider);
//                     final updatedNozzleIds = [...existingNozzleIds];

//                     for (var item in data) {
//                       if (item.nozzleId != null &&
//                           !updatedNozzleIds.contains(item.nozzleId)) {
//                         Utils.printLog(" item.nozzleId  ::: ${item.nozzleId}");
//                         updatedNozzleIds.add(item.nozzleId!);
//                       }
//                     }

//                     if (data.isNotEmpty) {
//                       WidgetsBinding.instance.addPostFrameCallback((_) {
//                         final existingNozzleIds = ref.read(nozzleIdsProvider);
//                         final mergedNozzleIds = {
//                           ...existingNozzleIds,
//                           ...updatedNozzleIds
//                         }.toList();

//                         ref.read(nozzleIdsProvider.notifier).state =
//                             mergedNozzleIds;
//                         Utils.printLog(
//                             "🧩 Merged Nozzle IDs: $mergedNozzleIds");
//                       });
//                     }

//                     if (data.isEmpty) {
//                       WidgetsBinding.instance.addPostFrameCallback((_) {
//                         if (mounted) {
//                           setState(() {
//                             isNozzle = false;
//                           });
//                         }
//                       });

//                       return Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: SizedBox(
//                           height: Constant.CONATAINER_SIZE_400,
//                           child: Center(
//                             child: Text(
//                               "No nozzle data available.",
//                               style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_SECONDARY,
//                                 FontWeight.w500,
//                                 Constant.CONTAINER_SIZE_20,
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     }

//                     return _buildSalesVolume(data, selectedDU);
//                   },
//                   loading: () => SizedBox(
//                       height: Constant.CONATAINER_SIZE_400,
//                       child: Center(child: ColorLoader3())),
//                   error: (err, _) => Text('Error loading nozzle data: $err'),
//                 );
//               }),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabBar(List<String> tabs) {
//     return Padding(
//       padding: const EdgeInsets.only(left: 5),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         dragStartBehavior: DragStartBehavior.start,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             TabBar(
//               controller: _subTabController,
//               tabAlignment: TabAlignment.start,
//               isScrollable: true,
//               indicatorColor: Constant.GREEN_PRIMARY,
//               dividerHeight: 0,
//               indicatorWeight: 2.5,
//               labelPadding: const EdgeInsets.symmetric(horizontal: 10),
//               tabs: List.generate(subTabs.length, (index) {
//                 final isSelected = _subTabController.index == index;
//                 return Tab(
//                   child: Text(
//                     subTabs[index],
//                     style: AppStyles.customTextStyle(
//                       context,
//                       isSelected
//                           ? Constant.GREEN_PRIMARY
//                           : Constant.BLACK_SECONDARY,
//                       Constant.FONT_WEIGHT_500,
//                       14,
//                     ),
//                   ),
//                 );
//               }),
//               onTap: (index) {
//                 setState(() {
//                   _subTabController.index = index;
//                 });
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildUIFromProvider(
//     BuildContext context,
//     List<String> tabs,
//     List<sales.DispensingUnitSalesDetailResponses> unitResponses,
//   ) {
//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: Column(
//         mainAxisAlignment: MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildTabBar(tabs),
//           SizedBox(height: Constant.SIZE_05),
//           Expanded(
//             child: TabBarView(
//               controller: _subTabController,
//               children: tabs.map((selectedDU) {
//                 // Match unit data for this tab
//                 final matchedUnit = unitResponses.firstWhere(
//                   (u) => u.dispensingUnit == selectedDU,
//                   orElse: () => sales.DispensingUnitSalesDetailResponses(),
//                 );

//                 final nozzleList = matchedUnit.dispensingUnitSales ?? [];

//                 WidgetsBinding.instance.addPostFrameCallback((_) {
//                   final existingUnits = ref.read(dispensingUnitsProvider);
//                   if (!existingUnits.contains(selectedDU)) {
//                     ref.read(dispensingUnitsProvider.notifier).state = [
//                       ...existingUnits,
//                       selectedDU,
//                     ];
//                   }

//                   // ✅ Add nozzle IDs for this unit
//                   for (var n in nozzleList) {
//                     if (n.nozzleId != null) {
//                       final existingNozzles = ref.read(nozzleIdsProvider);
//                       if (!existingNozzles.contains(n.nozzleId)) {
//                         ref.read(nozzleIdsProvider.notifier).state = [
//                           ...existingNozzles,
//                           n.nozzleId!,
//                         ];
//                       }
//                     }
//                   }
//                 });

//                 return _buildSalesVolume(nozzleList, selectedDU);
//               }).toList(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSalesVolume(data, String selectedDU) {
//     initControllersForTab(selectedDU);

//     if (data.isNotEmpty) {
//       setState(() {
//         isNozzle = true;
//       });
//     }

//     if (widget.isEdit && !_prefilledTabs.contains(selectedDU)) {
//       final closingVolumeResponses = ref
//           .read(salesCalculationCacheProvider)
//           .closingResponses; // List<ClosingVolumeResponses>
//       // final fuelType = closingVolumeResponses
//       //         .firstWhere(
//       //           (c) => c.tankNumbers?.contains(r.nozzleNumber) ?? false,
//       //           orElse: () =>
//       //               ClosingVolumeResponses(fuelType: "Fuel"), // fallback
//       //         )
//       //         .fuelType ??
//       //     "Fuel";
//       Utils.printLog(
//           " closingVolumeResponses.  : $closingVolumeResponses");
//       final matchedRequest =
//           ref.read(salesCalculationCacheProvider).unitResponses.firstWhere(
//                 (req) => req.dispensingUnit == selectedDU,
//                 orElse: () => DispensingUnitSalesDetailResponses(),
//               );

//       Utils.printLog(
//           "matchedRequest :::::::::: ${jsonEncode(matchedRequest.toJson())}");
// // debugPrint("matchedRequest :::::::::: ${(matchedRequest.toJson())}");
//       if (matchedRequest != null) {
//         // Date & Time
//         _dateControllers[selectedDU]?.text = matchedRequest.date ?? '';
//         _timeControllers[selectedDU]?.text = matchedRequest.time ?? '';

//         // Receipt Image
//         if (matchedRequest.receiptCopyFilePath != null &&
//             matchedRequest.receiptCopyFilePath!.isNotEmpty) {
//           // final bytes = base64Decode(matchedRequest.receiptCopy!);
//           // final tempFile = File('${Directory.systemTemp.path}/$selectedDU.jpg');
//           // tempFile.writeAsBytesSync(bytes);
//           _receiptImages[selectedDU] = [
//             File(matchedRequest.receiptCopyFilePath ?? "")
//           ];
//         }

//         // Nozzle Readings
//         if (matchedRequest.dispensingUnitSales != null) {
//           readingsByUnit.putIfAbsent(selectedDU, () => []);
//           readingsByUnit[selectedDU]!.clear();
//           for (final r in matchedRequest.dispensingUnitSales!) {
//             final fuelType = closingVolumeResponses
//                     .firstWhere(
//                       (c) => c.tankNumbers?.contains(r.nozzleNumber) ?? false,
//                       orElse: () => ClosingVolumeResponses(fuelType: "Fuel"),
//                     )
//                     .fuelType ??
//                 "Fuel";
//             readingsByUnit[selectedDU]!.add(
//               NozzleReadings(
//                 nozzleId: r.nozzleId ?? 0,
//                 nozzleNumber: r.nozzleNumber ?? 0,
//                 openingReading: r.openingNozzleReading ?? 0,
//                 closingReading: r.closingNozzleReading ?? 0,
//                 saleVolume: r.salesVolume ?? 0,
//                 saleAmount: r.salesAmount ?? 0,
//                 fuelType: fuelType ?? "",
//               ),
//             );
//           }
//         }

//         // ✅ Schedule provider update after current frame
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           final fuelRequest = FuelSaleRequests(
//             dispensingUnit: selectedDU,
//             date: matchedRequest.date,
//             time: matchedRequest.time,
//             // receiptCopy: matchedRequest.receiptCopy,
//             nozzleReadings: readingsByUnit[selectedDU] ?? [],
//           );

//           final currentState = ref.read(salesCalculationProvider);
//           final existingList = currentState.fuelSaleRequests ?? [];

//           final idx =
//               existingList.indexWhere((r) => r.dispensingUnit == selectedDU);

//           if (idx >= 0) {
//             final updatedList = [...existingList];
//             updatedList[idx] = fuelRequest;
//             ref
//                 .read(salesCalculationProvider.notifier)
//                 .updateFuelSaleRequests(updatedList);
//           } else {
//             ref
//                 .read(salesCalculationProvider.notifier)
//                 .updateFuelSaleRequests([...existingList, fuelRequest]);
//           }

//           debugPrint("✅ Prefilled & stored in provider for DU: $selectedDU");
//         });
//       }

//       // Mark this DU as prefilled
//       _prefilledTabs.add(selectedDU);
//     }

//     return SingleChildScrollView(
//       child: Column(
//         children: [
//           Container(
//             color: Constant.WHITE_SECONDARY,
//             child: Column(
//               children: [
//                 // ----------------- Image Section -----------------
//                 Container(
//                   margin: const EdgeInsets.all(12.0),
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                   decoration: AppStyles.cardContainerDecoration(context),
//                   child: Column(
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Align(
//                             alignment: Alignment.centerLeft,
//                             child: Text(
//                               "Image",
//                               style: AppStyles.customTextStyle(context,
//                                   Constant.BLACK_PRIMARY, FontWeight.w600, 20),
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () {
//                               _openExcelUploadDialog();
//                             },
//                             icon: SvgPicture.asset(
//                                 ImageAndSvgUtils.DESCRIPTION_SVG),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       DottedBoxCaptureButton(
//                         onPressed: () =>
//                             captureReceipt(selectedDU, data, widget.isEdit),
//                         title: 'Capture/Upload Dispensing Unit Receipt Copy',
//                         buttonText: 'Choose',
//                       ),
//                       const SizedBox(height: 10),
//                       if (_receiptImages.isNotEmpty)
//                         ListView.builder(
//                           shrinkWrap: true,
//                           physics: const NeverScrollableScrollPhysics(),
//                           itemCount: _receiptImages[selectedDU]?.length ?? 0,
//                           itemBuilder: (context, index) {
//                             final imageFile =
//                                 _receiptImages[selectedDU]![index];

//                             return GestureDetector(
//                               onTap: () async {
//                                 if (imageFile != null) {
//                                   NavUtil.navigateToPushScreen(
//                                     context,
//                                     ImagePreviewPage(
//                                       imageUrls: [imageFile],
//                                     ),
//                                   );
//                                 } else {
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                         content: Text('Image not available')),
//                                   );
//                                 }
//                               },
//                               child: Container(
//                                 margin: const EdgeInsets.symmetric(vertical: 6),
//                                 padding: EdgeInsets.only(
//                                     left: Constant.CONTAINER_SIZE_12),
//                                 decoration: BoxDecoration(
//                                   color: Constant.WHITE_SECONDARY,
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     SvgPicture.asset(
//                                         ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Text(
//                                         imageFile.path.split('/').last,
//                                         style: AppStyles.customTextStyle(
//                                           context,
//                                           Constant.BLACK_PRIMARY,
//                                           Constant.FONT_WEIGHT_400,
//                                           Constant.CONTAINER_SIZE_14,
//                                         ),
//                                       ),
//                                     ),
//                                     Utils.buildPopupMenu(
//                                       context: context,
//                                       onRemove: () {
//                                         setState(() {
//                                           _receiptImages[selectedDU]!
//                                               .removeAt(index);
//                                         });
//                                       },
//                                     )
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                     ],
//                   ),
//                 ),

//                 // ----------------- Date & Time Section -----------------
//                 Container(
//                   decoration: AppStyles.cardContainerDecoration(context),
//                   margin: const EdgeInsets.all(12.0),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: CommonDateFieldWidget(
//                             header: "Date*",
//                             errorText: null,
//                             controller: _dateControllers[selectedDU]!,
//                             onTaped: (value) =>
//                                 _selectDateOrTime("Date", selectedDU),
//                             isEditable: true,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: CommonDateFieldWidget(
//                             header: "Time",
//                             errorText: null,
//                             controller: _timeControllers[selectedDU]!,
//                             onTaped: (value) =>
//                                 _selectDateOrTime("Time", selectedDU),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 // ----------------- Sales Volume Section -----------------
//                 Container(
//                   decoration: AppStyles.cardContainerDecoration(context),
//                   margin: const EdgeInsets.all(12.0),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Align(
//                           alignment: Alignment.centerLeft,
//                           child: Text(
//                             "Sales Volume",
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_PRIMARY,
//                                 Constant.FONT_WEIGHT_600,
//                                 Constant.CONTAINER_SIZE_20),
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         ...List.generate(data.length, (index) {
//                           final item = data[index];
//                           final filtered = finalData['nozzles']
//                               .where((nozzle) =>
//                                   nozzle['dispensingUnit'] == selectedDU &&
//                                   nozzle['nozzleId'].toString() ==
//                                       item.nozzleId.toString())
//                               .map((n) => n['cumVolume'].toString())
//                               .toList();

//                           final cumVolume =
//                               filtered.isNotEmpty ? filtered.first : '';
//                           debugPrint(
//                               "🧾 Matched: DU=$selectedDU | Nozzle=${item.nozzleId} | CumVolume=$cumVolume");

//                           return Column(
//                             children: [
//                               widget.isEdit
//                                   ? _buildNozzleSection(
//                                       id: index,
//                                       nozzle: item.nozzleId?.toString() ?? "",
//                                       nozzleNumber:
//                                           item.nozzleId?.toString() ?? "",
//                                       opening: item.openingNozzleReading
//                                               ?.toString() ??
//                                           "",
//                                       dispensingUnit: selectedDU,
//                                       pricePerLiter: item.salesAmount ?? 0.0,
//                                       cumulativeVolume: cumVolume,
//                                     )
//                                   : _buildNozzleSection(
//                                       id: index,
//                                       nozzle: item.nozzleId?.toString() ?? "",
//                                       nozzleNumber:
//                                           item.nozzleNumber?.toString() ?? "",
//                                       opening:
//                                           item.closingReading?.toString() ?? "",
//                                       dispensingUnit:
//                                           item.dispensingUnitId.toString() ??
//                                               "",
//                                       pricePerLiter: item.perLiterPrice ?? 0.0,
//                                       cumulativeVolume: cumVolume,
//                                       fuelType: item.fuelTypeType ?? '',
//                                     ),
//                               const SizedBox(height: 20),
//                               if (index < data.length - 1) const Divider(),
//                             ],
//                           );
//                         }),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNozzleSection({
//     required int id,
//     required String nozzle,
//     required String nozzleNumber,
//     required String opening,
//     required String dispensingUnit,
//     required double pricePerLiter,
//     required String cumulativeVolume,
//     String? fuelType,
//   }) {
//     final nozzleKey = '$dispensingUnit-$nozzle';

//     final existingReading = readingsByUnit[dispensingUnit]?.firstWhere(
//       (r) => r.nozzleId.toString() == nozzle,
//       orElse: () => NozzleReadings(),
//     );

//     final openingController = TextEditingController(
//       text: opening.isNotEmpty
//           ? opening
//           : (existingReading?.openingReading?.toString() ?? ''),
//     );

//     final closingController = TextEditingController(
//       text: cumulativeVolume.isNotEmpty
//           ? cumulativeVolume
//           : (existingReading?.closingReading?.toString() ?? ''),
//     );

//     final volumeController = TextEditingController(
//       text: existingReading?.saleVolume?.toStringAsFixed(2) ?? '',
//     );

//     final amountController = TextEditingController(
//       text: existingReading?.saleAmount?.toStringAsFixed(2) ?? '',
//     );

//     bool isError = false;

//     return StatefulBuilder(
//       builder: (context, setState) {
//         // 🔹 ONLY ADDITION (state persistence)
//         bool isOcrValueSet = ocrAppliedForNozzle[nozzleKey] ?? false;

//         String formatDouble(double value, {int maxDecimal = 3}) {
//           String text = value.toStringAsPrecision(12);
//           if (text.contains('e')) {
//             text = value.toStringAsFixed(maxDecimal);
//           }
//           text = text.replaceAll(RegExp(r'\.?0+$'), '');
//           return text;
//         }

//         Future<void> calculateVolumeAndAmount() async {
//           final open = double.tryParse(openingController.text) ?? 0;
//           final close = double.tryParse(closingController.text) ?? 0;

//           if (close < open) {
//             setState(() {
//               isError = true;
//               volumeController.text = '';
//               amountController.text = '';
//             });
//             return;
//           }

//           final volume = close - open;
//           final amount = volume * pricePerLiter;

//           setState(() {
//             isError = false;
//             volumeController.text = formatDouble(volume, maxDecimal: 3);
//             amountController.text = formatDouble(amount, maxDecimal: 2);
//           });

//           final reading = NozzleReadings(
//             nozzleId: int.tryParse(nozzle) ?? 0,
//             nozzleNumber: int.tryParse(nozzleNumber) ?? 0,
//             openingReading: open,
//             closingReading: close,
//             saleVolume: volume,
//             saleAmount: amount,
//             fuelType: fuelType ?? '',
//           );

//           readingsByUnit.putIfAbsent(dispensingUnit, () => []);
//           final idx = readingsByUnit[dispensingUnit]!
//               .indexWhere((r) => r.nozzleId == reading.nozzleId);

//           if (idx >= 0) {
//             readingsByUnit[dispensingUnit]![idx] = reading;
//           } else {
//             readingsByUnit[dispensingUnit]!.add(reading);
//           }

//           String? base64String;
//           if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
//             final bytes =
//                 await _receiptImages[dispensingUnit]!.first.readAsBytes();
//             base64String = base64Encode(bytes);
//           }

//           final fuelRequest = FuelSaleRequests(
//             id: id,
//             dispensingUnit: dispensingUnit,
//             date: widget.saleDate,
//             time: _timeControllers[dispensingUnit]?.text,
//             receiptCopy: base64String,
//             nozzleReadings: readingsByUnit[dispensingUnit] ?? [],
//           );

//           final currentState = ref.read(salesCalculationProvider);
//           final existingList = currentState.fuelSaleRequests ?? [];

//           final existingIdx = existingList.indexWhere(
//             (req) =>
//                 req.dispensingUnit == dispensingUnit &&
//                 req.date == widget.saleDate,
//           );

//           final List<FuelSaleRequests> updatedList = [...existingList];

//           if (existingIdx >= 0) {
//             updatedList[existingIdx] = fuelRequest;
//           } else {
//             updatedList.add(fuelRequest);
//           }

//           ref
//               .read(salesCalculationProvider.notifier)
//               .updateFuelSaleRequests(updatedList);

//           double totalSaleAmount = 0.0;
//           for (final unit in readingsByUnit.values) {
//             for (final r in unit) {
//               totalSaleAmount += r.saleAmount ?? 0.0;
//             }
//           }
//           ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

//           final Map<String, List<NozzleReadings>> groupedByFuelType = {};

//           for (final request in updatedList) {
//             for (final r in request.nozzleReadings ?? []) {
//               final key = r.fuelType?.trim() ?? 'Unknown';
//               groupedByFuelType.putIfAbsent(key, () => []);
//               groupedByFuelType[key]!.add(r);
//             }
//           }

//           final List<FuelSaleResponses> groupedResponses = [];
//           groupedByFuelType.forEach((fuelType, readings) {
//             double qty = 0;
//             double amt = 0;

//             for (final r in readings) {
//               qty += r.saleVolume ?? 0;
//               amt += r.saleAmount ?? 0;
//             }

//             groupedResponses.add(
//               FuelSaleResponses(
//                 fuelType: fuelType,
//                 quantity: qty,
//                 salesAmount: amt,
//               ),
//             );
//           });

//           ref.read(fuelSaleResponsesProvider.notifier).state = groupedResponses;
//         }

//         /// ✅ OCR FETCH — ONLY ONCE PER NOZZLE (FIX)
//         if (!isOcrValueSet) {
//           final matchedNozzles = finalData['nozzles'].where(
//             (nozzleData) =>
//                 nozzleData['dispensingUnit'] == dispensingUnit &&
//                 nozzleData['nozzleId'].toString() == nozzle,
//           );

//           if (matchedNozzles.isNotEmpty) {
//             final rawValue =
//                 matchedNozzles.first['cumVolume']?.toString() ?? '';
//             if (rawValue.isNotEmpty) {
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 setState(() {
//                   closingController.text = rawValue;
//                   ocrAppliedForNozzle[nozzleKey] = true; // 🔹 ONLY ADDITION
//                 });
//                 calculateVolumeAndAmount();
//               });
//             }
//           }
//         }

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             CommonTextFieldWidget(
//               header: "Dispensing Unit SNo*",
//               controller: TextEditingController(text: dispensingUnit),
//               isReadOnly: true,
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Nozzle*",
//                     controller: TextEditingController(text: nozzleNumber),
//                     isReadOnly: true,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Opening Nozzle Reading",
//                     controller: openingController,
//                     isReadOnly: true,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Closing Nozzle Reading*",
//                     controller: closingController,
//                     isDecimal: true,
//                     onChanged: (_) {
//                       ocrAppliedForNozzle[nozzleKey] = true; // 🔹 ONLY ADDITION
//                       calculateVolumeAndAmount();
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Calculated sales Volume",
//                     controller: volumeController,
//                     isReadOnly: true,
//                   ),
//                 ),
//               ],
//             ),
//             if (isError)
//               Padding(
//                 padding: const EdgeInsets.only(top: 6),
//                 child: Text(
//                   "Closing reading must be greater than opening reading",
//                   style: TextStyle(color: Colors.red.shade700, fontSize: 12),
//                 ),
//               ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Sales Amount",
//                     controller: amountController,
//                     isReadOnly: true,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _updateFuelRequestWithDateTime(String dispensingUnit) {
//     final date = _dateControllers[dispensingUnit]?.text;
//     final time = _timeControllers[dispensingUnit]?.text;
//     final receiptCopy = _receiptImages[dispensingUnit]?.isNotEmpty == true
//         ? base64Encode(_receiptImages[dispensingUnit]!.first.readAsBytesSync())
//         : null;

//     final readings = readingsByUnit[dispensingUnit] ?? [];

//     final fuelRequest = FuelSaleRequests(
//       dispensingUnit: dispensingUnit,
//       date: date,
//       time: time,
//       receiptCopy: receiptCopy,
//       nozzleReadings: readings,
//     );

//     final currentState = ref.read(salesCalculationProvider);
//     final existingList = currentState.fuelSaleRequests ?? [];

//     final idx =
//         existingList.indexWhere((r) => r.dispensingUnit == dispensingUnit);
//     if (idx >= 0) {
//       final updatedList = [...existingList];
//       updatedList[idx] = fuelRequest;
//       ref
//           .read(salesCalculationProvider.notifier)
//           .updateFuelSaleRequests(updatedList);
//       Utils.printLog(
//           "📝 Updated request with Date=$date Time=$time for DU=$dispensingUnit");
//     } else {
//       ref
//           .read(salesCalculationProvider.notifier)
//           .updateFuelSaleRequests([...existingList, fuelRequest]);
//       Utils.printLog(
//           "📝 Created new request with Date=$date Time=$time for DU=$dispensingUnit");
//     }
//   }

//   Future<void> captureReceipt(
//     String selectedDispenseUnit,
//     List<dynamic> data,
//     bool isEdit,
//   ) async {
//     final provider = ref.read(salesCalculationProvider);
//     final fuelSaleRequests = provider.fuelSaleRequests ?? [];
//     final picker = ImagePicker();

//     // Call your Utils.takePicture method
//     Utils.takePicture(
//       context,
//       picker,
//       showDocument: false,
//       (croppedImage) async {
//         if (croppedImage != null) {
//           setState(() {
//             _receiptImages[selectedDispenseUnit] ??= [];
//             _receiptImages[selectedDispenseUnit]!.add(File(croppedImage.path));
//           });

//           await processText(croppedImage.path, selectedDispenseUnit, data,
//               isEdit: isEdit);

//           final matchingRequest = fuelSaleRequests.firstWhere(
//             (req) => req.dispensingUnit == selectedDispenseUnit,
//             orElse: () => FuelSaleRequests(id: 0),
//           );

//           final int id = matchingRequest.id ?? 0;

//           await _updateFuelSaleRequest(
//             id: id,
//             dispensingUnit: selectedDispenseUnit,
//           );
//         } else {
//           Utils.showToasts(
//             "No image captured.",
//             context,
//             ToastGravity.CENTER,
//           );
//         }
//       },
//     );
//   }

//   Future<void> _updateFuelSaleRequest({
//     required int id,
//     required String dispensingUnit,
//   }) async {
//     final currentState = ref.read(salesCalculationProvider);
//     final existingList = currentState.fuelSaleRequests ?? [];

//     final nozzleReadings = readingsByUnit[dispensingUnit] ?? [];

//     String? base64String;
//     if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
//       Uint8List imageBytes =
//           await _receiptImages[dispensingUnit]!.first.readAsBytes();
//       base64String = base64Encode(imageBytes);
//     }

//     final String? date = _dateControllers[dispensingUnit]?.text;
//     final String? time = _timeControllers[dispensingUnit]?.text;

//     final updatedRequest = FuelSaleRequests(
//       id: id,
//       dispensingUnit: dispensingUnit,
//       date: date,
//       time: time,
//       receiptCopy: base64String,
//       nozzleReadings: nozzleReadings,
//     );

//     final updatedList = [...existingList];
//     final existingIdx = updatedList.indexWhere(
//       (req) => req.dispensingUnit == dispensingUnit && req.date == date,
//     );

//     if (existingIdx >= 0) {
//       updatedList[existingIdx] = updatedRequest;
//     } else {
//       updatedList.add(updatedRequest);
//     }

//     ref
//         .read(salesCalculationProvider.notifier)
//         .updateFuelSaleRequests(updatedList);
//   }

//   Future<void> processText(
//     String imagePath,
//     String selectedDispenseUnit,
//     List<dynamic> apiNozzleData, {
//     required bool isEdit,
//   }) async {
//     try {
//       final inputImage = InputImage.fromFilePath(imagePath);
//       final textRecognizer =
//           TextRecognizer(script: TextRecognitionScript.latin);
//       final recognizedText = await textRecognizer.processImage(inputImage);

//       final scannedText = recognizedText.text;
//       final lines = scannedText.split('\n');
//       debugPrint("📄 OCR Raw Text:\n$scannedText");

//       final List<Map<String, String>> detectedNozzleData = [];
//       final Set<String> addedNozzleIds = finalData['nozzles']
//           .map<String>((e) => e['nozzleId'].toString())
//           .toSet();

//       for (int i = 0; i < lines.length; i++) {
//         final originalLine = lines[i];
//         final cleanLine = originalLine.toLowerCase().replaceAll(' ', '');

//         // -----------------------------
//         // Detect Nozzle
//         // -----------------------------
//         final nozzleMatch =
//             RegExp(r'nozzle\s*no?\.?\s*(\d+)', caseSensitive: false)
//                 .firstMatch(cleanLine);

//         if (nozzleMatch != null) {
//           final nozzleNumber = nozzleMatch.group(1)!;
//           String cumVolume = '';

//           // Look ahead for CumVolume
//           for (int j = i + 1; j < lines.length; j++) {
//             final nextLine = lines[j].toLowerCase().replaceAll(' ', '');
//             if (_looksLikeCumVolume(nextLine)) {
//               if (j + 1 < lines.length) {
//                 cumVolume = lines[j + 1]
//                     .replaceAll(RegExp(r'[^\d.]'), ''); // numeric only
//               }
//               break;
//             }

//             // Stop if next nozzle comes before CumVolume
//             if (RegExp(r'nozzle\s*no?\.?\d').hasMatch(nextLine)) break;
//           }

//           if (cumVolume.isNotEmpty) {
//             detectedNozzleData.add({
//               'nozzle': nozzleNumber,
//               'cumVolume': cumVolume,
//             });
//             debugPrint(
//                 "🔹 Detected Nozzle=$nozzleNumber | CumVolume=$cumVolume");
//           }
//         }
//       }

//       // -----------------------------
//       // Add all detected nozzle + CumVolume to finalData
//       // -----------------------------
//       for (var item in detectedNozzleData) {
//         await _addNozzleToFinalData(
//           item['nozzle']!,
//           item['cumVolume']!,
//           selectedDispenseUnit,
//           apiNozzleData,
//           isEdit,
//           addedNozzleIds,
//         );
//       }

//       await textRecognizer.close();
//       setState(() {});
//     } catch (e) {
//       debugPrint("❌ Error processing image: $e");
//       Utils.showToasts(
//         "Error processing receipt image.",
//         context,
//         ToastGravity.CENTER,
//       );
//     }
//   }

// // -----------------------------
// // CumVolume Detection Helper
// // -----------------------------
//   bool _looksLikeCumVolume(String text) {
//     final cleaned = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
//     const targets = ['cumvolume', 'cum ', 'Cumvo lume', 'vtot'];

//     for (final target in targets) {
//       int mismatches = 0;
//       final minLength =
//           cleaned.length < target.length ? cleaned.length : target.length;
//       for (int i = 0; i < minLength; i++) {
//         if (cleaned[i] != target[i]) mismatches++;
//       }
//       if (mismatches <= 2) return true;
//     }
//     return false;
//   }

//   Future<void> _addNozzleToFinalData(
//     String rawNozzle,
//     String cumVolume,
//     String selectedDispenseUnit,
//     List<dynamic> apiNozzleData,
//     bool isEdit,
//     Set<String> addedNozzleIds,
//   ) async {
//     final normalizedNozzle = int.tryParse(rawNozzle);
//     if (normalizedNozzle == null) {
//       debugPrint("❌ Invalid nozzle number: $rawNozzle");
//       return;
//     }

//     // Try to find nozzleId from API if available
//     String? nozzleId;
//     dynamic matched;

//     if (isEdit) {
//       final editData = (apiNozzleData as sales.Data);
//       for (final unit in editData.dispensingUnitSalesDetailResponses ?? []) {
//         if (unit.dispensingUnit?.trim() == selectedDispenseUnit.trim()) {
//           for (final sale in unit.dispensingUnitSales ?? []) {
//             final apiNozzleNum =
//                 int.tryParse(sale.nozzleNumber?.toString() ?? '');
//             if (apiNozzleNum == normalizedNozzle) {
//               matched = sale;
//               nozzleId = sale.nozzleId.toString();
//               break;
//             }
//           }
//         }
//         if (matched != null) break;
//       }
//     } else {
//       matched = (apiNozzleData as List<dispense.Data?>).firstWhereOrNull((n) {
//         final apiNozzleNum = int.tryParse(n?.nozzleNumber?.toString() ?? '');
//         if (n?.dispensingUnitId?.trim() == selectedDispenseUnit.trim() &&
//             apiNozzleNum == normalizedNozzle) {
//           nozzleId = n?.nozzleId.toString();
//           return true;
//         }
//         return false;
//       });
//     }

//     // If no match in API, just generate a temporary nozzleId
//     nozzleId ??= 'temp_${selectedDispenseUnit}_$normalizedNozzle';

//     if (addedNozzleIds.contains(nozzleId)) {
//       debugPrint("⚠️ Duplicate nozzleId=$nozzleId found. Skipping...");
//       return;
//     }

//     // Remove existing entry for this nozzle (if any)
//     finalData['nozzles'].removeWhere((entry) =>
//         entry['dispensingUnit'] == selectedDispenseUnit &&
//         entry['nozzleId'].toString() == nozzleId);

//     // Add detected nozzle + cumVolume
//     finalData['nozzles'].add({
//       'dispensingUnit': selectedDispenseUnit,
//       'nozzleId': nozzleId,
//       'cumVolume': cumVolume,
//     });

//     addedNozzleIds.add(nozzleId ?? "");
//     debugPrint(
//         "✅ Added: DU=$selectedDispenseUnit | Nozzle=$normalizedNozzle | CumVolume=$cumVolume");
//   }

//   bool _looksLikeNozzleId(String line) {
//     Utils.printLog(" line      items nozzle no ::: ${line}");
//     return line.contains('nozzle') &&
//         (line.contains('nol') ||
//             line.contains('no1') ||
//             line.contains('noz') ||
//             RegExp(r'no\d').hasMatch(line));
//   }

//   String getFormattedDate(DateTime date) {
//     final DateFormat formatter = DateFormat('dd-MM-yyyy');
//     return formatter.format(date);
//   }

//   void _openExcelUploadDialog() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       barrierColor: Colors.black54,
//       builder: (_) => FuelInputDialog(
//         fuelType: '',
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Row
//               Row(
//                 children: [
//                   Text(
//                     // 'Instructions',
//                     StringsUtil.INSTRACTION,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w600,
//                       Constant.CONTAINER_SIZE_20,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               _buildInstruction(
//                 context,
//                 'Make sure the receipt is placed flat and well-lit.',
//               ),
//               _buildInstruction(
//                 context,
//                 'Ensure the reading values are clearly visible.',
//               ),
//               _buildInstruction(
//                 context,
//                 'Capture the entire receipt including headers.',
//               ),
//               _buildInstruction(
//                 context,
//                 'Avoid blurry or cropped images.',
//               ),
//               _buildInstruction(
//                 context,
//                 'Use "Choose" to upload if you already have a photo.',
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildInstruction(BuildContext context, String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Text(
//         "* ${text}",
//         style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
//             FontWeight.w400, Constant.CONTAINER_SIZE_16),
//       ),
//     );
//   }

//   Future<void> _selectDateOrTime(String label, String selectedDU) async {
//     DateTime now = DateTime.now();
//     Utils.printLog("Clicked $label for DU=$selectedDU");

//     final lowerLabel = label.toLowerCase();

//     if (lowerLabel == "date") {
//       picker.DatePicker.showDatePicker(
//         context,
//         theme: const picker.DatePickerTheme(containerHeight: 210.0),
//         minTime: DateTime(1900, 1, 1),
//         maxTime: now,
//         showTitleActions: true,
//         onConfirm: (date) {
//           String formattedDate = DateFormat('dd/MM/yyyy').format(date);

//           // 🔍 Compare with widget.selected (your sales date)
//           final String? selectedSaleDate = widget.saleDate;
//           if (selectedSaleDate != null && selectedSaleDate.isNotEmpty) {
//             // normalize both dates to dd/MM/yyyy for comparison
//             final saleDate = selectedSaleDate.trim();
//             if (formattedDate != saleDate) {
//               Utils.showToasts(
//                 "Sales date and receipt date are not matched, please select correct sale date",
//                 context,
//                 ToastGravity.CENTER,
//               );
//               return; // 🚫 stop further processing
//             }
//           }

//           // ✅ If matched, proceed
//           setState(() {
//             _dateControllers[selectedDU]?.text = formattedDate;
//           });

//           // 🔥 Update FuelSaleRequest immediately
//           _updateFuelRequestWithDateTime(selectedDU);
//         },
//         currentTime: now,
//         locale: picker.LocaleType.en,
//       );
//     } else if (lowerLabel == "time") {
//       picker.DatePicker.showTimePicker(
//         context,
//         theme: const picker.DatePickerTheme(containerHeight: 210.0),
//         showTitleActions: true,
//         onConfirm: (time) {
//           String formattedTime = DateFormat('HH:mm:ss').format(time);
//           setState(() {
//             _timeControllers[selectedDU]?.text = formattedTime;
//           });

//           // 🔥 Update FuelSaleRequest immediately
//           _updateFuelRequestWithDateTime(selectedDU);
//         },
//         currentTime: now,
//         locale: picker.LocaleType.en,
//       );
//     }
//   }

//   bool validateAllNozzleReadings({
//     required String dispensingUnit,
//     required List<dynamic> apiNozzleData,
//     required bool isEdit,
//   }) {
//     final currentReadings = readingsByUnit[dispensingUnit] ?? [];

//     // Extract expected nozzleIds for this DU from API
//     final expectedNozzleIds = isEdit
//         ? (apiNozzleData as sales.Data)
//             .dispensingUnitSalesDetailResponses
//             ?.where((unit) => unit.dispensingUnit == dispensingUnit)
//             .expand((unit) => unit.dispensingUnitSales ?? [])
//             .map((e) => e.nozzleId.toString())
//             .toSet()
//         : (apiNozzleData as List<dispense.Data?>)
//             .where((n) =>
//                 n?.dispensingUnitId == dispensingUnit && n?.nozzleId != null)
//             .map((n) => n!.nozzleId.toString())
//             .toSet();

//     final recordedNozzleIds = currentReadings
//         .map((r) => r.nozzleId?.toString())
//         .where((id) => id != null)
//         .toSet();

//     // Validate each nozzle has proper readings
//     for (var r in currentReadings) {
//       if ((r.openingReading ?? 0) <= 0 ||
//           (r.closingReading ?? 0) <= (r.openingReading ?? 0) ||
//           (r.saleVolume ?? 0) <= 0 ||
//           (r.saleAmount ?? 0) <= 0) {
//         return false;
//       }
//     }

//     // Final validation: Are all expected nozzles added?
//     return recordedNozzleIds.containsAll(expectedNozzleIds ?? {});
//   }
// }
import 'dart:math';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:efuelsoft/model/dispensingUnitDetails.dart' as dispense;
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart'
    as sales;

final totalSaleAmountProvider = StateProvider<double>((ref) => 0.0);
final openingBalanceProvider = StateProvider<double>((ref) => 0.0);
final fuelSaleResponsesProvider =
    StateProvider<List<FuelSaleResponses>>((ref) => []);

class CreateFuelsaleData extends ConsumerStatefulWidget {
  const CreateFuelsaleData(
      {super.key,
      required this.isEdit,
      required this.openingBalance,
      required this.saleDate});

  final String? saleDate;
  final bool isEdit;
  final String openingBalance;

  @override
  FuelSalescalculationDetailsState createState() =>
      FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState extends ConsumerState<CreateFuelsaleData>
    with TickerProviderStateMixin {
  late TabController _subTabController;
  final Map<String, bool> ocrAppliedForNozzle = {};
  final List<String> subTabs = [];
  final Map<String, List<NozzleReadings>> readingsByUnit = {};

  final Set<String> _prefilledTabs = {};

  // ✅ FIX 1: Stores derived per-liter price for edit mode
  final Map<String, double> _editNozzlePriceMap = {};

  final Map<String, TextEditingController> _dateControllers = {};
  final Map<String, TextEditingController> _timeControllers = {};
  final Map<String, List<File>> _receiptImages = {};

  int loginUserId = 0;
  int petrolPumpId = 0;
  bool isDataLoaded = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() {
        fetchLoginUserDetails();

        if (widget.isEdit) {
          final cachedData = ref.read(salesCalculationCacheProvider);
          Utils.printLog("Edit Mode - Cached Data: $cachedData");
          Utils.printLog("Edit Mode - Cached Data closingResponses: ${cachedData.closingResponses}");
          ref.read(editfuelsaleCal.notifier).state = true;
          subTabs.addAll(cachedData.unitTabs);

          if (subTabs.isNotEmpty) {
            _subTabController =
                TabController(length: subTabs.length, vsync: this);
            isDataLoaded = true;

            final cachedUnits = cachedData.unitTabs;
            ref.read(dispensingUnitsProvider.notifier).state = [...cachedUnits];

            Utils.printLog("Restored Dispensing Units: $cachedUnits");

            final cachedNozzles = <int>{};

            bool xgFound = false;

            for (var unit in cachedData.unitResponses) {
              Utils.printLog("Unit: ${unit.dispensingUnit}");

              for (var nozzle in unit.dispensingUnitSales ?? []) {
                Utils.printLog(
                  "NozzleId: ${nozzle.nozzleId}, "
                  "NozzleNo: ${nozzle.nozzleNumber}, "
                  "FuelType: ${nozzle.fuelType}",
                );

                if (nozzle.fuelType == "XG") {
                  xgFound = true;
                  Utils.printLog("XG FOUND in Edit Cache (Nozzle ${nozzle.nozzleId})");
                }

                if (nozzle.nozzleId != null) {
                  cachedNozzles.add(nozzle.nozzleId!);
                }
              }
            }

            Utils.printLog(
              xgFound
                  ? "CONFIRMED: XG exists in cachedData"
                  : "XG NOT FOUND in cachedData",
            );

            for (var unit in cachedData.unitResponses) {
              for (var nozzle in unit.dispensingUnitSales ?? []) {
                if (nozzle.nozzleId != null) {
                  final fuelType = nozzle.fuelType;
                  cachedNozzles.add(nozzle.nozzleId!);
                }
              }
            }

            ref.read(nozzleIdsProvider.notifier).state = cachedNozzles.toList();

            Utils.printLog("Restored Nozzle IDs: ${cachedNozzles.toList()}");

            setState(() {});
          }
        } else {
          ref.invalidate(nozzleIdsProvider);
          ref.invalidate(dispensingUnitsProvider);
        }
      });
    });
  }

  @override
  void dispose() {
    if (widget.isEdit && subTabs.isNotEmpty) {
      _subTabController.dispose();
    }
    super.dispose();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  bool isNozzle = false;
  final Map<String, List<File>> receiptImagesByTab = {};

  void initControllersForTab(String tab) {
    _dateControllers.putIfAbsent(tab, () => TextEditingController());
    _timeControllers.putIfAbsent(tab, () => TextEditingController());
    _receiptImages.putIfAbsent(tab, () => <File>[]);
  }

  bool isPrefilled = false;

  final ImagePicker picker1 = ImagePicker();

  Map<String, dynamic> finalData = {
    'date': '',
    'time': '',
    'nozzles': [],
  };

  int nozzleCount = 1;
  String scannedText = '';
  List<Map<String, String>> parsedResults = [];

  bool _isInitialized = false;

  // ✅ FIX 2: Helper to safely derive per-liter price
  double _derivePerLiterPrice({
    required double salesAmount,
    required double salesVolume,
  }) {
    if (salesVolume > 0) return salesAmount / salesVolume;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final cachedData = ref.watch(salesCalculationCacheProvider);

    Utils.printLog("cached data: $cachedData");
    Utils.printLog(
        "isEdit: ${widget.isEdit}, Cached Tabs: ${cachedData.unitTabs}, Cached Responses Count: ${cachedData.unitResponses.length}");

    if (widget.isEdit) {
      return _buildUIFromProvider(
        context,
        cachedData.unitTabs,
        cachedData.unitResponses,
      );
    }
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/dispensing-units?petrolPumpId=$petrolPumpId",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: dispensingUnitList.when(
        data: (response) {
          if (!isDataLoaded && response.data != null && !widget.isEdit) {
            subTabs.addAll(response.data!);
            _subTabController =
                TabController(length: subTabs.length, vsync: this);
            isDataLoaded = true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              final existingUnits = ref.read(dispensingUnitsProvider);
              final updatedUnits = [...existingUnits];

              for (var unit in response.data!) {
                if (!updatedUnits.contains(unit)) {
                  updatedUnits.add(unit);
                }
              }

              ref.read(dispensingUnitsProvider.notifier).state = updatedUnits;
              Utils.printLog("Stored Dispensing Units: $updatedUnits");
            });
          }

          return _buildAPIBasedUI(context);
        },
        loading: () => Center(child: ColorLoader3()),
        error: (err, _) => Center(
          child: Text(
            "$err",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAPIBasedUI(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabBar(subTabs),
          SizedBox(height: Constant.SIZE_05),
          Expanded(
            child: TabBarView(
              controller: _subTabController,
              children: List.generate(subTabs.length, (index) {
                final selectedDU = subTabs[index];
                final params = jsonEncode({
                  'partUrl':
                      "efuel/salesCalculation/listOfNozzles?petrolpumpId=$petrolPumpId&dispensingUnit=$selectedDU&date=${widget.saleDate}",
                });

                final dispensingUnitListDetails =
                    ref.watch(getdispensingUnitDetail(params));

                return dispensingUnitListDetails.when(
                  data: (response) {
                    final data = response.data ?? [];

                    final existingNozzleIds = ref.read(nozzleIdsProvider);
                    final updatedNozzleIds = [...existingNozzleIds];

                    for (var item in data) {
                      if (item.nozzleId != null &&
                          !updatedNozzleIds.contains(item.nozzleId)) {
                        Utils.printLog(" item.nozzleId  ::: ${item.nozzleId}");
                        updatedNozzleIds.add(item.nozzleId!);
                      }
                    }

                    if (data.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        final existingNozzleIds = ref.read(nozzleIdsProvider);
                        final mergedNozzleIds = {
                          ...existingNozzleIds,
                          ...updatedNozzleIds
                        }.toList();

                        ref.read(nozzleIdsProvider.notifier).state =
                            mergedNozzleIds;
                        Utils.printLog("Merged Nozzle IDs: $mergedNozzleIds");
                      });
                    }

                    if (data.isEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            isNozzle = false;
                          });
                        }
                      });

                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          height: Constant.CONATAINER_SIZE_400,
                          child: Center(
                            child: Text(
                              "No nozzle data available.",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    return _buildSalesVolume(data, selectedDU);
                  },
                  loading: () => SizedBox(
                      height: Constant.CONATAINER_SIZE_400,
                      child: Center(child: ColorLoader3())),
                  error: (err, _) => Text('Error loading nozzle data: $err'),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(List<String> tabs) {
    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        dragStartBehavior: DragStartBehavior.start,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TabBar(
              controller: _subTabController,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              indicatorColor: Constant.GREEN_PRIMARY,
              dividerHeight: 0,
              indicatorWeight: 2.5,
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              tabs: List.generate(subTabs.length, (index) {
                final isSelected = _subTabController.index == index;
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
    );
  }

  Widget _buildUIFromProvider(
    BuildContext context,
    List<String> tabs,
    List<sales.DispensingUnitSalesDetailResponses> unitResponses,
  ) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabBar(tabs),
          SizedBox(height: Constant.SIZE_05),
          Expanded(
            child: TabBarView(
              controller: _subTabController,
              children: tabs.map((selectedDU) {
                final matchedUnit = unitResponses.firstWhere(
                  (u) => u.dispensingUnit == selectedDU,
                  orElse: () => sales.DispensingUnitSalesDetailResponses(),
                );

                final nozzleList = matchedUnit.dispensingUnitSales ?? [];

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final existingUnits = ref.read(dispensingUnitsProvider);
                  if (!existingUnits.contains(selectedDU)) {
                    ref.read(dispensingUnitsProvider.notifier).state = [
                      ...existingUnits,
                      selectedDU,
                    ];
                  }

                  for (var n in nozzleList) {
                    if (n.nozzleId != null) {
                      final existingNozzles = ref.read(nozzleIdsProvider);
                      if (!existingNozzles.contains(n.nozzleId)) {
                        ref.read(nozzleIdsProvider.notifier).state = [
                          ...existingNozzles,
                          n.nozzleId!,
                        ];
                      }
                    }
                  }
                });

                return _buildSalesVolume(nozzleList, selectedDU);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesVolume(data, String selectedDU) {
    initControllersForTab(selectedDU);

    if (data.isNotEmpty) {
      setState(() {
        isNozzle = true;
      });
    }

    if (widget.isEdit && !_prefilledTabs.contains(selectedDU)) {
      final closingVolumeResponses = ref
          .read(salesCalculationCacheProvider)
          .closingResponses;

      Utils.printLog(" closingVolumeResponses: $closingVolumeResponses");

      final matchedRequest =
          ref.read(salesCalculationCacheProvider).unitResponses.firstWhere(
                (req) => req.dispensingUnit == selectedDU,
                orElse: () => DispensingUnitSalesDetailResponses(),
              );

      Utils.printLog("matchedRequest: ${jsonEncode(matchedRequest.toJson())}");

      if (matchedRequest != null) {
        _dateControllers[selectedDU]?.text = matchedRequest.date ?? '';
        _timeControllers[selectedDU]?.text = matchedRequest.time ?? '';

        if (matchedRequest.receiptCopyFilePath != null &&
            matchedRequest.receiptCopyFilePath!.isNotEmpty) {
          _receiptImages[selectedDU] = [
            File(matchedRequest.receiptCopyFilePath ?? "")
          ];
        }

        if (matchedRequest.dispensingUnitSales != null) {
          readingsByUnit.putIfAbsent(selectedDU, () => []);
          readingsByUnit[selectedDU]!.clear();
          for (final r in matchedRequest.dispensingUnitSales!) {
            final fuelType = closingVolumeResponses
                    .firstWhere(
                      (c) => c.tankNumbers?.contains(r.nozzleNumber) ?? false,
                      orElse: () => ClosingVolumeResponses(fuelType: "Fuel"),
                    )
                    .fuelType ??
                "Fuel";

            // ✅ FIX 3: Derive per-liter price and store in map
            final salesVol = r.salesVolume ?? 0.0;
            final salesAmt = r.salesAmount ?? 0.0;
            final derivedPricePerLiter =
                (salesVol > 0) ? (salesAmt / salesVol) : 0.0;
            _editNozzlePriceMap['${selectedDU}_${r.nozzleId}'] =
                derivedPricePerLiter;

            readingsByUnit[selectedDU]!.add(
              NozzleReadings(
                nozzleId: r.nozzleId ?? 0,
                nozzleNumber: r.nozzleNumber ?? 0,
                openingReading: r.openingNozzleReading ?? 0,
                closingReading: r.closingNozzleReading ?? 0,
                saleVolume: r.salesVolume ?? 0,
                saleAmount: r.salesAmount ?? 0,
                fuelType: fuelType ?? "",
              ),
            );
          }
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          final fuelRequest = FuelSaleRequests(
            dispensingUnit: selectedDU,
            date: matchedRequest.date,
            time: matchedRequest.time,
            nozzleReadings: readingsByUnit[selectedDU] ?? [],
          );

          final currentState = ref.read(salesCalculationProvider);
          final existingList = currentState.fuelSaleRequests ?? [];

          final idx =
              existingList.indexWhere((r) => r.dispensingUnit == selectedDU);

          if (idx >= 0) {
            final updatedList = [...existingList];
            updatedList[idx] = fuelRequest;
            ref
                .read(salesCalculationProvider.notifier)
                .updateFuelSaleRequests(updatedList);
          } else {
            ref
                .read(salesCalculationProvider.notifier)
                .updateFuelSaleRequests([...existingList, fuelRequest]);
          }

          debugPrint("Prefilled & stored in provider for DU: $selectedDU");
        });
      }

      _prefilledTabs.add(selectedDU);
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                // ----------------- Image Section -----------------
                Container(
                  margin: const EdgeInsets.all(12.0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: AppStyles.cardContainerDecoration(context),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Image",
                              style: AppStyles.customTextStyle(context,
                                  Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              _openExcelUploadDialog();
                            },
                            icon: SvgPicture.asset(
                                ImageAndSvgUtils.DESCRIPTION_SVG),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DottedBoxCaptureButton(
                        onPressed: () =>
                            captureReceipt(selectedDU, data, widget.isEdit),
                        title: 'Capture/Upload Dispensing Unit Receipt Copy',
                        buttonText: 'Choose',
                      ),
                      const SizedBox(height: 10),
                      if (_receiptImages.isNotEmpty)
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _receiptImages[selectedDU]?.length ?? 0,
                          itemBuilder: (context, index) {
                            final imageFile =
                                _receiptImages[selectedDU]![index];

                            return GestureDetector(
                              onTap: () async {
                                if (imageFile != null) {
                                  NavUtil.navigateToPushScreen(
                                    context,
                                    ImagePreviewPage(
                                      imageUrls: [imageFile],
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Image not available')),
                                  );
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: EdgeInsets.only(
                                    left: Constant.CONTAINER_SIZE_12),
                                decoration: BoxDecoration(
                                  color: Constant.WHITE_SECONDARY,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                        ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        imageFile.path.split('/').last,
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    ),
                                    Utils.buildPopupMenu(
                                      context: context,
                                      onRemove: () {
                                        setState(() {
                                          _receiptImages[selectedDU]!
                                              .removeAt(index);
                                        });
                                      },
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),

                // ----------------- Date & Time Section -----------------
                Container(
                  decoration: AppStyles.cardContainerDecoration(context),
                  margin: const EdgeInsets.all(12.0),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: CommonDateFieldWidget(
                            header: "Date*",
                            errorText: null,
                            controller: _dateControllers[selectedDU]!,
                            onTaped: (value) =>
                                _selectDateOrTime("Date", selectedDU),
                            isEditable: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CommonDateFieldWidget(
                            header: "Time",
                            errorText: null,
                            controller: _timeControllers[selectedDU]!,
                            onTaped: (value) =>
                                _selectDateOrTime("Time", selectedDU),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ----------------- Sales Volume Section -----------------
                Container(
                  decoration: AppStyles.cardContainerDecoration(context),
                  margin: const EdgeInsets.all(12.0),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Sales Volume",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(data.length, (index) {
                          final item = data[index];
                          final filtered = finalData['nozzles']
                              .where((nozzle) =>
                                  nozzle['dispensingUnit'] == selectedDU &&
                                  nozzle['nozzleId'].toString() ==
                                      item.nozzleId.toString())
                              .map((n) => n['cumVolume'].toString())
                              .toList();

                          final cumVolume =
                              filtered.isNotEmpty ? filtered.first : '';
                          debugPrint(
                              "Matched: DU=$selectedDU | Nozzle=${item.nozzleId} | CumVolume=$cumVolume");

                          return Column(
                            children: [
                              widget.isEdit
                                  ? _buildNozzleSection(
                                      id: index,
                                      nozzle: item.nozzleId?.toString() ?? "",
                                      // ✅ FIX 4: was item.nozzleId, now item.nozzleNumber
                                      nozzleNumber:
                                          item.nozzleNumber?.toString() ?? "",
                                      opening: item.openingNozzleReading
                                              ?.toString() ??
                                          "",
                                      dispensingUnit: selectedDU,
                                      // ✅ FIX 5: use derived price from map, not salesAmount
                                      pricePerLiter: _editNozzlePriceMap[
                                              '${selectedDU}_${item.nozzleId}'] ??
                                          _derivePerLiterPrice(
                                            salesAmount:
                                                item.salesAmount ?? 0.0,
                                            salesVolume:
                                                item.salesVolume ?? 0.0,
                                          ),
                                      cumulativeVolume: cumVolume,
                                      fuelType: item.fuelType ?? '',
                                    )
                                  : _buildNozzleSection(
                                      id: index,
                                      nozzle: item.nozzleId?.toString() ?? "",
                                      nozzleNumber:
                                          item.nozzleNumber?.toString() ?? "",
                                      opening:
                                          item.closingReading?.toString() ?? "",
                                      dispensingUnit:
                                          item.dispensingUnitId.toString() ??
                                              "",
                                      pricePerLiter: item.perLiterPrice ?? 0.0,
                                      cumulativeVolume: cumVolume,
                                      fuelType: item.fuelTypeType ?? '',
                                    ),
                              const SizedBox(height: 20),
                              if (index < data.length - 1) const Divider(),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNozzleSection({
    required int id,
    required String nozzle,
    required String nozzleNumber,
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume,
    String? fuelType,
  }) {
    final nozzleKey = '$dispensingUnit-$nozzle';

    final existingReading = readingsByUnit[dispensingUnit]?.firstWhere(
      (r) => r.nozzleId.toString() == nozzle,
      orElse: () => NozzleReadings(),
    );

    final openingController = TextEditingController(
      text: opening.isNotEmpty
          ? opening
          : (existingReading?.openingReading?.toString() ?? ''),
    );

    final closingController = TextEditingController(
      text: cumulativeVolume.isNotEmpty
          ? cumulativeVolume
          : (existingReading?.closingReading?.toString() ?? ''),
    );

    final volumeController = TextEditingController(
      text: existingReading?.saleVolume?.toStringAsFixed(2) ?? '',
    );

    final amountController = TextEditingController(
      text: existingReading?.saleAmount?.toStringAsFixed(2) ?? '',
    );

    bool isError = false;

    return StatefulBuilder(
      builder: (context, setState) {
        bool isOcrValueSet = ocrAppliedForNozzle[nozzleKey] ?? false;

        String formatDouble(double value, {int maxDecimal = 3}) {
          String text = value.toStringAsPrecision(12);
          if (text.contains('e')) {
            text = value.toStringAsFixed(maxDecimal);
          }
          text = text.replaceAll(RegExp(r'\.?0+$'), '');
          return text;
        }

        Future<void> calculateVolumeAndAmount() async {
          final open = double.tryParse(openingController.text) ?? 0;
          final close = double.tryParse(closingController.text) ?? 0;

          if (close < open) {
            setState(() {
              isError = true;
              volumeController.text = '';
              amountController.text = '';
            });
            return;
          }

          final volume = close - open;
          final amount = volume * pricePerLiter;

          setState(() {
            isError = false;
            volumeController.text = formatDouble(volume, maxDecimal: 3);
            amountController.text = formatDouble(amount, maxDecimal: 2);
          });

          final reading = NozzleReadings(
            nozzleId: int.tryParse(nozzle) ?? 0,
            nozzleNumber: int.tryParse(nozzleNumber) ?? 0,
            openingReading: open,
            closingReading: close,
            saleVolume: volume,
            saleAmount: amount,
            fuelType: fuelType ?? '',
          );

          readingsByUnit.putIfAbsent(dispensingUnit, () => []);
          final idx = readingsByUnit[dispensingUnit]!
              .indexWhere((r) => r.nozzleId == reading.nozzleId);

          if (idx >= 0) {
            readingsByUnit[dispensingUnit]![idx] = reading;
          } else {
            readingsByUnit[dispensingUnit]!.add(reading);
          }

          String? base64String;
          if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
            final bytes =
                await _receiptImages[dispensingUnit]!.first.readAsBytes();
            base64String = base64Encode(bytes);
          }

          final fuelRequest = FuelSaleRequests(
            id: id,
            dispensingUnit: dispensingUnit,
            date: widget.saleDate,
            time: _timeControllers[dispensingUnit]?.text,
            receiptCopy: base64String,
            nozzleReadings: readingsByUnit[dispensingUnit] ?? [],
          );

          final currentState = ref.read(salesCalculationProvider);
          final existingList = currentState.fuelSaleRequests ?? [];

          final existingIdx = existingList.indexWhere(
            (req) =>
                req.dispensingUnit == dispensingUnit &&
                req.date == widget.saleDate,
          );

          final List<FuelSaleRequests> updatedList = [...existingList];

          if (existingIdx >= 0) {
            updatedList[existingIdx] = fuelRequest;
          } else {
            updatedList.add(fuelRequest);
          }

          ref
              .read(salesCalculationProvider.notifier)
              .updateFuelSaleRequests(updatedList);

          double totalSaleAmount = 0.0;
          for (final unit in readingsByUnit.values) {
            for (final r in unit) {
              totalSaleAmount += r.saleAmount ?? 0.0;
            }
          }
          ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

          final Map<String, List<NozzleReadings>> groupedByFuelType = {};

          for (final request in updatedList) {
            for (final r in request.nozzleReadings ?? []) {
              final key = r.fuelType?.trim() ?? 'Unknown';
              groupedByFuelType.putIfAbsent(key, () => []);
              groupedByFuelType[key]!.add(r);
            }
          }

          final List<FuelSaleResponses> groupedResponses = [];
          groupedByFuelType.forEach((fuelType, readings) {
            double qty = 0;
            double amt = 0;

            for (final r in readings) {
              qty += r.saleVolume ?? 0;
              amt += r.saleAmount ?? 0;
            }

            groupedResponses.add(
              FuelSaleResponses(
                fuelType: fuelType,
                quantity: qty,
                salesAmount: amt,
              ),
            );
          });

          ref.read(fuelSaleResponsesProvider.notifier).state = groupedResponses;
        }

        // OCR FETCH — ONLY ONCE PER NOZZLE
        if (!isOcrValueSet) {
          final matchedNozzles = finalData['nozzles'].where(
            (nozzleData) =>
                nozzleData['dispensingUnit'] == dispensingUnit &&
                nozzleData['nozzleId'].toString() == nozzle,
          );

          if (matchedNozzles.isNotEmpty) {
            final rawValue =
                matchedNozzles.first['cumVolume']?.toString() ?? '';
            if (rawValue.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  closingController.text = rawValue;
                  ocrAppliedForNozzle[nozzleKey] = true;
                });
                calculateVolumeAndAmount();
              });
            }
          } else if (widget.isEdit && closingController.text.isNotEmpty) {
            // ✅ FIX 6: Edit mode — closing is pre-filled but calculation never
            // triggered on load, causing "no nozzle reading found" on submit
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ocrAppliedForNozzle[nozzleKey] = true;
              calculateVolumeAndAmount();
            });
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonTextFieldWidget(
              header: "Dispensing Unit SNo*",
              controller: TextEditingController(text: dispensingUnit),
              isReadOnly: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Nozzle*",
                    controller: TextEditingController(text: nozzleNumber),
                    isReadOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Opening Nozzle Reading",
                    controller: openingController,
                    isReadOnly: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Closing Nozzle Reading*",
                    controller: closingController,
                    isDecimal: true,
                    onChanged: (_) {
                      ocrAppliedForNozzle[nozzleKey] = true;
                      calculateVolumeAndAmount();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Calculated sales Volume",
                    controller: volumeController,
                    isReadOnly: true,
                  ),
                ),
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
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Sales Amount",
                    controller: amountController,
                    isReadOnly: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _updateFuelRequestWithDateTime(String dispensingUnit) {
    final date = _dateControllers[dispensingUnit]?.text;
    final time = _timeControllers[dispensingUnit]?.text;
    final receiptCopy = _receiptImages[dispensingUnit]?.isNotEmpty == true
        ? base64Encode(_receiptImages[dispensingUnit]!.first.readAsBytesSync())
        : null;

    final readings = readingsByUnit[dispensingUnit] ?? [];

    final fuelRequest = FuelSaleRequests(
      dispensingUnit: dispensingUnit,
      date: date,
      time: time,
      receiptCopy: receiptCopy,
      nozzleReadings: readings,
    );

    final currentState = ref.read(salesCalculationProvider);
    final existingList = currentState.fuelSaleRequests ?? [];

    final idx =
        existingList.indexWhere((r) => r.dispensingUnit == dispensingUnit);
    if (idx >= 0) {
      final updatedList = [...existingList];
      updatedList[idx] = fuelRequest;
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests(updatedList);
      Utils.printLog(
          "Updated request with Date=$date Time=$time for DU=$dispensingUnit");
    } else {
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests([...existingList, fuelRequest]);
      Utils.printLog(
          "Created new request with Date=$date Time=$time for DU=$dispensingUnit");
    }
  }

  Future<void> captureReceipt(
    String selectedDispenseUnit,
    List<dynamic> data,
    bool isEdit,
  ) async {
    final provider = ref.read(salesCalculationProvider);
    final fuelSaleRequests = provider.fuelSaleRequests ?? [];
    final picker = ImagePicker();

    Utils.takePicture(
      context,
      picker,
      showDocument: false,
      (croppedImage) async {
        if (croppedImage != null) {
          setState(() {
            _receiptImages[selectedDispenseUnit] ??= [];
            _receiptImages[selectedDispenseUnit]!.add(File(croppedImage.path));
          });

          await processText(croppedImage.path, selectedDispenseUnit, data,
              isEdit: isEdit);

          final matchingRequest = fuelSaleRequests.firstWhere(
            (req) => req.dispensingUnit == selectedDispenseUnit,
            orElse: () => FuelSaleRequests(id: 0),
          );

          final int id = matchingRequest.id ?? 0;

          await _updateFuelSaleRequest(
            id: id,
            dispensingUnit: selectedDispenseUnit,
          );
        } else {
          Utils.showToasts(
            "No image captured.",
            context,
            ToastGravity.CENTER,
          );
        }
      },
    );
  }

  Future<void> _updateFuelSaleRequest({
    required int id,
    required String dispensingUnit,
  }) async {
    final currentState = ref.read(salesCalculationProvider);
    final existingList = currentState.fuelSaleRequests ?? [];

    final nozzleReadings = readingsByUnit[dispensingUnit] ?? [];

    String? base64String;
    if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
      Uint8List imageBytes =
          await _receiptImages[dispensingUnit]!.first.readAsBytes();
      base64String = base64Encode(imageBytes);
    }

    final String? date = _dateControllers[dispensingUnit]?.text;
    final String? time = _timeControllers[dispensingUnit]?.text;

    final updatedRequest = FuelSaleRequests(
      id: id,
      dispensingUnit: dispensingUnit,
      date: date,
      time: time,
      receiptCopy: base64String,
      nozzleReadings: nozzleReadings,
    );

    final updatedList = [...existingList];
    final existingIdx = updatedList.indexWhere(
      (req) => req.dispensingUnit == dispensingUnit && req.date == date,
    );

    if (existingIdx >= 0) {
      updatedList[existingIdx] = updatedRequest;
    } else {
      updatedList.add(updatedRequest);
    }

    ref
        .read(salesCalculationProvider.notifier)
        .updateFuelSaleRequests(updatedList);
  }

  Future<void> processText(
    String imagePath,
    String selectedDispenseUnit,
    List<dynamic> apiNozzleData, {
    required bool isEdit,
  }) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final recognizedText = await textRecognizer.processImage(inputImage);

      final scannedText = recognizedText.text;
      final lines = scannedText.split('\n');
      debugPrint("OCR Raw Text:\n$scannedText");

      final List<Map<String, String>> detectedNozzleData = [];
      final Set<String> addedNozzleIds = finalData['nozzles']
          .map<String>((e) => e['nozzleId'].toString())
          .toSet();

      for (int i = 0; i < lines.length; i++) {
        final originalLine = lines[i];
        final cleanLine = originalLine.toLowerCase().replaceAll(' ', '');

        final nozzleMatch =
            RegExp(r'nozzle\s*no?\.?\s*(\d+)', caseSensitive: false)
                .firstMatch(cleanLine);

        if (nozzleMatch != null) {
          final nozzleNumber = nozzleMatch.group(1)!;
          String cumVolume = '';

          for (int j = i + 1; j < lines.length; j++) {
            final nextLine = lines[j].toLowerCase().replaceAll(' ', '');
            if (_looksLikeCumVolume(nextLine)) {
              if (j + 1 < lines.length) {
                cumVolume = lines[j + 1]
                    .replaceAll(RegExp(r'[^\d.]'), '');
              }
              break;
            }

            if (RegExp(r'nozzle\s*no?\.?\d').hasMatch(nextLine)) break;
          }

          if (cumVolume.isNotEmpty) {
            detectedNozzleData.add({
              'nozzle': nozzleNumber,
              'cumVolume': cumVolume,
            });
            debugPrint("Detected Nozzle=$nozzleNumber | CumVolume=$cumVolume");
          }
        }
      }

      for (var item in detectedNozzleData) {
        await _addNozzleToFinalData(
          item['nozzle']!,
          item['cumVolume']!,
          selectedDispenseUnit,
          apiNozzleData,
          isEdit,
          addedNozzleIds,
        );
      }

      await textRecognizer.close();
      setState(() {});
    } catch (e) {
      debugPrint("Error processing image: $e");
      Utils.showToasts(
        "Error processing receipt image.",
        context,
        ToastGravity.CENTER,
      );
    }
  }

  bool _looksLikeCumVolume(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
    const targets = ['cumvolume', 'cum ', 'Cumvo lume', 'vtot'];

    for (final target in targets) {
      int mismatches = 0;
      final minLength =
          cleaned.length < target.length ? cleaned.length : target.length;
      for (int i = 0; i < minLength; i++) {
        if (cleaned[i] != target[i]) mismatches++;
      }
      if (mismatches <= 2) return true;
    }
    return false;
  }

  Future<void> _addNozzleToFinalData(
    String rawNozzle,
    String cumVolume,
    String selectedDispenseUnit,
    List<dynamic> apiNozzleData,
    bool isEdit,
    Set<String> addedNozzleIds,
  ) async {
    final normalizedNozzle = int.tryParse(rawNozzle);
    if (normalizedNozzle == null) {
      debugPrint("Invalid nozzle number: $rawNozzle");
      return;
    }

    String? nozzleId;
    dynamic matched;

    if (isEdit) {
      final editData = (apiNozzleData as sales.Data);
      for (final unit in editData.dispensingUnitSalesDetailResponses ?? []) {
        if (unit.dispensingUnit?.trim() == selectedDispenseUnit.trim()) {
          for (final sale in unit.dispensingUnitSales ?? []) {
            final apiNozzleNum =
                int.tryParse(sale.nozzleNumber?.toString() ?? '');
            if (apiNozzleNum == normalizedNozzle) {
              matched = sale;
              nozzleId = sale.nozzleId.toString();
              break;
            }
          }
        }
        if (matched != null) break;
      }
    } else {
      matched = (apiNozzleData as List<dispense.Data?>).firstWhereOrNull((n) {
        final apiNozzleNum = int.tryParse(n?.nozzleNumber?.toString() ?? '');
        if (n?.dispensingUnitId?.trim() == selectedDispenseUnit.trim() &&
            apiNozzleNum == normalizedNozzle) {
          nozzleId = n?.nozzleId.toString();
          return true;
        }
        return false;
      });
    }

    nozzleId ??= 'temp_${selectedDispenseUnit}_$normalizedNozzle';

    if (addedNozzleIds.contains(nozzleId)) {
      debugPrint("Duplicate nozzleId=$nozzleId found. Skipping...");
      return;
    }

    finalData['nozzles'].removeWhere((entry) =>
        entry['dispensingUnit'] == selectedDispenseUnit &&
        entry['nozzleId'].toString() == nozzleId);

    finalData['nozzles'].add({
      'dispensingUnit': selectedDispenseUnit,
      'nozzleId': nozzleId,
      'cumVolume': cumVolume,
    });

    addedNozzleIds.add(nozzleId ?? "");
    debugPrint(
        "Added: DU=$selectedDispenseUnit | Nozzle=$normalizedNozzle | CumVolume=$cumVolume");
  }

  bool _looksLikeNozzleId(String line) {
    Utils.printLog(" line      items nozzle no ::: ${line}");
    return line.contains('nozzle') &&
        (line.contains('nol') ||
            line.contains('no1') ||
            line.contains('noz') ||
            RegExp(r'no\d').hasMatch(line));
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  void _openExcelUploadDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => FuelInputDialog(
        fuelType: '',
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    StringsUtil.INSTRACTION,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInstruction(
                context,
                'Make sure the receipt is placed flat and well-lit.',
              ),
              _buildInstruction(
                context,
                'Ensure the reading values are clearly visible.',
              ),
              _buildInstruction(
                context,
                'Capture the entire receipt including headers.',
              ),
              _buildInstruction(
                context,
                'Avoid blurry or cropped images.',
              ),
              _buildInstruction(
                context,
                'Use "Choose" to upload if you already have a photo.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        "* ${text}",
        style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
            FontWeight.w400, Constant.CONTAINER_SIZE_16),
      ),
    );
  }

  Future<void> _selectDateOrTime(String label, String selectedDU) async {
    DateTime now = DateTime.now();
    Utils.printLog("Clicked $label for DU=$selectedDU");

    final lowerLabel = label.toLowerCase();

    if (lowerLabel == "date") {
      picker.DatePicker.showDatePicker(
        context,
        theme: const picker.DatePickerTheme(containerHeight: 210.0),
        minTime: DateTime(1900, 1, 1),
        maxTime: now,
        showTitleActions: true,
        onConfirm: (date) {
          String formattedDate = DateFormat('dd/MM/yyyy').format(date);

          final String? selectedSaleDate = widget.saleDate;
          if (selectedSaleDate != null && selectedSaleDate.isNotEmpty) {
            final saleDate = selectedSaleDate.trim();
            if (formattedDate != saleDate) {
              Utils.showToasts(
                "Sales date and receipt date are not matched, please select correct sale date",
                context,
                ToastGravity.CENTER,
              );
              return;
            }
          }

          setState(() {
            _dateControllers[selectedDU]?.text = formattedDate;
          });

          _updateFuelRequestWithDateTime(selectedDU);
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    } else if (lowerLabel == "time") {
      picker.DatePicker.showTimePicker(
        context,
        theme: const picker.DatePickerTheme(containerHeight: 210.0),
        showTitleActions: true,
        onConfirm: (time) {
          String formattedTime = DateFormat('HH:mm:ss').format(time);
          setState(() {
            _timeControllers[selectedDU]?.text = formattedTime;
          });

          _updateFuelRequestWithDateTime(selectedDU);
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    }
  }

  bool validateAllNozzleReadings({
    required String dispensingUnit,
    required List<dynamic> apiNozzleData,
    required bool isEdit,
  }) {
    final currentReadings = readingsByUnit[dispensingUnit] ?? [];

    final expectedNozzleIds = isEdit
        ? (apiNozzleData as sales.Data)
            .dispensingUnitSalesDetailResponses
            ?.where((unit) => unit.dispensingUnit == dispensingUnit)
            .expand((unit) => unit.dispensingUnitSales ?? [])
            .map((e) => e.nozzleId.toString())
            .toSet()
        : (apiNozzleData as List<dispense.Data?>)
            .where((n) =>
                n?.dispensingUnitId == dispensingUnit && n?.nozzleId != null)
            .map((n) => n!.nozzleId.toString())
            .toSet();

    final recordedNozzleIds = currentReadings
        .map((r) => r.nozzleId?.toString())
        .where((id) => id != null)
        .toSet();

    for (var r in currentReadings) {
      if ((r.openingReading ?? 0) <= 0 ||
          (r.closingReading ?? 0) <= (r.openingReading ?? 0) ||
          (r.saleVolume ?? 0) <= 0 ||
          (r.saleAmount ?? 0) <= 0) {
        return false;
      }
    }

    return recordedNozzleIds.containsAll(expectedNozzleIds ?? {});
  }
}