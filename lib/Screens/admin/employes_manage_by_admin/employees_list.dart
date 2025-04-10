import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

class Employee {
  final String name;
  final String designation;
  final String status;
  final String imageUrl;

  Employee({
    required this.name,
    required this.designation,
    required this.status,
    required this.imageUrl,
  });
}

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final List<Employee> allEmployees = [
    Employee(
        name: 'Ravi Kumar',
        designation: 'Manager',
        status: 'In Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=1'),
    Employee(
        name: 'Karan Karthick',
        designation: 'Customer Attendant',
        status: 'In Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=2'),
    Employee(
        name: 'Shreedhar',
        designation: 'Customer Attendant',
        status: 'In Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=3'),
    Employee(
        name: 'Nithish Kumar',
        designation: 'Customer Attendant',
        status: 'In Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=4'),
    Employee(
        name: 'Dinesh Kumar',
        designation: 'Customer Attendant',
        status: 'In Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=5'),
    Employee(
        name: 'John Dee',
        designation: 'Manager',
        status: 'Off Shift',
        imageUrl: 'https://i.pravatar.cc/150?img=6'),
  ];

  String searchQuery = '';
  String selectedStatus = 'All';
  String selectedDesignation = 'All';
  final TextEditingController _searchWord = TextEditingController();
  // String? selectedMonth;
  // String? selectedStatus;
  @override
  Widget build(BuildContext context) {
    List<Employee> filteredEmployees = allEmployees.where((employee) {
      final matchesSearch =
          employee.name.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesStatus =
          selectedStatus == 'All' || employee.status == selectedStatus;
      final matchesDesignation = selectedDesignation == 'All' ||
          employee.designation == selectedDesignation;
      return matchesSearch && matchesStatus && matchesDesignation;
    }).toList();

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Employees', style: TextStyle(fontWeight: FontWeight.bold)),
      //   centerTitle: true,
      //   actions: const [
      //     Padding(
      //       padding: EdgeInsets.only(right: 16),
      //       child: Icon(Icons.download, color: Colors.green),
      //     )
      //   ],
      // ),
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Employees",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {},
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
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(
                              bottom: Constant.CONTAINER_SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Status",
                            items: ['All', 'In Shift', 'Off Shift'],
                            selectedValue: selectedStatus,
                            selectedFilter:
                                selectedStatus != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Status $value");
                              // ref.read(selectedFilterProvider.notifier).state =
                              //     value;
                              // setState(() {
                              //   selectedMonth = value;
                              // });
                              setState(() => selectedStatus = value ?? 'All');
                            },
                          ),
                        ),
                      ),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(
                              bottom: Constant.CONTAINER_SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Designation",
                            items: ['All', 'Manager', 'Customer Attendant'],
                            selectedValue: selectedDesignation,
                            selectedFilter:
                                selectedDesignation != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog(
                                  "Selected selectedDesignation $value");
                              setState(
                                  () => selectedDesignation = value ?? 'All');
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Row(
                  //   children: [
                  //     Expanded(
                  //       child: _buildDropdown(
                  //         'Status',
                  //         ['All', 'In Shift', 'Off Shift'],
                  //         selectedStatus,
                  //         (val) =>
                  //             setState(() => selectedStatus = val ?? 'All'),
                  //       ),
                  //     ),
                  //     const SizedBox(width: 8),
                  //     Expanded(
                  //       child: _buildDropdown(
                  //         'Designation',
                  //         ['All', 'Manager', 'Customer Attendant'],
                  //         selectedDesignation,
                  //         (val) => setState(
                  //             () => selectedDesignation = val ?? 'All'),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: filteredEmployees.length,
                itemBuilder: (context, index) =>
                    _buildEmployeeCard(filteredEmployees[index]),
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
        onPressed: () {},
        child: const Icon(Icons.add, size: 24, weight: 26, opticalSize: 29),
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
        height: 30,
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
            Expanded(
              child: Text(selectedValue ?? title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis),
            ),
            selectedFilter!
                ? GestureDetector(
                    onTap: () {
                      if (title == "Select Status") {
                        setState(() {
                          selectedStatus = 'All';
                        });
                      } else {
                        setState(
                          () {
                            selectedDesignation = 'All';
                          },
                        );
                      }
                    },
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                    ),
                  )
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
                    child: SizedBox(
                      height: 10,
                      width: 10,
                      child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                    ),
                  )
          ],
        ),
      ),
    );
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

        // suffixIcon: IconButton(
        //   icon: SvgPicture.asset(
        //     ImageAndSvgUtils.FILTER_SVG,
        //     color: const Color(0xFF666666),
        //   ),
        //   onPressed: () {
        //     showModalBottomSheet(
        //       context: context,
        //       isScrollControlled: true,
        //       shape: const RoundedRectangleBorder(
        //         borderRadius: BorderRadius.vertical(
        //           top: Radius.circular(16),
        //         ),
        //       ),
        //       builder: (context) => FilterBottomSheet(),
        //     );
        //   },
        // ),

        suffixIcon: (_searchWord.text.isNotEmpty)
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CLOSE_SVG,
                  color: const Color(0xFF666666),
                ),
                onPressed: () {
                  _searchWord.clear();
                  // ref.invalidate(searchQueryProvider);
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

  Widget _buildDropdown(String label, List<String> items, String selected,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: selected,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map((e) => DropdownMenuItem(
              value: e,
              child: Text(
                e,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_10,
                ),
              )))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildEmployeeCard(Employee employee) {
    return Container(
      // margin: const EdgeInsets.only(bottom: 10),
      // padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(backgroundImage: NetworkImage(employee.imageUrl)),
        title: Text(
          employee.name,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          employee.designation,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: employee.status == 'In Shift'
                    ? Colors.green.shade100
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                employee.status,
                style: AppStyles.customTextStyle(
                  context,
                  employee.status == 'In Shift'
                      ? Constant.WHITE_PRIMARY
                      : Colors.grey,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
                // style: TextStyle(
                //   color: employee.status == 'In Shift'
                //       ? Colors.green
                //       : Colors.grey,
                //   fontWeight: FontWeight.w600,
                // ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16)
          ],
        ),
      ),
    );
  }
}
