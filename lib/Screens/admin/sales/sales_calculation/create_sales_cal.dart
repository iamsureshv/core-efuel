
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_fuelSale_data.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_payment_sale_calculation.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';

// import 'package:efuelsoft/model/price_details_model.dart';
// import 'package:efuelsoft/model/success_error_message_model.dart';
// import 'package:efuelsoft/provider/dropdown_notfier.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/network_url.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:fluttertoast/fluttertoast.dart';

// class CreateSalesCalculationPage extends ConsumerStatefulWidget {
//   @override
// _SalesCalculationPageState createState() => _SalesCalculationPageState();
// }

// class _SalesCalculationPageState extends ConsumerState<CreateSalesCalculationPage> with TickerProviderStateMixin {
//   late TabController _mainTabController;
//   late TabController _subTabController;
//   late TextEditingController uomController;
//   String? productCategory;
//   String? productName;
//   String? productType;
//   String? paymentType;
//   final List<String> mainTabs = ["Fuel Sales", "Non-fuel Sales", "Credit", "Expense" , "Payment" ];
//   // final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];

//   @override
//   void initState() {
//     super.initState();
//     _mainTabController = TabController(length: mainTabs.length, vsync: this);
//     // _subTabController = TabController(length: subTabs.length, vsync: this);
//   }

//   @override
//   void dispose() {
//     _mainTabController.dispose();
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
//     return Card(
//       child: ListTile(
//         leading: Icon(Icons.image),
//         title: Text('MG202492432_23322'),
//         trailing: Icon(Icons.upload),
//       ),
//     );
//   }

//   Widget _buildVolumeCard(int nozzle, int opening, int closing, int volume, int amount) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Nozzle : $nozzle'),
//             _buildKeyValueRow('Opening Nozzle Reading', opening.toString()),
//             _buildKeyValueRow('Closing Nozzle Reading', closing.toString()),
//             _buildKeyValueRow('Calculated Sales Volume', volume.toString()),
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
//           Text(key, style: TextStyle(fontSize: 14)),
//           Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildClosingVolume() {
//     return ListView(
//       padding: EdgeInsets.all(16),
//       children: [
//         _buildKeyValueRow('MS', '1,2132'),
//         _buildKeyValueRow('XP 95', '1,1232'),
//         _buildKeyValueRow('HSD', '1,2323'),
//         _buildKeyValueRow('XG', '1,6565'),
//       ],
//     );
//   }

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text('11/10/2024', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24)),
//             Text('Manager Name', style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//           ]),
//           Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//             Text('Opening Balance', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
//             SizedBox(height: Constant.SIZE_06,),
//             Text('30,000', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//           ]),
//         ],
//       ),
//     );
//   }



//  Widget buildDropdownField(BuildContext context,
//       {required String label,
//       required String selectedValue,
//       required String selecedType,
//       required Function(String) onSelected,
//       bool isDisabled = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: isDisabled
//               ? () {
//                   Utils.showToasts("Please select Product Category first.",
//                       context, ToastGravity.CENTER);
//                 }
//               : () {
//                   ref.invalidate(searchQueryProvider);
//                   showModalBottomSheet(
//                     backgroundColor: Constant.WHITE_PRIMARY,
//                     context: context,
//                     isScrollControlled: true,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.vertical(
//                             top: Radius.circular(Constant.CONTAINER_SIZE_16))),
//                     builder: (context) => CommonDropdownBottomSheet(
//                       selectedType: selecedType,
//                       title: label,
//                       onSelected: onSelected,
//                     ),
//                   );
//                 },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: isDisabled ? Colors.grey : const Color(0xFF666666),
//                 width: 0.3,
//               ),
//               color: isDisabled ? Colors.grey[200] : Colors.white,
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedValue.isEmpty ? "Please Select" : selectedValue,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                   ),
//                 ),
//                 Icon(Icons.arrow_drop_down,
//                     color: isDisabled ? Colors.grey : Colors.black),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildTextField(
//       {required String label,
//       required String hintText,
//       required TextEditingController controller}) {
//     bool isNumericField = label == "UOM/Qty*";

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         SizedBox(
//           height: 45,
//           child: TextField(
//             controller: controller,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//             textCapitalization: TextCapitalization.characters,

//             inputFormatters: isNumericField
//                 ? [FilteringTextInputFormatter.digitsOnly]
//                 : [
//                     FilteringTextInputFormatter.deny(
//                         StringsUtil.EMOJI_DENY_REGEX)
//                   ],
//             keyboardType: isNumericField
//                 ? TextInputType.number // Number keyboard for numeric input
//                 : TextInputType.text, // Default keyboard for other inputs
//             decoration: InputDecoration(
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//               hintText: hintText,
//               hintStyle: AppStyles.customTextStyle(
//                 context,
//                 const Color(0xFFC6C6C6),
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//               filled: true,
//               fillColor: Colors.white,
//               // Default Border
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.3,
//                 ),
//               ),

//               // Focused Border (When clicked)
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF007A4D),
//                   width: 1.5,
//                 ),
//               ),

