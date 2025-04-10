import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

class StockVariationScreen extends StatelessWidget {
  const StockVariationScreen({super.key});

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

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Text(month,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
      const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.purple, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.pink, fontWeight: FontWeight.w600),
      const TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.date,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
    );
  }
}

// Custom Toggle Tabs
class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _TabButton(label: 'Current stock', selected: false),
          _TabButton(label: 'Stock Variation', selected: true),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;

  const _TabButton({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: selected ? Colors.green : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
              fontWeight: FontWeight.w600,
            ),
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
    return Row(
      children: const [
        _DotLabel(label: 'MS'),
        SizedBox(width: 8),
        _DotLabel(label: 'XP 95'),
        SizedBox(width: 8),
        _DotLabel(label: 'HSD'),
        SizedBox(width: 8),
        _DotLabel(label: 'XG'),
      ],
    );
  }
}

class _DotLabel extends StatelessWidget {
  final String label;

  const _DotLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(radius: 4, backgroundColor: Colors.black),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
