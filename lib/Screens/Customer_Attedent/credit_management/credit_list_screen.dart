import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_status_and_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/fuel_credit_request_screen.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/non_fuel_credit_request_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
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
  int totalPages = 0;
  int currentPage = 1;
  int intialTotalPages = 0;
  String selectedLeaveType = '';
  String? selectedStatus;
  String? selectedMonth;
  String? selectedCreditRequest;

  final List<Map<String, String>> customers = [
    {"name": "Kiran Kumar"},
    {"name": "Shiva Kumar", "company": "Company Name"},
    {"name": "Suresh", "company": "Company Name"},
    {"name": "Shreedhar"},
  ];

  @override
  void initState() {
    super.initState();
  }

  final List<String> months = [
    "Pending/Approved",
    "Rejected",
  ];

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
                if (selectedTabIndex == 1)
                  SizedBox(height: Constant.CONTAINER_SIZE_15),
                if (selectedTabIndex == 1)
                  Align(
                    alignment: Alignment.topLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildfilterButton(selectedMonth == "Pending/Approved"
                              ? "Pending/Approved"
                              : "Rejected"),
                          SizedBox(width: Constant.SIZE_08),
                          _buildfilterButton("Stock"),
                          SizedBox(width: Constant.SIZE_08),
                          _buildfilterButton("Month"),
                        ],
                      ),
                    ),
                  ),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
                _buildSearchBar(),
                SizedBox(height: Constant.CONTAINER_SIZE_15),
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
      ),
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

  _buildfilterButton(value) {
    return GestureDetector(
      onTap: () {
        if (value == "Pending/Approved" || value == "Rejected") {
          showCreditStatusAndRequestBottomSheet(
            context: context,
            title: "Credit Status",
            items: months,
            selectedValue: selectedMonth,
            selectedFilter: selectedMonth != null ? true : false,
            onItemSelected: (value) {
              Utils.printLog("Selected Month $value");
              ref.read(selectedFilterProvider.notifier).state = value;
              setState(() {
                selectedMonth = value;
              });
            },
          );
        } else if (value == "Stock") {
        } else {}
        setState(() {
          Utils.printLog("selectedTabIndex:: $value");
        });
      },
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_10,
              vertical: Constant.SIZE_08),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14),
              ),
              const SizedBox(
                width: 10,
              ),
              SizedBox(
                height: 20,
                width: 20,
                child: SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                ),
              ),
            ],
          ),
        ),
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
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.WHITE_PRIMARY,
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
    return ListView.builder(
      itemCount: customers.length,
      itemBuilder: (context, index) {
        final customer = customers[index];
        return GestureDetector(
          onTap: () {
            showCreditStatusAndRequestBottomSheet(
              context: context,
              title: "Credit Request",
              items: creditRequestList,
              selectedValue: selectedCreditRequest,
              selectedFilter: selectedCreditRequest != null ? true : false,
              // onItemSelected: (value) {
              //   Utils.printLog("Selected Credit Request $value");

              //   ref.read(selectedFilterProvider.notifier).state = value;
              //   setState(() {
              //     selectedCreditRequest = value;
              //   });

              //   if (selectedCreditRequest == "Fuel") {
              //     NavUtil.navigateToPushScreen(
              //         context, const FuelCreditRequestScreen());
              //   } else {
              //     NavUtil.navigateToPushScreen(
              //         context, const FuelCreditRequestScreen());
              //   }
              // },

              // onItemSelected: (value) {
              //   Utils.printLog("Selected Credit Request $value");

              //   ref.read(selectedFilterProvider.notifier).state = value;
              //   setState(() {
              //     selectedCreditRequest = value;
              //   });

              //   // Close the bottom sheet before navigating
              //   Navigator.pop(context);

              //   Utils.printLog("selectedCreditRequest $selectedCreditRequest");

              //    if (selectedCreditRequest == "Fuel") {
              //     NavUtil.navigateToPushScreen(
              //         context, const FuelCreditRequestScreen());
              //   } else {
              //     NavUtil.navigateToPushScreen(context,
              //         const FuelCreditRequestScreen()); // Use a different screen
              //   }
              // },

              onItemSelected: (value) {
                Utils.printLog("Selected Credit Request $value");

                ref.read(selectedFilterProvider.notifier).state = value;
                setState(() {
                  selectedCreditRequest = value;
                });

                // Ensure bottom sheet is closed
                // Navigator.of(context, rootNavigator: true).pop();

                Utils.printLog("selectedCreditRequest $selectedCreditRequest");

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
            decoration: AppStyles.listCardContainerDecoration(context),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer["name"]!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_18,
                        ),
                      ),
                      if (customer.containsKey("company"))
                        Text(
                          customer["company"]!,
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
    );
  }

  Widget _buildCreditStatusList() {
    List<Map<String, dynamic>> creditStatusData = [
      {"name": "John Doe", "credit": "₹10,000", "status": "Pending"},
      {"name": "Jane Smith", "credit": "₹15,500", "status": "Cleared"},
      {"name": "Mike Johnson", "credit": "₹5,000", "status": "Overdue"},
    ];

    return ListView.builder(
      itemCount: creditStatusData.length,
      itemBuilder: (context, index) {
        final data = creditStatusData[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: AppStyles.listCardContainerDecoration(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data["name"],
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    "Credit: ${data["credit"]}",
                    style: AppStyles.customTextStyle(
                      context,
                      const Color(0xFF666666),
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
              Text(
                data["status"],
                style: AppStyles.customTextStyle(
                  context,
                  data["status"] == "Cleared" ? Colors.green : Colors.red,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdvanceSalaryList() {
    List<Map<String, String>> advanceSalaryList = [
      {
        "name": "Employee A",
        "date": "27-03-2025 10:30",
        "salary": "₹20,000",
        "status": "Approved"
      },
      {
        "name": "Employee B",
        "date": "27-04-2025 10:30",
        "salary": "₹25,000",
        "status": "Pending"
      },
      {
        "name": "Employee C",
        "date": "15-03-2025 09:15",
        "salary": "₹18,000",
        "status": "Approved"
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
          ...entry.value.map((data) => _buildListItem(data)).toList(),
        ];
      }).toList(),
    );
  }

  Widget _buildListItem(Map<String, String> data) {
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
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      keyboardType: TextInputType.visiblePassword,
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
        hintText: "Search Customer Name or Company Name",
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

  Widget _buildRadioOption(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLeaveType = title;
        });
      },
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedLeaveType,
            onChanged: (value) {
              setState(() {
                selectedLeaveType = value!;
              });
            },
          ),
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }
}
