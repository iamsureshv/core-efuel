import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/add_employe_screen.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/view_employee_details.dart';
import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/model/employee_list_model.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  _EmployeesScreenState createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  String searchQuery = '';
  String? selectedStatus;
  String? selectedDesignation;
  final TextEditingController _searchWord = TextEditingController();

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

    var params = jsonEncode({
      'date': formattedDate,
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allEmployeeUrl,
    });

    final employeeList = ref.watch(getEmployeeListProvider(params));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Center(
          child: Text(
            "Employees",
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
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                isScrollControlled: true,
                builder: (context) =>
                    const DateRangeBottomSheet(screenFrom: "employee"),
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
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSelectionField(
                          context: context,
                          title: "Select Status",
                          items: ListUtil.shiftStatus,
                          selectedValue: selectedStatus,
                          selectedFilter: selectedStatus != null,
                          onItemSelected: (value) =>
                              setState(() => selectedStatus = value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSelectionField(
                          context: context,
                          title: "Select Designation",
                          items: ['All', 'Manager', 'Customer Attendant'],
                          selectedValue: selectedDesignation,
                          selectedFilter: selectedDesignation != null,
                          onItemSelected: (value) =>
                              setState(() => selectedDesignation = value),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: employeeList.when(
                  data: (data) {
                    final allEmployees = data.employeeList ?? [];

                    if (allEmployees.isEmpty) {
                      return Center(
                        child: Text(
                          "No Employees Data Available",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      );
                    }

                    List<EmployeeList> filteredEmployees = allEmployees.where(
                      (employee) {
                        final name = employee.fullName ?? '';
                        final status = employee.shiftStatus ?? '';
                        final designation = employee.designation ?? '';

                        bool matchesSearch = name
                            .toLowerCase()
                            .contains(searchQuery.toLowerCase());
                        bool matchesStatus =
                            _isFilterMatch(selectedStatus, status);
                        bool matchesDesignation =
                            _isFilterMatch(selectedDesignation, designation);

                        return matchesSearch &&
                            matchesStatus &&
                            matchesDesignation;
                      },
                    ).toList();

                    return ListView.builder(
                      itemCount: filteredEmployees.length,
                      itemBuilder: (context, index) =>
                          _buildEmployeeCard(filteredEmployees[index]),
                    );
                  },
                  loading: () => Center(child: ColorLoader3()),
                  error: (err, _) {
                    Utils.printLog("Error $err");
                    return Center(
                      child: Text(
                        "$err",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    );
                  }),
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
          ref.invalidate(addEmployeeProvider);
          NavUtil.navigateToPushScreen(
              context, const AddEmployeeScreen(isEdit: false));
        },
        child: const Icon(Icons.add, size: 24),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(2, ref, context),
    );
  }

  bool _isFilterMatch(String? selected, String actual) {
    return selected == null || selected == 'All' || selected == actual;
  }

  Widget _buildSearchBar() {
    return TextField(
      inputFormatters: [
        FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
      ],
      keyboardType: TextInputType.visiblePassword,
      controller: _searchWord,
      onChanged: (value) => setState(() => searchQuery = value),
      decoration: InputDecoration(
        prefixIcon: IconButton(
          icon: SvgPicture.asset(
            ImageAndSvgUtils.SEARCH_SVG,
            color: const Color(0xFF666666),
          ),
          onPressed: () {},
        ),
        suffixIcon: _searchWord.text.isNotEmpty
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CLOSE_SVG,
                  color: const Color(0xFF666666),
                ),
                onPressed: () {
                  _searchWord.clear();
                  setState(() => searchQuery = '');
                },
              )
            : null,
        hintText: "Search by Employee Name",
        hintStyle: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          FontWeight.w400,
          Constant.CONTAINER_SIZE_14,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        filled: true,
        fillColor: Constant.WHITE_PRIMARY,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF666666), width: 0.3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF007A4D), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF666666), width: 0.2),
        ),
      ),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return GestureDetector(
      onTap: () => showSelectionBottomSheet(
        context: context,
        title: title,
        items: items,
        selectedFilter: selectedFilter,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
      ),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Constant.WHITE_PRIMARY,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue ?? title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  if (title == "Select Status") {
                    selectedStatus = null;
                  } else {
                    selectedDesignation = null;
                  }
                });
              },
              child: SizedBox(
                height: 10,
                width: 10,
                child: SvgPicture.asset(
                  selectedFilter
                      ? ImageAndSvgUtils.CLOSE_SVG
                      : ImageAndSvgUtils.ARROW_DOWN_SVG,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(EmployeeList employee) {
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
          NavUtil.navigateToPushScreen(
            context,
            ViewEmployeeScreen(employeeDetail: employee),
          );
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                color: shiftStatus != 'OffShift'
                    ? Constant.TINT_COLOR
                    : Constant.WHITE_SECONDARY_2,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                shiftStatus,
                style: AppStyles.customTextStyle(
                  context,
                  shiftStatus != 'OffShift'
                      ? Constant.WHITE_PRIMARY
                      : Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_12,
                ),
              ),
            ),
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

  // Widget _buildEmployeeCard(EmployeeList employee) {
  //   final name = employee.fullName ?? '';
  //   final designation = employee.designation ?? '';
  //   final shiftStatus = employee.shiftStatus ?? '';
  //   final image = employee.base64Image ?? '';

  //   return Container(
  //     decoration: AppStyles.listCardContainerDecoration(context),
  //     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     child: ListTile(
  //       dense: true,
  //       contentPadding: EdgeInsets.zero,
  //       leading: Padding(
  //         padding: const EdgeInsets.only(left: 8.0),
  //         child: CircleAvatar(
  //           backgroundColor: Colors.grey.shade200,
  //           radius: 24,
  //           child: ClipOval(
  //             child: _buildProfileImage(image),
  //           ),
  //         ),
  //       ),
  //       title: Text(
  //         name,
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_PRIMARY,
  //           FontWeight.w500,
  //           Constant.CONTAINER_SIZE_18,
  //         ),
  //       ),
  //       subtitle: Text(
  //         designation,
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_SECONDARY,
  //           FontWeight.w500,
  //           Constant.CONTAINER_SIZE_14,
  //         ),
  //       ),
  //       onTap: () {
  //         NavUtil.navigateToPushScreen(
  //           context,
  //           ViewEmployeeScreen(employeeDetail: employee),
  //         );
  //       },
  //       trailing: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
  //             decoration: BoxDecoration(
  //               color: shiftStatus != 'OffShift'
  //                   ? Constant.TINT_COLOR
  //                   : Constant.WHITE_SECONDARY_2,
  //               borderRadius: BorderRadius.circular(5),
  //             ),
  //             child: Text(
  //               shiftStatus,
  //               style: AppStyles.customTextStyle(
  //                 context,
  //                 shiftStatus != 'OffShift'
  //                     ? Constant.WHITE_PRIMARY
  //                     : Constant.BLACK_PRIMARY,
  //                 FontWeight.w400,
  //                 Constant.CONTAINER_SIZE_12,
  //               ),
  //             ),
  //           ),
  //           const SizedBox(width: 15),
  //           SvgPicture.asset(
  //             ImageAndSvgUtils.ARROW_FORWARD_IOS,
  //             height: 14,
  //             width: 14,
  //             color: Constant.BLACK_SECONDARY,
  //           ),
  //           const SizedBox(width: 10),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildProfileImage(String? base64Image) {
  //   if (base64Image == null || base64Image.isEmpty) {
  //     return _placeholderImage();
  //   }

  //   try {
  //     // Remove any possible data URL prefix like 'data:image/jpeg;base64,'
  //     final cleanedBase64 =
  //         base64Image.contains(',') ? base64Image.split(',').last : base64Image;

  //     // Decode base64 safely
  //     final bytes = base64Decode(cleanedBase64);

  //     // Validate byte data
  //     if (bytes.isEmpty) {
  //       throw Exception("Decoded image bytes are empty.");
  //     }

  //     return Image.memory(
  //       bytes,
  //       fit: BoxFit.cover,
  //       width: double.infinity,
  //       height: double.infinity,
  //       errorBuilder: (context, error, stackTrace) {
  //         debugPrint('Image.memory error: $error');
  //         return _placeholderImage();
  //       },
  //     );
  //   } catch (e) {
  //     debugPrint('Image decoding error: $e');
  //     return _placeholderImage();
  //   }
  // }

  // Widget _placeholderImage() {
  //   return Image.asset(
  //     ImageAndSvgUtils.PLASEHOLDER_JPG,
  //     fit: BoxFit.cover,
  //     width: double.infinity,
  //     height: double.infinity,
  //   );
  // }
}