//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.2,
//                 ),
//               ),

//               // Error Border
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 1.5,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }


// void showAddNonFuelBottomSheet(BuildContext context) {
//   String? selectedCategory = "Lubricant";
//   String? selectedBrand;
//   String? selectedType;
//   String? selectedPayment;
//   final qtyController = TextEditingController();
//   final totalController = TextEditingController(text: "Automatically Calculated");
//  double getFuelPrice() {
//     final productPrices = ref.watch(getProductPriceListProvider("Non-Fuel"));

//     if (productCategory == null) return 0.0;

//     return productPrices.maybeWhen(
//       data: (prices) {
//         if (prices.isEmpty) return 0.0;

//         final fuelData = prices.firstWhere(
//           (element) =>
//               element.productCategory == productCategory &&
//               element.productName == productName &&
//               element.productType == productType,
//           orElse: () => PriceDetailsModel(
//               quantity: "1L", productCategory: "", price: "0.0"),
//         );

//         return double.tryParse(fuelData.price.toString()) ?? 0.0;
//       },
//       orElse: () => 0.0,
//     );
//   }
//   double calculateAmount(String qtyText) {
//     double litres = double.tryParse(qtyText) ?? 0.0;
//     double pricePerLitre = getFuelPrice();
//     return litres * pricePerLitre;
//   }

  

//   showModalBottomSheet(
//     context: context,
//     isScrollControlled: true,
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//     ),
//     builder: (context) {
//       return Padding(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//           top: 16,
//           left: 16,
//           right: 16,
//         ),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             return SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 4,
//                     margin: EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[400],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text("Add Non-fuel", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                       IconButton(
//                         icon: Icon(Icons.close),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product Category*",
//                               selectedValue: productCategory ?? "",
//                               selecedType: "product_category",
//                               onSelected: (val) {
//                                 setState(() {
//                                   productCategory = val;
//                                   productName = '';
//                                   productType = '';
//                                 });
//                                 ref.read(dropdownProvider.notifier).updateDropdowns(val);
//                               },
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product Type*",
//                               selectedValue: productType ?? "",
//                               selecedType: "product_type",
//                               onSelected: (val) => setState(() => productType = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 5),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product name*",
//                               selectedValue: productName ?? "",
//                               selecedType: "product_name",
//                               onSelected: (val) => setState(() => productName = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: buildTextField(
//                               controller: qtyController,
//                               label: "UOM/Qty*",
//                               hintText: "Enter Number",
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 5),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Payment Type*",
//                               selectedValue: paymentType ?? "",
//                               selecedType: "paymentType",
//                               onSelected: (val) => setState(() => paymentType = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Amount*",
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     FontWeight.w400,
//                                     Constant.CONTAINER_SIZE_14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 5),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//                                   alignment: Alignment.topLeft,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(6),
//                                     border: Border.all(color: Colors.grey),
//                                     color: Colors.grey[200],
//                                   ),
//                                   child: Text(
//                                     calculateAmount(qtyController.text).toStringAsFixed(2),
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       FontWeight.w400,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 24),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 48,
//                     child: ElevatedButton(
//                       onPressed: () async {



//                         final double? qty = double.tryParse(qtyController.text);

//                         final data = [
//                           {
//                             "productCategory": productCategory ?? "",
//                             "brand": selectedBrand ?? "",
//                             "productType": productType ?? "",
//                             "uomQty": qty ?? 0.0,
//                             "paymentType": paymentType ?? "",
//                             "total": calculateAmount(qtyController.text),
//                           },
//                         ];

