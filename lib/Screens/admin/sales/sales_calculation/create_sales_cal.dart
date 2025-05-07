
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_fuelSale_data.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/fuel_salesCalculation_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/nonfuel_saleCalculation_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/payment_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/saleCalculation_details_screen.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/sales_summary_reportTab.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CreateSalesCalculationPage extends ConsumerStatefulWidget {
  @override
_SalesCalculationPageState createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState extends ConsumerState<CreateSalesCalculationPage> with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _subTabController;

  final List<String> mainTabs = ["Fuel Sales", "Non-fuel Sales", "Credit", "Expense" , "Payment" ];
  final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _subTabController = TabController(length: subTabs.length, vsync: this);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _subTabController.dispose();
    super.dispose();
  }

  Widget _buildSalesVolume() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildImageSection(),
          SizedBox(height: 16),
          _buildVolumeCard(1, 1000, 2000, 1000, 10000),
          _buildVolumeCard(2, 1000, 500, 500, 4500),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      child: ListTile(
        leading: Icon(Icons.image),
        title: Text('MG202492432_23322'),
        trailing: Icon(Icons.upload),
      ),
    );
  }

  Widget _buildVolumeCard(int nozzle, int opening, int closing, int volume, int amount) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nozzle : $nozzle'),
            _buildKeyValueRow('Opening Nozzle Reading', opening.toString()),
            _buildKeyValueRow('Closing Nozzle Reading', closing.toString()),
            _buildKeyValueRow('Calculated Sales Volume', volume.toString()),
            _buildKeyValueRow('Total Sales Amount', '₹ $amount'),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: TextStyle(fontSize: 14)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildClosingVolume() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        _buildKeyValueRow('MS', '1,2132'),
        _buildKeyValueRow('XP 95', '1,1232'),
        _buildKeyValueRow('HSD', '1,2323'),
        _buildKeyValueRow('XG', '1,6565'),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('11/10/2024', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24)),
            Text('Manager Name', style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Opening Balance', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14)),
            SizedBox(height: Constant.SIZE_06,),
            Text('30,000', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18)),
          ]),
        ],
      ),
    );
  }

  void showAddNonFuelBottomSheet(BuildContext context) {
  String? selectedCategory = "Lubricant";
  String? selectedBrand;
  String? selectedType;
  String? selectedPayment;
  final qtyController = TextEditingController();
  final totalController = TextEditingController(text: "Automatically Calculated");

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 16,
          left: 16,
          right: 16,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Add Non-fuel", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdown(
                          "Product Category*",
                          selectedCategory,
                          ["Lubricant"],
                          (val) => setState(() => selectedCategory = val),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildDropdown(
                          "Brand*",
                          selectedBrand,
                          ["Please Select", "Motul", "Castrol"],
                          (val) => setState(() => selectedBrand = val),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdown(
                          "Product Type*",
                          selectedType,
                          ["Please Select", "Oil", "Coolant"],
                          (val) => setState(() => selectedType = val),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField("UOM / Qty*", qtyController, isNumber: true),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdown(
                          "Payment Type*",
                          selectedPayment,
                          ["Please Select", "Cash", "UPI", "Card"],
                          (val) => setState(() => selectedPayment = val),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField("Total*", totalController, enabled: false),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async{
                        // Your save logic
                        print("Category: $selectedCategory");
                        print("Brand: $selectedBrand");
                        print("Type: $selectedType");
                        print("Qty: ${qtyController.text}");
                        print("Payment: $selectedPayment");
                        Navigator.pop(context);

final data=[{
  {
    "productCategory": "Beverages",
    "brand": "Coca-Cola",
    "productType": "Soft Drink",
    "uomQty": 2.0,
    "paymentType": "Cash",
    "total": 100.0
  },
}];

                        try {
                  final params = {
                   "jsonData":data,
                 
                    'url':  NetworkUrl.createNonFuelSale,
                  };
                  Utils.printLog("Json Params $params");
                  final SuccessErrorMessageModel responseData;
                 
                    responseData =
                        await ref.read(creditNonFuelCustomerRequestProvider(params).future);
                  

                  if (responseData != null) {
                    String? message = responseData.message?.isNotEmpty == true
                        ? responseData.message
                        : responseData.error;

                    Utils.printLog("Final Message: $message");

                    if (message != null && message.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Utils.showToasts(message, context, ToastGravity.CENTER);
                      
                      });
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    setState(() {
                      // _isLoading = false;
                    });
                  }
                }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Constant.GREEN_PRIMARY,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text("Add", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}


//   void showAddNonFuelDialog(BuildContext context) {
//   String? selectedCategory = "Lubricant";
//   String? selectedBrand;
//   String? selectedType;
//   String? selectedPayment;
//   final qtyController = TextEditingController();
//   final totalController = TextEditingController(text: "Automatically Calculated");

//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (context) {
//       return Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: Dialog(
//           backgroundColor: Constant.WHITE_PRIMARY,
//           insetPadding: EdgeInsets.all(5), // removes default margin from dialog
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           child: StatefulBuilder(
//             builder: (context, setState) {
//               return SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Close and Title Row
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           const Padding(
//                             padding: EdgeInsets.all(16),
//                             child: Text(
//                               "Add Non-fuel",
//                               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.close),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                         ],
//                       ),
                          
//                       const SizedBox(height: 12),
                          
//                       // First Row
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildDropdown(
//                               "Product Category*",
//                               selectedCategory,
//                               ["Lubricant"],
//                               (val) => setState(() => selectedCategory = val),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDropdown(
//                               "Brand*",
//                               selectedBrand,
//                               ["Please Select", "Motul", "Castrol"],
//                               (val) => setState(() => selectedBrand = val),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
                          
//                       // Second Row
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildDropdown(
//                               "Product Type*",
//                               selectedType,
//                               ["Please Select", "Oil", "Coolant"],
//                               (val) => setState(() => selectedType = val),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildTextField("UOM / Qty*", qtyController, isNumber: true),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
                          
//                       // Third Row
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildDropdown(
//                               "Payment Type*",
//                               selectedPayment,
//                               ["Please Select", "Cash", "UPI", "Card"],
//                               (val) => setState(() => selectedPayment = val),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildTextField("Total*", totalController, enabled: false),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
                          
//                       // Add Button
//                       SizedBox(
//                         width: double.infinity,
//                         height: 48,
//                         child: ElevatedButton(
//                           onPressed: () {
//                             // Your save logic
//                             print("Category: $selectedCategory");
//                             print("Brand: $selectedBrand");
//                             print("Type: $selectedType");
//                             print("Qty: ${qtyController.text}");
//                             print("Payment: $selectedPayment");
//                             Navigator.pop(context);
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Constant.GREEN_PRIMARY,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                           ),
//                           child: const Text("Add", style: TextStyle(color: Colors.white)),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       );
//     },
//   );
// }

//   void showAddNonFuelDialog(BuildContext context) {
//   String? selectedCategory = "Lubricant";
//   String? selectedBrand;
//   String? selectedType;
//   String? selectedPayment;
//   final qtyController = TextEditingController();
//   final totalController = TextEditingController(text: "Automatically Calculated");

//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (context) {
//       return Dialog(
//         backgroundColor: Constant.WHITE_PRIMARY,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             return Padding(
//               padding: const EdgeInsets.all(8),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // Close button
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                            const Text(
//                       "Add Non-fuel",
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                         Align(
//                           alignment: Alignment.topRight,
//                           child: IconButton(
//                             icon: const Icon(Icons.close),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                         ),
//                       ],
//                     ),

//                     // Title
                 
//                     const SizedBox(height: 20),

//                     // First Row
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildDropdown(
//                             "Product Category*",
//                             selectedCategory,
//                             ["Lubricant"],
//                             (val) => setState(() => selectedCategory = val),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _buildDropdown(
//                             "Brand*",
//                             selectedBrand,
//                             ["Please Select", "Motul", "Castrol"],
//                             (val) => setState(() => selectedBrand = val),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),

//                     // Second Row
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildDropdown(
//                             "Product Type*",
//                             selectedType,
//                             ["Please Select", "Oil", "Coolant"],
//                             (val) => setState(() => selectedType = val),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _buildTextField("UOM / Qty*", qtyController, isNumber: true),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),

//                     // Third Row
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildDropdown(
//                             "Payment Type*",
//                             selectedPayment,
//                             ["Please Select", "Cash", "UPI", "Card"],
//                             (val) => setState(() => selectedPayment = val),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _buildTextField("Total*", totalController, enabled: false),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 24),

//                     // Add Button
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton(
//                         onPressed: () {
//                           // Your save logic here
//                           print("Category: $selectedCategory");
//                           print("Brand: $selectedBrand");
//                           print("Type: $selectedType");
//                           print("Qty: ${qtyController.text}");
//                           print("Payment: $selectedPayment");
//                           Navigator.pop(context);
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Constant.GREEN_PRIMARY,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         child: const Text("Add", style: TextStyle(color: Colors.white)),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     },
//   );
// }

Widget _buildDropdown(String label, String? selected, List<String> items, Function(String?) onChanged) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13)),
      const SizedBox(height: 4),
      DropdownButtonFormField<String>(
        value: selected,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    ],
  );
}

Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false, bool enabled = true}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13)),
      const SizedBox(height: 4),
      TextFormField(
        enabled: enabled,
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    ],
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
  
      appBar: CustomAppBar(title: "Create Sales Calculation",   leading: IconButton(
          onPressed: () =>
              NavUtil.onBackPressed(context),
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
                // handle plus icon tap here
                showAddNonFuelBottomSheet(context);
              },
            )
          : const SizedBox.shrink();
    },
  ),
  SizedBox(width: Constant.SIZE_10),
],

        ),
        
      body: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======== Main Tabs ========
          // _buildHeader(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              color: Constant.GREEN_SECONDARY,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Text("Opening Balance" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),),
                Row(
                  children: [
                    SvgPicture.asset("assets/svgs/rupee.svg" , width: 18,height: 18,),SizedBox(width: Constant.CONTAINER_SIZE_10,),
                    Text("34000", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
                  ],
                ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10,),
          Container(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TabBar(
                controller: _mainTabController,
                isScrollable: true,
                dividerHeight: 0,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  color: Constant.BLACK_SECONDARY, 
                  borderRadius: BorderRadius.circular(8),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: EdgeInsets.zero,
                labelPadding: EdgeInsets.symmetric(horizontal: 3),
                labelColor: Constant.WHITE_PRIMARY,
                unselectedLabelColor: Constant.BLACK_SECONDARY,
                padding: EdgeInsets.zero,
                tabs: mainTabs.map((section) {
                  return SizedBox(
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text(
                            section,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          SizedBox(height: 10),
              Expanded(
            child: TabBarView(
              controller: _mainTabController,
              children: [
                CreateFuelsaleData(),
                CreateNonFuelDetails(),
                CreditDetailsTab(),
                FuelAndExpenseScreen(),
                PaymentDetailsScreen(),
                // SalesSummaryReporttab(),
             
              ],
            ),
          ),

         
        ],
      ),
   
    );
  }
}
