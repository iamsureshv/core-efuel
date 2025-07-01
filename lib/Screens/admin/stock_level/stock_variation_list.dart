import 'package:efuelsoft/Screens/admin/stock_level/view_stock_variation_details.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/stock_level_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StockVariationScreen extends ConsumerStatefulWidget {
  const StockVariationScreen({super.key});

  @override
  ConsumerState<StockVariationScreen> createState() =>
      _StockVariationScreenState();
}

class _StockVariationScreenState extends ConsumerState<StockVariationScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/stock/getstocklevels",
    });
    final stockLevel = ref.watch(getStockLevelsVariationProvider(params));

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
            stockLevel.when(
              data: (data) {
                final stockData = data.data;

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: stockData.length,
                    itemBuilder: (context, index) {
                      final monthData = stockData[index];
                      return _MonthSection(
                        month: monthData.monthYear,
                        entries: monthData.stockLeveldata,
                      );
                    },
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(child: Text("Error: $err")),
            )
          ],
        ),
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  final String month;
  final List<StockLevelData> entries;

  const _MonthSection({
    required this.month,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: AppStyles.listCardHeaderContainerDecoration(context),
          child: Text(
            month,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
        ...entries.map((entry) => _StockCard(entry: entry)).toList(),
      ],
    );
  }
}

class _StockCard extends StatelessWidget {
  final StockLevelData entry;

  const _StockCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        NavUtil.navigateToPushScreen(
            context,
            ViewStockVariationDetails(
              salesDate: entry.date,
            ));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              entry.date,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_18,
              ),
            ),
            _FuelValue(
                value: entry.ms.isNotEmpty ? entry.ms.first.currentStock : 0,
                color: Constant.GREEN_PRIMARY,
                unit: entry.ms.first.tank.toString()),
            _FuelValue(
                value:
                    entry.xp95.isNotEmpty ? entry.xp95.first.currentStock : 0,
                color: Colors.deepPurple),
            _FuelValue(
                value: entry.hsd.isNotEmpty ? entry.hsd.first.currentStock : 0,
                color: Colors.pink),
          ],
        ),
      ),
    );
  }
}

class _FuelValue extends ConsumerWidget {
  final double value;
  final Color color;
  final String? unit;

  const _FuelValue({
    required this.value,
    required this.color,
    this.unit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(
      '${value.toStringAsFixed(2)} ${unit ?? ''}',
      style: AppStyles.customTextStyle(
        context,
        color,
        FontWeight.w400,
        Constant.CONTAINER_SIZE_14,
      ),
    );
  }
}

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
