import 'dart:convert';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreateNonFuelDetails extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/non-fuel-sales/grouped-by-date?date=05-05-2025",
    });

    final nonFuelSaleDetails = ref.watch(getcreateNonFueldetails(params));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: nonFuelSaleDetails.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text("Error: $error")),
        data: (response) {
          final dataList = response.data ?? [];

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: dataList.length,
                  itemBuilder: (context, index) {
                    final category = dataList[index];
                    final items = category.products ?? [];

                    return _buildSalesCard(context,
                        title: category.productCategory ?? "Unknown",
                        items: items,
                        total:
                            "₹ ${items.fold<double>(0, (sum, item) => sum + (item.total ?? 0))}",
                        ref: ref);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Handle continue
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize: const Size(double.infinity, 48),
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
                        Constant.CONTAINER_SIZE_16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSalesCard(BuildContext context,
      {required String title,
      required List<dynamic> items,
      required String total,
      required WidgetRef ref}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Constant.WHITE_PRIMARY,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20)),
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      isScrollControlled: true,
                      builder: (_) =>
                          _buildEditBottomSheet(context, title, items, ref),
                    );
                  },
                  child: SvgPicture.asset("assets/svgs/edit.svg"),
                )
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((product) => _buildItemRow(
                product.productType ?? "",
                product.productName ?? "",
                (product.uomQty ?? 0).toString(),
                context)),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14)),
                Text(total,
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
    );
  }

  Widget _buildItemRow(
      String brand, String product, String qty, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                text: "$brand\n",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14),
                children: [
                  TextSpan(
                    text: product,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ],
              ),
            ),
          ),
          Text(
            ": $qty",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ],
      ),
    );
  }

  Widget _buildEditBottomSheet(
      BuildContext context, String title, List<dynamic> items, WidgetRef ref) {
    final qtyControllers = items
        .map((e) => TextEditingController(text: e.uomQty?.toString() ?? "0"))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 16,
        left: 16,
        right: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              )),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Edit $title",
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(items.length, (index) {
            final item = items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: "${item.productType ?? ""}\n",
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                        children: [
                          TextSpan(
                            text: item.productName ?? "",
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 13,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      controller: qtyControllers[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.all(8),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton(
              onPressed: () async {
                // Handle continue

                // final List<Map<String, Object>> params = [
                //   {
                //     "userId": 33,
                //     "productCategory": "Beverages",
                //     "productType": "Coca-Cola",
                //     "productName": "Soft Drink",
                //     "uomQty": 2.0,
                //     "paymentType": "Cash",
                //     "total": 100.0,
                //     "petrolPumpId": 2,
                //   },
                //   {
                //     "userId": 33,
                //     "productCategory": "Snacks",
                //     "productType": "Lays",
                //     "productName": "chips",
                //     "uomQty": 3.0,
                //     "paymentType": "Card",
                //     "total": 150.0,
                //     "petrolPumpId": 2,
                //   }
                // ];

                final params = {
                  // 'jsonData': getRequestrBody(),
                  'url':
                      "efuel/nonfuelsale/editnonfuelsalequantity?quantity=4&soldDate=05-05-2025&productType=Servo&productName=4T&petrolPumpId=2"
                };

                final SuccessErrorMessageModel responseData;
                responseData = await ref
                    .read(updateCreditCustomerRequestProvider(params).future);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Save Changes",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, Object>> getRequestrBody() {
    final data = [
      {
        "userId": 33,
        "productCategory": "Beverages",
        "productType": "Coca-Cola",
        "productName": "Soft Drink",
        "uomQty": 2.0,
        "paymentType": "Cash",
        "total": 100.0,
        "petrolPumpId": 2
      },
      {
        "userId": 33,
        "productCategory": "Snacks",
        "productType": "Lays",
        "productName": "chips",
        "uomQty": 3.0,
        "paymentType": "Card",
        "total": 150.0,
        "petrolPumpId": 2
      }
    ];
    return data;
  }

  // getRequestrBody() {}
}
