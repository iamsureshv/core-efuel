import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/advance_salary/view_advance_salary_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_approved_non_fuel_credit.dart';
import 'package:efuelsoft/widgets/filter_bottom_sheet.dart';

class CreditScreen extends ConsumerStatefulWidget {
  const CreditScreen({super.key});

  @override
  ConsumerState<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends ConsumerState<CreditScreen> {
  int selectedTabIndex = 0;
  bool isLoading = true;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchWord = TextEditingController();
  int currentPage = 1;
  String selectedLeaveType = '';
  String? selectedStatus;
  String? selectedCreditStatus;
  String? selectedStock;
  String selectedMonth = "All";
  String? role;
  String? selectedCreditRequest;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  final List<String> credit = [
    "Pending/Approved",
    "Rejected",
  ];

  final List<String> creditRequestList = [
    "Fuel",
    "Non Fuel",
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchWord = ref.watch(selectedsearchData);
    SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE).then((value) {
      role = value;
      // Utils.printLog('role ${role}');
      setState(() {
        role = value;
      });
    });
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(
            context, const CustomerAttendentDashboardScreen());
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
            onPressed: () async {
              NavUtil.navigateToPushScreen(
                  context, const CustomerAttendentDashboardScreen());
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
                            itemCount: ListUtil.monthList.length + 1,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              bool isAllSelected =
                                  index == 0 && selectedMonth == "All";
                              bool isSelected = index > 0 &&
                                  selectedMonth ==
                                      ListUtil.monthList[index - 1];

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
                                            ? Colors.green
                                            : Colors.transparent,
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
                if (selectedTabIndex != 2) SizedBox(height: Constant.SIZE_05),
                if (selectedTabIndex != 2) _buildSearchBar(),
                Expanded(
                  child: selectedTabIndex == 0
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

  void _showLeaveRequestBottomSheet() {
    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: const CreateAdvanceSalaryBottomSheet(isEdit: false),
    );
    // showModalBottomSheet(
    //   context: context,
    //   backgroundColor: Colors.transparent,
    //   isScrollControlled: true,
    //   useSafeArea: true,
    //   shape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(
    //         top: Radius.circular(Constant.CONTAINER_SIZE_20)),
    //   ),
    //   builder: (BuildContext context) {
    //     return Padding(
    //       padding:
    //           EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    //       child: CreateAdvanceSalaryBottomSheet(isEdit: false),
    //     );
    //   },
    // );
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
        if (index == 1) {
          ref.invalidate(getCreditListProvider);
        } else if (index == 0) {
          ref.invalidate(getCreditCustomerListProvider);
        } else if (index == 2) {
          ref.invalidate(getAdvanceSalaryListProvider);
        }

        ref.invalidate(selectedsearchData);
        ref.invalidate(searchQueryProvider);
        setState(() {
          selectedTabIndex = index;
          _searchWord.text = '';
          FocusScope.of(context).unfocus();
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
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCreditCustomerListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }
            final filteredData = data.where((item) {
              return (item.createdBy?.toLowerCase().contains(searchQuery) ??
                      false) ||
                  (item.customerName?.toLowerCase().contains(searchQuery) ??
                      false);
            }).toList();
            if (filteredData.isEmpty) {
              return Center(
                child: Text(
                  "No Data Found",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.only(top: Constant.SIZE_08),
              child: ListView.builder(
                itemCount: filteredData.length,
                itemBuilder: (context, index) {
                  final item = filteredData[index];

                  return GestureDetector(
                    onTap: () {
                      // if (item.createdByEmailId == "No credits created" ||
                      //     item.createdByEmailId == "User not found") {
                      //   Utils.showToasts("No credits created for this users",
                      //       context, ToastGravity.CENTER);
                      // } else {
                      showSelectionBottomSheet(
                        context: context,
                        title: "Credit Request",
                        items: creditRequestList,
                        selectedValue: selectedCreditRequest,
                        selectedFilter:
                            selectedCreditRequest != null ? true : false,
                        onItemSelected: (value) {
                          Utils.printLog("Selected Credit Request $value");

                          // ref.read(selectedFilterProvider.notifier).state =
                          //     value;
                          setState(() {
                            selectedCreditRequest = value;
                          });
                          Utils.printLog(
                              "selectedCreditRequest $selectedCreditRequest");
                          ref.invalidate(fuelAndNonFuelProvider);

                          ref
                              .read(selectedCreditCustomerProvider.notifier)
                              .state = item;

                          Future.delayed(const Duration(milliseconds: 50), () {
                            if (selectedCreditRequest == "Fuel") {
                              NavUtil.navigateToPushScreen(context,
                                  const FuelCreditRequestScreen(isEdit: false));
                            } else {
                              NavUtil.navigateToPushScreen(
                                context,
                                const NonFuelCreditRequestScreen(isEdit: false),
                              );
                            }
                          });
                        },
                      );
                      // }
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
          loading: () => Center(
            child: ColorLoader3(),
          ),
          error: (err, stack) => Center(
            child: Text(
              "$err",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        );
  }

  Widget _buildCreditStatusList() {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final selectedFilters = ref.watch(originalFiltersProvider);

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });

    return ref.watch(getCreditListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return Center(
                child: Text(
                  "No Data Available",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              );
            }

            final filteredData = (searchQuery.isEmpty &&
                    selectedFilters.isEmpty)
                ? data
                : data.where((item) {
                    final matchesSearch = searchQuery.isEmpty ||
                        (item.createdBy?.toLowerCase().contains(searchQuery) ??
                            false) ||
                        (item.customerName
                                ?.toLowerCase()
                                .contains(searchQuery) ??
                            false);

                    if (selectedFilters.isEmpty) {
                      return matchesSearch; // Only filter by searchQuery
                    }

                    if (item.createdDate == null) return false;

                    try {
                      DateTime date = DateFormat("dd-MM-yyyy HH:mm")
                          .parse(item.createdDate!.trim());
                      String monthYear = DateFormat("MMMM-yyyy").format(date);

                      final matchesFilters =
                          selectedFilters.entries.every((filter) {
                        final key = filter.key;
                        final value = filter.value.trim();

                        if (key == "Credit Status") {
                          return value.split('/').contains(item.status);
                        } else if (key == "Stock") {
                          return item.creditReqType == value;
                        } else if (key == "Month") {
                          return monthYear == value;
                        }
                        return true;
                      });

                      return matchesSearch && matchesFilters;
                    } catch (e) {
                      Utils.printLog("Error parsing date: $e");
                      return false;
                    }
                  }).toList();

            // **Check if filteredData is empty**
            if (filteredData.isEmpty) {
              return Center(
                child: Text(
                  "No Data Found",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              );
            }

            Map<String, List<GetCreditListModel>> groupedData = {};

            for (var item in filteredData) {
              if (item.createdDate != null && item.createdDate!.isNotEmpty) {
                try {
                  DateTime date =
                      DateFormat("dd-MM-yyyy HH:mm").parse(item.createdDate!);
                  String monthYear = DateFormat("MMMM-yyyy").format(date);

                  if (!groupedData.containsKey(monthYear)) {
                    groupedData[monthYear] = [];
                  }
                  groupedData[monthYear]!.add(item);
                } catch (e) {
                  Utils.printLog(
                      "Date parsing error: ${item.createdDate} - $e");
                }
              }
            }

            var sortedKeys = groupedData.keys.toList()
              ..sort((a, b) {
                DateTime dateA = DateFormat("MMMM-yyyy").parse(a);
                DateTime dateB = DateFormat("MMMM-yyyy").parse(b);
                return dateB.compareTo(dateA); // Newest month first
              });

            return ListView(
              padding: EdgeInsets.only(top: Constant.SIZE_08),
              children: sortedKeys.expand((monthYear) {
                groupedData[monthYear]!.sort((a, b) {
                  DateTime dateA =
                      DateFormat("dd-MM-yyyy HH:mm").parse(a.createdDate!);
                  DateTime dateB =
                      DateFormat("dd-MM-yyyy HH:mm").parse(b.createdDate!);
                  return dateB.compareTo(dateA); // Newest entries first
                });

                return [
                  Container(
                    decoration:
                        AppStyles.listCardHeaderContainerDecoration(context),
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 10),
                      child: Text(
                        monthYear,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          18,
                        ),
                      ),
                    ),
                  ),
                  ...groupedData[monthYear]!.map((item) {
                    return GestureDetector(
                      onTap: () {
                        ref.invalidate(fuelAndNonFuelProvider);
                        ref.read(selectedCreditListProvider.notifier).state =
                            item;

                        switch (item.status) {
                          case "Rejected":
                            Utils.printLog("I'm in Rejected;");
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                        Constant.CONTAINER_SIZE_20)),
                              ),
                              backgroundColor: Constant.WHITE_SECONDARY,
                              builder: (context) {
                                return ViewRejectedCreditBottomSheet(
                                    shiftList: item);
                              },
                            );
                            break;

                          case "Approved":
                            switch (item.creditReqType) {
                              case "Non Fuel":
                                Utils.printLog(
                                    "I'm in Approved/Completed Non Fuel;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  ViewApprovedNonFuelCreditApproval(
                                    id: item.customerId ?? 0,
                                    creditId: 0,
                                    status: item.status!,
                                    creditIds: item.creditIds!,
                                    name: item.customerName ?? "Default Name",
                                    date: item.createdDate ?? "Default Date",
                                    company: item.companyName ?? "Company Name",
                                  ),
                                );
                                break;

                              case "Fuel":
                                Utils.printLog(
                                    "I'm in Approved/Completed Fuel;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  ViewApprovedCreditFuel(
                                    id: item.customerId!,
                                    creditIds: item.creditIds!,
                                    name: item.customerName!,
                                    date: item.createdDate!,
                                    company: item.companyName!,
                                    status: item.status!,
                                  ),
                                );
                                break;
                            }
                            break;

                          case "Completed":
                            switch (item.creditReqType) {
                              case "Non Fuel":
                                Utils.printLog(
                                    "I'm in Approved/Completed Non Fuel;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  ViewApprovedNonFuelCreditApproval(
                                    id: item.customerId ?? 0,
                                    creditId: 0,
                                    status: item.status!,
                                    creditIds: item.creditIds!,
                                    name: item.customerName ?? "Default Name",
                                    date: item.createdDate ?? "Default Date",
                                    company: item.companyName ?? "Company Name",
                                  ),
                                );
                                break;

                              case "Fuel":
                                Utils.printLog("I'm in Completed Fuel Credit");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  ViewCompletedCreditFuel(
                                    id: item.customerId!,
                                    creditIds: item.creditIds!,
                                    name: item.customerName!,
                                    date: item.createdDate!,
                                    company: item.companyName!,
                                    status: item.status!,
                                  ),
                                );
                                break;
                            }
                            break;

                          default:
                            switch (item.creditReqType) {
                              case "Non Fuel":
                                Utils.printLog("I'm in Pending Non Fuel;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  CreditPendingApproval(
                                    id: item.customerId ?? 0,
                                    creditId: 0,
                                    name: item.customerName ?? "Default Name",
                                    date: item.createdDate ?? "Default Date",
                                    company: item.companyName ?? "Company Name",
                                  ),
                                );
                                break;

                              case "Fuel":
                                Utils.printLog("I'm in Pending Fuel;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  CreditPendingApprovedFuel(
                                    id: item.customerId ?? 0,
                                    creditId: 0,
                                    name: item.customerName ?? "Default Name",
                                    date: item.createdDate ?? "Default Date",
                                    company: item.companyName ?? "Company Name",
                                  ),
                                );
                                break;

                              default:
                                Utils.printLog("I'm in Final Else;");
                                NavUtil.navigateToPushScreen(
                                  context,
                                  ViewApprovedCreditFuel(
                                      id: item.customerId!,
                                      creditIds: item.creditIds!,
                                      name: item.customerName!,
                                      date: item.createdDate!,
                                      company: item.companyName!,
                                      status: item.status!),
                                );
                                break;
                            }
                        }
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
                                  if (item.status != null)
                                    Text(
                                      item.status!,
                                      style: AppStyles.customTextStyle(
                                        context,
                                        handleColors(item.status!),
                                        FontWeight.w500,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (item.creditReqType != null)
                              Text(
                                item.creditReqType!,
                                style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF666666),
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            const SizedBox(width: 20),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Color(0xFF666666),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ];
              }).toList(),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (err, stack) => Center(
              child: Text(
            "$err",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          )),
        );
  }

  handleColors(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present" || "Approved":
        return const Color(0xFF268F5D);
      case "Pending":
        return const Color(0xFFFFC107);
      case "Approve":
        return const Color(0xFF268F5D);
      case "Leave":
        return const Color(0xFFF44336);
      case "Rejected":
        return const Color(0xFFF44336);
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }

  // Widget _buildAdvanceSalaryList() {
  //   final params = jsonEncode({"userId": loginUserId.toString()});
  //   final salaryDataAsync = ref.watch(getAdvanceSalaryListProvider(params));

  //   return salaryDataAsync.when(
  //     data: (salarydata) {

  //       final List<AdvanceSalaryList> data = salarydata.advanceSalaryList ?? [];

  //       if (data.isEmpty) {
  //         return _buildNoDataWidget("No Data Available");
  //       }

  //       final int currentYear = DateTime.now().year;

  //       // Filter data based on selected month
  //       final filteredData = data.where((item) {
  //         final dateStr = item.requestedDate;
  //         if (dateStr == null || dateStr.isEmpty) return false;

  //         try {
  //           final date = DateFormat("dd-MM-yyyy").parse(dateStr);
  //           final itemMonth = DateFormat("MMMM").format(date);
  //           return selectedMonth == "All" ||
  //               (itemMonth == selectedMonth && date.year == currentYear);
  //         } catch (e) {
  //           Utils.printLog("Date parse error: $dateStr - $e");
  //           return false;
  //         }
  //       }).toList();

  //       // Group by Month-Year
  //       final Map<String, List<AdvanceSalaryListModel>> groupedData = {};
  //       for (var item in filteredData) {
  //         try {
  //           final date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
  //           final key = "${DateFormat("MMMM").format(date)}-${date.year}";
  //           groupedData.putIfAbsent(key, () => []).add(item);
  //         } catch (_) {}
  //       }

  //       final sortedKeys = groupedData.keys.toList()
  //         ..sort((a, b) {
  //           final dateA = DateFormat("MMMM-yyyy").parse(a);
  //           final dateB = DateFormat("MMMM-yyyy").parse(b);
  //           return dateB.compareTo(dateA);
  //         });

  //       if (groupedData.isEmpty) {
  //         return _buildNoDataWidget(
  //             "No data found for this $selectedMonth month");
  //       }

  //       return ListView(
  //         padding: const EdgeInsets.only(top: 8),
  //         children: sortedKeys.expand((monthYear) {
  //           final items = groupedData[monthYear]!;
  //           items.sort((a, b) => DateFormat("dd-MM-yyyy")
  //               .parse(b.requestedDate!)
  //               .compareTo(DateFormat("dd-MM-yyyy").parse(a.requestedDate!)));

  //           return [
  //             _buildMonthHeader(monthYear),
  //             ...items.map(_buildAdvanceSalaryItem).toList(),
  //           ];
  //         }).toList(),
  //       );
  //     },
  //     loading: () => Center(child: ColorLoader3()),
  //     error: (err, _) => _buildNoDataWidget("Error: $err"),
  //   );
  // }

  Widget _buildAdvanceSalaryList() {
    final params = jsonEncode({"userId": loginUserId.toString()});
    final salaryDataAsync = ref.watch(getAdvanceSalaryListProvider(params));

    return salaryDataAsync.when(
      data: (salarydata) {
        final List<AdvanceSalaryList> data = salarydata.advanceSalaryList ?? [];

        if (data.isEmpty) {
          return _buildNoDataWidget("No Data Available");
        }

        final int currentYear = DateTime.now().year;

        // Filter data based on selected month
        final filteredData = data.where((item) {
          final dateStr = item.requestedDate;
          if (dateStr == null || dateStr.isEmpty) return false;

          try {
            final date = DateFormat("dd-MM-yyyy").parse(dateStr);
            final itemMonth = DateFormat("MMMM").format(date);
            return selectedMonth == "All" ||
                (itemMonth == selectedMonth && date.year == currentYear);
          } catch (e) {
            Utils.printLog("Date parse error: $dateStr - $e");
            return false;
          }
        }).toList();

        // Group by Month-Year
        final Map<String, List<AdvanceSalaryList>> groupedData = {};
        for (var item in filteredData) {
          try {
            final date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
            final key = "${DateFormat("MMMM").format(date)}-${date.year}";
            groupedData.putIfAbsent(key, () => []).add(item);
          } catch (_) {}
        }

        final sortedKeys = groupedData.keys.toList()
          ..sort((a, b) {
            final dateA = DateFormat("MMMM-yyyy").parse(a);
            final dateB = DateFormat("MMMM-yyyy").parse(b);
            return dateB.compareTo(dateA);
          });

        if (groupedData.isEmpty) {
          return _buildNoDataWidget(
              "No data found for this $selectedMonth month");
        }

        return ListView(
          padding: const EdgeInsets.only(top: 8),
          children: sortedKeys.expand((monthYear) {
            final items = groupedData[monthYear]!;

            items.sort((a, b) => DateFormat("dd-MM-yyyy")
                .parse(b.requestedDate!)
                .compareTo(DateFormat("dd-MM-yyyy").parse(a.requestedDate!)));

            return [
              _buildMonthHeader(monthYear),
              ...items.map((item) => _buildAdvanceSalaryItem(item)).toList(),
            ];
          }).toList(),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => _buildNoDataWidget("Error: $err"),
    );
  }

  Widget _buildNoDataWidget(String message) => Center(
        child: Text(
          message,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      );

  Widget _buildMonthHeader(String monthYear) => Container(
        decoration: AppStyles.listCardHeaderContainerDecoration(context),
        margin: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_10),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Constant.CONTAINER_SIZE_10,
            horizontal: Constant.CONTAINER_SIZE_10,
          ),
          child: Text(
            monthYear,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
        ),
      );

  Widget _buildAdvanceSalaryItem(AdvanceSalaryList item) {
    return GestureDetector(
      onTap: () {
        Utils.showAnimatedBottomDialog(
          context: context,
          header: "",
          child: ViewPendingAdvanceSalaryBottomSheet(data: item),
        );
        // showModalBottomSheet(
        //   context: context,
        //   isScrollControlled: true,
        //   shape: RoundedRectangleBorder(
        //     borderRadius: BorderRadius.vertical(
        //       top: Radius.circular(Constant.CONTAINER_SIZE_20),
        //     ),
        //   ),
        //   backgroundColor: Constant.WHITE_SECONDARY,
        //   builder: (context) {
        //     return ViewPendingAdvanceSalaryBottomSheet(data: item);
        //   },
        // );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.purpose ?? '',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  if (item.requestedDate != null)
                    Text(
                      item.requestedDate!,
                      style: AppStyles.customTextStyle(
                        context,
                        const Color(0xFF666666),
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  if (item.status != null)
                    Text(
                      item.status!,
                      style: AppStyles.customTextStyle(
                        context,
                        handleColors(item.status!),
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                ],
              ),
            ),
            if (item.requestedAmount != null)
              Text(
                item.requestedAmount.toString(),
                style: AppStyles.customTextStyle(
                  context,
                  const Color(0xFF666666),
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            const SizedBox(width: 20),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Color(0xFF666666),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildNoDataWidget(String message) => Center(
  //       child: Text(
  //         message,
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_PRIMARY,
  //           FontWeight.w500,
  //           Constant.CONTAINER_SIZE_16,
  //         ),
  //       ),
  //     );

  // Widget _buildMonthHeader(String monthYear) => Container(
  //       margin: const EdgeInsets.symmetric(vertical: 10),
  //       decoration: AppStyles.listCardHeaderContainerDecoration(context),
  //       padding: const EdgeInsets.all(10),
  //       child: Text(
  //         monthYear,
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_PRIMARY,
  //           Constant.FONT_WEIGHT_400,
  //           Constant.CONTAINER_SIZE_18,
  //         ),
  //       ),
  //     );

  // Widget _buildAdvanceSalaryItem(AdvanceSalaryListModel item) =>
  //     GestureDetector(
  //       onTap: () {
  //         ref.invalidate(fuelAndNonFuelProvider);
  //         showModalBottomSheet(
  //           context: context,
  //           isScrollControlled: true,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(
  //               top: Radius.circular(Constant.CONTAINER_SIZE_20),
  //             ),
  //           ),
  //           backgroundColor: Constant.WHITE_SECONDARY,
  //           builder: (_) => ViewPendingAdvanceSalaryBottomSheet(data: item),
  //         );
  //       },
  //       child: Container(
  //         margin: const EdgeInsets.only(bottom: 10),
  //         padding: const EdgeInsets.all(10),
  //         decoration: AppStyles.listCardContainerDecoration(context),
  //         child: Row(
  //           children: [
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     item.purpose ?? '',
  //                     style: AppStyles.customTextStyle(
  //                       context,
  //                       Constant.BLACK_PRIMARY,
  //                       FontWeight.w500,
  //                       Constant.CONTAINER_SIZE_18,
  //                     ),
  //                   ),
  //                   if (item.requestedDate != null)
  //                     Text(
  //                       item.requestedDate!,
  //                       style: AppStyles.customTextStyle(
  //                         context,
  //                         const Color(0xFF666666),
  //                         FontWeight.w500,
  //                         Constant.CONTAINER_SIZE_14,
  //                       ),
  //                     ),
  //                   if (item.status != null)
  //                     Text(
  //                       item.status!,
  //                       style: AppStyles.customTextStyle(
  //                         context,
  //                         handleColors(item.status!),
  //                         FontWeight.w500,
  //                         Constant.CONTAINER_SIZE_14,
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //             ),
  //             if (item.requestedAmount != null)
  //               Text(
  //                 item.requestedAmount.toString(),
  //                 style: AppStyles.customTextStyle(
  //                   context,
  //                   const Color(0xFF666666),
  //                   FontWeight.w500,
  //                   Constant.CONTAINER_SIZE_14,
  //                 ),
  //               ),
  //             const SizedBox(width: 20),
  //             const Icon(Icons.arrow_forward_ios,
  //                 size: 16, color: Color(0xFF666666)),
  //           ],
  //         ),
  //       ),
  //     );

  // Widget _buildAdvanceSalaryList() {
  //   var params = jsonEncode({
  //     "userId": loginUserId.toString(),
  //   });
  //   final salaryDataAsync = ref.watch(getAdvanceSalaryListProvider(params));
  //   return salaryDataAsync.when(
  //     data: (salarydata) {
  //       final data = salarydata.advanceSalaryList;
  //       if (data == null) {
  //         return Center(
  //             child: Text(
  //           "No Data Available",
  //           style: AppStyles.customTextStyle(
  //             context,
  //             Constant.BLACK_PRIMARY,
  //             FontWeight.w500,
  //             Constant.CONTAINER_SIZE_16,
  //           ),
  //         ));
  //       }

  //       // Define the current year
  //       int currentYear = DateTime.now().year;

  //       // Step 1: Filter the data
  //       List<AdvanceSalaryListModel> filteredData = data.where((item) {
  //         if (item.requestedDate == null || item.requestedDate!.isEmpty) {
  //           return false;
  //         }
  //         try {
  //           DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
  //           String itemMonth = DateFormat("MMMM").format(date);
  //           int itemYear = date.year;
  //           if (selectedMonth == "All") {
  //             return true;
  //           }
  //           // Include items that match the selected month and current year
  //           return itemMonth == selectedMonth && itemYear == currentYear;
  //         } catch (e) {
  //           Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
  //           return false;
  //         }
  //       }).toList();

  //       // Step 2: Group the filtered data by 'Month-Year'
  //       Map<String, List<AdvanceSalaryListModel>> groupedData = {};
  //       for (var item in filteredData) {
  //         try {
  //           DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
  //           String itemMonth = DateFormat("MMMM").format(date);
  //           int itemYear = date.year;
  //           String key = "$itemMonth-$itemYear";

  //           if (!groupedData.containsKey(key)) {
  //             groupedData[key] = [];
  //           }
  //           groupedData[key]!.add(item);
  //         } catch (e) {
  //           Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
  //         }
  //       }

  //       var sortedKeys = groupedData.keys.toList()
  //         ..sort((a, b) {
  //           DateTime dateA = DateFormat("MMMM-yyyy").parse(a);
  //           DateTime dateB = DateFormat("MMMM-yyyy").parse(b);
  //           return dateB.compareTo(dateA);
  //         });

  //       return groupedData.isEmpty
  //           ? Center(
  //               child: Text(
  //                 'No data found for this $selectedMonth month',
  //                 style: AppStyles.customTextStyle(
  //                   context,
  //                   Constant.BLACK_PRIMARY,
  //                   FontWeight.w500,
  //                   Constant.CONTAINER_SIZE_16,
  //                 ),
  //               ),
  //             )
  //           : ListView(
  //               padding: EdgeInsets.only(top: Constant.SIZE_08),
  //               children: sortedKeys.expand((monthYear) {
  //                 // Sort items within the month by createdDate in descending order
  //                 groupedData[monthYear]!.sort((a, b) {
  //                   DateTime dateA =
  //                       DateFormat("dd-MM-yyyy").parse(a.requestedDate!);
  //                   DateTime dateB =
  //                       DateFormat("dd-MM-yyyy").parse(b.requestedDate!);
  //                   return dateB.compareTo(dateA);
  //                 });

  //                 return [
  //                   Container(
  //                     decoration:
  //                         AppStyles.listCardHeaderContainerDecoration(context),
  //                     margin: EdgeInsets.symmetric(
  //                         vertical: Constant.CONTAINER_SIZE_10),
  //                     child: Padding(
  //                       padding: EdgeInsets.symmetric(
  //                           vertical: Constant.CONTAINER_SIZE_10,
  //                           horizontal: Constant.CONTAINER_SIZE_10),
  //                       child: Text(
  //                         monthYear,
  //                         style: AppStyles.customTextStyle(
  //                           context,
  //                           Constant.BLACK_PRIMARY,
  //                           Constant.FONT_WEIGHT_400,
  //                           Constant.CONTAINER_SIZE_18,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   ...groupedData[monthYear]!.map((item) {
  //                     return GestureDetector(
  //                       onTap: () {
  //                         ref.invalidate(fuelAndNonFuelProvider);
  //                         showModalBottomSheet(
  //                           context: context,
  //                           isScrollControlled: true,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.vertical(
  //                               top:
  //                                   Radius.circular(Constant.CONTAINER_SIZE_20),
  //                             ),
  //                           ),
  //                           backgroundColor: Constant.WHITE_SECONDARY,
  //                           builder: (context) {
  //                             return ViewPendingAdvanceSalaryBottomSheet(
  //                               data: item,
  //                             );
  //                           },
  //                         );
  //                       },
  //                       child: Container(
  //                         margin: const EdgeInsets.only(bottom: 10),
  //                         padding: const EdgeInsets.all(10),
  //                         decoration:
  //                             AppStyles.listCardContainerDecoration(context),
  //                         child: Row(
  //                           children: [
  //                             Expanded(
  //                               child: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   Text(
  //                                     item.purpose!,
  //                                     style: AppStyles.customTextStyle(
  //                                       context,
  //                                       Constant.BLACK_PRIMARY,
  //                                       FontWeight.w500,
  //                                       Constant.CONTAINER_SIZE_18,
  //                                     ),
  //                                   ),
  //                                   if (item.requestedDate != null)
  //                                     Text(
  //                                       item.requestedDate!,
  //                                       style: AppStyles.customTextStyle(
  //                                         context,
  //                                         const Color(0xFF666666),
  //                                         FontWeight.w500,
  //                                         Constant.CONTAINER_SIZE_14,
  //                                       ),
  //                                     ),
  //                                   if (item.status != null)
  //                                     Text(
  //                                       item.status!,
  //                                       style: AppStyles.customTextStyle(
  //                                         context,
  //                                         handleColors(item.status!),
  //                                         FontWeight.w500,
  //                                         Constant.CONTAINER_SIZE_14,
  //                                       ),
  //                                     ),
  //                                 ],
  //                               ),
  //                             ),
  //                             if (item.requestedAmount != null)
  //                               Text(
  //                                 item.requestedAmount.toString(),
  //                                 style: AppStyles.customTextStyle(
  //                                   context,
  //                                   const Color(0xFF666666),
  //                                   FontWeight.w500,
  //                                   Constant.CONTAINER_SIZE_14,
  //                                 ),
  //                               ),
  //                             const SizedBox(width: 20),
  //                             const Icon(
  //                               Icons.arrow_forward_ios,
  //                               size: 16,
  //                               color: Color(0xFF666666),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     );
  //                   }).toList(),
  //                 ];
  //               }).toList(),
  //             );
  //     },
  //     loading: () => Center(
  //       child: ColorLoader3(),
  //     ),
  //     error: (err, stack) => Center(
  //       child: Text(
  //         "$err",
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_PRIMARY,
  //           FontWeight.w500,
  //           Constant.CONTAINER_SIZE_16,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  final searchQueryProvider = StateProvider<String>((ref) => '');

  Widget _buildSearchBar() {
    return TextField(
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      keyboardType: TextInputType.visiblePassword,
      controller: _searchWord,
      onChanged: (value) {
        ref.read(searchQueryProvider.notifier).state = value;
      },
      decoration: InputDecoration(
        prefixIcon: IconButton(
          icon: SvgPicture.asset(
            ImageAndSvgUtils.SEARCH_SVG,
            color: const Color(0xFF666666),
          ),
          onPressed: () {},
        ),

        suffixIcon: selectedTabIndex == 1
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.FILTER_SVG,
                  color: const Color(0xFF666666),
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    builder: (context) => FilterBottomSheet(),
                  );
                },
              )
            : (_searchWord.text.isNotEmpty)
                ? IconButton(
                    icon: SvgPicture.asset(
                      ImageAndSvgUtils.CLOSE_SVG,
                      color: const Color(0xFF666666),
                    ),
                    onPressed: () {
                      _searchWord.clear();
                      ref.invalidate(searchQueryProvider);
                    },
                  )
                : const SizedBox(),

        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        hintText: "Search by Customer Name",
        hintStyle: AppStyles.customTextStyle(
          context,
          const Color(0xFFC6C6C6),
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_14,
        ),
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