//   Widget _buildEmployeeCard(EmployeeList employee) {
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
//             child: _buildProfileImage(image),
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
//           NavUtil.navigateToPushScreen(
//             context,
//             ViewEmployeeScreen(employeeDetail: employee),
//           );
//         },
//         trailing: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
//               decoration: BoxDecoration(
//                 color: shiftStatus != 'OffShift'
//                     ? Constant.TINT_COLOR
//                     : Constant.WHITE_SECONDARY_2,
//                 borderRadius: BorderRadius.circular(5),
//               ),
//               child: Text(
//                 shiftStatus,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   shiftStatus != 'OffShift'
//                       ? Constant.WHITE_PRIMARY
//                       : Constant.BLACK_PRIMARY,
//                   FontWeight.w400,
//                   Constant.CONTAINER_SIZE_12,
//                 ),
//               ),
//             ),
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
//       // Remove possible data URI scheme prefix
//       final cleanedBase64 =
//           base64Image.contains(',') ? base64Image.split(',').last : base64Image;

//       final bytes = base64Decode(cleanedBase64);
//       if (bytes.isEmpty) throw Exception("Decoded bytes are empty");

//       return ClipOval(
//         child: Image.memory(
//           bytes,
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: double.infinity,
//           errorBuilder: (context, error, stackTrace) => _placeholderImage(),
//         ),
//       );
//     } catch (e) {
//       debugPrint('Image decoding error: $e');
//       return _placeholderImage();
//     }
//   }

