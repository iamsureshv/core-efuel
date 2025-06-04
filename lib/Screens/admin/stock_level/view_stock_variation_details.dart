import 'dart:convert';

import 'package:efuelsoft/model/view_stock_variation_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class ViewStockVariationDetails extends ConsumerStatefulWidget {
  const ViewStockVariationDetails({super.key, required this.salesDate});

  final String salesDate;

  @override
  ConsumerState<ViewStockVariationDetails> createState() =>
      _ViewStockVariationDetailsState();
}

class _ViewStockVariationDetailsState
    extends ConsumerState<ViewStockVariationDetails> {
  int selectedTabIndex = 0;

  String _formatDate(String date) {
    try {
      final parsedDate = DateFormat("dd/MM/yyyy").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      "petrolPumpId": 2,
      "saleDate": _formatDate(widget.salesDate),
      "partUrl": NetworkUrl.getStockVariationUrl,
    });

    final stockVariationAsync = ref.watch(viewStockVariationProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Stock Variations Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: stockVariationAsync.when(
          data: (data) {
            final fuelDataList = data.data ?? [];
            if (fuelDataList.isEmpty) {
              return const Center(child: Text("No data available"));
            }
            return _buildCustomTabContent(context, fuelDataList);
          },
          loading: () => Center(child: ColorLoader3()),
          error: (e, _) => Center(child: Text("Error: $e")),
        ),
      ),
    );
  }

  Widget _buildCustomTabContent(BuildContext context, List<Data> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Text(
            widget.salesDate,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
        ),
        // Custom Tab Header
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: List.generate(data.length, (index) {
              final isSelected = index == selectedTabIndex;
              return GestureDetector(
                onTap: () => setState(() => selectedTabIndex = index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Constant.BLACK_PRIMARY
                        : Constant.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFC6C6C6),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    data[index].fuelType ?? 'Unknown',
                    style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.WHITE_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        // Tab Content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                _buildDataSection(
                  context,
                  title: "Opening Details",
                  children: data[selectedTabIndex]
                          .fuelOpeningDetails
                          ?.map(_buildOpeningDetail)
                          .toList() ??
                      [const Center(child: Text("No opening details"))],
                ),
                const SizedBox(height: 16),
                _buildDataSection(
                  context,
                  title: "Closing & Variation Details",
                  children: data[selectedTabIndex]
                          .closingAndVariationDetails
                          ?.map(_buildClosingDetail)
                          .toList() ??
                      [const Center(child: Text("No closing details"))],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionTitle(title),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildOpeningDetail(FuelOpeningDetails detail) {
    return ListTile(
      title: Text(
        "Tank ${detail.tankNo ?? '-'}",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKeyValueRow("Opening Volume", detail.openingVolume?.toString()),
          const DividerWidget(),
          _buildKeyValueRow("Receipt", detail.receipt?.toString()),
          const DividerWidget(),
          _buildKeyValueRow("Total Stock", detail.totalStock?.toString()),
        ],
      ),
    );
  }

  Widget _buildClosingDetail(ClosingAndVariationDetails detail) {
    return ListTile(
      title: Text(
        "Tank ${detail.tankNo ?? '-'}",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKeyValueRow("Closing Volume", detail.closingVolume?.toString()),
          const DividerWidget(),
          _buildKeyValueRow("Variation", detail.variation?.toString()),
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String? value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: Text(
              value ?? '-',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}




// import 'dart:convert';

// import 'package:efuelsoft/model/view_stock_variation_model.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/network_url.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/widgets/divider_widget.dart';
// import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:intl/intl.dart';

// class ViewStockVariationDetails extends ConsumerStatefulWidget {
//   const ViewStockVariationDetails({super.key, required this.salesDate});

//   final String salesDate;

//   @override
//   ConsumerState<ViewStockVariationDetails> createState() =>
//       _ViewStockVariationDetailsState();
// }

// class _ViewStockVariationDetailsState
//     extends ConsumerState<ViewStockVariationDetails> {
//   String _formatDate(String date) {
//     try {
//       final DateTime parsedDate = DateFormat("dd/MM/yyyy").parse(date);
//       return DateFormat("dd-MM-yyyy").format(parsedDate);
//     } catch (e) {
//       return date;
//     }
//   }

//   int selectedTabIndex = 0;

//   @override
//   Widget build(BuildContext context) {
//     final params = jsonEncode({
//       "petrolPumpId": 2,
//       "saleDate": _formatDate(widget.salesDate),
//       "partUrl": NetworkUrl.getStockVariationUrl,
//     });

//     final nonFuelSaleDetailsAsync =
//         ref.watch(viewStockVariationProvider(params));

//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Stock Variations Details",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//           onPressed: () => NavUtil.onBackPressed(context),
//         ),
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: nonFuelSaleDetailsAsync.when(
//           data: (data) => _buildSalesRegisterContent(context, data.data!),
//           loading: () => Center(child: ColorLoader3()),
//           error: (e, _) => Center(child: Text("Error: $e")),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         title,
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           Constant.FONT_WEIGHT_600,
//           Constant.CONTAINER_SIZE_20,
//         ),
//       ),
//     );
//   }

//   Widget _buildOpeningDetail(FuelOpeningDetails detail) {
//     return ListTile(
//       title: Text(
//         "Tank ${detail.tankNo}",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           FontWeight.w500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ),
//       subtitle: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildKeyValueRow(
//               "Opening Volume", detail.openingVolume.toString(), context),
//           const DividerWidget(),
//           _buildKeyValueRow("Receipt", detail.receipt.toString(), context),
//           const DividerWidget(),
//           _buildKeyValueRow(
//               "Total Stock", detail.totalStock.toString(), context),
//         ],
//       ),
//     );
//   }

//   Widget _buildClosingDetail(ClosingAndVariationDetails detail) {
//     return ListTile(
//       title: Text(
//         "Tank ${detail.tankNo}",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           FontWeight.w500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ),
//       subtitle: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildKeyValueRow(
//               "Closing Volume", detail.closingVolume.toString(), context),
//           const DividerWidget(),
//           _buildKeyValueRow("Variation", detail.variation.toString(), context),
//         ],
//       ),
//     );
//   }

//   Widget _buildSalesRegisterContent(BuildContext context, List<Data> data) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.start,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Custom tab buttons
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: List.generate(data.length, (index) {
//               final isSelected = index == selectedTabIndex;
//               return GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     selectedTabIndex = index;
//                   });
//                 },
//                 child: Container(
//                   margin:
//                       const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? Constant.BLACK_PRIMARY
//                         : Constant.transparent,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: const Color(0xFFC6C6C6),
//                       width: 0.5,
//                     ),
//                   ),
//                   child: Text(
//                     data[index].fuelType ?? '',
//                     style: AppStyles.customTextStyle(
//                         context,
//                         isSelected
//                             ? Constant.WHITE_PRIMARY
//                             : Constant.BLACK_PRIMARY,
//                         FontWeight.w400,
//                         Constant.CONTAINER_SIZE_14),
//                   ),
//                 ),
//               );
//             }),
//           ),
//         ),

//         // Selected tab content
//         Expanded(
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: ListView(
//               children: [
//                 Container(
//                   decoration: AppStyles.cardContainerDecoration(context),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       _buildSectionTitle("Opening Details"),
//                       ...?data[selectedTabIndex].fuelOpeningDetails?.map(
//                             (opening) => _buildOpeningDetail(opening),
//                           ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   decoration: AppStyles.cardContainerDecoration(context),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       _buildSectionTitle("Closing & Variation Details"),
//                       ...?data[selectedTabIndex]
//                           .closingAndVariationDetails
//                           ?.map(
//                             (closing) => _buildClosingDetail(closing),
//                           ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildKeyValueRow(String key, String value, BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             key,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_SECONDARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//           ),
//         ),
//         const Text(":"),
//         Expanded(
//           child: Align(
//             alignment: Alignment.topRight,
//             child: Text(
//               value,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_16,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
