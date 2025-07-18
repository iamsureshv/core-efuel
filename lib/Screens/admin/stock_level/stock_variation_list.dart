import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/Screens/admin/stock_level/view_stock_variation_details.dart';

class StockVariationScreen extends ConsumerStatefulWidget {
  const StockVariationScreen({super.key});

  @override
  ConsumerState<StockVariationScreen> createState() =>
      _StockVariationScreenState();
}

class _StockVariationScreenState extends ConsumerState<StockVariationScreen> {
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchPetrolPumpId();
  }

  Future<void> _fetchPetrolPumpId() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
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

                if (stockData == null || stockData.isEmpty) {
                  return const Expanded(
                      child: Center(child: Text("No stock data available")));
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
              loading: () => Expanded(child: Center(child: ColorLoader3())),
              error: (err, _) =>
                  Expanded(child: Center(child: Text("Error: $err"))),
            ),
          ],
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
                FontWeight.w600,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            const SizedBox(width: 12),

            // ➡️ Fuel Variations (horizontally scrollable)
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

    for (var fuel in entry.fuelDetails ?? []) {
      final fuelColor = _getColorByFuelType(fuel.fuelType ?? "");

      for (var tank in fuel.tanks ?? []) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: RichText(
              text: TextSpan(
                text: (tank.currentStock ?? 0).toStringAsFixed(2),
                style: AppStyles.customTextStyle(
                  context,
                  fuelColor,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_14,
                ),
                children: [
                  if ((fuel.fuelType?.isNotEmpty ?? false))
                    TextSpan(
                      text: ' ${fuel.fuelType}',
                      style: AppStyles.customTextStyle(
                        context,
                        fuelColor.withOpacity(0.6),
                        FontWeight.w400,
                        Constant.SIZE_10,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );

        widgets.add(
          Text("|",
              style: TextStyle(
                  color: Colors.grey.shade400, fontWeight: FontWeight.w500)),
        );
      }
    }

    // Remove trailing pipe if exists
    if (widgets.isNotEmpty) widgets.removeLast();

    return widgets;
  }
// }

// class _StockCard extends StatelessWidget {
//   final StockLeveldata entry;

//   const _StockCard({required this.entry});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => NavUtil.navigateToPushScreen(
//         context,
//         ViewStockVariationDetails(salesDate: entry.date ?? ""),
//       ),
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//         decoration: AppStyles.listCardContainerDecoration(context),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 📅 Fixed Date Column
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   entry.date ?? "",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(width: 12),

//             // ⛽ Fuel Section (scrolls vertically if needed)
//             Expanded(
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.vertical,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: (entry.fuelDetails ?? []).map((fuel) {
//                     final fuelColor = _getColorByFuelType(fuel.fuelType ?? "");

//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           fuel.fuelType ?? "",
//                           style: AppStyles.customTextStyle(
//                             context,
//                             fuelColor,
//                             FontWeight.w600,
//                             Constant.CONTAINER_SIZE_14,
//                           ),
//                         ),
//                         const SizedBox(height: 4),

//                         // 🚀 Horizontally scrollable tank list for this fuel type
//                         SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: Row(
//                             children: (fuel.tanks ?? []).map((tank) {
//                               return Padding(
//                                 padding: const EdgeInsets.only(right: 12.0),
//                                 child: _FuelValue(
//                                   value: tank.currentStock ?? 0,
//                                   unit: "Tank ${tank.tank}",
//                                   color: fuelColor,
//                                 ),
//                               );
//                             }).toList(),
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _StockCard extends StatelessWidget {
//   final StockLeveldata entry;

//   const _StockCard({required this.entry});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => NavUtil.navigateToPushScreen(
//         context,
//         ViewStockVariationDetails(salesDate: entry.date ?? ""),
//       ),
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//         decoration: AppStyles.listCardContainerDecoration(context),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 📅 Fixed Date Column
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   entry.date ?? "",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(width: 12),

//             // ⛽ Fuel Section
//             SingleChildScrollView(
//                                       scrollDirection: Axis.vertical,

//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: (entry.fuelDetails ?? []).map((fuel) {
//                   final fuelColor = _getColorByFuelType(fuel.fuelType ?? "");

//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         fuel.fuelType ?? "",
//                         style: AppStyles.customTextStyle(
//                           context,
//                           fuelColor,
//                           FontWeight.w600,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       ),
//                       const SizedBox(height: 4),

//                       // 🚀 Horizontally scrollable tank list for this fuel type
//                       SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: Row(
//                           children: (fuel.tanks ?? []).map((tank) {
//                             return Padding(
//                               padding: const EdgeInsets.only(right: 12.0),
//                               child: _FuelValue(
//                                 value: tank.currentStock ?? 0,
//                                 unit: "Tank ${tank.tank}",
//                                 color: fuelColor,
//                               ),
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

// class _StockCard extends StatelessWidget {
//   final StockLeveldata entry;

//   const _StockCard({required this.entry});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => NavUtil.navigateToPushScreen(
//         context,
//         ViewStockVariationDetails(salesDate: entry.date ?? ""),
//       ),
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//         decoration: AppStyles.listCardContainerDecoration(context),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 🔒 Fixed Date
//             Text(
//               entry.date ?? "",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_18,
//               ),
//             ),
//             const SizedBox(width: 12),

//             // 🔓 Horizontally scrollable fuel details
//             Expanded(
//               child: SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: (entry.fuelDetails ?? []).expand((fuel) {
//                     final fuelColor = _getColorByFuelType(fuel.fuelType ?? "");
//                     return (fuel.tanks ?? []).map((tank) {
//                       return Padding(
//                         padding: const EdgeInsets.only(right: 12.0),
//                         child: _FuelValue(
//                           value: tank.currentStock ?? 0,
//                           unit: "${fuel.fuelType ?? ""} - Tank ${tank.tank}",
//                           color: fuelColor,
//                         ),
//                       );
//                     }).toList();
//                   }).toList(),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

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
}

class _FuelValue extends StatelessWidget {
  final double value;
  final Color color;
  final String? unit;

  const _FuelValue({required this.value, required this.color, this.unit});

  @override
  Widget build(BuildContext context) {
    return Text(
      '${value.toStringAsFixed(2)}${unit != null ? ' ($unit)' : ''}',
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
  String selectedMonth = "All";

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_50,
            child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: ListUtil.monthList.length + 1,
              itemBuilder: (context, index) {
                final isSelected = index == 0
                    ? selectedMonth == "All"
                    : selectedMonth == ListUtil.monthList[index - 1];

                return GestureDetector(
                  onTap: () => setState(() => selectedMonth =
                      index == 0 ? "All" : ListUtil.monthList[index - 1]),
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
                        index == 0 ? "All" : ListUtil.monthList[index - 1],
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
