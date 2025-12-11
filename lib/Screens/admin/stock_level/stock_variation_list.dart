import 'dart:async';

import 'package:efuelsoft/common/app_imports.dart';

class StockVariationScreen extends ConsumerStatefulWidget {
  const StockVariationScreen({super.key});

  @override
  ConsumerState<StockVariationScreen> createState() =>
      _StockVariationScreenState();
}

class _StockVariationScreenState extends ConsumerState<StockVariationScreen> {
  int petrolPumpId = 0;
  String selectedMonth = "All";
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _fetchPetrolPumpId();
  }

  Future<void> _fetchPetrolPumpId() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    _isInitialized = true;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/stock/getstocklevels",
    });

    final stockLevel = ref.watch(getStockLevelsVariationProvider(params));

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getStockLevelsVariationProvider);
      },
      child: Scaffold(
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MonthSelector(
                selectedMonth: selectedMonth,
                onMonthChanged: (month) {
                  setState(() => selectedMonth = month);
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: _LegendRow(),
              ),
              const SizedBox(height: 10),
              stockLevel.when(
                data: (data) {
                  var stockData = data.data ?? [];

                  if (selectedMonth != "All") {
                    stockData = stockData
                        .where((m) =>
                            m.monthYear?.startsWith(selectedMonth) ?? false)
                        .toList();
                  }

                  for (var monthData in stockData) {
                    monthData.stockLeveldata?.sort((a, b) {
                      final dateA = DateFormat("dd/MM/yyyy")
                          .parse(a.date ?? "01/01/1900");
                      final dateB = DateFormat("dd/MM/yyyy")
                          .parse(b.date ?? "01/01/1900");
                      return dateB.compareTo(dateA);
                    });
                  }

                  stockData.sort((a, b) {
                    final format = DateFormat("MMMM-yyyy");
                    final dateA = format.parse(a.monthYear ?? "January-1900");
                    final dateB = format.parse(b.monthYear ?? "January-1900");
                    return dateB.compareTo(dateA);
                  });

                  if (stockData.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          "No stock data available",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    );
                  }

                  return Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: stockData.length,
                      itemBuilder: (context, index) {
                        final monthData = stockData[index];
                        return _MonthSection(
                          month: monthData.monthYear ?? "",
                          entries: monthData.stockLeveldata ?? [],
                        );
                      },
                    ),
                  );
                },
                loading: () =>
                    const Expanded(child: Center(child: ColorLoader3())),
                error: (err, _) => Expanded(child: Center(child: Text("$err"))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  final String month;
  final List<StockLeveldata> entries;

  const _MonthSection({required this.month, required this.entries});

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
              Constant.FONT_WEIGHT_400,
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
  final StockLeveldata entry;

  const _StockCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(
        context,
        ViewStockVariationDetails(salesDate: entry.date ?? ""),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // 📅 Date
            Text(
              entry.date ?? "",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_18,
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _buildFuelValueWidgets(context, entry),
                ),
              ),
            ),

            // ➡️ Icon
            const Icon(Icons.chevron_right, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFuelValueWidgets(
      BuildContext context, StockLeveldata entry) {
    List<Widget> widgets = [];

    final Map<String, List<Tanks>> groupedTanks = {};
    for (var fuel in entry.fuelDetails ?? []) {
      final type = fuel.fuelType ?? "";
      groupedTanks.putIfAbsent(type, () => []);
      groupedTanks[type]!.addAll(fuel.tanks ?? []);
    }

    groupedTanks.forEach((fuelType, tanks) {
      final Color fuelColor = _getColorByFuelType(fuelType);

      Widget fuelWidget;

      if (tanks.length > 1) {
        fuelWidget = _AutoVerticalScrollList(
          tanks: tanks,
          fuelType: fuelType,
          fuelColor: fuelColor,
        );
      } else {
        final tank = tanks.first;
        fuelWidget = Row(
          children: [
            Text(
              (tank.variation ?? 0).toStringAsFixed(2),
              style: TextStyle(
                color: fuelColor,
                fontWeight: Constant.FONT_WEIGHT_400,
                fontSize: Constant.CONTAINER_SIZE_14,
              ),
            ),
            SizedBox(width: Constant.SIZE_02),
            Text(
              "T${tank.tank}",
              style: TextStyle(
                color: Constant.BLACK_PRIMARY,
                fontWeight: Constant.FONT_WEIGHT_400,
                fontSize: Constant.CONTAINER_SIZE_10,
              ),
            ),
          ],
        );
      }

      widgets.add(fuelWidget);
      widgets.add(Padding(
        padding: const EdgeInsets.only(right: 6.0),
        child: Text(
          "|",
          style: TextStyle(
              color: Colors.grey.shade400, fontWeight: FontWeight.w500),
        ),
      ));
    });

    if (widgets.isNotEmpty) widgets.removeLast();

    return widgets;
  }
}

