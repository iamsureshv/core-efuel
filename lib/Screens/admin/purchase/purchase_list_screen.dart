import 'dart:convert';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/leave_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/shift_start_and_end_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_leave_pending_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/view_shift_details_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
<<<<<<< Updated upstream
import 'package:efuelsoft/Screens/admin/purchase/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_fuel_purchase_data.dart';
import 'package:efuelsoft/Screens/admin/purchase/view_non_fuel_purchase_data.dart';
=======
>>>>>>> Stashed changes
import 'package:efuelsoft/model/attendance_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart';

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
<<<<<<< Updated upstream
  List<String> statusList = ["Fuel", "Non-fuel"];
  static final Location _location = Location();
  static LocationData? _locationData;

  final TextEditingController searchController = TextEditingController();

  // final TextEditingController searchController = TextEditingController();
  // String? searchText;

=======
  List<String> statusList = [];
  static final Location _location = Location();
  static LocationData? _locationData;

>>>>>>> Stashed changes
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
<<<<<<< Updated upstream
=======

    loadStatus();
  }

  loadStatus() async {
    final jsonString =
        await rootBundle.loadString('assets/stub_data/shift_status.json');
    Utils.printLog("Status List $jsonString");
    final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
    final jsonList = List<String>.from(jsonData["shift_status"]);
    setState(() {
      statusList = jsonList;
    });
  }

  Future<void> getLocationData() async {
    try {
      await Utils.checkLocationService(context);
      _locationData = await _location.getLocation();
      double latitude = _locationData!.latitude!;
      double longitude = _locationData!.longitude!;
      Utils.printLog("locationData  :::::::::: $_locationData");
      Utils.printLog(
          "Location fetched: ${_locationData!.latitude!}  ${_locationData!.longitude!}");
      setState(() {
        ref.read(latitudeProvider.notifier).state = latitude;
        ref.read(longitudeProvider.notifier).state = longitude;
      });
    } catch (e) {
      Utils.printLog("Error fetching location data: $e");
    }
>>>>>>> Stashed changes
  }

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
<<<<<<< Updated upstream
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    final shiftListAsync = ref.watch(getPurchaseListProvider(""));
    final isLoading = ref.watch(loadingProvider);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: const Color(0xFFF9F9F9),
        title: Center(
          child: Text(
            "Purchase",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
=======
    final shiftListAsync = ref.watch(getPurchaseListProvider(""));
    final isLoading = ref.watch(loadingProvider);
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: const Color(0xFFF9F9F9),
        title: Text(
          "Purchase",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
>>>>>>> Stashed changes
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
<<<<<<< Updated upstream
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
                builder: (context) => const DateRangeBottomSheet(),
              );
            },
          ),
        ],
=======
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                    placeholder: "Search by Vendor Name and Invoice No",
                    controller: searchController,
                  ),
=======
                      placeholder: "Search by Vendor Name and Invoice No"),
>>>>>>> Stashed changes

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
                            items: months,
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
<<<<<<< Updated upstream
                            title: "Stock Type",
=======
                            title: "Status",
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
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
=======
                              "No shifts available",
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                                          name: request.vendorName ??
                                              "Unknown Customer",
                                          date: request.createdDate ??
                                              "Unknown Date",
                                          category: request.purchaseReqType ==
                                                  "Non-fuel"
=======
                                          // customerId: request.customerId ?? 0,
                                          name: request.vendorName ??
                                              "Unknown Customer",
                                          // role: request.approvedBy ?? "Unknown",
                                          date: request.createdDate ??
                                              "Unknown Date",
                                          category: request.purchaseReqType ==
                                                  "NON_FUEL"
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_70),
=======
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_20),
>>>>>>> Stashed changes
        child: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
<<<<<<< Updated upstream
            NavUtil.navigateToPushScreen(
                context,
                const PurchaseTabScreen(
                  isEdit: false,
                  isSelected: StockTab.fuel,
                ));
=======
            NavUtil.navigateToPushScreen(context, const PurchaseTabScreen());
>>>>>>> Stashed changes
          },
          shape: const CircleBorder(),
          child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
        ),
      ),
<<<<<<< Updated upstream
      bottomNavigationBar: Utils.buildBottomNavigationBar(4, ref, context),
=======
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                      if (title == "Stock Type") {
=======
                      if (title == "Status") {
>>>>>>> Stashed changes
                        setState(() {
                          ref.read(selectedStatusProvider.notifier).state = '';
                          selectedStatus = null;
                        });
                      } else {
                        setState(
                          () {
                            selectedMonth = null;
<<<<<<< Updated upstream
=======

>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
=======
//Leave Requst
  void _showLeaveRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,

      isScrollControlled: true,
      // isDismissible: false,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: const LeaveRequestBottomSheet(
            selectedLeaveType: '',
          ),
        );
      },
    );
  }

  /// Build Shift List Item
  Widget _buildShiftCard(
      AttendancesModel shiftList, int id, String date, String status, height) {
    return GestureDetector(
      onTap: () {
        if (status == "Ongoing") {
          ref.invalidate(selectedImageProvider);
          Utils.printLog("Ongoing Selected");
          showModalBottomSheet(
            context: context,
            backgroundColor: Constant.transparent,
            isScrollControlled: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Constant.CONTAINER_SIZE_20),
              ),
            ),
            builder: (BuildContext context) {
              return ShiftStartBottomSheet(status: "Ongoing", startDate: date);
            },
          );
        } else if (status == "Present") {
          Utils.printLog("Present Selected");
          showPersentBottomSheet(
              context, ref, id, shiftList.startDate, shiftList.endDate);
        } else {
          Utils.printLog("Else Selected");
          ref.invalidate(viewLeaveAndPendingListProvider);

          leaveBottomSheet(context, ref, shiftList, id, shiftList.startDate,
              shiftList.endDate, status);
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: height * 0.02),
        // padding: EdgeInsets.all(height * 0.02),
        padding: EdgeInsets.all(16),

        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  formatterDate(shiftList.startDate!),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                if (shiftList.endDate != null && shiftList.status == "Leave")
                  Text(
                    " - ${formatterDate(shiftList.endDate!)}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
              ],
            ),
            Text(
              status,
              style: AppStyles.customTextStyle(
                context,
                handleShift(status),
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ],
        ),
      ),
    );
  }

>>>>>>> Stashed changes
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
        // margin: const EdgeInsets.symmetric( vertical: 10),
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                date,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
              ),
              Text(
                phone,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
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
<<<<<<< Updated upstream
          onTap: () {
            Utils.printLog("selectedd r$category");
            if (category == "Fuel") {
              NavUtil.navigateToPushScreen(
                  context,
                  FuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            } else {
              NavUtil.navigateToPushScreen(
                  context,
                  NonFuelPurchasePreviewScreen(
                    purchaseId: creditId,
                  ));
            }
          },
=======
          onTap: () {},
>>>>>>> Stashed changes
        ),
      ),
    );
  }
}