//   Widget _placeholderImage() {
//     return ClipOval(
//       child: Image.asset(
//         ImageAndSvgUtils.PLASEHOLDER_JPG,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//       ),
//     );
//   }

//   // Widget _buildProfileImage(String? base64Image) {
//   //   if (base64Image == null || base64Image.isEmpty) {
//   //     return ClipOval(
//   //       child: Image.asset(
//   //         ImageAndSvgUtils.PLASEHOLDER_JPG,
//   //         fit: BoxFit.cover,
//   //         width: double.infinity,
//   //         height: double.infinity,
//   //       ),
//   //     );
//   //   }

//   //   try {
//   //     final bytes = base64Decode(base64Image);
//   //     return ClipOval(
//   //       child: Image.memory(
//   //         bytes,
//   //         fit: BoxFit.cover,
//   //         width: double.infinity,
//   //         height: double.infinity,
//   //         errorBuilder: (context, error, stackTrace) {
//   //           return Image.asset(
//   //             ImageAndSvgUtils.PLASEHOLDER_JPG,
//   //             fit: BoxFit.cover,
//   //             width: double.infinity,
//   //             height: double.infinity,
//   //           );
//   //         },
//   //       ),
//   //     );
//   //   } catch (e) {
//   //     return ClipOval(
//   //       child: Image.asset(
//   //         ImageAndSvgUtils.PLASEHOLDER_JPG,
//   //         fit: BoxFit.cover,
//   //         width: double.infinity,
//   //         height: double.infinity,
//   //       ),
//   //     );
//   //   }
//   // }
// }
