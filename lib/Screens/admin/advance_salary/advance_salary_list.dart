import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';

class AdvanceSalaryListScreen extends ConsumerStatefulWidget {
  const AdvanceSalaryListScreen({super.key});

  @override
  ConsumerState<AdvanceSalaryListScreen> createState() =>
      _AdvanceSalaryListScreenState();
}

class _AdvanceSalaryListScreenState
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

  Future<void> fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    if (mounted) {
      setState(() => _isInitialized = true);
    }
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
        appBar: _buildAppBar(context),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: userRole == "ADMIN"
                    ? _buildEmployeeCard()
                    : _buildAdvanceSalaryList(),
              ),
            ],
          ),
        ),
        floatingActionButton: userRole != "ADMIN"
            ? _buildFloatingActionButton()
            : const SizedBox.shrink(),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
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
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: userRole == "ADMIN" ? _buildSearchBar() : _buildMonthSelector(),
    );
  }

  Widget _buildSearchBar() {
    return SearchBarWidget(
      placeholder: "Search by Customer Name",
      controller: _searchWord,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildMonthSelector() {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_50,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: ListUtil.monthList.length + 1,
        itemBuilder: (context, index) {
          final isAllSelected = index == 0 && selectedMonth == "All";
          final isSelected =
              index > 0 && selectedMonth == ListUtil.monthList[index - 1];

          final label = index == 0 ? "All" : ListUtil.monthList[index - 1];

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedMonth = label;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: (isAllSelected || isSelected)
                        ? Constant.GREEN_PRIMARY
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
              ),
              child: Center(
                child: Text(
                  label,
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
    );
  }

  FloatingActionButton _buildFloatingActionButton() {
    return FloatingActionButton(
      backgroundColor: Constant.GREEN_PRIMARY,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
      ),
      foregroundColor: Constant.WHITE_PRIMARY,
      onPressed: _showLeaveRequestBottomSheet,
      child: const Icon(Icons.add),
    );
  }

  void _showLeaveRequestBottomSheet() {
    Utils.showAnimatedBottomDialog(
      context: context,
      header: "",
      child: const CreateAdvanceSalaryBottomSheet(isEdit: false),
    );
  }

  // --- Employee Card (Admin) ---
  Widget _buildEmployeeCard() {
    final formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final params = jsonEncode({
      'date': formattedDate,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allEmployeeUrl,
    });

    final employeeList = ref.watch(getEmployeeListProvider(params));

    return employeeList.when(
      data: (data) {
        final employees = (data.employeeList ?? [])
            .where((e) =>
                (e.fullName ?? '').toLowerCase().contains(_searchWord.text))
            .toList();

        if (employees.isEmpty) {
          return _noDataWidget("No Employees Data Available");
        }

        return Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: ListView.builder(
            itemCount: employees.length,
            itemBuilder: (context, index) =>
                _buildEmployeeDetailsCard(employees[index]),
          ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(child: Text(err.toString())),
    );
  }

  Widget _buildEmployeeDetailsCard(EmployeeList employee) {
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
            child: ClipOval(child: _buildProfileImage(employee.base64Image)),
          ),
        ),
        title: Text(
          employee.fullName ?? '',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          employee.designation ?? '',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        trailing: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_FORWARD_IOS,
            height: 14,
            width: 14,
            color: Constant.BLACK_SECONDARY,
          ),
        ),
        onTap: () {
          ref.invalidate(getApprovedAdvanceSalaryListProvider);
          NavUtil.navigateToPushScreen(
            context,
            ViewSelecteUserSalaryScreen(employess: employee),
          );
        },
      ),
    );
  }

  Widget _buildProfileImage(String? base64Image) {
    if (base64Image == null || base64Image.isEmpty) {
      return _placeholderImage();
    }

    try {
      final cleaned = base64Image.contains(',')
          ? base64Image.split(',').last.trim()
          : base64Image.trim();
      final normalized = cleaned.replaceAll('\n', '');
      final Uint8List bytes = base64Decode(normalized);

      if (bytes.isEmpty) throw Exception("Decoded image empty");

      return Image.memory(bytes,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderImage());
    } catch (_) {
      return _placeholderImage();
    }
  }

  Widget _placeholderImage() {
    return Image.asset(
      ImageAndSvgUtils.PLASEHOLDER_JPG,
      fit: BoxFit.cover,
    );
  }

  // --- Advance Salary List (User) ---
  Widget _buildAdvanceSalaryList() {
    final params = jsonEncode({"userId": userId.toString()});
    final salaryData = ref.watch(getAdvanceSalaryListProvider(params));

    return salaryData.when(
      data: (salary) {
        final data = salary.advanceSalaryList ?? [];
        if (data.isEmpty) return _noDataWidget("No Data Available");

        final filtered = _filterAdvanceSalaryByMonth(data);

        if (filtered.isEmpty) {
          return _noDataWidget("No data found for $selectedMonth");
        }

        final grouped = _groupByMonthYear(filtered);

        return ListView(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          children: grouped.entries.expand((entry) {
            final monthYear = entry.key;
            final items = entry.value;

            return [
              _monthHeader(monthYear),
              ...items.map(_advanceSalaryItem),
            ];
          }).toList(),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => Center(child: Text(err.toString())),
    );
  }

  List<AdvanceSalaryList> _filterAdvanceSalaryByMonth(
      List<AdvanceSalaryList> data) {
    final now = DateTime.now();
    return data.where((item) {
      if (item.requestedDate == null) return false;
      try {
        final date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
        if (selectedMonth == "All") return true;
        return DateFormat("MMMM").format(date) == selectedMonth &&
            date.year == now.year;
      } catch (_) {
        return false;
      }
    }).toList();
  }

  Map<String, List<AdvanceSalaryList>> _groupByMonthYear(
      List<AdvanceSalaryList> data) {
    final Map<String, List<AdvanceSalaryList>> grouped = {};
    for (var item in data) {
      try {
        final date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
        final key = "${DateFormat("MMMM").format(date)}-${date.year}";
        grouped.putIfAbsent(key, () => []).add(item);
      } catch (_) {}
    }
    return Map.fromEntries(grouped.entries.toList()
      ..sort((a, b) => DateFormat("MMMM-yyyy")
          .parse(b.key)
          .compareTo(DateFormat("MMMM-yyyy").parse(a.key))));
  }

  Widget _monthHeader(String monthYear) {
    return Container(
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
      margin: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
      child: Padding(
        padding: EdgeInsets.all(Constant.SIZE_10),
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
    );
  }

  Widget _advanceSalaryItem(AdvanceSalaryList item) {
    return GestureDetector(
      onTap: () {
        ref.invalidate(fuelAndNonFuelProvider);
        Utils.showAnimatedBottomDialog(
          context: context,
          header: "",
          child: ViewPendingAdvanceSalaryBottomSheet(data: item),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: Constant.SIZE_10),
        padding: EdgeInsets.all(Constant.SIZE_10),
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
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  if (item.requestedDate != null)
                    Text(
                      Utils.toSlashDateFormat(item.requestedDate ?? ""),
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
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.RUPEE_SVG,
                    color: item.status == "Rejected"
                        ? Constant.RED_PRIMARY
                        : Constant.GREEN_PRIMARY,
                    width: Constant.CONTAINER_SIZE_16,
                    height: Constant.CONTAINER_SIZE_16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.requestedAmount.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      item.status == "Rejected"
                          ? Constant.RED_PRIMARY
                          : Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ],
              ),
            const SizedBox(width: 10),
            Icon(Icons.arrow_forward_ios,
                size: Constant.CONTAINER_SIZE_16,
                color: Constant.BLACK_SECONDARY),
          ],
        ),
      ),
    );
  }

  Widget _noDataWidget(String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Color handleColors(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
      case "Approved":
      case "Approve":
        return const Color(0xFF268F5D);
      case "Pending":
      case "Requested For Leave":
        return const Color(0xFFFFC107);
      case "Leave":
      case "Rejected":
        return const Color(0xFFF44336);
      default:
        return Constant.BLACK_PRIMARY;
    }
  }
}
