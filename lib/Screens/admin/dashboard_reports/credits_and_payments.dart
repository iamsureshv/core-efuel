// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/payment_recived_model.dart';
// import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';

// class CreditAndPaymentReportsScreen extends ConsumerStatefulWidget {
//   const CreditAndPaymentReportsScreen({super.key});

//   @override
//   ConsumerState<CreditAndPaymentReportsScreen> createState() =>
//       _CreditAndPaymentReportsScreenState();
// }

// enum CreditTab { credit, payment }

// class _CreditAndPaymentReportsScreenState
//     extends ConsumerState<CreditAndPaymentReportsScreen> {
//   CreditTab selectedCreditTab = CreditTab.credit;
//   String? selectedMonth;
//   String? selectedYear;

//   String? selectedCustomerName;
//   String? selectedCustomerId;
//   bool _isInitialized = false;

//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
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

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }

//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.dboardCreditAndPaymentUrl,
//     });

//     final creditAndPaymentAsyncValue =
//         ref.watch(dashboardCreditAndPaymentProvider(params));

//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: Column(
//         children: [
//           // This stays fixed
//           buildCustomerListDropDown(context),

//           // This expands and scrolls
//           Expanded(
//             child: SingleChildScrollView(
//               child: creditAndPaymentAsyncValue.when(
//                 data: (data) {
//                   return buildMainContainer(context, data);
//                 },
//                 loading: () => Center(child: ColorLoader3()),
//                 error: (_, __) => _buildErrorWidget(context),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget buildCustomerListDropDown(BuildContext context) {
//     var params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.getCreditCustomerUrl
//     });
//     return ref.watch(getCreditCustomerListProvider(params)).when(
//           data: (data) {
//             if (data.isEmpty) {
//               return const Center(child: Text("No Data Available"));
//             }

//             // Create map of name -> id
//             final customerMap = <String, String>{};

//             for (var e in data) {
//               final name = e.customerName?.trim();
//               final id = e.id?.toString();
//               if (name != null && name.isNotEmpty && id != null) {
//                 customerMap[name] = id;
//               }
//             }

//             final customerNames = customerMap.keys.toList();

//             return Container(
//               height: Constant.CONTAINER_SIZE_45,
//               margin: EdgeInsets.only(bottom: Constant.SIZE_10),
//               child: _buildSelectionField(
//                 context: context,
//                 title: "All Customer",
//                 items: customerNames,
//                 selectedValue: selectedCustomerName,
//                 selectedFilter: selectedCustomerName != null,
//                 onItemSelected: (value) {
//                   Utils.printLog("Selected Customer: $value");
//                   setState(() {
//                     selectedCustomerName = value;
//                     selectedCustomerId = customerMap[value];
//                     Utils.printLog("Selected Customer ID: $selectedCustomerId");
//                   });
//                 },
//               ),
//             );
//           },
//           loading: () => Center(child: ColorLoader3()),
//           error: (_, __) => _buildErrorWidget(context),
//         );
//   }

//   Widget buildMainContainer(
//       BuildContext context, DashboardCreditAndPaymentModel data) {
//     final model = data;
//     return Column(
//       children: [
//         Container(
//           decoration: AppStyles.cardContainerDecoration(context),
//           padding: EdgeInsets.all(Constant.SIZE_10),
//           child: Column(
//             children: [
//               SizedBox(height: Constant.SIZE_10),
//               _buildFilterRow(context),
//               SizedBox(height: Constant.CONTAINER_SIZE_16),
//               _buildFuelChartAndList(context, model)
//             ],
//           ),
//         ),
//         SizedBox(height: Constant.CONTAINER_SIZE_16),
//         buildTotalQuantity(context, data),
//         SizedBox(height: Constant.CONTAINER_SIZE_16),
//         Container(
//           decoration: AppStyles.cardContainerDecoration(context),
//           padding: EdgeInsets.all(Constant.SIZE_10),
//           child: Column(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextButton(
//                       onPressed: () {
//                         setState(() => selectedCreditTab = CreditTab.credit);
//                       },
//                       style: TextButton.styleFrom(
//                         backgroundColor: selectedCreditTab == CreditTab.credit
//                             ? Constant.GREEN_PRIMARY
//                             : Constant.transparent,
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(Constant.CONTAINER_SIZE_50),
//                         ),
//                       ),
//                       child: Text(
//                         'Credit Given',
//                         style: AppStyles.customTextStyle(
//                           context,
//                           selectedCreditTab == CreditTab.credit
//                               ? Constant.WHITE_PRIMARY
//                               : Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_500,
//                           Constant.CONTAINER_SIZE_16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: TextButton(
//                       onPressed: () {
//                         setState(() => selectedCreditTab = CreditTab.payment);
//                       },
//                       style: TextButton.styleFrom(
//                         backgroundColor: selectedCreditTab == CreditTab.payment
//                             ? Constant.GREEN_PRIMARY
//                             : Colors.transparent,
//                         shape: RoundedRectangleBorder(
//                           borderRadius:
//                               BorderRadius.circular(Constant.CONTAINER_SIZE_50),
//                         ),
//                       ),
//                       child: Text(
//                         'Payment Received',
//                         style: AppStyles.customTextStyle(
//                           context,
//                           selectedCreditTab == CreditTab.payment
//                               ? Constant.WHITE_PRIMARY
//                               : Constant.BLACK_PRIMARY,
//                           FontWeight.w500,
//                           Constant.CONTAINER_SIZE_16,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: Constant.CONTAINER_SIZE_12),
//               selectedCustomerId != null
//                   ? _buildTransactions()
//                   : buildFilterTransaction(context, data),
//               SizedBox(height: Constant.CONTAINER_SIZE_12),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   dynamic _getTypedModel(dynamic data) {
//     return selectedCreditTab == CreditTab.credit
//         ? data as PaymentReceivedModel
//         : data as AllCreditCustomerTransactionModel;
//   }

