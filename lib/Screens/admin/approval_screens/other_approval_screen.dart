import 'package:efuelsoft/Screens/admin/view_pending_approval_bottomsheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class OtherApprovalScreen extends ConsumerStatefulWidget {
  const OtherApprovalScreen({super.key});

  @override
  ConsumerState<OtherApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<OtherApprovalScreen> {
  int selectedTabIndex = 0;
  List allOrders = [];
  int offset = 0;
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  int totalPages = 0;
  int currentPage = 1;
  int intialTotalPages = 0;
  String? selectedLeaveType;

  final List<Map<String, String>> customers = [
    {'status': 'leave', "name": "Kiran Kumar"},
    {'status': 'leave', "name": "Shiva Kumar", "company": "Company Name"},
    {'status': 'leave', "name": "Suresh", "company": "Company Name"},
    {'status': 'credit', "name": "Shreedhar"},
  ];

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
    final shiftListAsync = ref.watch(getApprovalListProvider(""));

    return WillPopScope(
      onWillPop: () async {
        //TODO
        // Navigator.pushAndRemoveUntil(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => const DashboardScreen(),
        //   ),
        //   (route) => route.isFirst,
        // );
        NavUtil.onBackPressed(context);
        return true;
      },
      child: Scaffold(
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
            child: shiftListAsync.when(
              data: (shiftList) => ListView.builder(
                itemCount: shiftList.length,
                itemBuilder: (context, index) {
                  final shift = shiftList[index];
                  Utils.printLog("shift :: $shift");
                  return shiftList.isNotEmpty && shiftList != null
                      ? _buildCustomerList(shift)
                      : const Center(child: Text("No shift available"));
                },
              ),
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
              )),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerList(leave) {
    return GestureDetector(
      onTap: () {
        _showFuelTypeBottomSheet(leave);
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
                    "Leave Request for ${foramtedLeave(leave.type)}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    "${leave.employeeName}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  Text(
                    "${leave.startTime}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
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
                    "${StringsUtil.CREDIT_TAB}: ${data["credit"]}",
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
      {"name": "Employee A", "salary": "₹20,000", "status": "Approved"},
      {"name": "Employee B", "salary": "₹25,000", "status": "Pending"},
    ];

    return ListView.builder(
      itemCount: advanceSalaryList.length,
      itemBuilder: (context, index) {
        final data = advanceSalaryList[index];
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
                    data["name"]!,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    "${StringsUtil.ADVANCE_SALARY_TAB}: ${data["salary"]!}",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
              Text(
                data["status"]!,
                style: AppStyles.customTextStyle(
                  context,
                  data["status"] == "Approved"
                      ? Constant.GREEN_PRIMARY
                      : Constant.RED_PRIMARY,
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
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          borderSide: const BorderSide(
            color: Constant.BLACK_SECONDARY,
            width: 0.3,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          borderSide: const BorderSide(
            color: Color(0xFF007A4D),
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

  void _showFuelTypeBottomSheet(leave) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return ViewPendingApprovalBottomSheet(leave: leave);
      },
    );
  }

  _buildfilterButton(value) {
    return GestureDetector(
      onTap: () {
        if (value == "${StringsUtil.PENDING}/${StringsUtil.APPROVED_TEXT}") {
          _showLeaveRequestBottomSheet();
        } else if (value == StringsUtil.STOCK_TEXT) {
        } else {}
        setState(() {
          Utils.printLog("selectedTabIndex:: $value");
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_10, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w400, Constant.CONTAINER_SIZE_14),
            ),
            SizedBox(
              width: Constant.CONTAINER_SIZE_10,
            ),
            SizedBox(
              height: Constant.CONTAINER_SIZE_20,
              width: Constant.CONTAINER_SIZE_20,
              child: SvgPicture.asset(
                ImageAndSvgUtils.ARROW_DOWN_SVG,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLeaveRequestBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Constant.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  color: Constant.WHITE_PRIMARY,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: Constant.CONTAINER_SIZE_50,
                          height: Constant.SIZE_05,
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_20),
                      if (selectedLeaveType == null)
                        Text(
                          StringsUtil.CREDIT_STATUS,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                      SizedBox(
                        height: Constant.SIZE_05,
                      ),
                      _buildRadioOption(
                          "${StringsUtil.PENDING}/${StringsUtil.APPROVED_TEXT}"),
                      _buildRadioOption(StringsUtil.REJECT),
                      SizedBox(
                        height: Constant.CONTAINER_SIZE_15,
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize:
                              Size(double.infinity, Constant.CONTAINER_SIZE_50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                        onPressed: selectedLeaveType == null
                            ? () {
                                Fluttertoast.showToast(
                                  msg: "Please select request day",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Constant.RED_PRIMARY,
                                  textColor: Constant.WHITE_PRIMARY,
                                );
                              }
                            : () async {
                                NavUtil.onBackPressed(context);
                              },
                        child: Text(StringsUtil.CONTINUE_LABEL,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16)),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -Constant.CONTAINER_SIZE_50,
                right: Constant.CONTAINER_SIZE_12,
                child: GestureDetector(
                  onTap: () {
                    setState(() {});
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(Constant.SIZE_08),
                    decoration: BoxDecoration(
                      color: Constant.WHITE_PRIMARY,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Constant.BLACK_PRIMARY,
                          blurRadius: Constant.SIZE_05,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.close,
                      size: Constant.CONTAINER_SIZE_24,
                      color: Constant.BLACK_PRIMARY,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRadioOption(String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          value: title,
          groupValue: selectedLeaveType,
          onChanged: (value) {
            setState(() {
              selectedLeaveType = value;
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
    );
  }

  String foramtedLeave(String type) {
    if (type == "HALF_DAY") {
      return "Half Day";
    } else if (type == "FULL_DAY") {
      return "Full Day";
    }
    return type;
  }
}
