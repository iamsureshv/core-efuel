import 'package:efuelsoft/Screens/admin/sales/view_registered_sales_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

class DailySalesRegisterScreen extends ConsumerStatefulWidget {
  const DailySalesRegisterScreen({super.key});

  @override
  ConsumerState<DailySalesRegisterScreen> createState() =>
      _DailySalesRegisterScreenState();
}

class _DailySalesRegisterScreenState
    extends ConsumerState<DailySalesRegisterScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    var params = jsonEncode({
      'id': petrolPumpId,
      'partUrl': NetworkUrl.getAllDsrListUrl
      // "efuel/sales/getallsalesbydate",
    });

    final selectedMonth = ref.watch(selectedMonthProvider);

    final sales = ref.watch(getDailySalesRegisterProvider(params));

    return Scaffold(
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: Constant.CONTAINER_SIZE_50,
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: ListUtil.monthList.length + 1,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final selectedMonth = ref.watch(selectedMonthProvider);

                        bool isAllSelected =
                            index == 0 && selectedMonth == "All";
                        bool isSelected = index > 0 &&
                            selectedMonth == ListUtil.monthList[index - 1];

                        return GestureDetector(
                          onTap: () {
                            ref.read(selectedMonthProvider.notifier).state =
                                index == 0
                                    ? "All"
                                    : ListUtil.monthList[index - 1];
                          },
                          child: Container(
                            height: Constant.CONTAINER_SIZE_40,
                            margin: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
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
                                index == 0
                                    ? "All"
                                    : ListUtil.monthList[index - 1],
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
            ),
            Expanded(
              child: sales.when(
                data: (data) {
                  if (data.allDateWithMonth?.dateList?.isEmpty ?? true) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_20,
                        ),
                      ),
                    );
                  }

                  debugPrint("fuelCreditDetails data: $data");

                  Map<String, List<Map<String, String>>> fullList = {};

                  if (data.allDateWithMonth != null) {
                    var monthItem = data.allDateWithMonth!;

                    if (monthItem.month != null && monthItem.dateList != null) {
                      List<Map<String, String>> dateList =
                          monthItem.dateList!.map((dateObj) {
                        return {
                          "date": dateObj.date ?? "",
                          "fullName": dateObj.fullName ?? "",
                        };
                      }).toList();

                      // 🔥 Sort the list by date descending (recent first)
                      dateList.sort((a, b) {
                        DateTime dateA =
                            DateFormat('dd-MM-yyyy').parse(a['date']!);
                        DateTime dateB =
                            DateFormat('dd-MM-yyyy').parse(b['date']!);
                        return dateB.compareTo(dateA); // Recent first
                      });

                      fullList[monthItem.month!] = dateList;
                    }
                  }

                  // Apply month filter
                  Map<String, List<Map<String, String>>> filteredData = {};
                  if (selectedMonth == "All") {
                    filteredData = fullList;
                  } else {
                    String formattedMonth = "$selectedMonth - 2025";
                    if (fullList.containsKey(formattedMonth)) {
                      filteredData[formattedMonth] = fullList[formattedMonth]!;
                    }
                  }

                  if (filteredData.isEmpty) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_18),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredData.keys.length,
                    padding: EdgeInsets.only(
                        top: Constant.SIZE_08, left: 5, right: 5),
                    itemBuilder: (context, monthIndex) {
                      String month = filteredData.keys.elementAt(monthIndex);
                      List<Map<String, String>> salesList =
                          filteredData[month]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration:
                                AppStyles.listCardHeaderContainerDecoration(
                                    context),
                            padding: const EdgeInsets.all(12),
                            margin: EdgeInsets.symmetric(
                                vertical: Constant.SIZE_05, horizontal: 8),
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
                          ...salesList.map((sale) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: Constant.SIZE_08),
                              child: GestureDetector(
                                onTap: () {
                                  ref.invalidate(viewDailyRegisterProvider);
                                  NavUtil.navigateToPushScreen(
                                      context,
                                      ViewDailySalesRegister(
                                        salesDate: sale['date']!,
                                      ));
                                  ref.invalidate(getNonFuelSaleProvider);
                                  ref.invalidate(selectedImageProvider);
                                },
                                child: Container(
                                  decoration:
                                      AppStyles.listCardContainerDecoration(
                                          context),
                                  child: ListTile(
                                    title: Text(
                                      Utils.toSlashDateFormat(sale['date']!),
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_16,
                                      ),
                                    ),
                                    subtitle: Text(
                                      sale['fullName'] ?? "",
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                    ),
                                    trailing: SvgPicture.asset(
                                        ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      );
                    },
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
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
          ],
        ),
      ),
    );
  }
}

String _formatDate(String date) {
  try {
    final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
    return DateFormat("dd-MM-yyyy").format(parsedDate);
  } catch (e) {
    return date;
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