//   Widget _buildTransactions() {
//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'customerId': int.tryParse(selectedCustomerId ?? "0"),
//       'partUrl': selectedCreditTab == CreditTab.credit
//           ? NetworkUrl.getGivenCreditUrl
//           : NetworkUrl.getReceivedPaymentUrl,
//     });

//     Utils.printLog("Params $params");

//     final provider = selectedCreditTab == CreditTab.credit
//         ? paymentRecivedProvider
//         : getAllTransactionProvider;

//     final paymentData = ref.watch(provider(params));

//     return paymentData.when(
//       data: (data) {
//         final model = _getTypedModel(data);
//         final rawList = model.paymentReciveList ?? [];

//         if (rawList.isEmpty) {
//           return Center(
//             child: Text(
//               "No transactions available",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//           );
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: rawList.length,
//           separatorBuilder: (_, __) => const DividerWidget(),
//           itemBuilder: (context, index) {
//             final item = rawList[index];

//             return Container(
//               decoration: AppStyles.listCardContainerDecoration(context),
//               child: ListTile(
//                 contentPadding: EdgeInsets.zero,
//                 title: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "₹ ${item.amount?.toStringAsFixed(2) ?? "0.00"}",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                     SizedBox(height: Constant.SIZE_04),
//                     Text(
//                       item.date ?? "N/A",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_400,
//                         Constant.CONTAINER_SIZE_14,
//                       ),
//                     ),
//                   ],
//                 ),
//                 trailing: Text(
//                   item.fullName ?? "",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     Constant.FONT_WEIGHT_400,
//                     Constant.CONTAINER_SIZE_14,
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//       loading: () => Center(child: ColorLoader3()),
//       error: (error, _) => Center(
//         child: Text(
//           "Error loading data",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_20,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildTotalQuantity(BuildContext context, dynamic data) {
//     double credit = 0.0;
//     double payment = 0.0;

//     if (selectedCustomerName != null && selectedCustomerName!.isNotEmpty) {
//       // Filter based on selected customer name
//       final filtered = data.monthWiseRecordsResponses.where((record) =>
//           record.creditCustomerName?.toLowerCase() ==
//           selectedCustomerName!.toLowerCase());

//       // Sum credit and payment for that customer
//       for (final record in filtered) {
//         credit += record.creditAmount ?? 0.0;
//         payment += record.paymentAmount ?? 0.0;
//       }
//     } else {
//       // Show total credit/payment from top-level data
//       credit = data.totalCredit ?? 0.0;
//       payment = data.totalPayment ?? 0.0;
//     }

//     return Row(
//       children: [
//         // CREDIT
//         Expanded(
//           child: Container(
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
//             decoration: BoxDecoration(
//               border: Border.all(color: Constant.GREEN_PRIMARY),
//               borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//             ),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Icon(Icons.circle,
//                         color: Constant.GREEN_PRIMARY,
//                         size: Constant.CONTAINER_SIZE_12),
//                     SizedBox(width: Constant.SIZE_04),
//                     Text(
//                       "Credit Given",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.GREEN_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_12,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: Constant.SIZE_08),
//                 Row(
//                   children: [
//                     SvgPicture.asset(
//                       ImageAndSvgUtils.FUEL_DROP_SVG,
//                       color: Constant.GREEN_PRIMARY,
//                     ),
//                     SizedBox(width: Constant.SIZE_05),
//                     Text(
//                       credit.toStringAsFixed(2),
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.GREEN_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),

//         SizedBox(width: Constant.CONTAINER_SIZE_12),

