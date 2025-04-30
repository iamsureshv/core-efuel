import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NonfuelSalecalculationDetails extends ConsumerStatefulWidget {
  @override
  NonfuelSalecalculationDetailsState createState() => NonfuelSalecalculationDetailsState();
}



class NonfuelSalecalculationDetailsState extends ConsumerState<NonfuelSalecalculationDetails> {
  final List<Map<String, dynamic>> nonFuelSalesData = [
    {
      "category": "Lubricant",
      "items": [
        {
          "name": "Motul",
          "description": "7100 4T Synthetic Oil",
          "quantity": 2,
        },
        {
          "name": "Castrol",
          "description": "Magnetic 5W-30 Oil Full Synthetic",
          "quantity": 2,
        },
      ],
      "total": 2000,
    },
    {
      "category": "Snacks",
      "items": [
        {
          "name": "Amul",
          "description": "Dark Chocolate",
          "quantity": 1,
        },
      ],
      "total": 180,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: nonFuelSalesData.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final category = nonFuelSalesData[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          color: Constant.WHITE_PRIMARY,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category['category'],
                  style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
                ),
                const SizedBox(height: 12),
                ...category['items'].map<Widget>((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name'], style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
                              const SizedBox(height: 4),
                              Text(item['description'], style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
                            ],
                          ),
                        ),

                        Align( alignment: Alignment.centerRight,  child: Text(":", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16))),
                        Expanded(child: Align( alignment: Alignment.centerRight,  child: Text(item['quantity'].toString(), style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)))),
                      ],
                    ),
                  );
                }).toList(),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,Constant.FONT_WEIGHT_500 , Constant.CONTAINER_SIZE_14)),
                    Text('₹ ${category['total']}', style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
