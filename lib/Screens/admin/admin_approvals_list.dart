import 'package:efuelsoft/Screens/admin/approval_screens/advance_salary_approvals/view_advance_salary_approval_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_and_payment_approvals/credit_payment_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/credit_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/expanses_approvals/expanses_approval_list.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/other_approval_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/sales_calculation_approvals/sales_calculation_approvals.dart';
import 'package:efuelsoft/common/app_imports.dart';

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
  String userType = "";

  List<String> get visibleTabTitles {
    if (userType == "ADMIN") {
      return [
        'Credit',
        'Credit Payment',
        'Sales Calculation',
        'Expense',
        'Advance Salary',
        'Other',
      ];
    } else {
      return ['Credit'];
    }
  }

  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      petrolPumpId = pumpId;
      userType = roles;
      _isInitialized = true;

      if (roles != "ADMIN") {
        selectedTabIndex = 0;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabindex = ref.watch(selectedTabIndexProvider);
    setState(() {
      if (tabindex != 0) {
        selectedTabIndex = tabindex;
      }
    });
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: StringsUtil.APPROVAL_TEXT,
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () {
              NavUtil.navigateToPushScreen(context, const DashboardScreen());
            },
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: _buildTabButtons(),
                ),
                const SizedBox(height: 15),
                Expanded(child: _buildTabContent()),
              ],
            ),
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
        children: visibleTabTitles.asMap().entries.map((entry) {
          int index = entry.key;
          String title = entry.value;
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
        if (index == 0) {
          ref.invalidate(getCreditAndSalaryApprovalListProvider);
        } else if (index == 1) {
          ref.invalidate(getCreditPaymentApprovalListProvider);
        } else if (index == 2) {
          ref.invalidate(getSalesCalculationApprovalProvider);
        } else if (index == 3) {
          ref.invalidate(getExpansesApprovalListProvider);
        } else if (index == 4) {
          ref.invalidate(getCreditAndSalaryApprovalListProvider);
        } else if (index == 5) {
          ref.invalidate(getApprovalListProvider);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: Constant.GREYISH_BLUE,
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (visibleTabTitles.isEmpty) {
      return const Center(child: Text("No tabs available"));
    }

    String selectedTab = visibleTabTitles[selectedTabIndex];

    switch (selectedTab) {
      case 'Other':
        return OtherApprovalScreen(petrolPumpId: petrolPumpId);
      case 'Credit':
        return const CreditApprovalList();
      case 'Credit Payment':
        return const CreditPaymentApprovalList();
      case 'Sales Calculation':
        return const SalesCalculationApprovalList();
      case 'Expense':
        return const ExpansesApprovalList();
      case 'Advance Salary':
        return _buildAdvanceSalaryContent();
      default:
        return const Center(child: Text("Unknown tab"));
    }
  }

  Widget _buildAdvanceSalaryContent() {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    final getCreditListAsync =
        ref.watch(getCreditAndSalaryApprovalListProvider(params));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          Expanded(
            child: getCreditListAsync.when(
              data: (creditList) {
                // ✅ Filter only Advance Salary items
                final advanceSalaryList = creditList
                    .where((item) => item.requestedAmount != null)
                    .toList();

                if (advanceSalaryList.isEmpty) {
                  return Center(
                    child: Text(
                      'No advance salary requests available.',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: advanceSalaryList.length,
                  itemBuilder: (context, index) {
                    final item = advanceSalaryList[index];

                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.SIZE_08,
                      ),
                      child: Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        child: ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.customerName?.isNotEmpty == true
                                    ? item.customerName!
                                    : 'Advance Salary',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_18,
                                ),
                              ),
                              Text(
                                item.requestedByUser?.isNotEmpty == true
                                    ? item.requestedByUser!
                                    : item.createdBy ?? '',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                              Text(
                                Utils.toSlashDateFormat(item.createdDate ?? ''),
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            ],
                          ),
                          trailing: SizedBox(
                            width: Constant.CONTAINER_SIZE_120,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                                    color: Constant.GREEN_PRIMARY,
                                    height: Constant.CONTAINER_SIZE_12,
                                    width: Constant.CONTAINER_SIZE_12),
                                SizedBox(width: Constant.SIZE_04),
                                Text(
                                  item.requestedAmount.toString(),
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.GREEN_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_18,
                                  ),
                                ),
                                SizedBox(width: Constant.CONTAINER_SIZE_10),
                                SvgPicture.asset(
                                    ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              ],
                            ),
                          ),
                          onTap: () {
                            ref.invalidate(getFuelCreditDetailsProvider);
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                      Constant.CONTAINER_SIZE_16),
                                ),
                              ),
                              builder: (context) {
                                ref.invalidate(
                                    commonFormFieldsValidationProvider);
                                return ViewAdvanceSalaryApprovalBottomSheet(
                                    requestData: item);
                              },
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                  child: Text(
                    err.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
