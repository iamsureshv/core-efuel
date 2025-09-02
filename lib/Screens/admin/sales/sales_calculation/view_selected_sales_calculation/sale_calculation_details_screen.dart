import 'package:efuelsoft/Screens/admin/approval_screens/sales_calculation_approvals/reject_sales_calculation_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/closing_volume_provider.dart';

class SalesCalculationPage extends ConsumerStatefulWidget {
  const SalesCalculationPage(
      {super.key,
      required this.id,
      required this.saleDate,
      required this.status,
      required this.managerName,
      required this.openingBalance,
      required this.closingBalance,
      this.isApproval});
  final String id;
  final String saleDate;
  final String status;
  final String managerName;
  final String openingBalance;
  final String closingBalance;

  final bool? isApproval;

  @override
  ConsumerState<SalesCalculationPage> createState() =>
      _SalesCalculationPageState();
}

class _SalesCalculationPageState extends ConsumerState<SalesCalculationPage>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  final ScrollController _scrollController = ScrollController();
  int currentTabIndex = 0;
  final List<String> mainTabs = [
    "Fuel Sales",
    "Non-fuel Sales",
    "Credit",
    "Expense",
    "Payment",
    "Summary Report"
  ];

  @override
  void initState() {
    super.initState();
    Utils.printLog("init closing balance ::: ${widget.closingBalance}");
    fetchLoginUserDetails();

    _mainTabController = TabController(length: mainTabs.length, vsync: this);
    _mainTabController.addListener(() {
      setState(() {});
    });
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  bool _isLoading = false;

  @override
  void dispose() {
    _mainTabController.dispose();
    super.dispose();
  }

  void _scrollToSelectedTab() {
    final selectedTabIndex = _mainTabController.index;
    final double offset = selectedTabIndex * 120.0;
    _scrollController.animateTo(offset,
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Sales Calculation Details",
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          // if (widget.status == "Pending" && widget.isApproval != true)
          IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
              onPressed: () {
                ref.invalidate(closingVolumeProvider);
                return NavUtil.navigateToPushScreen(
                  context,
                  CreateSalesCalculationPage(
                      isEdit: true,
                      saleDate: widget.saleDate,
                      saleId: widget.id,
                      openingBalance: widget.openingBalance),
                );
              }),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(mainTabs.length, (index) {
                  final isSelected = _mainTabController.index == index;

                  return GestureDetector(
                    onTap: () {
                      _mainTabController.animateTo(index);
                      setState(() {}); // Forces UI update
                      _scrollToSelectedTab();
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Constant.BLACK_PRIMARY
                            : Constant.transparent,
                        border: Border.all(
                          color: Constant.GREYISH_BLUE,
                          width: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          mainTabs[index],
                          style: AppStyles.customTextStyle(
                              context,
                              isSelected
                                  ? Constant.WHITE_PRIMARY
                                  : Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: TabBarView(
              controller: _mainTabController,
              children: [
                FuelSalescalculationDetails(saleDate: widget.saleDate),
                CreateNonFuelDetails(saleDate: widget.saleDate),
                CreditDetailsTab(saleDate: widget.saleDate),
                FuelAndExpenseScreen(saleDate: widget.saleDate),
                PaymentDetailsScreen(saleDate: widget.saleDate),
                SalesSummaryReporttab(saleDate: widget.saleDate),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(5),
        height: widget.isApproval == true
            ? Constant.CONTAINER_SIZE_100
            : Constant.CONTAINER_SIZE_50,
        child: Center(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Closing Balance",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                  const Text(":"),
                  SvgPicture.asset(
                    "assets/svgs/rupee.svg",
                    height: 18,
                    width: 18,
                    color: Constant.GREEN_PRIMARY,
                  ),
                  Text(
                    widget.closingBalance ?? "",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.GREEN_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_24),
                  ),
                ],
              ),
              if (widget.isApproval == true)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: RejectSalesCalculationBottomSheet(
                              header: "",
                              data: widget.id,
                              isEdit: false,
                            ),
                          );
                        },
                        // onPressed: _handleReject,
                        style: AppStyles.errorOutlineButtonStyle(),
                        child: Text(
                          StringsUtil.REJECT,
                          style: AppStyles.customTextStyle(context,
                              Constant.RED_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize:
                              Size(double.infinity, Constant.CONTAINER_SIZE_50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                        onPressed: _isLoading ? null : _approvePayment,
                        child: Text(
                          StringsUtil.APPROVED_TEXT,
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _approvePayment() async {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Approval?",
      message:
          "Are you sure you want to approve this? This action cannot be undone.",
      onConfirm: () async {
        setState(() => _isLoading = true);

        final networkAvailable =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkAvailable) {
          Utils.showToasts(
              StringsUtil.NO_CONNECTION_TEXT,
              // ignore: use_build_context_synchronously
              context,
              ToastGravity.CENTER);
          setState(() => _isLoading = false);
          return;
        }

        final id = widget.id;

        final params = {
          "partUrl":
              "${NetworkUrl.approveOrRejectSalesCalculationUrl}?salesCalculationId=$id&isApproved=true&petrolPumpId=$petrolPumpId&approvedById=$loginUserId",
        };

        try {
          final response =
              await ref.read(postApiThroughUrlProvider(params).future);

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          Utils.showToasts(
              message ?? StringsUtil.SOMETHING_WENT_WRONG,
              // ignore: use_build_context_synchronously
              context,
              ToastGravity.CENTER);

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getSalesCalculationApprovalProvider);
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
          }

          // final message = response.message?.isNotEmpty == true
          //     ? response.message
          //     : response.error ?? StringsUtil.SOMETHING_WENT_WRONG;

          // // ignore: use_build_context_synchronously
          // Utils.showToasts(message!, context, ToastGravity.CENTER);
          // ref.invalidate(getSalesCalculationApprovalProvider);
          // // ignore: use_build_context_synchronously
          // NavUtil.onBackPressed(context);
        } catch (e) {
          Utils.printLog('Approval error: $e');
          Utils.showToasts(
            'Approval failed.',
            // ignore: use_build_context_synchronously
            context,
            ToastGravity.CENTER,
          );
        } finally {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.saleDate,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24)),
            Text(widget.managerName,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18)),
          ]),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Opening Balance',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14)),
              SizedBox(
                height: Constant.SIZE_06,
              ),
              Text(
                widget.openingBalance,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
