import 'dart:convert';
import 'package:efuelsoft/model/getCreate_Nonfuel_detail_model.dart';
import 'package:efuelsoft/model/successModel.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

// Helper class to include productType with each product
class ProductWithType {
  final String productType;
  final Product product;

  ProductWithType(this.productType, this.product);
}

class CreateNonFuelDetails extends ConsumerWidget {
  const CreateNonFuelDetails({super.key});

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final formattedDate = getFormattedDate(now);
    Utils.printLog(formattedDate); // Output: e.g., "14-05-2025"
    var params = jsonEncode({
      'partUrl':
          "efuel/nonfuelsale/soldallnonfuelproduct?petrolPumpId=2&soldDate=$formattedDate",
    });

    final nonFuelSaleDetails = ref.watch(getcreateNonFueldetails(params));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: nonFuelSaleDetails.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text("Error: $error")),
        data: (response) {
          final dataList = response.nonFuelSales ?? [];
          if (dataList.isEmpty) {
            return Center(
              child: Text(
                "No non-fuel sales data available.",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: dataList.length,
                  itemBuilder: (context, index) {
                    final category = dataList[index];
                    final List<ProductWithType> items = category.productType
                            ?.expand((pt) =>
                                pt.product
                                    ?.map((p) => ProductWithType(
                                        pt.productType ?? "", p))
                                    .toList() ??
                                [])
                            .toList()
                            .cast<ProductWithType>() ??
                        [];

                    final total =
                        "₹ ${items.fold<double>(0, (sum, item) => sum + (item.product.total ?? 0))}";

                    return _buildSalesCard(
                      context,
                      title: category.category ?? "Unknown",
                      items: items,
                      total: total,
                      ref: ref,
                    );
                  },
                ),
              ),
              // Padding(
              //   padding: const EdgeInsets.all(12.0),
              //   child: ElevatedButton(
              //     onPressed: () {
              //       // Handle continue
              //     },
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: Constant.GREEN_PRIMARY,
              //       minimumSize: const Size(double.infinity, 48),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(8),
              //       ),
              //     ),
              //     child: Text(
              //       "Continue",
              //       style: AppStyles.customTextStyle(
              //           context,
              //           Constant.WHITE_PRIMARY,
              //           Constant.FONT_WEIGHT_500,
              //           Constant.CONTAINER_SIZE_16),
              //     ),
              //   ),
              // ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSalesCard(BuildContext context,
      {required String title,
      required List<ProductWithType> items,
      required String total,
      required WidgetRef ref}) {
    final iSeditnonfuelsaleCal = ref.watch(editnonfuelsaleCal);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: AppStyles.listCardContainerDecoration(context),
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
                if (iSeditnonfuelsaleCal)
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
            ...items.map((item) => _buildItemRow(
                item.productType,
                item.product.productName ?? "",
                (item.product.uomQty ?? 0).toString(),
                context)),
            const DividerWidget(),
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
          const Text(
            ":",
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                qty,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditBottomSheet(BuildContext context, String title,
      List<ProductWithType> items, WidgetRef ref) {
    final qtyControllers = items
        .map((e) =>
            TextEditingController(text: e.product.uomQty?.toString() ?? "0"))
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
                        text: "${item.productType}\n",
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                        children: [
                          TextSpan(
                            text: item.product.productName ?? "",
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
                final List<Map<String, dynamic>> updatedData = [];

                for (int i = 0; i < items.length; i++) {
                  final qty =
                      double.tryParse(qtyControllers[i].text.trim()) ?? 0.0;
                  final product = items[i];

                  updatedData.add({
                    "productName": product.product.productName,
                    "productType": product.productType,
                    "quantity": qty,
                    "petrolPumpId": 2,
                    "soldDate": "05-05-2025",
                  });
                }
                final params = {
                  "jsonData": updatedData,
                  'url': "efuel/nonfuelsale/editnonfuelsalequantity"
                };
                try {
                  final SuccessModel responseData;
                  responseData =
                      await ref.read(editnonfuelsalecreate(params).future);
                  if (responseData.status == "success") {
                    NavUtil.onBackPressed(context);
                    var params = jsonEncode({
                      'partUrl':
                          "efuel/nonfuelsale/soldallnonfuelproduct?petrolPumpId=2&soldDate=05-05-2025",
                    });

                    ref.invalidate(getcreateNonFueldetails(params));
                  }
                } catch (e) {}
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
          SizedBox(
            height: Constant.CONTAINER_SIZE_10,
          )
        ],
      ),
    );
  }

//   List<Map<String, Object>> getRequestrBody() {
//     final data = [
//   {
//     "productName": "4T",
//     "productType":"Servo",
//     "quantity": 10.0,
//     "petrolPumpId":2 ,
//     "soldDate":"05-05-2025"
//     },
//   {
//     "productName": "IT500-SLK",
//     "productType":"Exide",
//     "quantity": 30.0,
//     "petrolPumpId":2,
//     "soldDate":"05-05-2025"
//   }
// ];
//     return data;
//   }
}
