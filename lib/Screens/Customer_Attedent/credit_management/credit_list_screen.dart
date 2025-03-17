import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_advace_salary_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_pending_approval_nonfuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_pending_approved_fuel.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_status_and_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/fuel_credit_request_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/non_fuel_credit_request_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_advance_salary_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class CreditScreen extends ConsumerStatefulWidget {
  const CreditScreen({super.key});

  @override
  ConsumerState<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends ConsumerState<CreditScreen> {
  int selectedTabIndex = 0;
  List allOrders = [];
  bool isLoading = true;
  int offset = 0;
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchWord = TextEditingController();
  int totalPages = 0;
  int currentPage = 1;
  int intialTotalPages = 0;
  String selectedLeaveType = '';
  String? selectedStatus;
  String? selectedCreditStatus;
  String? selectedStock;
  String? selectedMonth;

  String? selectedCreditRequest;

  final List<Map<String, String>> customers = [
    {"name": "Kiran Kumar"},
    {"name": "Shiva Kumar", "companyName": "Company Name"},
    {"name": "Suresh", "companyName": "Company Name"},
    {"name": "Shreedhar"},
  ];

  @override
  void initState() {
    super.initState();
    setState(() {
      selectedStock = "";
    });
  }

  final List<String> credit = [
    "Pending/Approved",
    "Rejected",
  ];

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
  String selectedMonthTab = "All";

  final List<String> creditRequestList = [
    "Fuel",
    "Non-fuel",
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchWord = ref.watch(selectedsearchData);
    final selectedDataAsync =
        ref.watch(getCreditCustomerListProvider(searchWord));

    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Credit",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: _buildTabButtons(),
                ),
                if (selectedTabIndex == 1 || selectedTabIndex == 2)
                  SizedBox(height: Constant.SIZE_05),
                if (selectedTabIndex == 2)
                  Row(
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
                              bool isAllSelected =
                                  index == 0 && selectedMonth == "All";
                              bool isSelected = index > 0 &&
                                  selectedMonth == months[index - 1];

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedMonth =
                                        index == 0 ? "All" : months[index - 1];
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
                                            ? Colors.green
                                            : Colors.transparent,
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
                  ),
                //TODO
                // Row(
                //   children: [
                //     Expanded(
                //       child: SizedBox(
                //         height: Constant.CONTAINER_SIZE_50,
                //         child: ListView.builder(
                //           shrinkWrap: true,
                //           scrollDirection: Axis.horizontal,
                //           itemCount: months.length + 1,
                //           physics: const AlwaysScrollableScrollPhysics(),
                //           itemBuilder: (context, index) {
                //             bool isAllSelected =
                //                 index == 0 && selectedMonth == "All";
                //             bool isSelected = index > 0 &&
                //                 selectedMonth == months[index - 1];

                //             return GestureDetector(
                //               onTap: () {
                //                 setState(() {
                //                   selectedMonth =
                //                       index == 0 ? "All" : months[index - 1];
                //                 });
                //               },
                //               child: Container(
                //                 width: Constant.CONTAINER_SIZE_90,
                //                 height: Constant.CONTAINER_SIZE_40,
                //                 margin: const EdgeInsets.symmetric(
                //                     vertical: 7, horizontal: 5),
                //                 padding: const EdgeInsets.symmetric(
                //                     vertical: 5, horizontal: 8),
                //                 decoration: BoxDecoration(
                //                   color: isAllSelected || isSelected
                //                       ? const Color(0xFFEAF7F1)
                //                       : Constant.WHITE_PRIMARY,
                //                   borderRadius: BorderRadius.circular(10),
                //                   border: Border(
                //                     bottom: BorderSide(
                //                       color: isAllSelected || isSelected
                //                           ? Colors.green
                //                           : Colors.transparent,
                //                       width: 3,
                //                     ),
                //                   ),
                //                 ),
                //                 child: Center(
                //                   child: Text(
                //                     index == 0 ? "All" : months[index - 1],
                //                     style: AppStyles.customTextStyle(
                //                       context,
                //                       (isAllSelected || isSelected)
                //                           ? Constant.GREEN_PRIMARY
                //                           : Constant.BLACK_PRIMARY,
                //                       Constant.FONT_WEIGHT_400,
                //                       Constant.CONTAINER_SIZE_13,
                //                     ),
                //                   ),
                //                 ),
                //               ),
                //             );
                //           },
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                if (selectedTabIndex == 1)
                  Align(
                    alignment: Alignment.topLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: Constant.CONTAINER_SIZE_40,
                            // margin: EdgeInsets.only(
                            //     bottom: Constant.CONTAINER_SIZE_10),
                            child: _buildSelectionField(
                              context: context,
                              title: selectedMonth == "Pending/Approved"
                                  ? "Pending/Approved"
                                  : "Rejected",
                              items: credit,
                              selectedValue: selectedCreditStatus,
                              selectedFilter:
                                  selectedCreditStatus != null ? true : false,
                              onItemSelected: (value) {
                                Utils.printLog("Selected Month $value");
                                ref
                                    .read(selectedFilterProvider.notifier)
                                    .state = value;
                                setState(() {
                                  selectedCreditStatus = value;
                                });
                              },
                            ),
                          ),

                          SizedBox(width: Constant.SIZE_08),

                          SizedBox(
                            height: Constant.CONTAINER_SIZE_40,
                            child: _buildSelectionField(
                              context: context,
                              title: "Stock",
                              items: creditRequestList,
                              selectedValue: selectedStock,
                              selectedFilter:
                                  selectedStock != null ? true : false,
                              onItemSelected: (value) {
                                Utils.printLog("Selected Stock $value");
                                // ref
                                //     .read(selectedFilterProvider.notifier)
                                //     .state = value;
                                setState(() {
                                  selectedStock = value;
                                });
                              },
                            ),
                          ),
                          // _buildfilterButton("Stock"),
                          SizedBox(width: Constant.SIZE_08),
                          SizedBox(
                            height: Constant.CONTAINER_SIZE_40,
                            child: _buildSelectionField(
                              context: context,
                              title: "Month",
                              items: months,
                              selectedValue: selectedMonth,
                              selectedFilter:
                                  selectedMonth != null ? true : false,
                              onItemSelected: (value) {
                                Utils.printLog("Selected Month $value");
                                ref
                                    .read(selectedFilterProvider.notifier)
                                    .state = value;
                                setState(() {
                                  selectedMonth = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (selectedTabIndex != 2)
                  SizedBox(height: Constant.CONTAINER_SIZE_10),
                if (selectedTabIndex != 2) _buildSearchBar(),

                Expanded(
                  child: customers.isEmpty
                      ? Center(
                          child: Text(
                          StringsUtil.NO_DATA_AVAILABLE,
                          style: AppStyles.customStyle(
                              25, Constant.BLACK_PRIMARY, FontWeight.w500),
                        ))
                      : selectedTabIndex == 0
                          ? _buildCustomerList()
                          : selectedTabIndex == 1
                              ? _buildCreditStatusList()
                              : _buildAdvanceSalaryList(),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: (selectedTabIndex == 2)
            ? FloatingActionButton(
                backgroundColor: Constant.GREEN_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                ),
                foregroundColor: Constant.WHITE_PRIMARY,
                onPressed: _showLeaveRequestBottomSheet,
                child: const Icon(Icons.add,
                    size: 24, weight: 26, opticalSize: 29),
              )
            : Container(),
      ),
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
      onTap: () {
        showSelectionBottomSheet(
          context: context,
          title: title,
          items: items,
          selectedFilter: selectedFilter,
          selectedValue: selectedValue,
          onItemSelected: onItemSelected,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_10),
        decoration: BoxDecoration(
          color: selectedValue != null
              ? const Color(0xFFEAF7F1)
              : Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(selectedValue ?? title,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
                textAlign: TextAlign.left,
                overflow: TextOverflow.ellipsis),
            const SizedBox(
              width: 10,
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        if (title == "Stock") {
                          // setState(() {
                          selectedStock = null;
                          // });
                        } else if (title == 'Month') {
                          // setState(() {
                          selectedMonth = null;
                          // });
                        } else {
                          // setState(() {
                          selectedCreditStatus = null;
                          // });
                        }
                      });
                    },
                    child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG))
                : GestureDetector(
                    onTap: () {
                      showSelectionBottomSheet(
                        context: context,
                        title: title,
                        items: items,
                        selectedFilter: selectedFilter,
                        selectedValue: selectedValue,
                        onItemSelected: onItemSelected,
                      );
                    },
                    child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG))
          ],
        ),
      ),
    );
  }

  void _showLeaveRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: const CreateAdvanceSalaryBottomSheet(),
        );
      },
    );
  }

  Widget _buildTabButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildTabButton(StringsUtil.CUSTOMER_LIST_TAB, 0),
          SizedBox(width: Constant.SIZE_08),
          _buildTabButton(StringsUtil.CREDIT_STATUS_TAB, 1),
          SizedBox(width: Constant.SIZE_08),
          _buildTabButton(StringsUtil.ADVANCE_SALARY_TAB, 2),
          SizedBox(width: Constant.SIZE_08),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;

          currentPage = 1;
          Utils.printLog("selectedTabIndex:: $selectedTabIndex");
        });
        if (index == 0) {}
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: const Color(0xFFC6C6C6),
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14),
        ),
      ),
    );
  }

  Widget _buildCustomerList() {
    return ref.watch(getCreditCustomerListProvider("")).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }
            return Padding(
              padding: EdgeInsets.only(top: Constant.SIZE_08),
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];

                  return GestureDetector(
                    onTap: () {
                      showCreditStatusAndRequestBottomSheet(
                        context: context,
                        title: "Credit Request",
                        items: creditRequestList,
                        selectedValue: selectedCreditRequest,
                        selectedFilter:
                            selectedCreditRequest != null ? true : false,
                        onItemSelected: (value) {
                          Utils.printLog("Selected Credit Request $value");

                          ref.read(selectedFilterProvider.notifier).state =
                              value;
                          setState(() {
                            selectedCreditRequest = value;
                          });
                          Utils.printLog(
                              "selectedCreditRequest $selectedCreditRequest");

                          ref
                              .read(selectedCreditCustomerProvider.notifier)
                              .state = item;

                          Future.delayed(Duration(milliseconds: 50), () {
                            if (selectedCreditRequest == "Fuel") {
                              NavUtil.navigateToPushScreen(
                                  context, const FuelCreditRequestScreen());
                            } else {
                              NavUtil.navigateToPushScreen(context,
                                  const NonFuelCreditRequestScreen()); // Change to a different screen
                            }
                          });
                        },
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.customerName!,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w500,
                                    Constant.CONTAINER_SIZE_18,
                                  ),
                                ),
                                if (item.companyName != null)
                                  Text(
                                    item.companyName!,
                                    style: AppStyles.customTextStyle(
                                      context,
                                      const Color(0xFF666666),
                                      FontWeight.w500,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Color(0xFF666666),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => Center(child: Text("$err")),
        );
  }

  Widget _buildCreditStatusList() {
    List<Map<String, String>> creditStatusData = [
      {"name": "John Doe", "date": "27-03-2025 10:30", "type": "Fuel"},
      {"name": "Jane Smith", "date": "27-04-2025 10:30", "type": "Non-Fuel"},
      {"name": "Mike Johnson", "date": "15-03-2025 09:15", "type": "Fuel"},
    ];

    // Convert string dates to DateTime objects and group by "MMM-yyyy"
    Map<String, List<Map<String, String>>> groupedData = {};

    for (var item in creditStatusData) {
      DateTime date = DateFormat("dd-MM-yyyy HH:mm").parse(item["date"]!);
      String monthYear =
          DateFormat("MMMM-yyyy").format(date); // e.g., "March-2025"

      if (!groupedData.containsKey(monthYear)) {
        groupedData[monthYear] = [];
      }
      groupedData[monthYear]!.add(item);
    }

    return ListView(
      children: groupedData.entries.expand((entry) {
        return [
          Container(
            decoration: AppStyles.listCardHeaderContainerDecoration(context),
            margin: const EdgeInsets.symmetric(
              vertical: 10,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Text(
                entry.key,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  18,
                ),
              ),
            ),
          ),
          ...entry.value
              .map((data) => _buildCreditStatusListItem(data))
              .toList(),
        ];
      }).toList(),
    );
  }

  Widget _buildCreditStatusListItem(Map<String, String> data) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardContainerDecoration(
          context), // Pass context if needed
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data["name"]!,
                  style: AppStyles.customTextStyle(
                    context,
                    Colors.black,
                    FontWeight.w500,
                    18,
                  ),
                ),
                Text(
                  "${data["date"]!}",
                  style: AppStyles.customTextStyle(
                    context,
                    const Color(0xFF666666),
                    FontWeight.w400,
                    14,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                data["type"]!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
              IconButton(
                alignment: Alignment.centerRight,
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: () {
                  if (data["type"] == "Non-Fuel") {
                    NavUtil.navigateToPushScreen(
                        context,
                        CreditPendingApproval(
                          name: data["name"] ?? "Default Name",
                          date: data["date"] ?? "Default Date",
                          company: data["companyName"] ?? " Company Name",
                        ));
                  } else {
                    NavUtil.navigateToPushScreen(
                        context,
                        CreditPendingApprovedFuel(
                          name: data["name"] ?? "Default Name",
                          date: data["date"] ?? "Default Date",
                          company: data["companyName"] ?? " Company Name",
                        ));
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvanceSalaryList() {
    List<Map<String, String>> advanceSalaryList = [
      {
        "name": "Employee A",
        "date": "27-03-2025 10:30",
        "month": "March",
        "purpose": "To Fuel Buses",
        "salary": "₹20,000",
        "status": "Approved"
      },
      {
        "name": "Employee B",
        "date": "27-04-2025 10:30",
        "salary": "₹25,000",
        "month": "April",
        "purpose": "To Fuel Containers",
        "status": "Pending"
      },
      {
        "name": "Employee C",
        "date": "15-03-2025 09:15",
        "salary": "₹18,000",
        "month": "March",
        "purpose": "To Fuel Car",
        "status": "Approved"
      },
      {
        "name": "Employee D",
        "date": "15-05-2025 09:15",
        "salary": "₹18,000",
        "month": "May",
        "purpose": "To Fuel Tank",
        "status": "Rejected"
      },
    ];

    // Convert string dates to DateTime objects and group by "MMM-yyyy"
    Map<String, List<Map<String, String>>> groupedData = {};

    for (var item in advanceSalaryList) {
      DateTime date = DateFormat("dd-MM-yyyy HH:mm").parse(item["date"]!);
      String monthYear =
          DateFormat("MMMM-yyyy").format(date); // e.g., "March-2025"

      if (!groupedData.containsKey(monthYear)) {
        groupedData[monthYear] = [];
      }
      groupedData[monthYear]!.add(item);
    }

    return ListView(
      children: groupedData.entries.expand((entry) {
        return [
          GestureDetector(
            onTap: () {
              // leaveBottomSheet(context, ref, shiftList, id, shiftList.startDate,
              //     shiftList.endDate, status);
            },
            child: Container(
              decoration: AppStyles.listCardHeaderContainerDecoration(context),
              margin: const EdgeInsets.symmetric(
                vertical: 10,
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                child: Text(
                  entry.key,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    18,
                  ),
                ),
              ),
            ),
          ),
          ...entry.value.map((data) => _buildListItem(data)).toList(),
        ];
      }).toList(),
    );
  }

  void leaveBottomSheet(BuildContext context, shiftList) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      builder: (context) {
        return ViewAdvanceSalaryBottomSheet(
          shiftList: shiftList,
        );
      },
    );
  }

  Widget _buildListItem(Map<String, String> data) {
    return GestureDetector(
      onTap: () {
        leaveBottomSheet(context, data);
        // leaveBottomSheet();
      },
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        padding: const EdgeInsets.all(10),
        decoration: AppStyles.listCardContainerDecoration(
            context), // Pass context if needed
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data["name"]!,
                  style: AppStyles.customTextStyle(
                    context,
                    Colors.black,
                    FontWeight.w500,
                    18,
                  ),
                ),
                Text(
                  "Advance Salary: ${data["salary"]!}",
                  style: AppStyles.customTextStyle(
                    context,
                    const Color(0xFF666666),
                    FontWeight.w400,
                    14,
                  ),
                ),
              ],
            ),
            Text(
              data["status"]!,
              style: AppStyles.customTextStyle(
                context,
                data["status"] == "Approved" ? Colors.green : Colors.red,
                FontWeight.w400,
                14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onSubmitted: (value) {
        Utils.printLog("selectedsearchData ::: $value ");
        ref.read(selectedsearchData.notifier).state = value;

        final SEARCHWORD = ref.watch(selectedsearchData);
        Utils.printLog("SEARCHWORD  ::::::::: $SEARCHWORD");
        ref.invalidate(getCreditCustomerListProvider(SEARCHWORD));
      },
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      keyboardType: TextInputType.visiblePassword,
      controller: _searchWord,
      decoration: InputDecoration(
        prefixIcon: IconButton(
          icon: SvgPicture.asset(
            ImageAndSvgUtils.SEARCH_SVG,
            color: const Color(0xFF666666),
          ),
          onPressed: () {},
        ),

        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        hintText: "Search by Customer Name",
        hintStyle: AppStyles.placeholder(context),
        filled: true,
        fillColor: Constant.WHITE_PRIMARY,
        // Default Border
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF666666),
            width: 0.3,
          ),
        ),

        // Focused Border (When clicked)
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF007A4D), // Green Border when focused
            width: 1.5,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF666666),
            width: 0.2, // Reduced width
          ),
        ),
      ),
    );
  }
}
