import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/view_credit_request_status/view_approved_non_fuel_credit.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/filter_bottom_sheet.dart';

class AdminCreditListScreen extends ConsumerStatefulWidget {
  const AdminCreditListScreen({super.key});

  @override
  ConsumerState<AdminCreditListScreen> createState() =>
      _AdminCreditListScreenState();
}

enum CreditTab { customerList, creditHistory }

class _AdminCreditListScreenState extends ConsumerState<AdminCreditListScreen> {
  CreditTab selectedTab = CreditTab.customerList;

  // String? _searchWord;
  final TextEditingController _searchWord = TextEditingController();

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userRole = '';
  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userRole = role;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Center(
            child: Text(
              "Credit",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
          leading: const IconButton(
            icon: SizedBox.shrink(),
            onPressed: null,
          ),
          actions: [
            IconButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  isScrollControlled: true,
                  builder: (context) =>
                      const DateRangeBottomSheet(screenFrom: "credit"),
                );
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            ),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Constant.TAB_COLOR,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: TextButton(
                          onPressed: () {
                            setState(
                                () => selectedTab = CreditTab.customerList);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor:
                                selectedTab == CreditTab.customerList
                                    ? Constant.GREEN_PRIMARY
                                    : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: Text(
                            'Customers List',
                            style: AppStyles.customTextStyle(
                              context,
                              selectedTab == CreditTab.customerList
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_18,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = CreditTab.creditHistory);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == CreditTab.creditHistory
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Credit History',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == CreditTab.creditHistory
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildSearchBar(),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: selectedTab == CreditTab.customerList
                    ? buildCustomerList()
                    : buildCreditHistory(),
              )
            ],
          ),
        ),
        floatingActionButton: userRole == "ADMIN"
            ? FloatingActionButton(
                backgroundColor: Constant.GREEN_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_50),
                ),
                foregroundColor: Constant.WHITE_PRIMARY,
                onPressed: () {
                  NavUtil.navigateToPushScreen(
                    context,
                    const AddCreditCustomerScreen(isEdit: false),
                  );
                },
                child: const Icon(Icons.add,
                    size: 24, weight: 26, opticalSize: 29),
              )
            : const SizedBox.shrink(),
        bottomNavigationBar: Utils.buildBottomNavigationBar(3, ref, context),
      ),
    );
  }

  // Customer list widget
  Widget buildCustomerList() {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getCreditCustomerUrl
    });
    return ref.watch(getCreditCustomerListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return Center(
                  child: Text(
                "No Credit Customer Available",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_20,
                ),
              ));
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
                  "No Credit Customer Available for ${_searchWord.text}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
              );
            }

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Padding(
                key: const ValueKey('customerList'),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    final customer = filteredData[index];
                    return CustomerCard(
                      id: customer.id,
                      customerData: customer,
                      name: customer.customerName ?? '',
                      company: customer.companyName?.isNotEmpty == true
                          ? customer.companyName
                          : null,
                    );
                  },
                ),
              ),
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
            ),
          ),
        );
  }

  Widget buildCreditHistory() {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final selectedFilters = ref.watch(originalFiltersProvider);

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getCreditCustomerUrl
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
                      return matchesSearch;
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

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Padding(
                key: const ValueKey('creditHistory'),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView(
                  // padding: EdgeInsets.only(top: Constant.SIZE_08),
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
                        decoration: AppStyles.listCardHeaderContainerDecoration(
                            context),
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
                              Constant.CONTAINER_SIZE_16,
                            ),
                          ),
                        ),
                      ),
                      ...groupedData[monthYear]!.map((item) {
                        return GestureDetector(
                          onTap: () {
                            ref.invalidate(fuelAndNonFuelProvider);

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
                                        name: item.customerName ?? "N/A",
                                        createddate: item.createdDate ?? "N/A",
                                        approveddate: item.approvedDate ?? "",
                                        company:
                                            item.companyName ?? "Company Name",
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
                                        approvedDate: item.approvedDate!,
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
                                        name: item.customerName ?? "N/A",
                                        createddate: item.createdDate ?? "N/A",
                                        approveddate: item.approvedDate ?? "",
                                        company: item.companyName ?? "N/A",
                                      ),
                                    );
                                    break;

                                  case "Fuel":
                                    Utils.printLog(
                                        "I'm in Completed Fuel Credit");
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
                                        name: item.customerName ?? "N/A",
                                        date: item.createdDate ?? "N/A",
                                        company: item.companyName ?? "N/A",
                                      ),
                                    );
                                    break;

                                  case "Fuel":
                                    Utils.printLog("I'm in Pending Fuel;");
                                    ref.invalidate(
                                        getApprovalFuelCreditDetailsProvider);
                                    NavUtil.navigateToPushScreen(
                                      context,
                                      CreditPendingApprovedFuel(
                                        id: item.customerId ?? 0,
                                        creditId: 0,
                                        name: item.customerName ?? "N/A",
                                        date: item.createdDate ?? "N/A",
                                        company: item.companyName ?? "N/A",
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
                                          approvedDate: item.approvedDate!,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      // if (item.createdBy != null)
                                      //   Text(
                                      //     item.createdBy!,
                                      //     style: AppStyles.customTextStyle(
                                      //       context,
                                      //       Constant.BLACK_SECONDARY,
                                      //       FontWeight.w500,
                                      //       Constant.CONTAINER_SIZE_14,
                                      //     ),
                                      //   ),
                                      if (item.createdDate != null)
                                        Text(
                                          Utils.toSlashDateFormat(
                                              item.createdDate ?? ""),
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            FontWeight.w500,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                        ),
                                      if (item.status != null)
                                        Text(
                                          item.status == "Pending"
                                              ? "Customer Attendant Yet To Give"
                                              : item.status ?? "",
                                          // item.status!,
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Utils.handleStatusColor(
                                                item.status!),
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
                                      Constant.BLACK_SECONDARY,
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
                ),
              ),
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

  Widget _buildSearchBar() {
    final selectedFilters = ref.watch(originalFiltersProvider);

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
            color: Constant.BLACK_SECONDARY,
          ),
          onPressed: () {},
        ),

        suffixIcon: selectedTab == CreditTab.creditHistory
            ? Stack(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      ImageAndSvgUtils.FILTER_SVG,
                      color: Constant.BLACK_SECONDARY,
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
                        builder: (context) => const FilterBottomSheet(),
                      );
                    },
                  ),
                  if (selectedFilters.isNotEmpty)
                    Positioned(
                      top: 12,
                      right: 10,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              )
            : (_searchWord.text.isNotEmpty)
                ? IconButton(
                    icon: SvgPicture.asset(
                      ImageAndSvgUtils.CLOSE_SVG,
                      color: Constant.BLACK_SECONDARY,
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
          Constant.GREYISH_BLUE,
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
            color: Constant.GREEN_PRIMARY, // Green Border when focused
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

class CreditHistoryCard extends StatelessWidget {
  final String title;
  final String amount;
  final String date;

  const CreditHistoryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      // padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardContainerDecoration(context),
      // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          'Date: $date',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        trailing: Text(
          amount,
          style: AppStyles.customTextStyle(
            context,
            Constant.GREEN_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        onTap: () {},
      ),
    );
  }
}

class CustomerCard extends ConsumerWidget {
  final int? id;
  final String name;
  final String? company;
  final CreditApprovalListModel customerData;

  const CustomerCard(
      {super.key,
      required this.id,
      required this.name,
      this.company,
      required this.customerData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        title: Text(
          name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: company != null
            ? Text(
                company!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ref.invalidate(getCreditCustomerDetailsProvider);
          ref.invalidate(addCreditCustomerFormProvider);
          ref.invalidate(getAllTransactionProvider);

          NavUtil.navigateToPushScreen(
              context,
              TransactionDetailsScreen(
                  idViewOnly: false, customerId: id ?? 0, customerName: name));
        },
      ),
    );
  }
}
