import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/credit_status_and_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/add_compitator_analysis_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/delete_compitator_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/update_compitator_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/fuel_price/fuel_price_bottom_sheet.dart';
import 'package:efuelsoft/model/compitator_performance_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CompetitorAnalysisScreen extends ConsumerStatefulWidget {
  const CompetitorAnalysisScreen({super.key});

  @override
  ConsumerState<CompetitorAnalysisScreen> createState() =>
      _CompetitorAnalysisScreenState();
}

class _CompetitorAnalysisScreenState
    extends ConsumerState<CompetitorAnalysisScreen> {
  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  final List<String> competitorRequestList = [
    "Add Competitor",
    "Edit Competitor",
    "Remove Competitor"
  ];

  String? selectedCompetitorRequestListRequest;

  String? selectedMonth = "All";
  String? selectedPrimary;
  String? selectedSecondary;

  @override
  Widget build(BuildContext context) {
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    final competitorList =
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Competitor Analysis",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        actions: [
          IconButton(
            onPressed: () {
              showCreditStatusAndRequestBottomSheet(
                context: context,
                title: "Competitor Analysis",
                items: competitorRequestList,
                selectedValue: selectedCompetitorRequestListRequest,
                selectedFilter:
                    selectedCompetitorRequestListRequest != null ? true : false,
                onItemSelected: (value) {
                  Utils.printLog("Selected Income Tax $value");

                  setState(() {
                    selectedCompetitorRequestListRequest = value;
                  });

                  Future.delayed(const Duration(milliseconds: 50), () {
                    if (selectedCompetitorRequestListRequest ==
                        "Add Competitor") {
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: "Add Competitor",
                        child: AddCompitatorAnalysisBottomSheet(
                          header: "Add Competitor",
                          isEdit: false,
                        ),
                      );
                    } else if (selectedCompetitorRequestListRequest ==
                        "Remove Competitor") {
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: "Remove Competitor",
                        child: DeleteCompitatorBottomSheet(
                          header: "Remove Competitor",
                          isEdit: false,
                        ),
                      );
                    } else {
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: "Edit Competitor",
                        child: UpdateCompitatorAnalysisBottomSheet(
                          header: "Edit Competitor",
                          isEdit: true,
                        ),
                      );
                    }
                  });
                },
              );
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            competitorList.when(
              data: (data) {
                final list = data.competitorList ?? [];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: Column(
                    children: [
                      _buildDropdownCard(
                        context,
                        title: "Primary Competitor",
                        items: list,
                        selectedValue: selectedPrimary,
                        onItemSelected: (val) =>
                            setState(() => selectedPrimary = val),
                      ),
                      const SizedBox(height: 10),
                      _buildDropdownCard(
                        context,
                        title: "Secondary Competitor",
                        items: list,
                        selectedValue: selectedSecondary,
                        onItemSelected: (val) =>
                            setState(() => selectedSecondary = val),
                      ),
                    ],
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (e, s) => Center(
                  child: Text(
                "No competitor names available",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              )),
            ),
            const SizedBox(height: 10),
            Text(
              'Performance',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_24,
              ),
            ),
            _buildMonthTabs(),
            const SizedBox(height: 10),
            Expanded(child: _buildPerformanceCards(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            title == "Primary Competitor"
                ? Constant.GREEN_PRIMARY
                : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        _buildSelectionField(
          context: context,
          title: title,
          items: items,
          selectedValue: selectedValue,
          selectedFilter: selectedValue != null,
          onItemSelected: onItemSelected,
        ),
      ],
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return GestureDetector(
      onTap: () => showSelectionBottomSheet(
        context: context,
        title: title,
        items: items,
        selectedFilter: selectedFilter,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
      ),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: title == "Primary Competitor"
                  ? Constant.GREEN_PRIMARY
                  : Constant.BLACK_SECONDARY),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? title,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.customTextStyle(
                  context,
                  title == "Primary Competitor"
                      ? Constant.GREEN_PRIMARY
                      : Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthTabs() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_50,
            child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: months.length + 1,
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                bool isAllSelected = index == 0 && selectedMonth == "All";
                bool isSelected =
                    index > 0 && selectedMonth == months[index - 1];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMonth = index == 0 ? "All" : months[index - 1];
                    });
                  },
                  child: Container(
                    height: Constant.CONTAINER_SIZE_40,
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isAllSelected || isSelected
                              ? Constant.GREEN_PRIMARY
                              : Constant.transparent,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        index == 0 ? "All" : months[index - 1],
                        style: AppStyles.customTextStyle(
                          context,
                          (isAllSelected || isSelected)
                              ? Constant.GREEN_PRIMARY
                              : Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<CompetitorPerformanceList> _fullList = [];
  List<CompetitorPerformanceList> _filteredList = [];

  Widget _buildPerformanceCards(BuildContext context) {
    if (selectedPrimary == null || selectedSecondary == null) {
      return Center(
        child: Text(
          "Please select primary and secondary competitor first",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final params = jsonEncode({
      'petrolPumpId': "2",
      'primaryCompetitorName': selectedPrimary,
      'secondaryCompetitorName': selectedSecondary,
      'partUrl': NetworkUrl.getCompitatorPerformanceUrl,
    });

    final performanceProvider =
        ref.watch(getCompitatorPerformaceProvider(params));

    return performanceProvider.when(
      data: (data) {
        _fullList = data.competitorPerformanceList ?? [];

        // Apply month filter locally
        _filteredList = selectedMonth == "All"
            ? _fullList
            : _fullList.where((e) => e.month == selectedMonth).toList();

        if (_filteredList.isEmpty) {
          return Center(
              child: Text(
            "No performance data available",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ));
        }

        return GridView.builder(
          itemCount: _filteredList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemBuilder: (context, index) {
            final item = _filteredList[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    item.fuelType ?? "-",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.opacity, color: Colors.green, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        item.totalPurchaseVolumeOfCompetitorOne?.toString() ??
                            "-",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(Icons.opacity, color: Colors.grey, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        item.totalPurchaseVolumeOfCompetitorTwo?.toString() ??
                            "-",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (e, s) => Center(
          child: Text(
        "Error loading performance",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_20,
        ),
      )),
    );
  }
}
