import 'package:efuelsoft/common/app_imports.dart';

enum ApprovalTab {
  credit,
  creditPayment,
  salesCalculation,
  expense,
  advanceSalary,
  other,
}

class AdminApprovalScreen extends ConsumerStatefulWidget {
  const AdminApprovalScreen({super.key, this.selectedTab});
  final ApprovalTab? selectedTab;

  @override
  ConsumerState<AdminApprovalScreen> createState() =>
      _AdminApprovalScreenState();
}

class _AdminApprovalScreenState extends ConsumerState<AdminApprovalScreen> {
  ApprovalTab? selectedTab;
  List allOrders = [];
  final int limit = 10;
  bool hasMoreData = true;
  bool isFetchingMore = false;
  String searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  String? selectedLeaveType;
  String userType = "";

  List<ApprovalTab> get visibleTabs {
    if (userType == "ADMIN") {
      return [
        ApprovalTab.credit,
        ApprovalTab.creditPayment,
        ApprovalTab.salesCalculation,
        ApprovalTab.expense,
        ApprovalTab.advanceSalary,
        ApprovalTab.other,
      ];
    } else {
      return [ApprovalTab.credit];
    }
  }

  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    selectedTab = widget.selectedTab;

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

      if (selectedTab == null) {
        if (roles != "ADMIN") {
          selectedTab = ApprovalTab.credit;
        } else {
          selectedTab = ApprovalTab.credit;
        }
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
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          switch (selectedTab) {
            case ApprovalTab.credit:
              ref.invalidate(getCreditAndSalaryApprovalListProvider);
              break;
            case ApprovalTab.creditPayment:
              ref.invalidate(getCreditPaymentApprovalListProvider);
              break;
            case ApprovalTab.salesCalculation:
              ref.invalidate(getSalesCalculationApprovalProvider);
              break;
            case ApprovalTab.expense:
              ref.invalidate(getExpansesApprovalListProvider);
              break;
            case ApprovalTab.advanceSalary:
              ref.invalidate(getCreditAndSalaryApprovalListProvider);
              break;
            case ApprovalTab.other:
              ref.invalidate(getApprovalListProvider);
              break;
            case null:
              throw UnimplementedError();
          }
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
                  SizedBox(height: Constant.CONTAINER_SIZE_15),
                  Expanded(child: _buildTabContent()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: visibleTabs.map((tab) {
          return _buildTabButton(tab);
        }).toList(),
      ),
    );
  }

  Widget _buildTabButton(ApprovalTab tab) {
    bool isSelected = selectedTab == tab;
    String title = _tabTitle(tab);

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = tab;
        });

        switch (tab) {
          case ApprovalTab.credit:
            ref.invalidate(getCreditAndSalaryApprovalListProvider);
            break;
          case ApprovalTab.creditPayment:
            ref.invalidate(getCreditPaymentApprovalListProvider);
            break;
          case ApprovalTab.salesCalculation:
            ref.invalidate(getSalesCalculationApprovalProvider);
            break;
          case ApprovalTab.expense:
            ref.invalidate(getExpansesApprovalListProvider);
            break;
          case ApprovalTab.advanceSalary:
            ref.invalidate(getCreditAndSalaryApprovalListProvider);
            break;
          case ApprovalTab.other:
            ref.invalidate(getApprovalListProvider);
            break;
        }
      },
      child: Container(
        margin: EdgeInsets.only(left: Constant.SIZE_04),
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: Constant.GREYISH_BLUE,
            width: Constant.SIZE_005,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  String _tabTitle(ApprovalTab tab) {
    switch (tab) {
      case ApprovalTab.credit:
        return "Credit";
      case ApprovalTab.creditPayment:
        return "Credit Payment";
      case ApprovalTab.salesCalculation:
        return "Sales Calculation";
      case ApprovalTab.expense:
        return "Expense";
      case ApprovalTab.advanceSalary:
        return "Advance Salary";
      case ApprovalTab.other:
        return "Other";
    }
  }

  Widget _buildTabContent() {
    if (selectedTab == null) {
      return const Center(child: Text("No tab selected"));
    }

    switch (selectedTab!) {
      case ApprovalTab.credit:
        return const CreditApprovalList();
      case ApprovalTab.creditPayment:
        return const CreditPaymentApprovalList();
      case ApprovalTab.salesCalculation:
        return SalesCalculationApprovalList(petrolPumpId: petrolPumpId);
      case ApprovalTab.expense:
        return const ExpansesApprovalList();
      case ApprovalTab.advanceSalary:
        return _buildAdvanceSalaryContent();
      case ApprovalTab.other:
        return OtherApprovalScreen(petrolPumpId: petrolPumpId);
    }
  }

  Widget _buildAdvanceSalaryContent() {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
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
                //  Filter only Advance Salary items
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
                        Constant.FONT_WEIGHT_500,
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
              loading: () => const Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                  child: Text(
                    err.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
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
