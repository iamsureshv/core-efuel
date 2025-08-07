import 'package:efuelsoft/Screens/admin/daily_compalince/add_complains_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/daily_compalince/view_complaines.dart';
import 'package:efuelsoft/common/app_imports.dart';

class DailyCompalianceList extends ConsumerStatefulWidget {
  const DailyCompalianceList({super.key});

  @override
  DailyCompalianceListState createState() => DailyCompalianceListState();
}

class DailyCompalianceListState extends ConsumerState<DailyCompalianceList> {
  String selectedMonth = "All";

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
      'year': "2025",
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allComplainesUrl,
    });

    final nonFuelSaleDetails = ref.watch(getAllComplainesProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Daily Compliance",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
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
                        bool isAllSelected =
                            index == 0 && selectedMonth == "All";
                        bool isSelected = index > 0 &&
                            selectedMonth == ListUtil.monthList[index - 1];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMonth = index == 0
                                  ? "All"
                                  : ListUtil.monthList[index - 1];
                            });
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
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("fuelCreditDetails data: $data");

                  Map<String, List<Map<String, String>>> fullList = {};

                  if (data.dateList != null) {
                    var monthItem = data.dateList!;
                    if (monthItem.month != null && monthItem.dateList != null) {
                      fullList[monthItem.month!] =
                          monthItem.dateList!.map((dateObj) {
                        return {"date": dateObj.date ?? ""};
                      }).toList();
                    }
                  }

                  Map<String, List<Map<String, String>>> filteredData = {};
                  if (selectedMonth == "All") {
                    filteredData = fullList;
                  } else {
                    String formattedMonth = "$selectedMonth-2025";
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
                    padding: const EdgeInsets.only(top: 8, left: 5, right: 5),
                    itemBuilder: (context, monthIndex) {
                      // Sort months descending by DateTime
                      List<String> sortedMonths = filteredData.keys.toList()
                        ..sort((a, b) {
                          final aDate = DateFormat('MMMM-yyyy').parse(a);
                          final bDate = DateFormat('MMMM-yyyy').parse(b);
                          return bDate.compareTo(aDate); // descending
                        });

                      String month = sortedMonths[monthIndex];
                      List<Map<String, String>> salesList =
                          filteredData[month]!;

                      // Sort dates descending within the month
                      salesList.sort((a, b) {
                        final aDate =
                            DateFormat('dd-MM-yyyy').parse(a['date'] ?? '');
                        final bDate =
                            DateFormat('dd-MM-yyyy').parse(b['date'] ?? '');
                        return bDate.compareTo(aDate); // descending
                      });

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration:
                                AppStyles.listCardHeaderContainerDecoration(
                                    context),
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 8),
                            child: Text(
                              month,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_18,
                              ),
                            ),
                          ),
                          ...salesList.map((sale) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: Constant.SIZE_08),
                              child: GestureDetector(
                                onTap: () {
                                  ref.invalidate(viewComplainesProvider);
                                  NavUtil.navigateToPushScreen(
                                      context,
                                      ViewComplianceScreen(
                                          date: sale['date']!));
                                },
                                child: Container(
                                  decoration:
                                      AppStyles.listCardContainerDecoration(
                                          context),
                                  child: ListTile(
                                    title: Text(
                                      sale['date']!,
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_16,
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
        ),
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {
          _showFuelInputBottomSheet(
            context,
            "Toilet Maintenance Record",
          );
        },
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
      ),
    );
  }

  void _showFuelInputBottomSheet(BuildContext context, String filename) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: 'Ravi',
        child: AddComplainsBottomSheet(header: filename, isEdit: false),
      ),
    );
  }
}