//                         try {
//                           final params = {
//                             "jsonData": data,
//                             'url': NetworkUrl.createNonFuelSaleUrl,
//                           };

//                           Utils.printLog("Json Params $params");

//                           final SuccessErrorMessageModel responseData =
//                               await ref.read(creditNonFuelCustomerRequestProvider(params).future);

//                           if (responseData != null) {
//                             String? message = responseData.message?.isNotEmpty == true
//                                 ? responseData.message
//                                 : responseData.error;

//                             if (message != null && message.isNotEmpty) {
//                               WidgetsBinding.instance.addPostFrameCallback((_) {
//                                 Utils.showToasts(message, context, ToastGravity.CENTER);
//                               });
//                             }
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             setState(() {
//                               // handle error or loading state
//                             });
//                           }
//                         }

//                         Navigator.pop(context);
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Constant.GREEN_PRIMARY,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                       ),
//                       child: Text("Add", style: TextStyle(color: Colors.white)),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                 ],
//               ),
//             );
//           },
//         ),
//       );
//     },
//   );
// }





// Widget _buildDropdown(String label, String? selected, List<String> items, Function(String?) onChanged) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(label, style: const TextStyle(fontSize: 13)),
//       const SizedBox(height: 4),
//       DropdownButtonFormField<String>(
//         value: selected,
//         decoration: InputDecoration(
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         icon: const Icon(Icons.keyboard_arrow_down),
//         items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//         onChanged: onChanged,
//       ),
//     ],
//   );
// }

// Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false, bool enabled = true}) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(label, style: const TextStyle(fontSize: 13)),
//       const SizedBox(height: 4),
//       TextFormField(
//         enabled: enabled,
//         controller: controller,
//         keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//         decoration: InputDecoration(
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       ),
//     ],
//   );
// }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
  
//       appBar: CustomAppBar(title: "Create Sales Calculation",   leading: IconButton(
//           onPressed: () =>
//               NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         backgroundColor: Constant.WHITE_SECONDARY,
//       actions: [
//   AnimatedBuilder(
//     animation: _mainTabController,
//     builder: (context, _) {
//       return _mainTabController.index == 1
//           ? IconButton(
//               icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
//               onPressed: () {
//                 // handle plus icon tap here
//                 showAddNonFuelBottomSheet(context);
//               },
//             )
//           : const SizedBox.shrink();
//     },
//   ),
//   SizedBox(width: Constant.SIZE_10),
// ],

//         ),
        
//       body: Column(
//         // crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ======== Main Tabs ========
//           // _buildHeader(),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Container(
//               color: Constant.GREEN_SECONDARY,
//               child: Padding(
//                 padding: const EdgeInsets.all(10.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                 Text("Opening Balance" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
//                 Row(
//                   children: [
//                     SvgPicture.asset("assets/svgs/rupee.svg" , width: 18,height: 18,),SizedBox(width: Constant.CONTAINER_SIZE_10,),
//                     Text("34000", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
//                   ],
//                 ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_10,),
//           Container(
//             color: Colors.white,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8.0),
//               child: TabBar(
//                 controller: _mainTabController,
//                 isScrollable: true,
//                 dividerHeight: 0,
//                 tabAlignment: TabAlignment.start,
//                 indicator: BoxDecoration(
//                   color: Constant.BLACK_SECONDARY, 
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 indicatorSize: TabBarIndicatorSize.tab,
//                 indicatorPadding: EdgeInsets.zero,
//                 labelPadding: EdgeInsets.symmetric(horizontal: 3),
//                 labelColor: Constant.WHITE_PRIMARY,
//                 unselectedLabelColor: Constant.BLACK_SECONDARY,
//                 padding: EdgeInsets.zero,
//                 tabs: mainTabs.map((section) {
//                   return SizedBox(
//                     height: 40,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                           child: Text(
//                             section,
//                             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//           SizedBox(height: 10),
//               Expanded(
//             child: TabBarView(
//               controller: _mainTabController,
//               children: [
//                 CreateFuelsaleData(),
//                 CreateNonFuelDetails(),
//                 CreditDetailsTab(),
//                 FuelAndExpenseScreen(),
//                 SalesPaymentForm(),
//                 // SalesSummaryReporttab(),
             
