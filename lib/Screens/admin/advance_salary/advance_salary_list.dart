import 'dart:convert';
import 'dart:typed_data';

import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      padding: EdgeInsets.symmetric(horizontal:  Constant.CONTAINER_SIZE_16),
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

        return ListView.builder(
          itemCount: employees.length,
          itemBuilder: (context, index) =>
              _buildEmployeeDetailsCard(employees[index]),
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
        trailing: SvgPicture.asset(
          ImageAndSvgUtils.ARROW_FORWARD_IOS,
          height: 14,
          width: 14,
          color: Constant.BLACK_SECONDARY,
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

// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/widgets/side_drawer.dart';

// class AdvanceSalaryListScreen extends ConsumerStatefulWidget {
//   const AdvanceSalaryListScreen({super.key});

//   @override
//   AdvanceSalaryListScreenState createState() => AdvanceSalaryListScreenState();
// }

// class AdvanceSalaryListScreenState
//     extends ConsumerState<AdvanceSalaryListScreen> {
//   String searchQuery = '';
//   String userRole = '';
//   bool _isInitialized = false;
//   String? selectedStatus;
//   String? selectedDesignation;
//   final TextEditingController _searchWord = TextEditingController();
//   String selectedMonth = "All";

//   int petrolPumpId = 0;
//   int userId = 0;

//   fetchLoginUserDetails() async {
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     userRole =
//         await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
//     _isInitialized = true;
//     setState(() {});
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }
//     return WillPopScope(
//       onWillPop: () async {
//         NavUtil.navigateToPushScreen(context, const DrawerScreen());
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           surfaceTintColor: Constant.transparent,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             "Advance Salary",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           leading: IconButton(
//             icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//             onPressed: () {
//               NavUtil.navigateToPushScreen(context, const DrawerScreen());
//             },
//           ),
//           actions: [
//             IconButton(
//               icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
//               onPressed: () {
//                 showModalBottomSheet(
//                   context: context,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.vertical(
//                         top: Radius.circular(Constant.CONTAINER_SIZE_24)),
//                   ),
//                   isScrollControlled: true,
//                   builder: (context) =>
//                       const DateRangeBottomSheet(screenFrom: "salary"),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: Container(
//           color: Constant.WHITE_SECONDARY,
//           child: Column(
//             children: [
//               Padding(
//                 padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//                 child: Column(
//                   children: [
//                     userRole == "ADMIN"
//                         ? _buildSearchBar()
//                         : Row(
//                             children: [
//                               Expanded(
//                                 child: SizedBox(
//                                   height: Constant.CONTAINER_SIZE_50,
//                                   child: ListView.builder(
//                                     shrinkWrap: true,
//                                     scrollDirection: Axis.horizontal,
//                                     itemCount: ListUtil.monthList.length + 1,
//                                     physics:
//                                         const AlwaysScrollableScrollPhysics(),
//                                     itemBuilder: (context, index) {
//                                       bool isAllSelected =
//                                           index == 0 && selectedMonth == "All";
//                                       bool isSelected = index > 0 &&
//                                           selectedMonth ==
//                                               ListUtil.monthList[index - 1];

//                                       return GestureDetector(
//                                         onTap: () {
//                                           setState(() {
//                                             selectedMonth = index == 0
//                                                 ? "All"
//                                                 : ListUtil.monthList[index - 1];
//                                           });
//                                         },
//                                         child: Container(
//                                           height: Constant.CONTAINER_SIZE_40,
//                                           margin: const EdgeInsets.symmetric(
//                                               vertical: 8, horizontal: 10),
//                                           decoration: BoxDecoration(
//                                             border: Border(
//                                               bottom: BorderSide(
//                                                 color:
//                                                     isAllSelected || isSelected
//                                                         ? Colors.green
//                                                         : Colors.transparent,
//                                                 width: 1,
//                                               ),
//                                             ),
//                                           ),
//                                           child: Center(
//                                             child: Text(
//                                               index == 0
//                                                   ? "All"
//                                                   : ListUtil
//                                                       .monthList[index - 1],
//                                               style: AppStyles.customTextStyle(
//                                                 context,
//                                                 (isAllSelected || isSelected)
//                                                     ? Constant.GREEN_PRIMARY
//                                                     : Constant.BLACK_PRIMARY,
//                                                 Constant.FONT_WEIGHT_400,
//                                                 Constant.CONTAINER_SIZE_13,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: userRole == "ADMIN"
//                     ? _buildEmployeeCard()
//                     : _buildAdvanceSalaryList(),
//               ),
//             ],
//           ),
//         ),
//         floatingActionButton: userRole != "ADMIN"
//             ? FloatingActionButton(
//                 backgroundColor: Constant.GREEN_PRIMARY,
//                 shape: RoundedRectangleBorder(
//                   borderRadius:
//                       BorderRadius.circular(Constant.CONTAINER_SIZE_50),
//                 ),
//                 foregroundColor: Constant.WHITE_PRIMARY,
//                 onPressed: _showLeaveRequestBottomSheet,
//                 child: const Icon(Icons.add,
//                     size: 24, weight: 26, opticalSize: 29),
//               )
//             : const SizedBox.shrink(),
//       ),
//     );
//   }

//   void _showLeaveRequestBottomSheet() {
//     Utils.showAnimatedBottomDialog(
//       context: context,
//       header: "",
//       child: const CreateAdvanceSalaryBottomSheet(isEdit: false),
//     );
//   }

//   Widget _buildSearchBar() => SearchBarWidget(
//         placeholder: "Search by Customer Name",
//         controller: _searchWord,
//         onChanged: (p0) {
//           setState(() {});
//         },
//       );

//   Widget _buildEmployeeCard() {
//     String formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

//     var params = jsonEncode({
//       'date': formattedDate,
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.allEmployeeUrl,
//     });

//     final employeeList = ref.watch(getEmployeeListProvider(params));

//     return employeeList.when(
//       data: (data) {
//         final allEmployees = data.employeeList ?? [];

//         if (allEmployees.isEmpty) {
//           return Center(
//             child: Text(
//               "No Employees Data Available",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//           );
//         }

//         List<EmployeeList> filteredEmployees = allEmployees.where(
//           (employee) {
//             final name = employee.fullName ?? '';
//             bool matchesSearch = name.toLowerCase().contains(_searchWord.text);
//             return matchesSearch;
//           },
//         ).toList();

//         if (filteredEmployees == null && filteredEmployees.isEmpty) {
//           return Center(
//             child: Text(
//               "No Employees Data Available",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//           );
//         }

//         return ListView.builder(
//           itemCount: filteredEmployees.length,
//           itemBuilder: (context, index) =>
//               _buildEmployeeDetailsCard(filteredEmployees[index]),
//         );
//       },
//       loading: () => Center(child: ColorLoader3()),
//       error: (err, stack) => Center(
//         child: Text(
//           "$err",
//           style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmployeeDetailsCard(EmployeeList employee) {
//     final userId = employee.id ?? 0;

//     final name = employee.fullName ?? '';
//     final designation = employee.designation ?? '';
//     final shiftStatus = employee.shiftStatus ?? '';
//     final image = employee.base64Image ?? '';

//     return Container(
//       decoration: AppStyles.listCardContainerDecoration(context),
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: ListTile(
//         dense: true,
//         contentPadding: EdgeInsets.zero,
//         leading: Padding(
//           padding: const EdgeInsets.only(left: 8.0),
//           child: CircleAvatar(
//             backgroundColor: Colors.grey.shade200,
//             radius: 24,
//             child: ClipOval(child: _buildProfileImage(image)),
//           ),
//         ),
//         title: Text(
//           name,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_18,
//           ),
//         ),
//         subtitle: Text(
//           designation,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         onTap: () {
//           ref.invalidate(getApprovedAdvanceSalaryListProvider);

//           NavUtil.navigateToPushScreen(
//               context,
//               ViewSelecteUserSalaryScreen(
//                 employess: employee,
//               ));
//         },
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const SizedBox(width: 15),
//             SvgPicture.asset(
//               ImageAndSvgUtils.ARROW_FORWARD_IOS,
//               height: 14,
//               width: 14,
//               color: Constant.BLACK_SECONDARY,
//             ),
//             const SizedBox(width: 10),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildProfileImage(String? base64Image) {
//     if (base64Image == null || base64Image.isEmpty) {
//       return _placeholderImage();
//     }

//     try {
//       // Clean and validate base64 string
//       final cleanedBase64 = base64Image.contains(',')
//           ? base64Image.split(',').last.trim()
//           : base64Image.trim();

//       // Some base64 encoders add newlines, remove them
//       final normalizedBase64 = cleanedBase64.replaceAll('\n', '');

//       final bytes = base64Decode(normalizedBase64);
//       if (bytes.isEmpty) throw Exception("Decoded image bytes are empty.");

//       return Image.memory(
//         bytes,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//         errorBuilder: (context, error, stackTrace) {
//           debugPrint('Image.memory error: $error');
//           return _placeholderImage();
//         },
//       );
//     } catch (e) {
//       debugPrint('Image decoding error: $e');
//       return _placeholderImage();
//     }
//   }

//   Widget _placeholderImage() {
//     return Image.asset(
//       ImageAndSvgUtils.PLASEHOLDER_JPG,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: double.infinity,
//     );
//   }

//   Widget _buildAdvanceSalaryList() {
//     if (!_isInitialized) {
//       return Center(child: ColorLoader3());
//     }
//     var params = jsonEncode({
//       "userId": userId.toString(),
//     });
//     final salaryDataAsync = ref.watch(getAdvanceSalaryListProvider(params));
//     return salaryDataAsync.when(
//       data: (salarydata) {
//         final List<AdvanceSalaryList> data = salarydata.advanceSalaryList ?? [];

//         if (data.isEmpty) {
//           return Center(
//               child: Text(
//             "No Data Available",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ));
//         }

//         // Define the current year
//         int currentYear = DateTime.now().year;

//         // Step 1: Filter the data
//         List<AdvanceSalaryList> filteredData = data.where((item) {
//           if (item.requestedDate == null || item.requestedDate!.isEmpty) {
//             return false;
//           }
//           try {
//             DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
//             String itemMonth = DateFormat("MMMM").format(date);
//             int itemYear = date.year;
//             if (selectedMonth == "All") {
//               return true;
//             }
//             // Include items that match the selected month and current year
//             return itemMonth == selectedMonth && itemYear == currentYear;
//           } catch (e) {
//             Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
//             return false;
//           }
//         }).toList();

//         // Step 2: Group the filtered data by 'Month-Year'
//         Map<String, List<AdvanceSalaryList>> groupedData = {};
//         for (var item in filteredData) {
//           try {
//             DateTime date = DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
//             String itemMonth = DateFormat("MMMM").format(date);
//             int itemYear = date.year;
//             String key = "$itemMonth-$itemYear";

//             if (!groupedData.containsKey(key)) {
//               groupedData[key] = [];
//             }
//             groupedData[key]!.add(item);
//           } catch (e) {
//             Utils.printLog("Date parsing error: ${item.requestedDate} - $e");
//           }
//         }

//         var sortedKeys = groupedData.keys.toList()
//           ..sort((a, b) {
//             DateTime dateA = DateFormat("MMMM-yyyy").parse(a);
//             DateTime dateB = DateFormat("MMMM-yyyy").parse(b);
//             return dateB.compareTo(dateA);
//           });

//         return groupedData.isEmpty
//             ? Center(
//                 child: Text(
//                   'No data found for this $selectedMonth month',
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     Constant.FONT_WEIGHT_500,
//                     Constant.CONTAINER_SIZE_16,
//                   ),
//                 ),
//               )
//             : ListView(
//                 padding: EdgeInsets.symmetric(
//                     horizontal: Constant.CONTAINER_SIZE_16),
//                 children: sortedKeys.expand((monthYear) {
//                   groupedData[monthYear]!.sort((a, b) {
//                     DateTime dateA =
//                         DateFormat("dd-MM-yyyy").parse(a.requestedDate!);
//                     DateTime dateB =
//                         DateFormat("dd-MM-yyyy").parse(b.requestedDate!);
//                     return dateB.compareTo(dateA);
//                   });

//                   return [
//                     Container(
//                       decoration:
//                           AppStyles.listCardHeaderContainerDecoration(context),
//                       margin: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
//                       child: Padding(
//                         padding: EdgeInsets.symmetric(
//                             vertical: Constant.SIZE_10,
//                             horizontal: Constant.SIZE_10),
//                         child: Text(
//                           monthYear,
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_16,
//                           ),
//                         ),
//                       ),
//                     ),
//                     ...groupedData[monthYear]!.map((item) {
//                       return GestureDetector(
//                         onTap: () {
//                           ref.invalidate(fuelAndNonFuelProvider);
//                           Utils.showAnimatedBottomDialog(
//                             context: context,
//                             header: "",
//                             child:
//                                 ViewPendingAdvanceSalaryBottomSheet(data: item),
//                           );
//                         },
//                         child: Container(
//                           margin: EdgeInsets.only(bottom: Constant.SIZE_10),
//                           padding: EdgeInsets.all(Constant.SIZE_10),
//                           decoration:
//                               AppStyles.listCardContainerDecoration(context),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       item.purpose!,
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_18,
//                                       ),
//                                     ),
//                                     if (item.requestedDate != null)
//                                       Text(
//                                         Utils.toSlashDateFormat(
//                                             item.requestedDate ?? ""),
//                                         style: AppStyles.customTextStyle(
//                                           context,
//                                           Constant.BLACK_SECONDARY,
//                                           Constant.FONT_WEIGHT_500,
//                                           Constant.CONTAINER_SIZE_14,
//                                         ),
//                                       ),
//                                     if (item.status != null)
//                                       Text(
//                                         item.status!,
//                                         style: AppStyles.customTextStyle(
//                                           context,
//                                           handleColors(item.status!),
//                                           Constant.FONT_WEIGHT_500,
//                                           Constant.CONTAINER_SIZE_14,
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                               ),
//                               if (item.requestedAmount != null)
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.end,
//                                   children: [
//                                     SvgPicture.asset(
//                                       ImageAndSvgUtils.RUPEE_SVG,
//                                       color: item.status == "Rejected"
//                                           ? Constant.RED_PRIMARY
//                                           : Constant.GREEN_PRIMARY,
//                                       width: Constant.CONTAINER_SIZE_16,
//                                       height: Constant.CONTAINER_SIZE_16,
//                                     ),
//                                     SizedBox(width: 04),
//                                     Text(
//                                       item.requestedAmount.toString(),
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         item.status == "Rejected"
//                                             ? Constant.RED_PRIMARY
//                                             : Constant.GREEN_PRIMARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_18,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               SizedBox(width: Constant.CONTAINER_SIZE_20),
//                               Icon(
//                                 Icons.arrow_forward_ios,
//                                 size: Constant.CONTAINER_SIZE_16,
//                                 color: Constant.BLACK_SECONDARY,
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ];
//                 }).toList(),
//               );
//       },
//       loading: () => Center(
//         child: ColorLoader3(),
//       ),
//       error: (err, stack) => Center(
//         child: Text(
//           "$err",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             Constant.FONT_WEIGHT_500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       ),
//     );
//   }

//   handleColors(String status) {
//     switch (status) {
//       case "Ongoing":
//         return Constant.BLACK_PRIMARY;
//       case "Present" || "Approved":
//         return const Color(0xFF268F5D);
//       case "Pending":
//         return const Color(0xFFFFC107);
//       case "Approve":
//         return const Color(0xFF268F5D);
//       case "Leave":
//         return const Color(0xFFF44336);
//       case "Rejected":
//         return const Color(0xFFF44336);
//       case "Requested For Leave":
//         return const Color(0xFFFFC107);
//       default:
//         return Constant.BLACK_PRIMARY;
//     }
//   }
// }
