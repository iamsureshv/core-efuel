import 'dart:io';

import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> data;

  const DensityPreviewPage({Key? key, required this.data}) : super(key: key);
  @override
  DensityPreviewState createState() => DensityPreviewState();
}

class DensityPreviewState extends ConsumerState<DensityPreviewPage> {
  bool loading = false;
  Widget _buildSelectedTabBarPreview(BuildContext context, String selectedTab) {
    final List<String> tabOptions = ['MS', 'XP 95', 'HSD', 'XG'];

    return Container(
      color: Constant.WHITE_SECONDARY,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: tabOptions.map((section) {
            final bool isSelected = section == selectedTab;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                height: Constant.CONTAINER_SIZE_40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Constant.BLACK_SECONDARY
                      : Colors.transparent,
                  border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
                  borderRadius: BorderRadius.circular(8),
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
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> dataList = widget.data;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: loading
          ? ColorLoader3()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dataList.length,
              itemBuilder: (context, index) {
                final item = dataList[index];
                final morningDensity = item['morningDensity'] ?? [];
                final file = item['file'];
                final filePath =
                    (file != null && file is File) ? file.path : null;
                final fileName = filePath != null
                    ? filePath.split('/').last
                    : 'No file selected';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSelectedTabBarPreview(
                        context, item['selectedTab'] ?? ''),
                    const SizedBox(height: 12),
                    Text(
                      'Fuel Type: ${item['selectedTab'] ?? 'Unknown'}',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                    const SizedBox(height: 10),
                    _buildSectionCard(
                      context,
                      title: "Morning Density Check",
                      child: Column(
                        children: List.generate(morningDensity.length, (i) {
                          final tank = morningDensity[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Tank ${i + 1}",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_16)),
                                const SizedBox(height: 4),
                                _buildRow("Observed Density",
                                    tank['observedDensity'], context),
                                _buildRow("Observed Temp", tank['observedTemp'],
                                    context),
                                _buildRow("Density at 15°C",
                                    tank['densityAt15degCel'], context),
                                const Divider(),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Receipt Details",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildRow("Receipt Quantity",
                              item['chambers']['receiptQuanitity'], context),
                          _buildRow("Chamber 1", item['chambers']['chamber1'],
                              context),
                          _buildRow("Chamber 2", item['chambers']['chamber2'],
                              context),
                          _buildRow("Chamber 3", item['chambers']['chamber3'],
                              context),
                          _buildRow("Chamber 4", item['chambers']['chamber4'],
                              context),
                          _buildRow("15°C Density (Per Challan)",
                              item['chambers']['challanDensity'], context),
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
                              item['preDecantation']['observedDensity'],
                              context),
                          _buildRow(
                              "Observed Temp",
                              item['preDecantation']['observedTempreture'],
                              context),
                          _buildRow(
                              "Density at 15°C",
                              item['preDecantation']['densityAt15DegCel'],
                              context),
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
                              item['postDecantation']['observedDensity'],
                              context),
                          _buildRow(
                              "Observed Temp",
                              item['postDecantation']['observedTempreture'],
                              context),
                          _buildRow(
                              "Density at 15°C",
                              item['postDecantation']['densityAt15DegCel'],
                              context),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (fileName.isNotEmpty)
                      Card(
                        color: Constant.WHITE_PRIMARY,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  fileName,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    _buildSectionCard(
                      context,
                      title: "Remarks",
                      child: Text(item['remarks'] ?? '-',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                    const Divider(thickness: 2),
                  ],
                );
              },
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
                  Constant.CONTAINER_SIZE_14),
            ),
          ),
          const Text(" : "),
          Expanded(
            flex: 3,
            child: Text(
              value?.toString() ?? "-",
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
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
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
