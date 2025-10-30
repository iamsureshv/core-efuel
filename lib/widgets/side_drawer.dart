import 'package:efuelsoft/common/app_imports.dart';

class DrawerScreen extends ConsumerStatefulWidget {
  const DrawerScreen({super.key});

  @override
  ConsumerState<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends ConsumerState<DrawerScreen> {
  String userName = "";
  String userType = "";
  String userEmail = "";
  String userProfile = "";
  String subscriptionEndDate = "";
  List<DrawerOption> options = [];
  late String profileImage = "";

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
    final baseImageIssueApi = BaseApiImage.baseImageUrl(profile);

    setState(() {
      if (profile != null && profile.isNotEmpty) {
        profileImage = baseImageIssueApi;
      }
    });
  }

  Future<void> _getUserProfile() async {
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    final name =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERNAME);
    final email =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.EMAILID);
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);

    final endDate = await SharedPreferenceUtils.getStringValuesSF(
        StringsUtil.SUBSCRIPTIONENDDATE);

    Utils.printLog("Scbscription End Date $endDate");

    final baseImageIssueApi = BaseApiImage.baseImageUrl(profile);

    if (mounted) {
      setState(() {
        userType = roles ?? '';
        userName = name ?? "";
        userEmail = email ?? "";
        profileImage = baseImageIssueApi;

        subscriptionEndDate = endDate;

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
          screen: const CSOReportsList()),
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
          label: "Advance Salary",
          svgPath: "assets/svgs/Advance Loan.svg",
          screen: const AdvanceSalaryListScreen()),
      DrawerOption(
          label: "Certificate",
          svgPath: "assets/svgs/Certificate.svg",
          screen: const CertificateList()),
      DrawerOption(
          label: "GST Report",
          svgPath: "assets/svgs/Gst report.svg",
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
          svgPath: "assets/svgs/Fuel Drop.svg",
          screen: const DashboardScreen()),
      if (userType == "ADMIN")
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

  Widget _placeholderImage() {
    return Padding(
      padding: EdgeInsets.all(Constant.SIZE_08),
      child: SvgPicture.asset(ImageAndSvgUtils.PROFILE_PLACEHOLDER_SVG),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DashboardScreen());
        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: CustomAppBar(
          title: "Menu",
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            onPressed: () {
              NavUtil.navigateToPushScreen(context, const DashboardScreen());
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
        ),
        body: SizedBox(
          width: double.infinity,
          child: Drawer(
            child: Container(
              padding: EdgeInsets.fromLTRB(Constant.SIZE_00, Constant.SIZE_00,
                  Constant.SIZE_03, Constant.SIZE_03),
              color: Constant.WHITE_SECONDARY,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => NavUtil.navigateToPushScreen(
                        context, const LoginUserProfileScreen()),
                    child: Container(
                      color: Constant.GREEN_SECONDARY,
                      child: Padding(
                        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(width: Constant.SIZE_10),
                            CircleAvatar(
                              radius: Constant.CONTAINER_SIZE_20,
                              backgroundColor: Constant.WHITE_PRIMARY,
                              child: ClipOval(
                                child: Image.network(
                                  profileImage,
                                  fit: BoxFit.cover,
                                  width: Constant.CONTAINER_SIZE_40,
                                  height: Constant.CONTAINER_SIZE_40,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _placeholderImage(),
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return _placeholderImage();
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: Constant.CONTAINER_SIZE_16),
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
                                      "Valid until: ${Utils.toSlashDateFormat(subscriptionEndDate)}",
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
                  ),
                  SizedBox(height: Constant.SIZE_10),
                  Expanded(
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        return Container(
                          color: Constant.WHITE_SECONDARY,
                          child: ListTile(
                            title: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      margin: EdgeInsets.only(
                                          left: Constant.CONTAINER_SIZE_14),
                                      child: SvgPicture.asset(
                                        options[index].svgPath,
                                      ),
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
                                        child: SvgPicture.asset(ImageAndSvgUtils
                                            .ARROW_FORWARD_IOS)),
                                  ],
                                ),
                                if (index != options.length - 1) ...[
                                  SizedBox(
                                    height: Constant.SIZE_10,
                                  ),
                                  const DividerWidget(),
                                ]
                              ],
                            ),
                            onTap: () {
                              if (options[index].label == 'Shift') {
                                ref.invalidate(getShiftLitProvider);
                              }
                              if (options[index].label == 'Advance Salary') {
                                ref.invalidate(getAdvanceSalaryListProvider);
                              }

                              if (options[index].label == 'Expense') {
                                ref.invalidate(getExpansesListProvider);
                              }
                              if (options[index].label == "Announcement") {
                                Utils.showAnimatedBottomDialog(
                                  context: context,
                                  header: "Announcement",
                                  child: const AnnounceMentBottomSheet(
                                    header: "Announcement",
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
                                  builder: (context) =>
                                      const DateRangeBottomSheet(
                                          header: "GST Report",
                                          screenFrom: "gstReport"),
                                );
                              } else if (options[index].label == "Income Tax") {
                                showSelectionBottomSheet(
                                  context: context,
                                  title: "Income Tax",
                                  items: creditRequestList,
                                  selectedValue: selectedCreditRequest,
                                  selectedFilter: selectedCreditRequest != null
                                      ? true
                                      : false,
                                  onItemSelected: (value) {
                                    Utils.printLog(
                                        "Selected Income Tax $value");

                                    setState(() {
                                      selectedCreditRequest = value;
                                    });

                                    Future.delayed(
                                        const Duration(milliseconds: 50), () {
                                      if (selectedCreditRequest ==
                                          "Monthly Expense") {
                                        showModalBottomSheet(
                                          context: context,
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(24)),
                                          ),
                                          isScrollControlled: true,
                                          builder: (context) =>
                                              const DateRangeBottomSheet(
                                                  header: "Monthly Expense",
                                                  screenFrom:
                                                      "Monthly Expense"),
                                        );
                                      } else {
                                        Utils.printLog("Welcofe");
                                        showModalBottomSheet(
                                          context: context,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(Constant
                                                    .CONTAINER_SIZE_24)),
                                          ),
                                          isScrollControlled: true,
                                          builder: (context) =>
                                              const DateRangeBottomSheet(
                                                  header:
                                                      "Monthly Proof of Expense",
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
                              } else if (options[index].label ==
                                  "Sales Margin") {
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
                                if (options[index].label == "Dispensing Unit") {
                                  // ref.invalidate(
                                  //     getDispensingUnitListProvider);
                                } else if (options[index].label ==
                                    "Advance Salary") {
                                  ref.invalidate(getAdvanceSalaryListProvider);
                                }
                                NavUtil.navigateToPushScreen(
                                    context, options[index].screen);
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DrawerOption {
  final String label;
  final String svgPath;
  final Widget screen;

  DrawerOption(
      {required this.label, required this.svgPath, required this.screen});
}
