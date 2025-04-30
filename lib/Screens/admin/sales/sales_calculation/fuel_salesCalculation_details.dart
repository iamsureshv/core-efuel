import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FuelSalescalculationDetails extends ConsumerStatefulWidget{

  FuelSalescalculationDetailsState createState( )  => FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState extends ConsumerState<FuelSalescalculationDetails>with TickerProviderStateMixin {
   late TabController _subTabController;

final List<String> subTabs = ["3453456", "3453455", "Closing Volume"];
    @override
  void initState() {
    super.initState();
  
    _subTabController = TabController(length: subTabs.length, vsync: this);
  }

  @override
  void dispose() {
  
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
    return SizedBox(
      width: double.infinity,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
        // child: ListTile(
        //   leading: Icon(Icons.image),
        //   title: Text('MG202492432_23322'),
        //   trailing: Icon(Icons.upload),
        // ),
        color: Constant.WHITE_PRIMARY,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Align( alignment: Alignment.centerLeft, child: Text("Images" , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),)),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10,),
      Padding(
        padding:  EdgeInsets.symmetric(horizontal: 8.0),
        child: Card( color: Constant.WHITE_SECONDARY,  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),   child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              SvgPicture.asset("assets/svgs/img_default.svg"),
              SizedBox(width: Constant.SIZE_05,),
              Text('MG202492432_23322'),
            ],
          ),
        )),
      ),
      SizedBox(height:Constant.SIZE_05)
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeCard(int nozzle, int opening, int closing, int volume, int amount) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      color: Constant.WHITE_PRIMARY,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Sales Volume", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),),
        
           
              _buildKeyValueRow('Nozzle', nozzle.toString()),
             Divider(),
            _buildKeyValueRow('Opening Nozzle Reading', opening.toString()),
                Divider(),
            _buildKeyValueRow('Closing Nozzle Reading', closing.toString()),
                Divider(),
            _buildKeyValueRow('Calculated Sales Volume', volume.toString()),
                Divider(),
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
          Expanded(child: Align( alignment: Alignment.centerLeft,  child: Text(key, style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)))),
             Align( alignment: Alignment.centerRight, child: Text(":", style: TextStyle(fontSize: 14))),
          Expanded(child: Align ( alignment: Alignment.centerRight,   child: Text(value, style: TextStyle(fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }

  Widget _buildClosingVolume() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        _buildKeyValueRow('MS', '1,2132'),
            Divider(),
        _buildKeyValueRow('XP 95', '1,1232'),
            Divider(),
        _buildKeyValueRow('HSD', '1,2323'),
            Divider(),
        _buildKeyValueRow('XG', '1,6565'),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
   return Column(
    children: [
       Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              TabBar(
                controller: _subTabController,
                tabAlignment: TabAlignment.start,
                isScrollable: true,
                indicatorColor: Constant.GREEN_PRIMARY,
                dividerHeight: 0,
                indicatorWeight: 2.5,
                labelPadding: EdgeInsets.symmetric(horizontal: 10),
                tabs: List.generate(subTabs.length, (index) {
                  final isSelected = _subTabController.index == index;
                  return Tab(
                    child: Text(
                      subTabs[index],
                      style: AppStyles.customTextStyle(
                          context,
                          isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_14),
                    ),
                  );
                }),
                onTap: (index) {
                  setState(() {}); // Refresh when tab changes
                },
              ),
            ],
          ),
          SizedBox(height: 10),

          // ======== Content based on selected Sub Tab ========
          Expanded(
            child: TabBarView(
              controller: _subTabController,
              children: [
                _buildSalesVolume(),
                _buildSalesVolume(),
                _buildClosingVolume(),
              ],
            ),
          ),
    ],
    
   );
   
  }
  
}