//         // PAYMENT
//         Expanded(
//           child: Container(
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
//             decoration: BoxDecoration(
//               border: Border.all(color: Constant.BLACK_PRIMARY),
//               borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//             ),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Icon(Icons.circle,
//                         color: Constant.BLACK_PRIMARY,
//                         size: Constant.CONTAINER_SIZE_12),
//                     SizedBox(width: Constant.SIZE_05),
//                     Text(
//                       "Payment Received",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_12,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: Constant.SIZE_08),
//                 Row(
//                   children: [
//                     SvgPicture.asset(
//                       ImageAndSvgUtils.FUEL_DROP_SVG,
//                       color: Constant.BLACK_PRIMARY,
//                     ),
//                     SizedBox(width: Constant.SIZE_05),
//                     Text(
//                       payment.toStringAsFixed(2),
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildFilterRow(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           flex: 2,
//           child: _buildSelectionField(
//             context: context,
//             title: "Month",
//             items: ListUtil.monthList,
//             selectedValue: selectedMonth,
//             selectedFilter: selectedMonth != null,
//             onItemSelected: (value) => setState(() {
//               selectedMonth = value;
//             }),
//           ),
//         ),
//         SizedBox(width: Constant.SIZE_08),
//         Expanded(
//           flex: 2,
//           child: _buildSelectionField(
//             context: context,
//             title: "Year",
//             items: ListUtil.yearList,
//             selectedValue: selectedYear,
//             selectedFilter: selectedYear != null,
//             onItemSelected: (value) => setState(() {
//               selectedYear = value;
//             }),
//           ),
//         ),
//         Expanded(
//           flex: 3,
//           child: Container(),
//         )
//       ],
//     );
//   }

//   Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
//     final monthWiseData = data.monthWiseRecordsResponses ?? [];

//     // Filter by selected customer ID (if selected)
//     final customerFilteredData =
//         selectedCustomerId != null && selectedCustomerId!.isNotEmpty
//             ? monthWiseData
//                 .where((e) => e.creditCustomerName == selectedCustomerName)
//                 .toList()
//             : monthWiseData;

//     // Further filter by month (if selected)
//     final filteredData = selectedMonth != null
//         ? customerFilteredData.where((e) => e.month == selectedMonth).toList()
//         : customerFilteredData;

//     final creditGrouped = <String, double>{};
//     final paymentGrouped = <String, double>{};

//     for (var record in filteredData) {
//       final name = record.month ?? 'Unknown';
//       final credit = record.creditAmount?.toDouble() ?? 0.0;
//       final payment = record.paymentAmount?.toDouble() ?? 0.0;

//       creditGrouped[name] = (creditGrouped[name] ?? 0.0) + credit;
//       paymentGrouped[name] = (paymentGrouped[name] ?? 0.0) + payment;
//     }

//     final months = creditGrouped.keys.toList();
//     final creditData = months.map((m) => creditGrouped[m] ?? 0.0).toList();
//     final paymentData = months.map((m) => paymentGrouped[m] ?? 0.0).toList();

//     final maxYValue = [
//       ...creditData,
//       ...paymentData,
//     ].fold<double>(0.0, (prev, curr) => curr > prev ? curr : prev);

//     final double roundedMaxY = ((maxYValue / 20000).ceil() * 20000).toDouble();

//     return BarChartWithScroll(
//       creditData: creditData,
//       paymentData: paymentData,
//       months: months,
//       maxY: roundedMaxY,
//     );
//   }

//   Widget buildFilterTransaction(BuildContext context, dynamic data) {
//     if (selectedCreditTab == CreditTab.credit) {
//       final creditList = data.creditResponses ?? [];

//       final creditMap = creditList.map<Map<String, String>>((e) {
//         return {
//           "title": e.creditCustomerName?.toString() ?? '',
//           "subtitle": e.creditDate?.toString() ?? '',
//           "amount": e.creditAmount?.toString() ?? '0.0',
//         };
//       }).toList();

//       return _buildTransactionList(context, creditMap);
//     } else {
//       final paymentList = data.paymentDashboardResponses ?? [];

//       final paymentMap = paymentList.map<Map<String, String>>((e) {
//         return {
//           "title": e.creditCustomerName?.toString() ?? '',
//           "subtitle": e.createdDate?.toString() ?? '',
//           "amount": e.paymentAmount?.toString() ?? '0.0',
//         };
//       }).toList();

//       return _buildTransactionList(context, paymentMap);
//     }
//   }

//   Widget _buildTransactionList(
//       BuildContext context, List<Map<String, String>> list) {
//     if (list.isEmpty) {
//       return Center(
//         child: Text(
//           "No records available",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//       );
//     }

//     return ListView.separated(
//       physics: const NeverScrollableScrollPhysics(),
//       shrinkWrap: true,
//       itemCount: list.length,
//       separatorBuilder: (_, __) => const DividerWidget(),
//       itemBuilder: (context, index) {
//         final item = list[index];
//         return Padding(
//           padding: EdgeInsets.symmetric(
//             vertical: Constant.SIZE_04,
//             horizontal: Constant.CONTAINER_SIZE_16,
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   item['title'] ?? '',
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     Constant.FONT_WEIGHT_400,
//                     Constant.CONTAINER_SIZE_14,
//                   ),
//                 ),
//               ),
//               const Text(":"),
//               Expanded(
//                 child: Align(
//                   alignment: Alignment.topRight,
//                   child: Text(
//                     item['amount'] ?? '',
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildErrorWidget(BuildContext context) {
//     return Center(
//       child: Text(
//         "No profit/loss data available.",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           Constant.FONT_WEIGHT_500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ),
//     );
//   }

//   Widget _buildSelectionField({
//     required BuildContext context,
//     required String title,
//     required List<String> items,
//     required String? selectedValue,
//     required bool? selectedFilter,
//     required Function(String) onItemSelected,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         GestureDetector(
//           onTap: () {
//             showSelectionBottomSheet(
//               context: context,
//               title: title,
//               items: items,
//               selectedFilter: selectedFilter,
//               selectedValue: selectedValue,
//               onItemSelected: onItemSelected,
//             );
//           },
//           child: Container(
//             height: 40,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: Constant.BLACK_SECONDARY,
//                 width: 0.3,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(selectedValue ?? title,
//                       style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14),
//                       textAlign: TextAlign.left,
//                       overflow: TextOverflow.ellipsis),
//                 ),
//                 selectedFilter!
//                     ? GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedCustomerName = null;
//                             selectedCustomerId = null;
//                           });
//                         },
//                         child: SizedBox(
//                           height: 10,
//                           width: 10,
//                           child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
//                         ),
//                       )
//                     : GestureDetector(
//                         onTap: () {
//                           showSelectionBottomSheet(
//                             context: context,
//                             title: title,
//                             items: items,
//                             selectedFilter: selectedFilter,
//                             selectedValue: selectedValue,
//                             onItemSelected: onItemSelected,
//                           );
//                         },
//                         child: SizedBox(
//                           height: 10,
//                           width: 10,
//                           child:
//                               SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
//                         ),
//                       )
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // class BarChartWithScroll extends StatefulWidget {
// //   final List<double> creditData;
// //   final List<double> paymentData;
// //   final List<String> months;
// //   final double maxY;

// //   const BarChartWithScroll({
// //     super.key,
// //     required this.creditData,
// //     required this.paymentData,
// //     required this.months,
// //     required this.maxY,
// //   });

// //   @override
// //   State<BarChartWithScroll> createState() => _BarChartWithScrollState();
// // }

// // class _BarChartWithScrollState extends State<BarChartWithScroll> {
// //   final ScrollController _scrollController = ScrollController();
// //   bool _atEnd = false;

// //   void _toggleScroll() {
// //     final double scrollAmount = _scrollController.position.maxScrollExtent;
// //     _scrollController.animateTo(
// //       _atEnd ? 0 : scrollAmount,
// //       duration: const Duration(milliseconds: 500),
// //       curve: Curves.easeInOut,
// //     );
// //     setState(() {
// //       _atEnd = !_atEnd;
// //     });
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final barWidth = Constant.CONTAINER_SIZE_40;

// //     return Column(
// //       mainAxisSize: MainAxisSize.min,
// //       children: [
// //         Row(
// //           crossAxisAlignment: CrossAxisAlignment.center,
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             // Rotated Y-axis label
// //             Container(
// //               height: Constant.CONTAINER_SIZE_200,
// //               alignment: Alignment.center,
// //               child: RotatedBox(
// //                 quarterTurns: 3,
// //                 child: Text(
// //                   'Amount',
// //                   style: AppStyles.customTextStyle(
// //                     context,
// //                     Constant.BLACK_PRIMARY,
// //                     Constant.FONT_WEIGHT_400,
// //                     Constant.CONTAINER_SIZE_14,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //             SizedBox(width: Constant.SIZE_05),

// //             // Horizontal scrollable chart with arrow icon
// //             Expanded(
// //               child: Stack(
// //                 children: [
// //                   SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     controller: _scrollController,
// //                     child: SizedBox(
// //                       width: widget.months.length * barWidth,
// //                       height: Constant.CONTAINER_SIZE_200,
// //                       child: BarChart(
// //                         BarChartData(
// //                           alignment: BarChartAlignment.spaceAround,
// //                           maxY: widget.maxY == 0 ? 10000 : widget.maxY,
// //                           barTouchData: BarTouchData(enabled: false),
// //                           borderData: FlBorderData(show: false),
// //                           gridData: const FlGridData(show: false),
// //                           titlesData: FlTitlesData(
// //                             leftTitles: AxisTitles(
// //                               sideTitles: SideTitles(
// //                                 showTitles: true,
// //                                 reservedSize: 40,
// //                                 interval: 20000,
// //                                 getTitlesWidget: (value, _) {
// //                                   final int intValue = value.toInt();
// //                                   if (intValue % 20000 != 0) return SizedBox();
// //                                   return Text(
// //                                     '${(intValue ~/ 1000)}k',
// //                                     style:
// //                                         TextStyle(fontSize: Constant.SIZE_10),
// //                                   );
// //                                 },
// //                               ),
// //                             ),
// //                             bottomTitles: AxisTitles(
// //                               sideTitles: SideTitles(
// //                                 showTitles: true,
// //                                 getTitlesWidget: (value, _) {
// //                                   if (value.toInt() >= widget.months.length) {
// //                                     return const SizedBox();
// //                                   }
// //                                   return Padding(
// //                                     padding:
// //                                         EdgeInsets.only(top: Constant.SIZE_04),
// //                                     child: Text(
// //                                       widget.months[value.toInt()]
// //                                           .substring(0, 3),
// //                                       style: TextStyle(
// //                                           fontSize: Constant.CONTAINER_SIZE_12),
// //                                     ),
// //                                   );
// //                                 },
// //                               ),
// //                             ),
// //                             rightTitles: const AxisTitles(
// //                                 sideTitles: SideTitles(showTitles: false)),
// //                             topTitles: const AxisTitles(
// //                                 sideTitles: SideTitles(showTitles: false)),
// //                           ),
// //                           barGroups: List.generate(widget.months.length, (i) {
// //                             return BarChartGroupData(x: i, barRods: [
// //                               BarChartRodData(
// //                                 toY: widget.creditData[i],
// //                                 color: Constant.GREEN_PRIMARY,
// //                                 width: Constant.SIZE_10,
// //                                 borderRadius:
// //                                     BorderRadius.circular(Constant.SIZE_04),
// //                               ),
// //                               BarChartRodData(
// //                                 toY: widget.paymentData[i],
// //                                 color: Constant.BLACK_PRIMARY,
// //                                 width: Constant.SIZE_10,
// //                                 borderRadius:
// //                                     BorderRadius.circular(Constant.SIZE_04),
// //                               ),
// //                             ]);
// //                           }),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   // Toggle scroll button
// //                   // Positioned(
// //                   //   right: 0,
// //                   //   top: 0,
// //                   //   bottom: 0,
// //                   //   child: IconButton(
// //                   //     icon:
// //                   //         Icon(_atEnd ? Icons.arrow_back : Icons.arrow_forward),
// //                   //     onPressed: _toggleScroll,
// //                   //   ),
// //                   // ),
// //                   Positioned(
// //                     right: 0,
// //                     top: 0,
// //                     bottom: 0,
// //                     child: GestureDetector(
// //                       onTap: _toggleScroll,
// //                       child: _atEnd
// //                           ? const ShimmerArrows(
// //                               direction: ShimmerArrowDirection.backward)
// //                           : const ShimmerArrows(
// //                               direction: ShimmerArrowDirection.forward),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //         SizedBox(
// //           height: Constant.CONTAINER_SIZE_30,
// //           child: Center(
// //             child: Text(
// //               'Months',
// //               style: AppStyles.customTextStyle(
// //                 context,
// //                 Constant.BLACK_PRIMARY,
// //                 Constant.FONT_WEIGHT_400,
// //                 Constant.CONTAINER_SIZE_14,
// //               ),
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// class BarChartWithScroll extends StatefulWidget {
//   final List<double> creditData;
//   final List<double> paymentData;
//   final List<String> months;
//   final double maxY;

//   const BarChartWithScroll({
//     super.key,
//     required this.creditData,
//     required this.paymentData,
//     required this.months,
//     required this.maxY,
//   });

//   @override
//   State<BarChartWithScroll> createState() => _BarChartWithScrollState();
// }

// class _BarChartWithScrollState extends State<BarChartWithScroll> {
//   final ScrollController _scrollController = ScrollController();
//   bool _atEnd = false;

//   void _toggleScroll() {
//     final double scrollAmount = _scrollController.position.maxScrollExtent;
//     _scrollController.animateTo(
//       _atEnd ? 0 : scrollAmount,
//       duration: const Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//     setState(() {
//       _atEnd = !_atEnd;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     const barWidth = 10.0; // width of each individual bar
//     const groupSpacing = 35.0; // horizontal gap between months
//     final chartWidth = widget.months.length * (barWidth * 2 + groupSpacing);

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Y-axis label
//             Container(
//               height: 200,
//               alignment: Alignment.center,
//               child: RotatedBox(
//                 quarterTurns: 3,
//                 child: Text(
//                   'Amount',
//                   style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 5),

//             // Scrollable chart
//             Expanded(
//               child: Stack(
//                 children: [
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     controller: _scrollController,
//                     child: SizedBox(
//                       width: chartWidth,
//                       height: 200,
//                       child: BarChart(
//                         BarChartData(
//                           alignment: BarChartAlignment.start,
//                           groupsSpace: groupSpacing,
//                           maxY: widget.maxY == 0 ? 10000 : widget.maxY,
//                           barTouchData: BarTouchData(enabled: false),
//                           borderData: FlBorderData(show: false),
//                           gridData: const FlGridData(show: false),
//                           titlesData: FlTitlesData(
//                             leftTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 reservedSize: 40,
//                                 interval: 20000,
//                                 getTitlesWidget: (value, _) {
//                                   final int intValue = value.toInt();
//                                   if (intValue % 20000 != 0) return const SizedBox();
//                                   return Text('${(intValue ~/ 1000)}k',
//                                       style: const TextStyle(fontSize: 10));
//                                 },
//                               ),
//                             ),
//                             bottomTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 getTitlesWidget: (value, _) {
//                                   final index = value.toInt();
//                                   if (index >= widget.months.length) return const SizedBox();
//                                   return Padding(
//                                     padding: const EdgeInsets.only(top: 4),
//                                     child: Text(
//                                       widget.months[index].substring(0, 3),
//                                       style: const TextStyle(fontSize: 12),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                             rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                             topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                           ),
//                           barGroups: List.generate(widget.months.length, (i) {
//                             return BarChartGroupData(
//                               x: i,
//                               barRods: [
//                                 BarChartRodData(
//                                   toY: widget.creditData[i],
//                                   color: Colors.green,
//                                   width: barWidth,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 BarChartRodData(
//                                   toY: widget.paymentData[i],
//                                   color: Colors.black,
//                                   width: barWidth,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                               ],
//                             );
//                           }),
//                         ),
//                       ),
//                     ),
//                   ),
//                   // Scroll toggle arrow
//                   Positioned(
//                     right: 0,
//                     top: 0,
//                     bottom: 0,
//                     child: GestureDetector(
//                       onTap: _toggleScroll,
//                       child: _atEnd
//                           ? const ShimmerArrows(direction: ShimmerArrowDirection.backward)
//                           : const ShimmerArrows(direction: ShimmerArrowDirection.forward),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 30),
//         const Text('Months', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
//       ],
//     );
//   }
// }

import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/payment_recived_model.dart';
import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';

class CreditAndPaymentReportsScreen extends ConsumerStatefulWidget {
  const CreditAndPaymentReportsScreen({super.key});

  @override
  ConsumerState<CreditAndPaymentReportsScreen> createState() =>
      _CreditAndPaymentReportsScreenState();
}

enum CreditTab { credit, payment }

class _CreditAndPaymentReportsScreenState
    extends ConsumerState<CreditAndPaymentReportsScreen> {
  CreditTab selectedCreditTab = CreditTab.credit;
  String? selectedMonth;
  // ✅ Default to current year and current month dynamically
  String? selectedYear = DateTime.now().year.toString();

  String? selectedCustomerName;
  String? selectedCustomerId;
  bool _isInitialized = false;

  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    // ✅ Set current month as default
    int currentMonthIndex = DateTime.now().month - 1;
    selectedMonth = ListUtil.monthList[currentMonthIndex];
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

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.dboardCreditAndPaymentUrl,
      'selectedYear':selectedYear,
    });

    final creditAndPaymentAsyncValue =
        ref.watch(dashboardCreditAndPaymentProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          buildCustomerListDropDown(context),
          Expanded(
            child: SingleChildScrollView(
              child: creditAndPaymentAsyncValue.when(
                data: (data) => buildMainContainer(context, data),
                loading: () => Center(child: ColorLoader3()),
                error: (_, __) => _buildErrorWidget(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCustomerListDropDown(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getCreditCustomerUrl
    });
    return ref.watch(getCreditCustomerListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            final customerMap = <String, String>{};
            for (var e in data) {
              final name = e.customerName?.trim();
              final id = e.id?.toString();
              if (name != null && name.isNotEmpty && id != null) {
                customerMap[name] = id;
              }
            }

            final customerNames = customerMap.keys.toList();

            return Container(
              height: Constant.CONTAINER_SIZE_45,
              margin: EdgeInsets.only(bottom: Constant.SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "All Customer",
                items: customerNames,
                selectedValue: selectedCustomerName,
                selectedFilter: selectedCustomerName != null,
                onItemSelected: (value) {
                  setState(() {
                    selectedCustomerName = value;
                    selectedCustomerId = customerMap[value];
                  });
                },
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (_, __) => _buildErrorWidget(context),
        );
  }

  Widget buildMainContainer(
      BuildContext context, DashboardCreditAndPaymentModel data) {
    return Column(
      children: [
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.SIZE_10),
          child: Column(
            children: [
              SizedBox(height: Constant.SIZE_10),
              _buildFilterRow(context),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildFuelChartAndList(context, data),
            ],
          ),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        buildTotalQuantity(context, data),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
        Container(
          decoration: AppStyles.cardContainerDecoration(context),
          padding: EdgeInsets.all(Constant.SIZE_10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () =>
                          setState(() => selectedCreditTab = CreditTab.credit),
                      style: TextButton.styleFrom(
                        backgroundColor: selectedCreditTab == CreditTab.credit
                            ? Constant.GREEN_PRIMARY
                            : Constant.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                        ),
                      ),
                      child: Text('Credit Given',
                          style: AppStyles.customTextStyle(
                              context,
                              selectedCreditTab == CreditTab.credit
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16)),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () =>
                          setState(() => selectedCreditTab = CreditTab.payment),
                      style: TextButton.styleFrom(
                        backgroundColor: selectedCreditTab == CreditTab.payment
                            ? Constant.GREEN_PRIMARY
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                        ),
                      ),
                      child: Text('Payment Received',
                          style: AppStyles.customTextStyle(
                              context,
                              selectedCreditTab == CreditTab.payment
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              selectedCustomerId != null
                  ? _buildTransactions()
                  : buildFilterTransaction(context, data),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
            ],
          ),
        ),
      ],
    );
  }

  dynamic _getTypedModel(dynamic data) {
    return selectedCreditTab == CreditTab.credit
        ? data as PaymentReceivedModel
        : data as AllCreditCustomerTransactionModel;
  }

  Widget _buildTransactions() {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'customerId': int.tryParse(selectedCustomerId ?? "0"),
      'partUrl': selectedCreditTab == CreditTab.credit
          ? NetworkUrl.getGivenCreditUrl
          : NetworkUrl.getReceivedPaymentUrl,
    });

    final provider = selectedCreditTab == CreditTab.credit
        ? paymentRecivedProvider
        : getAllTransactionProvider;

    final paymentData = ref.watch(provider(params));

    return paymentData.when(
      data: (data) {
        final model = _getTypedModel(data);
        final rawList = model.paymentReciveList ?? [];

        if (rawList.isEmpty) {
          return Center(
            child: Text("No transactions available",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20)),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rawList.length,
          separatorBuilder: (_, __) => const DividerWidget(),
          itemBuilder: (context, index) {
            final item = rawList[index];
            return Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "₹ ${item.amount?.toStringAsFixed(2) ?? "0.00"}",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                    SizedBox(height: Constant.SIZE_04),
                    Text(item.date ?? "N/A",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14)),
                  ],
                ),
                trailing: Text(item.fullName ?? "",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14)),
              ),
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, _) => Center(
        child: Text("Error loading data",
            style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20)),
      ),
    );
  }

  Widget buildTotalQuantity(BuildContext context, dynamic data) {
    double credit = 0.0;
    double payment = 0.0;

    if (selectedCustomerName != null && selectedCustomerName!.isNotEmpty) {
      final filtered = data.monthWiseRecordsResponses.where((record) =>
          record.creditCustomerName?.toLowerCase() ==
          selectedCustomerName!.toLowerCase());
      for (final record in filtered) {
        credit += record.creditAmount ?? 0.0;
        payment += record.paymentAmount ?? 0.0;
      }
    } else {
      credit = data.totalCredit ?? 0.0;
      payment = data.totalPayment ?? 0.0;
    }

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              border: Border.all(color: Constant.GREEN_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        color: Constant.GREEN_PRIMARY,
                        size: Constant.CONTAINER_SIZE_12),
                    SizedBox(width: Constant.SIZE_04),
                    Text("Credit Given",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_12)),
                  ],
                ),
                SizedBox(height: Constant.SIZE_08),
                Row(
                  children: [
                    SvgPicture.asset(ImageAndSvgUtils.FUEL_DROP_SVG,
                        color: Constant.GREEN_PRIMARY),
                    SizedBox(width: Constant.SIZE_05),
                    Text(credit.toStringAsFixed(2),
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_12),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              border: Border.all(color: Constant.BLACK_PRIMARY),
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        color: Constant.BLACK_PRIMARY,
                        size: Constant.CONTAINER_SIZE_12),
                    SizedBox(width: Constant.SIZE_05),
                    Text("Payment Received",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_12)),
                  ],
                ),
                SizedBox(height: Constant.SIZE_08),
                Row(
                  children: [
                    SvgPicture.asset(ImageAndSvgUtils.FUEL_DROP_SVG,
                        color: Constant.BLACK_PRIMARY),
                    SizedBox(width: Constant.SIZE_05),
                    Text(payment.toStringAsFixed(2),
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildSelectionField(
            context: context,
            title: "Month",
            items: ListUtil.monthList,
            selectedValue: selectedMonth,
            selectedFilter: selectedMonth != null,
            onItemSelected: (value) => setState(() => selectedMonth = value),
          ),
        ),
        SizedBox(width: Constant.SIZE_08),
        Expanded(
          flex: 2,
          child: _buildSelectionField(
            context: context,
            title: "Year",
            items: ListUtil.yearList,
            selectedValue: selectedYear,
            selectedFilter: selectedYear != null,
            onItemSelected: (value) => setState(() => selectedYear = value),
          ),
        ),
        Expanded(flex: 3, child: Container()),
      ],
    );
  }

  Widget _buildFuelChartAndList(BuildContext context, dynamic data) {
    final monthWiseData = data.monthWiseRecordsResponses ?? [];

    final customerFilteredData =
        selectedCustomerId != null && selectedCustomerId!.isNotEmpty
            ? monthWiseData
                .where((e) => e.creditCustomerName == selectedCustomerName)
                .toList()
            : monthWiseData;

    final filteredData = selectedMonth != null
        ? customerFilteredData.where((e) => e.month == selectedMonth).toList()
        : customerFilteredData;

    final creditGrouped = <String, double>{};
    final paymentGrouped = <String, double>{};

    for (var record in filteredData) {
      final name = record.month ?? 'Unknown';
      creditGrouped[name] =
          (creditGrouped[name] ?? 0.0) + (record.creditAmount?.toDouble() ?? 0.0);
      paymentGrouped[name] =
          (paymentGrouped[name] ?? 0.0) + (record.paymentAmount?.toDouble() ?? 0.0);
    }

    final months = creditGrouped.keys.toList();
    final creditData = months.map((m) => creditGrouped[m] ?? 0.0).toList();
    final paymentData = months.map((m) => paymentGrouped[m] ?? 0.0).toList();

    final maxYValue = [...creditData, ...paymentData]
        .fold<double>(0.0, (prev, curr) => curr > prev ? curr : prev);

    final double roundedMaxY =
        ((maxYValue / 20000).ceil() * 20000).toDouble();

    return BarChartWithScroll(
      creditData: creditData,
      paymentData: paymentData,
      months: months,
      maxY: roundedMaxY,
    );
  }

  Widget buildFilterTransaction(BuildContext context, dynamic data) {
    if (selectedCreditTab == CreditTab.credit) {
      final creditList = data.creditResponses ?? [];
      final creditMap = creditList.map<Map<String, String>>((e) => {
            "title": e.creditCustomerName?.toString() ?? '',
            "subtitle": e.creditDate?.toString() ?? '',
            "amount": e.creditAmount?.toString() ?? '0.0',
          }).toList();
      return _buildTransactionList(context, creditMap);
    } else {
      final paymentList = data.paymentDashboardResponses ?? [];
      final paymentMap = paymentList.map<Map<String, String>>((e) => {
            "title": e.creditCustomerName?.toString() ?? '',
            "subtitle": e.createdDate?.toString() ?? '',
            "amount": e.paymentAmount?.toString() ?? '0.0',
          }).toList();
      return _buildTransactionList(context, paymentMap);
    }
  }

  Widget _buildTransactionList(
      BuildContext context, List<Map<String, String>> list) {
    if (list.isEmpty) {
      return Center(
        child: Text("No records available",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_14)),
      );
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: list.length,
      separatorBuilder: (_, __) => const DividerWidget(),
      itemBuilder: (context, index) {
        final item = list[index];
        return Padding(
          padding: EdgeInsets.symmetric(
              vertical: Constant.SIZE_04,
              horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(item['title'] ?? '',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14)),
              ),
              const Text(":"),
              Expanded(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Text(item['amount'] ?? '',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text("No profit/loss data available.",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            showSelectionBottomSheet(
              context: context,
              title: title,
              items: items,
              selectedFilter: selectedFilter,
              selectedValue: selectedValue,
              onItemSelected: onItemSelected,
            );
          },
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Constant.BLACK_SECONDARY, width: 0.3),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(selectedValue ?? title,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14),
                      textAlign: TextAlign.left,
                      overflow: TextOverflow.ellipsis),
                ),
                selectedFilter!
                    ? GestureDetector(
                        onTap: () => setState(() {
                          selectedCustomerName = null;
                          selectedCustomerId = null;
                        }),
                        child: SizedBox(
                          height: 10,
                          width: 10,
                          child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                        ),
                      )
                    : GestureDetector(
                        onTap: () {
                          showSelectionBottomSheet(
                            context: context,
                            title: title,
                            items: items,
                            selectedFilter: selectedFilter,
                            selectedValue: selectedValue,
                            onItemSelected: onItemSelected,
                          );
                        },
                        child: SizedBox(
                          height: 10,
                          width: 10,
                          child: SvgPicture.asset(
                              ImageAndSvgUtils.ARROW_DOWN_SVG),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class BarChartWithScroll extends StatefulWidget {
  final List<double> creditData;
  final List<double> paymentData;
  final List<String> months;
  final double maxY;

  const BarChartWithScroll({
    super.key,
    required this.creditData,
    required this.paymentData,
    required this.months,
    required this.maxY,
  });

  @override
  State<BarChartWithScroll> createState() => _BarChartWithScrollState();
}

class _BarChartWithScrollState extends State<BarChartWithScroll> {
  final ScrollController _scrollController = ScrollController();
  bool _atEnd = false;

  void _toggleScroll() {
    final double scrollAmount = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      _atEnd ? 0 : scrollAmount,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    setState(() => _atEnd = !_atEnd);
  }

  @override
  Widget build(BuildContext context) {
    const double barWidth = 10.0;
    const double groupSpacing = 20.0;
    // ✅ Wider per-group width to avoid bars crowding left edge
    const double groupWidth = barWidth * 2 + groupSpacing + 20.0;
    final double chartWidth =
        widget.months.isEmpty ? 200 : widget.months.length * groupWidth;

    // ✅ Calculate a clean interval based on actual maxY
    final double effectiveMaxY = widget.maxY == 0 ? 10000 : widget.maxY;
    final double interval = (effectiveMaxY / 5).ceilToDouble();
    // Round interval to nearest 10000 for clean labels
    final double roundedInterval =
        interval <= 10000 ? 10000 : ((interval / 10000).ceil() * 10000).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Y-axis label
            Container(
              height: 200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'Amount',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
              ),
            ),
            const SizedBox(width: 5),

            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    child: SizedBox(
                      width: chartWidth,
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          // ✅ spaceAround distributes bars evenly, no left crowding
                          alignment: BarChartAlignment.spaceAround,
                          maxY: effectiveMaxY,
                          barTouchData: BarTouchData(enabled: false),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                // ✅ More reserved space so labels don't bleed into bars
                                reservedSize: 48,
                                interval: roundedInterval,
                                getTitlesWidget: (value, _) {
                                  if (value == 0) {
                                    return Text('0',
                                        style: const TextStyle(fontSize: 10));
                                  }
                                  final int intValue = value.toInt();
                                  if (intValue % roundedInterval.toInt() != 0) {
                                    return const SizedBox();
                                  }
                                  // Show as k (thousands) or L (lakhs)
                                  String label;
                                  if (intValue >= 100000) {
                                    label =
                                        '${(intValue / 100000).toStringAsFixed(1)}L';
                                  } else {
                                    label = '${(intValue ~/ 1000)}k';
                                  }
                                  return Text(label,
                                      style: const TextStyle(fontSize: 10));
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, _) {
                                  final index = value.toInt();
                                  if (index < 0 ||
                                      index >= widget.months.length) {
                                    return const SizedBox();
                                  }
                                  final month = widget.months[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      month.length >= 3
                                          ? month.substring(0, 3)
                                          : month,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: List.generate(widget.months.length, (i) {
                            return BarChartGroupData(
                              x: i,
                              // ✅ Small barsSpace between the two rods in a group
                              barsSpace: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: widget.creditData[i],
                                  color: Colors.green,
                                  width: barWidth,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                BarChartRodData(
                                  toY: widget.paymentData[i],
                                  color: Colors.black,
                                  width: barWidth,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                  // Scroll arrow
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _toggleScroll,
                      child: _atEnd
                          ? const ShimmerArrows(
                              direction: ShimmerArrowDirection.backward)
                          : const ShimmerArrows(
                              direction: ShimmerArrowDirection.forward),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const Text(
          'Months',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}

// class BarChartWithScroll extends StatefulWidget {
//   final List<double> creditData;
//   final List<double> paymentData;
//   final List<String> months;
//   final double maxY;

//   const BarChartWithScroll({
//     super.key,
//     required this.creditData,
//     required this.paymentData,
//     required this.months,
//     required this.maxY,
//   });

//   @override
//   State<BarChartWithScroll> createState() => _BarChartWithScrollState();
// }

// class _BarChartWithScrollState extends State<BarChartWithScroll> {
//   final ScrollController _scrollController = ScrollController();
//   bool _atEnd = false;

//   void _toggleScroll() {
//     final double scrollAmount = _scrollController.position.maxScrollExtent;
//     _scrollController.animateTo(
//       _atEnd ? 0 : scrollAmount,
//       duration: const Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//     setState(() => _atEnd = !_atEnd);
//   }

//   @override
//   Widget build(BuildContext context) {
//     const barWidth = 10.0;
//     const groupSpacing = 35.0;
//     final chartWidth =
//         widget.months.length * (barWidth * 2 + groupSpacing);

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               height: 200,
//               alignment: Alignment.center,
//               child: RotatedBox(
//                 quarterTurns: 3,
//                 child: Text('Amount',
//                     style:
//                         TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
//               ),
//             ),
//             const SizedBox(width: 5),
//             Expanded(
//               child: Stack(
//                 children: [
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     controller: _scrollController,
//                     child: SizedBox(
//                       width: chartWidth,
//                       height: 200,
//                       child: BarChart(
//                         BarChartData(
//                           alignment: BarChartAlignment.start,
//                           groupsSpace: groupSpacing,
//                           maxY: widget.maxY == 0 ? 10000 : widget.maxY,
//                           barTouchData: BarTouchData(enabled: false),
//                           borderData: FlBorderData(show: false),
//                           gridData: const FlGridData(show: false),
//                           titlesData: FlTitlesData(
//                             leftTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 reservedSize: 40,
//                                 interval: 20000,
//                                 getTitlesWidget: (value, _) {
//                                   final int intValue = value.toInt();
//                                   if (intValue % 20000 != 0)
//                                     return const SizedBox();
//                                   return Text('${(intValue ~/ 1000)}k',
//                                       style: const TextStyle(fontSize: 10));
//                                 },
//                               ),
//                             ),
//                             bottomTitles: AxisTitles(
//                               sideTitles: SideTitles(
//                                 showTitles: true,
//                                 getTitlesWidget: (value, _) {
//                                   final index = value.toInt();
//                                   if (index >= widget.months.length)
//                                     return const SizedBox();
//                                   return Padding(
//                                     padding: const EdgeInsets.only(top: 4),
//                                     child: Text(
//                                       widget.months[index].substring(0, 3),
//                                       style: const TextStyle(fontSize: 12),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                             rightTitles: const AxisTitles(
//                                 sideTitles: SideTitles(showTitles: false)),
//                             topTitles: const AxisTitles(
//                                 sideTitles: SideTitles(showTitles: false)),
//                           ),
//                           barGroups:
//                               List.generate(widget.months.length, (i) {
//                             return BarChartGroupData(
//                               x: i,
//                               barRods: [
//                                 BarChartRodData(
//                                   toY: widget.creditData[i],
//                                   color: Colors.green,
//                                   width: barWidth,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 BarChartRodData(
//                                   toY: widget.paymentData[i],
//                                   color: Colors.black,
//                                   width: barWidth,
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                               ],
//                             );
//                           }),
//                         ),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     right: 0,
//                     top: 0,
//                     bottom: 0,
//                     child: GestureDetector(
//                       onTap: _toggleScroll,
//                       child: _atEnd
//                           ? const ShimmerArrows(
//                               direction: ShimmerArrowDirection.backward)
//                           : const ShimmerArrows(
//                               direction: ShimmerArrowDirection.forward),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 30),
//         const Text('Months',
//             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400)),
//       ],
//     );
//   }
// }