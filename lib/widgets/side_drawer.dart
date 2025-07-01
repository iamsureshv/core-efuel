import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/Screens/admin/expense/expense_tabs_list.dart';

class DrawerScreen extends ConsumerStatefulWidget {
  const DrawerScreen({
    Key? key,
    required this.buildRef,
  }) : super(key: key);

  final WidgetRef buildRef;

  static const double drawerWidth = 290;

  @override
  ConsumerState<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends ConsumerState<DrawerScreen> {
  String userName = "";
  String userType = "";
  String userEmail = "";
  String userProfile = "";
  List<DrawerOption> options = [];

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  Future<void> _getUserProfile() async {
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.ROLE);
    final name = await SharedPreferenceUtils.getStringValuesSF("NAME");
    final email = await SharedPreferenceUtils.getStringValuesSF("EMAILID");
    final profile = await SharedPreferenceUtils.getStringValuesSF("PROFILE");

    if (mounted) {
      setState(() {
        userType = roles ?? '';
        userName = name ?? "";
        userEmail = email ?? "";
        userProfile = profile ?? "";
        options = _buildDrawerOptions();
      });
    }
  }

  List<DrawerOption> _buildDrawerOptions() {
    return [
      if (userType != "ADMIN")
        DrawerOption(
          label: "Shift",
          svgPath: "assets/svgs/On shift.svg",
          screen: const OnShiftScreen(),
        ),
      DrawerOption(
          label: "Daily Compliances",
          svgPath: "assets/svgs/Complioance.svg",
          screen: const DailyCompalianceList()),
      DrawerOption(
          label: "Expense",
          svgPath: "assets/svgs/rupee.svg",
          screen: const ExpanseTabsScreen()),
      DrawerOption(
          label: "CSO Report",
          svgPath: "assets/svgs/Report.svg",
          screen: const CSOReoprtsList()),
      DrawerOption(
          label: "Audit Report",
          svgPath: "assets/svgs/Audit.svg",
          screen: const AllAuditReportsList()),
      DrawerOption(
          label: "Profit & Loss",
          svgPath: "assets/svgs/profit_loss.svg",
          screen: const ProfitAndLostList()),
      DrawerOption(
          label: "Competitor",
          svgPath: "assets/svgs/Competitor.svg",
          screen: const CompetitorAnalysisScreen()),
      DrawerOption(
          label: "Announcement",
          svgPath: "assets/svgs/announcement.svg",
          screen: const DashboardScreen()),
      DrawerOption(
          label: "Adavance Salary",
          svgPath: "assets/svgs/Advance Loan.svg",
          screen: const AdvanceSalaryListScreen()),
      DrawerOption(
          label: "Certificate",
          svgPath: "assets/svgs/Certificate.svg",
          screen: const CertificateList()),
      DrawerOption(
          label: "GST Report",
          svgPath: "assets/svgs/GST_Report.svg",
          screen: const DashboardScreen()),
      DrawerOption(
          label: "Income Tax",
          svgPath: "assets/svgs/Income Tax.svg",
          screen: const DashboardScreen()),
      DrawerOption(
          label: "Dispensing Unit",
          svgPath: "assets/svgs/dispensing unit.svg",
          screen: const DispensingUnitListScreen(isFirstTime: false)),
      DrawerOption(
          label: "Fuel Price",
          svgPath: "assets/svgs/FuelPrice.svg",
          screen: const DashboardScreen()),
      DrawerOption(
          label: "Sales Margin",
          svgPath: "assets/svgs/Dealer Margin.svg",
          screen: const DashboardScreen()),
    ];
  }

  final List<String> creditRequestList = [
    "Monthly Expense",
    "Monthly Proof of Expense",
  ];

  String? selectedCreditRequest;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return SizedBox(
      width: width / 1.15,
      child: Drawer(
        child: Container(
          padding: EdgeInsets.fromLTRB(Constant.SIZE_00, Constant.SIZE_03,
              Constant.SIZE_03, Constant.SIZE_03),
          color: Constant.WHITE_PRIMARY,
          child: Column(
            children: [
              Container(
                color: Constant.GREEN_SECONDARY,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // const AvatarScreen(),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                userName.isNotEmpty ? userName : "",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_18),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Valid until: 10/10/2025",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_SECONDARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Align(
                          alignment: Alignment.centerRight,
                          child: SvgPicture.asset(
                              ImageAndSvgUtils.ARROW_FORWARD_IOS)),
                      SizedBox(
                        width: Constant.CONTAINER_SIZE_22,
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: Constant.CONTAINER_SIZE_10,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SvgPicture.asset(
                                  options[index].svgPath,
                                ),
                                SizedBox(width: Constant.CONTAINER_SIZE_16),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      options[index].label,
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_500,
                                          Constant.CONTAINER_SIZE_16),
                                    ),
                                  ),
                                ),
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: SvgPicture.asset(
                                        ImageAndSvgUtils.ARROW_FORWARD_IOS)),
                              ],
                            ),
                            const Divider()
                          ],
                        ),
                        onTap: () {
                          if (options[index].label == "Announcement") {
                            Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "Announcement",
                              child: AnnounceMentBottomSheet(
                                header: "Announcement",
                                isEdit: false,
                              ),
                            );
                          } else if (options[index].label == "GST Report") {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24)),
                              ),
                              isScrollControlled: true,
                              builder: (context) => const DateRangeBottomSheet(
                                  screenFrom: "gstReport"),
                            );
                          } else if (options[index].label == "Income Tax") {
                            showCreditStatusAndRequestBottomSheet(
                              context: context,
                              title: "Income Tax",
                              items: creditRequestList,
                              selectedValue: selectedCreditRequest,
                              selectedFilter:
                                  selectedCreditRequest != null ? true : false,
                              onItemSelected: (value) {
                                Utils.printLog("Selected Income Tax $value");

                                setState(() {
                                  selectedCreditRequest = value;
                                });

                                Future.delayed(const Duration(milliseconds: 50),
                                    () {
                                  if (selectedCreditRequest ==
                                      "Monthly Expense") {
                                    // Utils.printLog("Hello");

                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(24)),
                                      ),
                                      isScrollControlled: true,
                                      builder: (context) =>
                                          const DateRangeBottomSheet(
                                              screenFrom: "Monthly Expense"),
                                    );
                                  } else {
                                    Utils.printLog("Welcofe");
                                    showModalBottomSheet(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(24)),
                                      ),
                                      isScrollControlled: true,
                                      builder: (context) =>
                                          const DateRangeBottomSheet(
                                              screenFrom:
                                                  "Monthly Proof of Expense"),
                                    );
                                  }
                                });
                              },
                            );
                          } else if (options[index].label == "Fuel Price") {
                            Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "Fuel Price",
                              child: const FuelPriceBottomSheet(
                                header: "Fuel Price",
                                isEdit: false,
                              ),
                            );
                          } else if (options[index].label == "Sales Margin") {
                            ref.invalidate(sellerMarginProvider);
                            Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "Sales Margin",
                              child: const DealerMarginBottomSheet(
                                header: "Sales Margin",
                                isEdit: false,
                              ),
                            );
                          } else {
                            NavUtil.navigateToPushScreen(
                                context, options[index].screen);
                          }
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Model class for Drawer Option
class DrawerOption {
  final String label;
  final String svgPath;
  final Widget screen;

  DrawerOption(
      {required this.label, required this.svgPath, required this.screen});
}
