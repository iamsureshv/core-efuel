import 'package:efuelsoft/Screens/admin/advance_salary/view_selected_customer_salary_list.dart';
import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class AdvanceSalaryListScreen extends ConsumerStatefulWidget {
  const AdvanceSalaryListScreen({super.key});

  @override
  _AdvanceSalaryListScreenState createState() =>
      _AdvanceSalaryListScreenState();
}

class _AdvanceSalaryListScreenState
    extends ConsumerState<AdvanceSalaryListScreen> {
  String searchQuery = '';
  String? selectedStatus;
  String? selectedDesignation;
  final TextEditingController _searchWord = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Advance Salary",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, DashboardScreen());
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildSearchBar(),
                ],
              ),
            ),
            Expanded(
              child: _buildEmployeeCard(),
            ),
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
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w500,
        Constant.CONTAINER_SIZE_18,
      ),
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

        suffixIcon: (_searchWord.text.isNotEmpty)
            ? IconButton(
                icon: SvgPicture.asset(
                  ImageAndSvgUtils.CLOSE_SVG,
                  color: const Color(0xFF666666),
                ),
                onPressed: () {
                  _searchWord.clear();
                },
              )
            : const SizedBox(),

        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
        ),
        hintText: "Search by Customer Name",
        hintStyle: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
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
            width: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeCard() {
    return ref.watch(getCreditCustomerListProvider("")).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            final filteredData = data.where((item) {
              return (item.createdBy
                          ?.toLowerCase()
                          .contains(_searchWord.text) ??
                      false) ||
                  (item.customerName
                          ?.toLowerCase()
                          .contains(_searchWord.text) ??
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
                    var name = customer.customerName ?? '';
                    var company = customer.companyName?.isNotEmpty == true
                        ? customer.companyName
                        : null;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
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
                                company,
                                style: AppStyles.customTextStyle(
                                  context,
                                  const Color(0xFF666666),
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              )
                            : null,
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          NavUtil.navigateToPushScreen(
                              context, const ViewSelecteUserSalaryScreen());
                        },
                      ),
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
    // Container(
    //   decoration: AppStyles.listCardContainerDecoration(context),
    //   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    //   child: ListTile(
    //     leading: CircleAvatar(backgroundImage: NetworkImage(employee.imageUrl)),
    //     title: Text(
    //       employee.name,
    //       style: AppStyles.customTextStyle(
    //         context,
    //         Constant.BLACK_PRIMARY,
    //         FontWeight.w500,
    //         Constant.CONTAINER_SIZE_18,
    //       ),
    //     ),
    //     subtitle: Text(
    //       employee.designation,
    //       style: AppStyles.customTextStyle(
    //         context,
    //         Constant.BLACK_SECONDARY,
    //         FontWeight.w500,
    //         Constant.CONTAINER_SIZE_14,
    //       ),
    //     ),
    //     trailing: Row(
    //       mainAxisSize: MainAxisSize.min,
    //       children: [
    //         // Container(
    //         //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    //         //   decoration: BoxDecoration(
    //         //     color: employee.status == 'In Shift'
    //         //         ? Constant.TINT_COLOR
    //         //         : Constant.WHITE_SECONDARY_2,
    //         //     borderRadius: BorderRadius.circular(8),
    //         //   ),
    //         //   child: Text(
    //         //     employee.status,
    //         //     style: AppStyles.customTextStyle(
    //         //       context,
    //         //       employee.status == 'In Shift'
    //         //           ? Constant.WHITE_PRIMARY
    //         //           : Constant.BLACK_PRIMARY,
    //         //       FontWeight.w500,
    //         //       Constant.CONTAINER_SIZE_14,
    //         //     ),
    //         //     // style: TextStyle(
    //         //     //   color: employee.status == 'In Shift'
    //         //     //       ? Colors.green
    //         //     //       : Colors.grey,
    //         //     //   fontWeight: FontWeight.w600,
    //         //     // ),
    //         //   ),
    //         // ),
    //         const SizedBox(width: 8),
    //         Icon(
    //           Icons.arrow_forward_ios,
    //           size: 16,
    //           color: Constant.BLACK_SECONDARY,
    //         )
    //       ],
    //     ),
    //   ),
    // );
  }
}
