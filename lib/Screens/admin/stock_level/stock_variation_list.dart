import 'package:efuelsoft/Screens/admin/stock_level/view_stock_variation_details.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StockVariationScreen extends ConsumerStatefulWidget {
  const StockVariationScreen({super.key});

  @override
  ConsumerState<StockVariationScreen> createState() =>
      _StockVariationScreenState();
}

class _StockVariationScreenState extends ConsumerState<StockVariationScreen> {
  @override
  Widget build(BuildContext context) {
    final stockData = {
      'November': [
        StockEntry(date: '05/11/2024', values: [6.65, 83.35, -95.67, 0.39]),
        StockEntry(date: '04/11/2024', values: [6.65, 12.66, -106.8, -1.15]),
        StockEntry(date: '03/11/2024', values: [6.65, 65.5, -95.67, 0.39]),
        StockEntry(date: '02/11/2024', values: [6.65, 83.35, -77.58, 2.06]),
        StockEntry(date: '01/11/2024', values: [6.65, 83.35, -95.67, 0.39]),
      ],
      'October': [
        StockEntry(date: '30/10/2024', values: [6.65, 83.35, -95.67, 0.39]),
        StockEntry(date: '29/10/2024', values: [6.65, 83.35, -95.67, 0.7]),
      ]
    };
    // final fuelStockLevel = ref.watch(getFuelStockLevelsProvider(""));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _MonthSelector(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: _LegendRow(),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: stockData.keys.length,
                itemBuilder: (context, index) {
                  final month = stockData.keys.elementAt(index);
                  final entries = stockData[month]!;
                  return _MonthSection(month: month, entries: entries);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data Model
class StockEntry {
  final String date;
  final List<double> values;
  StockEntry({required this.date, required this.values});
}

// Month Section Widget
class _MonthSection extends StatelessWidget {
  final String month;
  final List<StockEntry> entries;

  const _MonthSection({
    required this.month,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            width: double.infinity,
            decoration: AppStyles.listCardHeaderContainerDecoration(context),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Text(
                month,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ),
        ...entries.map((entry) => _StockItem(entry: entry)).toList(),
      ],
    );
  }
}

// Individual List Tile
class _StockItem extends StatelessWidget {
  final StockEntry entry;

  const _StockItem({required this.entry});

  @override
  Widget build(BuildContext context) {
    final valueStyles = [
      AppStyles.customTextStyle(
        context,
        Constant.GREEN_PRIMARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
      AppStyles.customTextStyle(
        context,
        Constant.containerColor,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
      AppStyles.customTextStyle(
        context,
        Constant.blue,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
      AppStyles.customTextStyle(
        context,
        Constant.RED_PRIMARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
    ];

    return GestureDetector(
      onTap: () {
        NavUtil.navigateToPushScreen(
            context,
            ViewStockVariationDetails(
              salesDate: entry.date,
            ));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
          decoration: AppStyles.listCardContainerDecoration(context),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  entry.date,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              ),
              ...entry.values.asMap().entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    e.value.toStringAsFixed(2),
                    style: valueStyles[e.key],
                  ),
                );
              }).toList(),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// Month Filter Tabs
class _MonthSelector extends StatefulWidget {
  const _MonthSelector();

  @override
  State<_MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<_MonthSelector> {
  @override
  Widget build(BuildContext context) {
    String selectedMonth = "All";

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
}

// Fuel Legends
class _LegendRow extends StatelessWidget {
  const _LegendRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        _DotLabel(label: 'MS', color: Constant.GREEN_PRIMARY),
        SizedBox(width: 8),
        _DotLabel(label: 'XP 95', color: Constant.blue),
        SizedBox(width: 8),
        _DotLabel(label: 'HSD', color: Constant.containerColor),
        SizedBox(width: 8),
        _DotLabel(label: 'XG', color: Constant.RED_PRIMARY),
      ],
    );
  }
}

class _DotLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _DotLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_12,
          ),
        ),
      ],
    );
  }
}
