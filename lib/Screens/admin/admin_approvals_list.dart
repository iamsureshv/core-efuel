import 'package:efuelsoft/Screens/admin/approval_screens/credit_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approval_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AdminApprovalScreen extends ConsumerStatefulWidget {
  const AdminApprovalScreen({super.key});

  @override
  ConsumerState<AdminApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen> {
  int selectedTabIndex = 0;
  List allOrders = [];
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  String? selectedLeaveType;

  final List<String> tabTitles = [
    'Other',
    'Credit',
    'Advance Salary',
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
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: StringsUtil.APPROVAL_TEXT,
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: _buildTabButtons(),
              ),
              SizedBox(height: 15),
              Expanded(child: _buildTabContent()),
            ],
          ),
        ),
      ),
    );
  }

  // Method to build tab buttons for switching
  Widget _buildTabButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: tabTitles.map((title) {
          int index = tabTitles.indexOf(title);
          return _buildTabButton(title, index);
        }).toList(),
      ),
    );
  }

  // Method to build individual tab button
  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
        });
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_13,
              vertical: Constant.SIZE_08),
          decoration: BoxDecoration(
              color: isSelected
                  ? Constant.BLACK_PRIMARY
                  : Constant.WHITE_SECONDARY,
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              border: Border.all(
                  width: Constant.SIZE_01, color: Constant.BLACK_PRIMARY)),
          child: Text(
            title,
            style: AppStyles.customTextStyle(
                context,
                isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (selectedTabIndex) {
      case 0:
        return OtherApprovalScreen();
      case 1:
        return CreditApprovalList();
      case 2:
        return _buildAdvanceSalaryContent();
      default:
        return Center(child: Text("Select a tab"));
    }
  }

  // Content for "Leave Requests" tab
  Widget _buildLeaveRequestsContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('Leave #${index + 1}'),
          subtitle: Text('Details of leave request #${index + 1}'),
        );
      },
    );
  }

  // Content for "Credit Approvals" tab
  Widget _buildCreditApprovalsContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('${StringsUtil.CREDIT_TAB}  #${index + 1}'),
          subtitle: Text('Details of credit approval #${index + 1}'),
        );
      },
    );
  }

  // Content for "Advance Salary" tab
  Widget _buildAdvanceSalaryContent() {
    return ListView.builder(
      itemCount: Constant.MAX_LINE_5,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('Advance Salary Request #${index + 1}'),
          subtitle: Text('Details of advance salary #${index + 1}'),
        );
      },
    );
  }
}
