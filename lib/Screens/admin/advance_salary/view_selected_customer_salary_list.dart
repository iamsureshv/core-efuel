import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/advance_salary/view_pending_advance_salary_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendent_dashboard.dart';
import 'package:efuelsoft/model/credit_advance_salary_list_model.dart';
import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ViewSelecteUserSalaryScreen extends ConsumerStatefulWidget {
  const ViewSelecteUserSalaryScreen({super.key});

  @override
  ConsumerState<ViewSelecteUserSalaryScreen> createState() =>
      _ViewSelecteUserSalaryScreenState();
}

class _ViewSelecteUserSalaryScreenState
    extends ConsumerState<ViewSelecteUserSalaryScreen> {
  bool isLoading = true;
  bool hasMoreData = true;
  final ScrollController _scrollController = ScrollController();
  String selectedMonth = "All";

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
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
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () async {
              NavUtil.navigateToPushScreen(
                  context, CustomerAttendentDashboardScreen());
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
            child: Column(
              children: [
                Expanded(
                  child: _buildAdvanceSalaryList(),
                ),
              ],
            ),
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

  Widget _buildAdvanceSalaryList() {
    return ref.watch(getAdvanceSalaryListProvider("")).when(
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
              ));
            }

            // Define the current year
            int currentYear = DateTime.now().year;

            // Step 1: Filter the data
            List<AdvanceSalaryListModel> filteredData = data.where((item) {
              if (item.requestedDate == null || item.requestedDate!.isEmpty) {
                return false;
              }
              try {
                DateTime date =
                    DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
                String itemMonth = DateFormat("MMMM").format(date);
                int itemYear = date.year;
                if (selectedMonth == "All") {
                  return true;
                }
                // Include items that match the selected month and current year
                return itemMonth == selectedMonth && itemYear == currentYear;
              } catch (e) {
                Utils.printLog(
                    "Date parsing error: ${item.requestedDate} - $e");
                return false;
              }
            }).toList();

            // Step 2: Group the filtered data by 'Month-Year'
            Map<String, List<AdvanceSalaryListModel>> groupedData = {};
            for (var item in filteredData) {
              try {
                DateTime date =
                    DateFormat("dd-MM-yyyy").parse(item.requestedDate!);
                String itemMonth = DateFormat("MMMM").format(date);
                int itemYear = date.year;
                String key = "$itemMonth-$itemYear";

                if (!groupedData.containsKey(key)) {
                  groupedData[key] = [];
                }
                groupedData[key]!.add(item);
              } catch (e) {
                Utils.printLog(
                    "Date parsing error: ${item.requestedDate} - $e");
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
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.only(top: Constant.SIZE_08),
                    children: sortedKeys.expand((monthYear) {
                      // Sort items within the month by createdDate in descending order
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
                              AppStyles.listCardHeaderContainerDecoration(
                                  context),
                          margin: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_10),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: Constant.CONTAINER_SIZE_10,
                                horizontal: Constant.CONTAINER_SIZE_10),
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
                        ),
                        ...groupedData[monthYear]!.map((item) {
                          return GestureDetector(
                            onTap: () {
                              ref.invalidate(fuelAndNonFuelProvider);
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(
                                        Constant.CONTAINER_SIZE_20),
                                  ),
                                ),
                                backgroundColor: Constant.WHITE_SECONDARY,
                                builder: (context) {
                                  return ViewPendingAdvanceSalaryBottomSheet(
                                    data: item,
                                  );
                                },
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.purpose!,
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
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        );
  }

  final searchQueryProvider = StateProvider<String>((ref) => '');
}
