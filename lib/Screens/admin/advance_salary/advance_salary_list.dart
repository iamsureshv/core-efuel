import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';

class AdvanceSalaryListScreen extends ConsumerStatefulWidget {
  const AdvanceSalaryListScreen({super.key});

  @override
  AdvanceSalaryListScreenState createState() => AdvanceSalaryListScreenState();
}

class AdvanceSalaryListScreenState
    extends ConsumerState<AdvanceSalaryListScreen> {
  String searchQuery = '';
  String userRole = '';
  bool _isInitialized = false;
  String? selectedStatus;
  String? selectedDesignation;
  final TextEditingController _searchWord = TextEditingController();
  String selectedMonth = "All";

  int petrolPumpId = 0;
  int userId = 0;

  fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    _isInitialized = true;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Advance Salary",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              NavUtil.navigateToPushScreen(context, const DrawerScreen());
            },
          ),
          actions: [
            IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(Constant.CONTAINER_SIZE_24)),
                  ),
                  isScrollControlled: true,
                  builder: (context) =>
                      const DateRangeBottomSheet(screenFrom: "salary"),
                );
              },
            ),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                child: Column(
                  children: [
                    userRole == "ADMIN"
                        ? _buildSearchBar()
                        : Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: Constant.CONTAINER_SIZE_50,
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.horizontal,
                                    itemCount: ListUtil.monthList.length + 1,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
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
                                                color:
                                                    isAllSelected || isSelected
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
                                                  : ListUtil
                                                      .monthList[index - 1],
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
                  ],
                ),
              ),
              Expanded(
                child: userRole == "ADMIN"
                    ? _buildEmployeeCard()
                    : _buildAdvanceSalaryList(),
              ),
            ],
          ),
        ),
        floatingActionButton: userRole != "ADMIN"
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
            : const SizedBox.shrink(),
      ),
    );
  }

  void _showLeaveRequestBottomSheet() {
    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: const CreateAdvanceSalaryBottomSheet(isEdit: false),
    );
  }

  Widget _buildSearchBar() => SearchBarWidget(
        placeholder: "Search by Customer Name",
        controller: _searchWord,
        onChanged: (p0) {
          setState(() {});
        },
      );

  Widget _buildEmployeeCard() {
    String formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

    var params = jsonEncode({
      'date': formattedDate,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allEmployeeUrl,
    });

    final employeeList = ref.watch(getEmployeeListProvider(params));

    return employeeList.when(
      data: (data) {
        final allEmployees = data.employeeList ?? [];

        if (allEmployees.isEmpty) {
          return Center(
            child: Text(
              "No Employees Data Available",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          );
        }

        List<EmployeeList> filteredEmployees = allEmployees.where(
          (employee) {
            final name = employee.fullName ?? '';
            bool matchesSearch = name.toLowerCase().contains(_searchWord.text);
            return matchesSearch;
          },
        ).toList();

        if (filteredEmployees == null && filteredEmployees.isEmpty) {
          return Center(
            child: Text(
              "No Employees Data Available",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredEmployees.length,
          itemBuilder: (context, index) =>
              _buildEmployeeDetailsCard(filteredEmployees[index]),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(
        child: Text(
          "$err",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
        ),
      ),
    );
  }

  Widget _buildEmployeeDetailsCard(EmployeeList employee) {
    final userId = employee.id ?? 0;

    final name = employee.fullName ?? '';
    final designation = employee.designation ?? '';
    final shiftStatus = employee.shiftStatus ?? '';
    final image = employee.base64Image ?? '';

    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            radius: 24,
            child: ClipOval(child: _buildProfileImage(image)),
          ),
        ),
        title: Text(
          name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          designation,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        onTap: () {
          ref.invalidate(getApprovedAdvanceSalaryListProvider);

          NavUtil.navigateToPushScreen(
              context,
              ViewSelecteUserSalaryScreen(
                employess: employee,
              ));
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 15),
            SvgPicture.asset(
              ImageAndSvgUtils.ARROW_FORWARD_IOS,
              height: 14,
              width: 14,
              color: Constant.BLACK_SECONDARY,
            ),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(String? base64Image) {
    if (base64Image == null || base64Image.isEmpty) {
      return _placeholderImage();
    }

    try {
      // Clean and validate base64 string
      final cleanedBase64 = base64Image.contains(',')
          ? base64Image.split(',').last.trim()
          : base64Image.trim();

      // Some base64 encoders add newlines, remove them
      final normalizedBase64 = cleanedBase64.replaceAll('\n', '');

      final bytes = base64Decode(normalizedBase64);
      if (bytes.isEmpty) throw Exception("Decoded image bytes are empty.");

      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Image.memory error: $error');
          return _placeholderImage();
        },
      );
    } catch (e) {
      debugPrint('Image decoding error: $e');
      return _placeholderImage();
    }
  }

  Widget _placeholderImage() {
    return Image.asset(
      ImageAndSvgUtils.PLASEHOLDER_JPG,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }

  Widget _buildAdvanceSalaryList() {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      "userId": userId.toString(),
    });
    final salaryDataAsync = ref.watch(getAdvanceSalaryListProvider(params));
    return salaryDataAsync.when(
      data: (salarydata) {
        final List<AdvanceSalaryList> data = salarydata.advanceSalaryList ?? [];

        if (data.isEmpty) {
          return Center(
              child: Text(
            "No Data Available",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ));
        }

        // Define the current year
        int currentYear = DateTime.now().year;

        // Step 1: Filter the data
        List<AdvanceSalaryList> filteredData = data.where((item) {
          if (item.requestedDate == null || item.requestedDate!.isEmpty) {
            return false;
          }
          try {
            DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
            String itemMonth = DateFormat("MMMM").format(date);
            int itemYear = date.year;
            if (selectedMonth == "All") {
              return true;
            }
            // Include items that match the selected month and current year
            return itemMonth == selectedMonth && itemYear == currentYear;
          } catch (e) {
            Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
            return false;
          }
        }).toList();

        // Step 2: Group the filtered data by 'Month-Year'
        Map<String, List<AdvanceSalaryList>> groupedData = {};
        for (var item in filteredData) {
          try {
            DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
            String itemMonth = DateFormat("MMMM").format(date);
            int itemYear = date.year;
            String key = "$itemMonth-$itemYear";

            if (!groupedData.containsKey(key)) {
              groupedData[key] = [];
            }
            groupedData[key]!.add(item);
          } catch (e) {
            Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
          }
        }

        var sortedKeys = groupedData.keys.toList()
          ..sort((a, b) {
            DateTime dateA = DateFormat("MMMM-yyyy").parse(a);
            DateTime dateB = DateFormat("MMMM-yyyy").parse(b);
            return dateB.compareTo(dateA);
          });

        return groupedData.isEmpty
            ? Center(
                child: Text(
                  'No data found for this $selectedMonth month',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              )
            : ListView(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_16),
                children: sortedKeys.expand((monthYear) {
                  groupedData[monthYear]!.sort((a, b) {
                    DateTime dateA =
                        DateFormat("dd-MM-yyyy").parse(a.requestedDate!);
                    DateTime dateB =
                        DateFormat("dd-MM-yyyy").parse(b.requestedDate!);
                    return dateB.compareTo(dateA);
                  });

                  return [
                    Container(
                      decoration:
                          AppStyles.listCardHeaderContainerDecoration(context),
                      margin: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: Constant.SIZE_10,
                            horizontal: Constant.SIZE_10),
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
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child:
                                ViewPendingAdvanceSalaryBottomSheet(data: item),
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: Constant.SIZE_10),
                          padding: EdgeInsets.all(Constant.SIZE_10),
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.purpose!,
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_18,
                                      ),
                                    ),
                                    if (item.requestedDate != null)
                                      Text(
                                        Utils.toSlashDateFormat(
                                            item.requestedDate ?? ""),
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_SECONDARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    if (item.status != null)
                                      Text(
                                        item.status!,
                                        style: AppStyles.customTextStyle(
                                          context,
                                          handleColors(item.status!),
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (item.requestedAmount != null)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    SvgPicture.asset(
                                      ImageAndSvgUtils.RUPEE_SVG,
                                      width: Constant.CONTAINER_SIZE_12,
                                      height: Constant.CONTAINER_SIZE_12,
                                    ),
                                    SizedBox(
                                      width: 04,
                                    ),
                                    Text(
                                      item.requestedAmount.toString(),
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                    ),
                                  ],
                                ),
                              SizedBox(width: Constant.CONTAINER_SIZE_20),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: Constant.CONTAINER_SIZE_16,
                                color: Constant.BLACK_SECONDARY,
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
      loading: () => Center(
        child: ColorLoader3(),
      ),
      error: (err, stack) => Center(
        child: Text(
          "$err",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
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
}
