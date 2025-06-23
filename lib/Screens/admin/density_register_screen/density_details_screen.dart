import 'dart:convert';

import 'package:efuelsoft/model/density_register_detail_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DensityDetailsScreen extends ConsumerStatefulWidget {
  final String? date;
  final String? createdby;

  const DensityDetailsScreen({Key? key, this.date, this.createdby})
      : super(key: key);

  @override
  DensityDetailsState createState() => DensityDetailsState();
}

class DensityDetailsState extends ConsumerState<DensityDetailsScreen> {
  String? selectedFuelType;

  Widget _buildSelectedTabBarPreview(List<String> tabOptions) {
    return Container(
      color: Constant.WHITE_SECONDARY,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabOptions.map((section) {
            final bool isSelected = section == selectedFuelType;

            return GestureDetector(
              onTap: () {
                if (!isSelected) {
                  setState(() {
                    selectedFuelType = section;
                  });
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  height: Constant.CONTAINER_SIZE_40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Constant.BLACK_PRIMARY
                        : Constant.transparent,
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    border: Border.all(
                      color: const Color(0xFFC6C6C6),
                      width: 0.5,
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        section,
                        style: AppStyles.customTextStyle(
                          context,
                          isSelected ? Colors.white : Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/density-details?date=18-06-2025&petrolPumpId=2",
    });

    final densityResponse = ref.watch(getDensityDetails(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Density Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          if (densityResponse.hasValue &&
              (densityResponse.value?.data ?? []).isNotEmpty)
            IconButton(
              onPressed: () {},
              icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            ),
        ],
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: densityResponse.when(
        data: (response) {
          final List<Data> dataList = response.data ?? [];
          if (dataList.isEmpty) {
            return const Center(child: Text("No Data Found"));
          }

          final List<String> fuelTabs =
              dataList.map((e) => e.fuelTypeTab ?? "").toList();
          // Initialize selectedFuelType with the first tab if not set
          if (selectedFuelType == null && fuelTabs.isNotEmpty) {
            selectedFuelType = fuelTabs.first;
          }

          final Data selectedData = dataList.firstWhere(
            (element) => element.fuelTypeTab == selectedFuelType,
            orElse: () => Data(),
          );

          if (selectedData.fuelData == null) {
            return const Center(child: Text("No data for selected fuel type"));
          }

          final fuelData = selectedData.fuelData!;

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [_buildSelectedTabBarPreview(fuelTabs)],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSectionCard(
                      context,
                      title: "Morning Density Check",
                      child: Column(
                        children: fuelData.tankerDetails?.map((tank) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tank.tankName ?? '-',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  _buildRow("Observed Density",
                                      tank.observedDensity, context),
                                  const DividerWidget(),
                                  _buildRow("Temperature", tank.observedTemp,
                                      context),
                                  const DividerWidget(),
                                  _buildRow("Density at 15°C",
                                      tank.densityAt15degCel, context),
                                  const SizedBox(height: 16),
                                ],
                              );
                            }).toList() ??
                            [],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Receipt Details",
                      child: Column(
                        children: [
                          _buildRow(
                              "Receipt Quantity",
                              fuelData.receiptDetails?.receiptQuantity,
                              context),
                          const DividerWidget(),
                          _buildRow("Chamber 1",
                              fuelData.receiptDetails?.chamber1, context),
                          const DividerWidget(),
                          _buildRow("Chamber 2",
                              fuelData.receiptDetails?.chamber2, context),
                          const DividerWidget(),
                          _buildRow("Chamber 3",
                              fuelData.receiptDetails?.chamber3, context),
                          const DividerWidget(),
                          _buildRow("Chamber 4",
                              fuelData.receiptDetails?.chamber4, context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C (Challan)",
                              fuelData.receiptDetails?.density15DegCelPerChalan,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Pre-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              fuelData.preDecantation?.observedDensity,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Temperature",
                              fuelData.preDecantation?.observedTempreture,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C",
                              fuelData.preDecantation?.densityAt15DegCel,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Post-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              fuelData.postDecantation?.observedDensity,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Temperature",
                              fuelData.postDecantation?.observedTempreture,
                              context),
                          const DividerWidget(),
                          _buildRow(
                              "Density at 15°C",
                              fuelData.postDecantation?.densityAt15DegCel,
                              context),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Remarks",
                      child: Text(fuelData.remark ?? '-',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(" : "),
          Expanded(
            flex: 3,
            child: Text(
              value?.toString() ?? "-",
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
