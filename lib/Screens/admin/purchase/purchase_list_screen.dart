import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_leave_pending_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_shift_details_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/download_reports/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_fuel_purchase_data.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_non_fuel_purchase_data.dart';
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/list_util.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class PurchaseListScreen extends ConsumerStatefulWidget {
  @override
  _PurchaseListScreenState createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends ConsumerState<PurchaseListScreen> {
  String? selectedMonth;
  String? selectedStatus;
  String? selectedLeaveType;
  String? selectedHalfDay;
  DateTime? selectedDate;
  List<String> statusList = ["Fuel", "Non-fuel"];

  final TextEditingController searchController = TextEditingController();
  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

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
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/purchaselist",
    });
    final shiftListAsync = ref.watch(getPurchaseListProvider(params));
    final isLoading = ref.watch(loadingProvider);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: const Color(0xFFF9F9F9),
        centerTitle: true,
        leading: Opacity(opacity: 0, child: Container()),
        title: Center(
          child: Text(
            "Purchase",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        automaticallyImplyLeading: false,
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
                    const DateRangeBottomSheet(screenFrom: "purchase"),
              );
            },
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFF9F9F9),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchBarWidget(
                    placeholder: "Search by Vendor Name and Invoice No",
                    controller: searchController,
                  ),

                  SizedBox(height: height * 0.02),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: Constant.CONTAINER_SIZE_40,
                          margin: EdgeInsets.only(
                              bottom: Constant.CONTAINER_SIZE_10),
                          child: _buildSelectionField(
                            context: context,
                            title: "Select Month",
                            items: ListUtil.monthList,
                            selectedValue: selectedMonth,
                            selectedFilter:
                                selectedMonth != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Month $value");
                              ref.read(selectedFilterProvider.notifier).state =
                                  value;
                              setState(() {
                                selectedMonth = value;
                              });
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
                            title: "Stock Type",
                            items: statusList,
                            selectedValue: selectedStatus,
                            selectedFilter:
                                selectedStatus != null ? true : false,
                            onItemSelected: (value) {
                              Utils.printLog("Selected Status $value");
                              ref.read(selectedStatusProvider.notifier).state =
                                  value;
                              setState(
                                () {
                                  selectedStatus = value;
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.010),
                  // Shift List
                  Expanded(
                    child: shiftListAsync.when(
                      data: (purchaseList) {
                        if (purchaseList.isEmpty) {
                          return Center(
                            child: Text(
                              "No purchase available",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          );
                        }

                        purchaseList = purchaseList
                            .map((monthData) {
                              final filteredPurchases =
                                  monthData.purchaseList?.where((purchase) {
                                final matchesMonth = selectedMonth == null ||
                                    (monthData.month
                                            ?.split("-")
                                            .first
                                            .toLowerCase() ==
                                        selectedMonth?.toLowerCase());

                                final matchesStatus = selectedStatus == null ||
                                    purchase.purchaseReqType?.toLowerCase() ==
                                        (selectedStatus == "Fuel"
                                            ? "fuel"
                                            : "non-fuel");

                                final matchesSearch = searchQuery == null ||
                                    searchQuery.isEmpty ||
                                    purchase.vendorName?.toLowerCase().contains(
                                            searchQuery.toLowerCase()) ==
                                        true ||
                                    purchase.invoiceNo?.toLowerCase().contains(
                                            searchQuery.toLowerCase()) ==
                                        true;

                                return matchesMonth &&
                                    matchesStatus &&
                                    matchesSearch;
                              }).toList();

                              filteredPurchases?.sort((a, b) {
                                DateTime dateA = DateFormat("dd-MM-yyyy")
                                    .parse(a.createdDate ?? "01-01-1970");
                                DateTime dateB = DateFormat("dd-MM-yyyy")
                                    .parse(b.createdDate ?? "01-01-1970");
                                return dateB.compareTo(dateA);
                              });

                              return monthData.copyWith(
                                  purchaseList: filteredPurchases);
                            })
                            .where((monthData) =>
                                monthData.purchaseList?.isNotEmpty == true)
                            .toList();

                        if (purchaseList.isEmpty) {
                          return Center(
                            child: Text(
                              "No purchase available",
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
                          itemCount: purchaseList.length,
                          itemBuilder: (context, monthIndex) {
                            final monthData = purchaseList[monthIndex];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Month Header
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  color: Constant.GREEN_SECONDARY,
                                  child: Text(
                                    monthData.month ?? "Unknown Month",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_18),
                                  ),
                                ),
                                // Display Requests for the Month
                                ...monthData.purchaseList
                                        ?.map<Widget>((request) {
                                      return RequestCard(
                                          creditId: request.purchaseId ?? 0,
                                          name: request.vendorName ??
                                              "Unknown Customer",
                                          date: request.createdDate ??
                                              "Unknown Date",
                                          category: request.purchaseReqType ==
                                                  "Non-fuel"
                                              ? "Non-fuel"
                                              : "Fuel",
                                          phone: request.invoiceNo ?? "");
                                    }).toList() ??
                                    [],

                                SizedBox(height: Constant.SIZE_08),
                              ],
                            );
                          },
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (error, stack) => Center(
                        child: Text(
                          "$error",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_70),
        child: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            ref.invalidate(selectedImageProvider);
            ref.invalidate(fuelListProvider);
            NavUtil.navigateToPushScreen(
              context,
              const PurchaseTabScreen(
                isEdit: false,
                isSelected: StockTab.fuel,
              ),
            );
          },
          shape: const CircleBorder(),
          child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
        ),
      ),
      bottomNavigationBar: Utils.buildBottomNavigationBar(4, ref, context),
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
                      if (title == "Stock Type") {
                        setState(() {
                          ref.read(selectedStatusProvider.notifier).state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(
                          () {
                            selectedMonth = null;
                            ref.read(selectedFilterProvider.notifier).state =
                                '';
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

  void leaveBottomSheet(
      BuildContext context,
      WidgetRef ref,
      AttendancesModel shiftList,
      int id,
      String? startDate,
      String? endDate,
      status) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      builder: (context) {
        return ViewLeavePendingBottomSheet(
            shiftList: shiftList,
            id: id,
            startDate: startDate!,
            endDate: endDate!,
            status: status);
      },
    );
  }

  void showPersentBottomSheet(BuildContext context, WidgetRef ref, int id,
      String? startDate, String? endDate) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ViewShiftBottomSheet(
              id: id, startDate: startDate, endDate: endDate),
        );
      },
    );
  }

  String formatterDate(String date) {
    try {
      DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd/MM/yyyy").format(parsedDate);
    } catch (e) {
      Utils.printLog("Invalid date format: $date, Error: $e");
      return "Invalid Date";
    }
  }

  handleShift(String status) {
    switch (status) {
      case "Ongoing":
        return Constant.BLACK_PRIMARY;
      case "Present":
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

// Widget for Each Request Card
class RequestCard extends ConsumerWidget {
  final int creditId;
  final String name;
  final String date;
  final String category;
  final String phone;

  const RequestCard({
    required this.creditId,
    required this.name,
    required this.date,
    required this.category,
    required this.phone,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_10),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            name,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                phone,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
              Text(
                date,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
              ),
            ],
          ),
          trailing: SizedBox(
            width: 100.0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  category,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SizedBox(
                  width: Constant.CONTAINER_SIZE_20,
                ),
                SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
              ],
            ),
          ),
          onTap: () {
            Utils.printLog("selectedd r$category");
            ref.invalidate(selectedImageProvider);

            if (category == "Fuel") {
              ref.invalidate(getFuelPurchaseListProvider);
              NavUtil.navigateToPushScreen(
                  context,
                  FuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            } else {
              // ref.invalidate(getNonFuelPurchaseListProvider);

              NavUtil.navigateToPushScreen(
                  context,
                  NonFuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            }
          },
        ),
      ),
    );
  }
}