//               ],
//             ),
//           ),

         
//         ],
//       ),
//     bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Constant.GREEN_PRIMARY,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: Text(
//                   "Continue",
//                   style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                       Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//                 ),
//               ),
//             ),
//           ),
//     );
//   }
// }



// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_fuelSale_data.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_payment_sale_calculation.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';

// import 'package:efuelsoft/model/price_details_model.dart';
// import 'package:efuelsoft/model/success_error_message_model.dart';
// import 'package:efuelsoft/provider/dropdown_notfier.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/network_url.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:fluttertoast/fluttertoast.dart';

// class CreateSalesCalculationPage extends ConsumerStatefulWidget {
//   @override
// _SalesCalculationPageState createState() => _SalesCalculationPageState();
// }

// class _SalesCalculationPageState extends ConsumerState<CreateSalesCalculationPage> with TickerProviderStateMixin {
//   late TabController _mainTabController;
//   late TabController _subTabController;
//   late TextEditingController uomController;
//   String? productCategory;
//   String? productName;
//   String? productType;
//   String? paymentType;
//   final List<String> mainTabs = ["Fuel Sales", "Non-fuel Sales", "Credit", "Expense" , "Payment" ];
//   // final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];

//   @override
//   void initState() {
//     super.initState();
//     _mainTabController = TabController(length: mainTabs.length, vsync: this);
//     // _subTabController = TabController(length: subTabs.length, vsync: this);
//   }

//   @override
//   void dispose() {
//     _mainTabController.dispose();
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
//     return Card(
//       child: ListTile(
//         leading: Icon(Icons.image),
//         title: Text('MG202492432_23322'),
//         trailing: Icon(Icons.upload),
//       ),
//     );
//   }

//   Widget _buildVolumeCard(int nozzle, int opening, int closing, int volume, int amount) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Nozzle : $nozzle'),
//             _buildKeyValueRow('Opening Nozzle Reading', opening.toString()),
//             _buildKeyValueRow('Closing Nozzle Reading', closing.toString()),
//             _buildKeyValueRow('Calculated Sales Volume', volume.toString()),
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
//           Text(key, style: TextStyle(fontSize: 14)),
//           Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildClosingVolume() {
//     return ListView(
//       padding: EdgeInsets.all(16),
//       children: [
//         _buildKeyValueRow('MS', '1,2132'),
//         _buildKeyValueRow('XP 95', '1,1232'),
//         _buildKeyValueRow('HSD', '1,2323'),
//         _buildKeyValueRow('XG', '1,6565'),
//       ],
//     );
//   }

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text('11/10/2024', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24)),
//             Text('Manager Name', style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//           ]),
//           Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//             Text('Opening Balance', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
//             SizedBox(height: Constant.SIZE_06,),
//             Text('30,000', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
//           ]),
//         ],
//       ),
//     );
//   }



//  Widget buildDropdownField(BuildContext context,
//       {required String label,
//       required String selectedValue,
//       required String selecedType,
//       required Function(String) onSelected,
//       bool isDisabled = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: isDisabled
//               ? () {
//                   Utils.showToasts("Please select Product Category first.",
//                       context, ToastGravity.CENTER);
//                 }
//               : () {
//                   ref.invalidate(searchQueryProvider);
//                   showModalBottomSheet(
//                     backgroundColor: Constant.WHITE_PRIMARY,
//                     context: context,
//                     isScrollControlled: true,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.vertical(
//                             top: Radius.circular(Constant.CONTAINER_SIZE_16))),
//                     builder: (context) => CommonDropdownBottomSheet(
//                       selectedType: selecedType,
//                       title: label,
//                       onSelected: onSelected,
//                     ),
//                   );
//                 },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: isDisabled ? Colors.grey : const Color(0xFF666666),
//                 width: 0.3,
//               ),
//               color: isDisabled ? Colors.grey[200] : Colors.white,
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedValue.isEmpty ? "Please Select" : selectedValue,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                   ),
//                 ),
//                 Icon(Icons.arrow_drop_down,
//                     color: isDisabled ? Colors.grey : Colors.black),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildTextField(
//       {required String label,
//       required String hintText,
//       required TextEditingController controller}) {
//     bool isNumericField = label == "UOM/Qty*";

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         SizedBox(
//           height: 45,
//           child: TextField(
//             controller: controller,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//             textCapitalization: TextCapitalization.characters,

//             inputFormatters: isNumericField
//                 ? [FilteringTextInputFormatter.digitsOnly]
//                 : [
//                     FilteringTextInputFormatter.deny(
//                         StringsUtil.EMOJI_DENY_REGEX)
//                   ],
//             keyboardType: isNumericField
//                 ? TextInputType.number // Number keyboard for numeric input
//                 : TextInputType.text, // Default keyboard for other inputs
//             decoration: InputDecoration(
//               contentPadding:
//                   const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//               hintText: hintText,
//               hintStyle: AppStyles.customTextStyle(
//                 context,
//                 const Color(0xFFC6C6C6),
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//               filled: true,
//               fillColor: Colors.white,
//               // Default Border
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.3,
//                 ),
//               ),

//               // Focused Border (When clicked)
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF007A4D),
//                   width: 1.5,
//                 ),
//               ),

