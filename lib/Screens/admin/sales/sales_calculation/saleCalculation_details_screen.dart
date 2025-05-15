// import 'package:flutter/material.dart';

// class SalesCalculationDetailsPage extends StatefulWidget {
//   @override
//   _SalesCalculationDetailsPageState createState() => _SalesCalculationDetailsPageState();
// }

// class _SalesCalculationDetailsPageState extends State<SalesCalculationDetailsPage> with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   int selectedMeterIndex = 0;
//   List<String> meters = ['3453456', '3453455'];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Sales Calculation Details'),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {},
//         ),
//       ),
//       body: Column(
//         children: [
//           _buildHeader(),
//           _buildTabs(),
//           _buildMeterTabs(),
//           Expanded(child: _buildTabContent()),
//           _buildClosingBalance(),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text('11/10/2024', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             Text('Manager Name', style: TextStyle(fontSize: 14)),
//           ]),
//           Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//             Text('Opening Balance', style: TextStyle(fontSize: 14)),
//             Text('30,000', style: TextStyle(fontWeight: FontWeight.bold)),
//           ]),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabs() {
//     return TabBar(
//       controller: _tabController,
//       labelColor: Colors.black,
//       indicatorColor: Colors.black,
//       tabs: [
//         Tab(text: 'Fuel Sales'),
//         Tab(text: 'Non-fuel Sales'),
//         Tab(text: 'Credit'),
//         Tab(text: 'Expense'),
//       ],
//     );
//   }

//   Widget _buildMeterTabs() {
//     return Container(
//       height: 50,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: meters.length + 1,
//         itemBuilder: (context, index) {
//           if (index == meters.length) {
//             return Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8.0),
//               child: ElevatedButton(
//                 onPressed: () {},
//                 child: Text('Closing Volume'),
//               ),
//             );
//           }
//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 selectedMeterIndex = index;
//               });
//             },
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//               margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//               decoration: BoxDecoration(
//                 color: selectedMeterIndex == index ? Colors.black : Colors.grey[200],
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Center(
//                 child: Text(
//                   meters[index],
//                   style: TextStyle(color: selectedMeterIndex == index ? Colors.white : Colors.black),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildTabContent() {
//     if (selectedMeterIndex == meters.length) {
//       return _buildClosingVolume();
//     } else {
//       return _buildSalesVolume();
//     }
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

//   Widget _buildClosingBalance() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Text('Closing Balance : ', style: TextStyle(fontSize: 16)),
//           Text(
//             '₹ 34,500',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
//           ),
//         ],
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';

// class SalesCalculationDetailsPage extends StatefulWidget {
//   @override
//   _SalesCalculationDetailsPageState createState() => _SalesCalculationDetailsPageState();
// }

// class _SalesCalculationDetailsPageState extends State<SalesCalculationDetailsPage> with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   int selectedMeterIndex = 0;
//   List<String> meters = ['3453456', '3453455', 'Closing Volume'];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Sales Calculation Details'),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {},
//         ),
//       ),
//       body: Column(
//         children: [
//           _buildHeader(),
//           _buildMainTabs(),
//           _buildSubTabs(),
//           Expanded(child: _buildTabContent()),
//           _buildClosingBalance(),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text('11/10/2024', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             Text('Manager Name', style: TextStyle(fontSize: 14)),
//           ]),
//           Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
//             Text('Opening Balance', style: TextStyle(fontSize: 14)),
//             Text('30,000', style: TextStyle(fontWeight: FontWeight.bold)),
//           ]),
//         ],
//       ),
//     );
//   }

//   Widget _buildMainTabs() {
//     return Container(
//       height: 50,
//       padding: EdgeInsets.symmetric(horizontal: 8),
//       child: TabBar(
//         controller: _tabController,
//         indicator: BoxDecoration(), // No indicator because we'll customize selected tab
//         labelColor: Colors.black,
//         unselectedLabelColor: Colors.black,
//         labelPadding: EdgeInsets.zero,
//         tabs: List.generate(4, (index) {
//           final isSelected = _tabController.index == index;
//           final tabTitles = ['Fuel Sales', 'Non-fuel Sales', 'Credit', 'Expense'];
//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 _tabController.index = index;
//               });
//             },
//             child: Container(
//               margin: EdgeInsets.symmetric(horizontal: 6),
//               decoration: BoxDecoration(
//                 color: isSelected ? Colors.blue[50] : Colors.transparent,
//                 borderRadius: BorderRadius.circular(10),
//                 border: isSelected ? Border.all(color: Colors.blue) : null,
//               ),
//               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//               child: Center(
//                 child: Text(
//                   tabTitles[index],
//                   style: TextStyle(
//                     fontWeight: FontWeight.w500,
//                     color: isSelected ? Colors.blue : Colors.black,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }

//   Widget _buildSubTabs() {
//     return Container(
//       height: 50,
//       child: Row(
//         children: List.generate(meters.length, (index) {
//           final isSelected = selectedMeterIndex == index;
//           return Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 setState(() {
//                   selectedMeterIndex = index;
//                 });
//               },
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     meters[index],
//                     style: TextStyle(
//                       fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//                       color: isSelected ? Colors.black : Colors.grey,
//                     ),
//                   ),
//                   SizedBox(height: 4),
//                   Container(
//                     height: 2,
//                     width: 40,
//                     color: isSelected ? Colors.blue : Colors.transparent,
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }

//   Widget _buildTabContent() {
//     if (selectedMeterIndex == meters.length - 1) {
//       return _buildClosingVolume();
//     } else {
//       return _buildSalesVolume();
//     }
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

//   Widget _buildClosingBalance() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           Text('Closing Balance : ', style: TextStyle(fontSize: 16)),
//           Text(
//             '₹ 34,500',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
//           ),
//         ],
//       ),
//     );
//   }
// }







import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_non_fuel_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/credit_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/expenses_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/fuel_salesCalculation_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/nonfuel_saleCalculation_details.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/payment_details_tab.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/sales_summary_reportTab.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SalesCalculationPage extends StatefulWidget {
  @override
  State<SalesCalculationPage> createState() => _SalesCalculationPageState();
}

class _SalesCalculationPageState extends State<SalesCalculationPage> with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _subTabController;

  final List<String> mainTabs = ["Fuel Sales", "Non-fuel Sales", "Credit", "Expense" , "Payment" ,"Summary Report"];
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      // appBar: AppBar(
      //   title: Text('Sales Calculation Details'),
      //   centerTitle: true,
      //   backgroundColor: Colors.white,
      //   foregroundColor: Colors.black,
      //   elevation: 0,
      // ),
      appBar: CustomAppBar(title: "Sales Calculation Details",   leading: IconButton(
          onPressed: () =>
              NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        ),
        
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======== Main Tabs ========
          _buildHeader(),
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
                FuelSalescalculationDetails(),
                CreateNonFuelDetails(),
                CreditDetailsTab(),
                FuelAndExpenseScreen(),
                PaymentDetailsScreen(),
                SalesSummaryReporttab(),
             
              ],
            ),
          ),

          // ======== Sub Tabs ========
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.start,
          //   children: [
          //     TabBar(
          //       controller: _subTabController,
          //       tabAlignment: TabAlignment.start,
          //       isScrollable: true,
          //       indicatorColor: Constant.GREEN_PRIMARY,
          //       dividerHeight: 0,
          //       indicatorWeight: 2.5,
          //       labelPadding: EdgeInsets.symmetric(horizontal: 10),
          //       tabs: List.generate(subTabs.length, (index) {
          //         final isSelected = _subTabController.index == index;
          //         return Tab(
          //           child: Text(
          //             subTabs[index],
          //             style: AppStyles.customTextStyle(
          //                 context,
          //                 isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_SECONDARY,
          //                 Constant.FONT_WEIGHT_500,
          //                 Constant.CONTAINER_SIZE_14),
          //           ),
          //         );
          //       }),
          //       onTap: (index) {
          //         setState(() {}); // Refresh when tab changes
          //       },
          //     ),
          //   ],
          // ),
          // SizedBox(height: 10),

          // // ======== Content based on selected Sub Tab ========
          // Expanded(
          //   child: TabBarView(
          //     controller: _subTabController,
          //     children: [
          //       _buildSalesVolume(),
          //       _buildSalesVolume(),
          //       _buildClosingVolume(),
          //     ],
          //   ),
          // ),
        ],
      ),
     bottomNavigationBar: SizedBox(height: Constant.CONTAINER_SIZE_50,  child: Center(child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
       children: [
         Text("Closing Balance" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
         Text(":"),
         SvgPicture.asset("assets/svgs/rupee.svg" , height: 18,width: 18,color: Constant.GREEN_PRIMARY,),
         Text(" 34,500" , style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24),),
       ],
     ))),
    );
  }
}
