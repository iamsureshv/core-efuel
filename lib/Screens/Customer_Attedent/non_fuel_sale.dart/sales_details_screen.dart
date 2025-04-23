import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/collapse_and_expand_list.dart';
import 'package:efuelsoft/model/view_non_fuel_sale_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SalesDetailsScreen extends ConsumerStatefulWidget {
  const SalesDetailsScreen({super.key, required this.date});
  final String date;

  @override
  ConsumerState<SalesDetailsScreen> createState() => _SalesDetailsScreenState();
}

class _SalesDetailsScreenState extends ConsumerState<SalesDetailsScreen> {
  final Map<String, bool> _expandedProductType = {};
  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'soldDate': widget.date,
      'userId': "33",
      'partUrl': "efuel/nonfuelsale/soldnonfuelproduct",
    });

    final nonFuelSaleDetails = ref.watch(getNonFuelSaleProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Sales Details",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: nonFuelSaleDetails.when(
          data: (data) {
            final List<ViewNonFuleSaleModel> categories = data ?? [];

            if (categories.isEmpty) {
              return const Center(child: Text("No data available."));
            }

            selectedCategory ??= categories.first.category;

            // Calculate total for selected category
            final selectedCategoryData = categories.firstWhere(
                (c) => c.category == selectedCategory,
                orElse: () => categories.first);

            double totalAmount = 0.0;

            for (var category in categories) {
              for (var productType in category.productType ?? []) {
                for (var product in productType.product ?? []) {
                  totalAmount += product.total?.toDouble() ?? 0.0;
                }
              }
            }
            // for (var pt in selectedCategoryData.productType ?? []) {
            //   for (var p in pt.product ?? []) {
            //     totalAmount += p.total?.toDouble() ?? 0.0;
            //   }
            // }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 2.0),
                    child: Text(
                      widget.date,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration:
                        AppStyles.listCardHeaderContainerDecoration(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Amount",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                        Text(
                          ":",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                        Text(
                          "₹ ${totalAmount.toStringAsFixed(2)}",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w600,
                            Constant.CONTAINER_SIZE_24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: categories.map((e) {
                        final isSelected = e.category == selectedCategory;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategory = e.category;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: Constant.CONTAINER_SIZE_10,
                                  vertical: Constant.SIZE_08),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Constant.BLACK_PRIMARY
                                    : Constant.transparent,
                                borderRadius: BorderRadius.circular(
                                    Constant.CONTAINER_SIZE_10),
                                border: Border.all(
                                  color: const Color(0xFFC6C6C6),
                                  width: 0.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  e.category ?? '',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      isSelected
                                          ? Constant.WHITE_PRIMARY
                                          : Constant.BLACK_PRIMARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_14),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 10),
                  // Product Types and Products
                  Expanded(
                    child: ListView.builder(
                      itemCount: selectedCategoryData.productType?.length ?? 0,
                      itemBuilder: (context, index) {
                        final productType =
                            selectedCategoryData.productType![index];
                        final ptKey =
                            "${selectedCategory}_${productType.productType}";
                        final isExpanded = _expandedProductType[ptKey] ?? false;

                        return Container(
                          margin: const EdgeInsets.only(left: 3),
                          // padding: EdgeInsets.zero,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Constant.BLACK_SECONDARY,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpandableProductTile(
                              title:
                                  "${productType.productType} (${productType.product?.length ?? 0})",
                              isExpanded: isExpanded,
                              onToggle: () {
                                setState(() {
                                  _expandedProductType.clear(); // Close all
                                  _expandedProductType[ptKey] =
                                      !isExpanded; // Open selected
                                });
                              },
                              children: List.generate(
                                productType.product?.length ?? 0,
                                (i) {
                                  final product = productType.product![i];
                                  final isLast =
                                      i == productType.product!.length - 1;

                                  return Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildRow("Product Name ",
                                                product.productName ?? ""),
                                            DividerWidget(),
                                            _buildRow(
                                                "Quantity Sold",
                                                product.uomQty?.toString() ??
                                                    "0"),
                                            DividerWidget(),
                                            _buildRow("Payment Type",
                                                product.paymentType ?? "N/A"),
                                            DividerWidget(),
                                            _buildRow("Total Amount",
                                                "₹ ${product.total?.toStringAsFixed(0)}"),
                                          ],
                                        ),
                                      ),
                                      if (!isLast)
                                        const Divider(
                                            color: Constant.BLACK_PRIMARY,
                                            thickness: 1.0),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => Center(
            child: ColorLoader3(),
          ),
          error: (err, stack) => Center(
            child: Text(
              "$err",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14)),
        ),
        Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: Text(value.toString(),
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16)),
          ),
        ),
      ],
    );
  }
}