//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.2,
//                 ),
//               ),

//               // Error Border
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 1.5,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }


// void showAddNonFuelBottomSheet(BuildContext context) {
//   String? selectedCategory = "Lubricant";
//   String? selectedBrand;
//   String? selectedType;
//   String? selectedPayment;
//   final qtyController = TextEditingController();
//   final totalController = TextEditingController(text: "Automatically Calculated");
//  double getFuelPrice() {
//     final productPrices = ref.watch(getProductPriceListProvider("Non-Fuel"));

//     if (productCategory == null) return 0.0;

//     return productPrices.maybeWhen(
//       data: (prices) {
//         if (prices.isEmpty) return 0.0;

//         final fuelData = prices.firstWhere(
//           (element) =>
//               element.productCategory == productCategory &&
//               element.productName == productName &&
//               element.productType == productType,
//           orElse: () => PriceDetailsModel(
//               quantity: "1L", productCategory: "", price: "0.0"),
//         );

//         return double.tryParse(fuelData.price.toString()) ?? 0.0;
//       },
//       orElse: () => 0.0,
//     );
//   }
//   double calculateAmount(String qtyText) {
//     double litres = double.tryParse(qtyText) ?? 0.0;
//     double pricePerLitre = getFuelPrice();
//     return litres * pricePerLitre;
//   }

  

