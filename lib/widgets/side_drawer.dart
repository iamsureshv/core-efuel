import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/credit_status_and_request_bottom_sheet.dart';
import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/onshift_screen.dart';
import 'package:efuelsoft/Screens/admin/advance_salary/advance_salary_list.dart';
import 'package:efuelsoft/Screens/admin/announcements/new_announcements_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/audit_reports/all_audit_reports_list.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
import 'package:efuelsoft/Screens/admin/compitator_analysis/compitator_analysis_screen.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_report_lists.dart';
import 'package:efuelsoft/Screens/admin/daily_compalince/daily_compalince_list.dart';
import 'package:efuelsoft/Screens/admin/dealer_margin/dealer_margin_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/despensing_unit_list.dart';
import 'package:efuelsoft/Screens/admin/expense/expense_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/fuel_price/fuel_price_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/profit_and_loss/profit_and_loss_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/downoad_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/Avtar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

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
  int apartmentId = 0;
  String imageUrl = '';
  String baseImageIssueApi = '';
  String userName = "";
  String userType = "";
  String? userEmailId;
  int userId = 0;
  String parsedRoles = '';
  var registrationState;

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _getUserProfile() async {
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.ROLE);
    final name = await SharedPreferenceUtils.getStringValuesSF("USERNAME");

    if (mounted) {
      setState(() {
        userType = roles ?? '';
        userName = name ?? "";
      });
    }
  }

  final List<String> creditRequestList = [
    "Monthly Expense",
    "Monthly Proof of Expense",
  ];

  String? selectedCreditRequest;

  final List<DrawerOption> options = [
    DrawerOption(
        label: "shift",
        svgPath: "assets/svgs/On shift.svg",
        screen: OnShiftScreen()),
    DrawerOption(
        label: "Daily Compliances",
        svgPath: "assets/svgs/Complioance.svg",
        screen: DailyCompalianceList()),
    DrawerOption(
        label: "Expense",
        svgPath: "assets/svgs/rupee.svg",
        screen: ExpanseTabsScreen()),
    DrawerOption(
        label: "CSO Report",
        svgPath: "assets/svgs/Report.svg",
        screen: CSOReoprtsList()),
    DrawerOption(
        label: "Audit Report",
        svgPath: "assets/svgs/Audit.svg",
        screen: AllAuditReportsList()),
    DrawerOption(
        label: "Profit & Loss",
        svgPath: "assets/svgs/profit_loss.svg",
        screen: ProfitAndLostList()),
    DrawerOption(
        label: "Competitor",
        svgPath: "assets/svgs/Competitor.svg",
        screen: CompetitorAnalysisScreen()),
    DrawerOption(
        label: "Announcement",
        svgPath: "assets/svgs/announcement.svg",
        screen: DashboardScreen()),
    DrawerOption(
        label: "Adavance Salary",
        svgPath: "assets/svgs/Advance Loan.svg",
        screen: AdvanceSalaryListScreen()),
    DrawerOption(
        label: "Certificate",
        svgPath: "assets/svgs/Certificate.svg",
        screen: CertificateList()),
    DrawerOption(
        label: "GST Report",
        svgPath: "assets/svgs/GST_Report.svg",
        screen: DashboardScreen()),
    DrawerOption(
        label: "Income Tax",
        svgPath: "assets/svgs/Income Tax.svg",
        screen: DashboardScreen()),
    DrawerOption(
        label: "Dispensing Unit",
        svgPath: "assets/svgs/dispensing unit.svg",
        screen: DispensingUnitListScreen(isFirstTime: false)),
    DrawerOption(
        label: "Fuel Price",
        svgPath: "assets/svgs/FuelPrice.svg",
        screen: DashboardScreen()),
    DrawerOption(
        label: "Dealer Margin",
        svgPath: "assets/svgs/Dealer Margin.svg",
        screen: DashboardScreen()),
  ];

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
                      const AvatarScreen(),
                      SizedBox(width: Constant.CONTAINER_SIZE_10),
                      Expanded(
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                userName.isNotEmpty ? userName : "Suresh Kumar",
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
                    shrinkWrap:
                        true, // Makes ListView take only the necessary space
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
                                  screenFrom: "GST Report"),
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
                              child: FuelPriceBottomSheet(
                                header: "Fuel Price",
                                isEdit: false,
                              ),
                            );
                          } else if (options[index].label == "Dealer Margin") {
                            Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "Dealer Margin",
                              child: DealerMarginBottomSheet(
                                header: "Dealer Margin",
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