Color _getColorByFuelType(String type) {
  switch (type.toUpperCase()) {
    case "MS":
      return Constant.GREEN_PRIMARY;
    case "XP95":
      return Constant.blue;
    case "HSD":
      return Constant.containerColor;
    case "XG":
      return Constant.RED_PRIMARY;
    default:
      return Colors.grey;
  }
}

class _MonthSelector extends StatefulWidget {
  final String selectedMonth;
  final ValueChanged<String> onMonthChanged;

  const _MonthSelector({
    required this.selectedMonth,
    required this.onMonthChanged,
    super.key,
  });

  @override
  State<_MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<_MonthSelector> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: ListUtil.monthList.length + 1,
              itemBuilder: (context, index) {
                final monthName =
                    index == 0 ? "All" : ListUtil.monthList[index - 1];
                final isSelected = widget.selectedMonth == monthName;

                return GestureDetector(
                  onTap: () => widget.onMonthChanged(monthName),
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isSelected
                              ? Constant.GREEN_PRIMARY
                              : Colors.transparent,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        monthName,
                        style: AppStyles.customTextStyle(
                          context,
                          isSelected
                              ? Constant.GREEN_PRIMARY
                              : Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        )
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow();

  @override
  Widget build(BuildContext context) {
    const legends = [
      {'label': 'MS', 'color': Constant.GREEN_PRIMARY},
      {'label': 'XP 95', 'color': Constant.blue},
      {'label': 'HSD', 'color': Constant.containerColor},
      {'label': 'XG', 'color': Constant.RED_PRIMARY},
    ];

    return Row(
      children: legends.map((legend) {
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Row(
            children: [
              CircleAvatar(
                  radius: 4, backgroundColor: legend['color'] as Color),
              const SizedBox(width: 4),
              Text(
                legend['label'] as String,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_12,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AutoVerticalScrollList extends StatefulWidget {
  final List<Tanks> tanks;
  final String fuelType;
  final Color fuelColor;

  const _AutoVerticalScrollList({
    Key? key,
    required this.tanks,
    required this.fuelType,
    required this.fuelColor,
  }) : super(key: key);

  @override
  State<_AutoVerticalScrollList> createState() =>
      _AutoVerticalScrollListState();
}

class _AutoVerticalScrollListState extends State<_AutoVerticalScrollList> {
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;

      _currentIndex++;
      if (_currentIndex >= widget.tanks.length) {
        _currentIndex = 0;
      }

      _scrollController.animateTo(
        _currentIndex * 20.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 20, maxWidth: 80),
      child: ListView.builder(
        controller: _scrollController,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.vertical,
        itemCount: widget.tanks.length,
        itemBuilder: (context, index) {
          final tank = widget.tanks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 00),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (tank.variation ?? 0).toStringAsFixed(2),
                    style: TextStyle(
                      color: widget.fuelColor,
                      fontWeight: Constant.FONT_WEIGHT_400,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: Constant.SIZE_02),
                Expanded(
                  child: Text(
                    "T${tank.tank}",
                    style: TextStyle(
                      color: Constant.BLACK_PRIMARY,
                      fontWeight: Constant.FONT_WEIGHT_400,
                      fontSize: Constant.CONTAINER_SIZE_10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
