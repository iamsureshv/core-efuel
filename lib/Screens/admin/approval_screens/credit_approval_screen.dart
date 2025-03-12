import 'package:efuelsoft/Screens/admin/approval_screens/credit_approval_detail_screen.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/provider.dart'; 
import 'package:efuelsoft/utility/constant.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreditApprovalList extends ConsumerStatefulWidget {
  CreditApprovalListState createState() => CreditApprovalListState();
}

class CreditApprovalListState extends ConsumerState<CreditApprovalList> {
  @override
  Widget build(BuildContext context) {
    final getCreditListAsync = ref.watch(getCreditApprovalListProvider(""));
     Utils.printLog("getCreditListAsync :::: $getCreditListAsync");
    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
         
          Expanded(
            child: getCreditListAsync.when(
              data: (creditList) {
                // Debug: Check if data is received
                print("Data loaded successfully: ${creditList.length} items");
                print("Loaded Data: ${creditList.toString()}");


                // Check if creditList is empty
                if (creditList.isEmpty) {
                  return Center(child: Text('No credit approval data available.'));
                }

                return ListView.builder(
                  itemCount: creditList.length,
                  itemBuilder: (context, index) {
                    final item = creditList[index];
                    // Debug: Check the properties of each item
                    print("Item: ${item.customerName}, ${item.createdBy}, ${item.runtimeType}");
                    
                    return Padding(
                      padding:  EdgeInsets.symmetric(horizontal:   Constant.CONTAINER_SIZE_12 ,vertical: Constant.SIZE_08),
                      child: Container(decoration: AppStyles.listCardContainerDecoration(context),

                        child: ListTile(
                          title: Column(
                            children: [
                              Align( alignment: Alignment.centerLeft,  child: Text(item.customerName ?? '' ,style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),)),
                              Align( alignment: Alignment.centerLeft,  child: Text(item.createdBy ?? '',style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
                              Align( alignment: Alignment.centerLeft,  child: Text(item.createdDate ?? '',style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),

                            
                            ],
                          ),
                         trailing: SizedBox(
                          width: Constant.CONTAINER_SIZE_100,
                           child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                             children: [
                                Text(item.creditReqType ?? '',style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
                                SizedBox(width: Constant.CONTAINER_SIZE_10,),
                               SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              
                             ],
                           ),
                         ),
                                           
                          onTap: () {
                            NavUtil.navigateToPushScreen(context, CreditApprovalDetailScreen(name: item.customerName??"",role: item.createdBy??"",date:item.createdDate??"",category:item.creditReqType??"",));
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text('Error loading data: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