//   showModalBottomSheet(
//     context: context,
//     isScrollControlled: true,
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//     ),
//     builder: (context) {
//       return Padding(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//           top: 16,
//           left: 16,
//           right: 16,
//         ),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             return SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 4,
//                     margin: EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[400],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text("Add Non-fuel", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                       IconButton(
//                         icon: Icon(Icons.close),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product Category*",
//                               selectedValue: productCategory ?? "",
//                               selecedType: "product_category",
//                               onSelected: (val) {
//                                 setState(() {
//                                   productCategory = val;
//                                   productName = '';
//                                   productType = '';
//                                 });
//                                 ref.read(dropdownProvider.notifier).updateDropdowns(val);
//                               },
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product Type*",
//                               selectedValue: productType ?? "",
//                               selecedType: "product_type",
//                               onSelected: (val) => setState(() => productType = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 5),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Product name*",
//                               selectedValue: productName ?? "",
//                               selecedType: "product_name",
//                               onSelected: (val) => setState(() => productName = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: buildTextField(
//                               controller: qtyController,
//                               label: "UOM/Qty*",
//                               hintText: "Enter Number",
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 5),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: buildDropdownField(
//                               context,
//                               label: "Payment Type*",
//                               selectedValue: paymentType ?? "",
//                               selecedType: "paymentType",
//                               onSelected: (val) => setState(() => paymentType = val),
//                               isDisabled: productCategory == null || productCategory!.isEmpty,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "Amount*",
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     FontWeight.w400,
//                                     Constant.CONTAINER_SIZE_14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 5),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//                                   alignment: Alignment.topLeft,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(6),
//                                     border: Border.all(color: Colors.grey),
//                                     color: Colors.grey[200],
//                                   ),
//                                   child: Text(
//                                     calculateAmount(qtyController.text).toStringAsFixed(2),
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       FontWeight.w400,
//                                       Constant.CONTAINER_SIZE_14,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 24),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 48,
//                     child: ElevatedButton(
//                       onPressed: () async {



//                         final double? qty = double.tryParse(qtyController.text);

//                         final data = [
//                           {
//                             "productCategory": productCategory ?? "",
//                             "brand": selectedBrand ?? "",
//                             "productType": productType ?? "",
//                             "uomQty": qty ?? 0.0,
//                             "paymentType": paymentType ?? "",
//                             "total": calculateAmount(qtyController.text),
//                           },
//                         ];

//                         try {
//                           final params = {
//                             "jsonData": data,
//                             'url': NetworkUrl.createNonFuelSaleUrl,
//                           };

//                           Utils.printLog("Json Params $params");

//                           final SuccessErrorMessageModel responseData =
//                               await ref.read(creditNonFuelCustomerRequestProvider(params).future);

//                           if (responseData != null) {
//                             String? message = responseData.message?.isNotEmpty == true
//                                 ? responseData.message
//                                 : responseData.error;

//                             if (message != null && message.isNotEmpty) {
//                               WidgetsBinding.instance.addPostFrameCallback((_) {
//                                 Utils.showToasts(message, context, ToastGravity.CENTER);
//                               });
//                             }
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             setState(() {
//                               // handle error or loading state
//                             });
//                           }
//                         }

//                         Navigator.pop(context);
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Constant.GREEN_PRIMARY,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                       ),
//                       child: Text("Add", style: TextStyle(color: Colors.white)),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                 ],
//               ),
//             );
//           },
//         ),
//       );
//     },
//   );
// }





// Widget _buildDropdown(String label, String? selected, List<String> items, Function(String?) onChanged) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(label, style: const TextStyle(fontSize: 13)),
//       const SizedBox(height: 4),
//       DropdownButtonFormField<String>(
//         value: selected,
//         decoration: InputDecoration(
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         icon: const Icon(Icons.keyboard_arrow_down),
//         items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//         onChanged: onChanged,
//       ),
//     ],
//   );
// }

// Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false, bool enabled = true}) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(label, style: const TextStyle(fontSize: 13)),
//       const SizedBox(height: 4),
//       TextFormField(
//         enabled: enabled,
//         controller: controller,
//         keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//         decoration: InputDecoration(
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       ),
//     ],
//   );
// }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
  
//       appBar: CustomAppBar(title: "Create Sales Calculation",   leading: IconButton(
//           onPressed: () =>
//               NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         backgroundColor: Constant.WHITE_SECONDARY,
//       actions: [
//   AnimatedBuilder(
//     animation: _mainTabController,
//     builder: (context, _) {
//       return _mainTabController.index == 1
//           ? IconButton(
//               icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
//               onPressed: () {
//                 // handle plus icon tap here
//                 showAddNonFuelBottomSheet(context);
//               },
//             )
//           : const SizedBox.shrink();
//     },
//   ),
//   SizedBox(width: Constant.SIZE_10),
// ],

//         ),
        
//       body: Column(
//         // crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ======== Main Tabs ========
//           // _buildHeader(),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Container(
//               color: Constant.GREEN_SECONDARY,
//               child: Padding(
//                 padding: const EdgeInsets.all(10.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                 Text("Opening Balance" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
//                 Row(
//                   children: [
//                     SvgPicture.asset("assets/svgs/rupee.svg" , width: 18,height: 18,),SizedBox(width: Constant.CONTAINER_SIZE_10,),
//                     Text("34000", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
//                   ],
//                 ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_10,),
//           Container(
//             color: Colors.white,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8.0),
//               child: TabBar(
//                 controller: _mainTabController,
//                 isScrollable: true,
//                 dividerHeight: 0,
//                 tabAlignment: TabAlignment.start,
//                 indicator: BoxDecoration(
//                   color: Constant.BLACK_SECONDARY, 
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 indicatorSize: TabBarIndicatorSize.tab,
//                 indicatorPadding: EdgeInsets.zero,
//                 labelPadding: EdgeInsets.symmetric(horizontal: 3),
//                 labelColor: Constant.WHITE_PRIMARY,
//                 unselectedLabelColor: Constant.BLACK_SECONDARY,
//                 padding: EdgeInsets.zero,
//                 tabs: mainTabs.map((section) {
//                   return SizedBox(
//                     height: 40,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                           child: Text(
//                             section,
//                             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//           SizedBox(height: 10),
//               Expanded(
//             child: TabBarView(
//               controller: _mainTabController,
//               children: [
//                 CreateFuelsaleData(),
//                 CreateNonFuelDetails(),
//                 CreditDetailsTab(),
//                 FuelAndExpenseScreen(),
//                 SalesPaymentForm(),
//                 // SalesSummaryReporttab(),
             
//               ],
//             ),
//           ),

         
//         ],
//       ),
//     bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {},
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Constant.GREEN_PRIMARY,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: Text(
//                   "Continue",
//                   style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                       Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//                 ),
//               ),
//             ),
//           ),
//     );
//   }
// }




import 'package:efuelsoft/Screens/admin/sales/sales_calculation/clossing_volume_bottomsheet.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_fuelSale_data.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_payment_sale_calculation.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/payment_details_tab.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateSalesCalculationPage extends ConsumerStatefulWidget {
  @override
  _SalesCalculationPageState createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState extends ConsumerState<CreateSalesCalculationPage> with TickerProviderStateMixin {
  late TabController _mainTabController;
  int currentTabIndex = 0;
  final ScrollController _scrollController = ScrollController();

  final List<String> mainTabs = ["Fuel Sales", "Non-fuel Sales", "Credit", "Expense", "Payment"];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _mainTabController.addListener(() {
      // Keep current index in sync
      setState(() {
        currentTabIndex = _mainTabController.index;
      });
    });
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // This function will automatically scroll the tabs when a new one is selected.
  void _scrollToSelectedTab() {
    final selectedTabIndex = _mainTabController.index;
    final double offset = selectedTabIndex * 120.0; // Adjust 120.0 based on your tab width
    _scrollController.animateTo(offset,
        duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_mainTabController.index > 0) {
          _mainTabController.animateTo(_mainTabController.index - 1);
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: CustomAppBar(
          title: "Create Sales Calculation",
          leading: IconButton(
            onPressed: () => NavUtil.onBackPressed(context),
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          backgroundColor: Constant.WHITE_SECONDARY,
          actions: [
            AnimatedBuilder(
              animation: _mainTabController,
              builder: (context, _) {
                return _mainTabController.index == 1
                    ? IconButton(
                        icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                        onPressed: () {
                          // Add Non-Fuel logic here
                        },
                      )
                    : const SizedBox.shrink();
              },
            ),
            SizedBox(width: Constant.SIZE_10),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                color: Constant.GREEN_SECONDARY,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Opening Balance",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_14)),
                      Row(
                        children: [
                          SvgPicture.asset("assets/svgs/rupee.svg", width: 18, height: 18),
                          SizedBox(width: Constant.CONTAINER_SIZE_10),
                          Text("34000",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_600,
                                  Constant.CONTAINER_SIZE_20)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            // Scrollable Tabs
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(mainTabs.length, (index) {
                      final isSelected = _mainTabController.index == index;
                      final isClickable = index <= currentTabIndex;

                      return GestureDetector(
                        onTap: () {
                          if (isClickable) {
                            _mainTabController.animateTo(index);
                            _scrollToSelectedTab(); // Scroll to the selected tab
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 4),
                          height: 40,
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? Constant.BLACK_SECONDARY : Colors.white,
                            border: Border.all(
                              width: 1,
                              color: Constant.BLACK_SECONDARY,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              mainTabs[index],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : Constant.BLACK_SECONDARY,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                controller: _mainTabController,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  CreateFuelsaleData(),
                  CreateNonFuelDetails(),
                  CreditDetailsTab(),
                  FuelAndExpenseScreen(),
                  SalesPaymentForm(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final currentIndex = _mainTabController.index;
                final nextIndex = currentIndex + 1;

                if (nextIndex < _mainTabController.length) {
                  setState(() {
                    currentTabIndex = nextIndex;
                  });
                  _mainTabController.animateTo(nextIndex);
                  _scrollToSelectedTab(); // Ensure the new tab is visible
                } else {
                 clossingVolumeBottomSheet();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Continue",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



