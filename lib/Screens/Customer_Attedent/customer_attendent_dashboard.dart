import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendant_dashboard/approve_indecator.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/boolean_approved_notifier.dart';

class CustomerAttendentDashboardScreen extends ConsumerStatefulWidget {
  const CustomerAttendentDashboardScreen({super.key});

  @override
  ConsumerState<CustomerAttendentDashboardScreen> createState() =>
      _CustomerAttendentDashboardScreenState();
}

class _CustomerAttendentDashboardScreenState
    extends ConsumerState<CustomerAttendentDashboardScreen> {
  DateTime? _selectedDay = DateTime.now();
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  File? selectedImage;
  int loginUserId = 0;
  int petrolPumpId = 0;
  String userEmail = "";
  String userName = "";
  String userRole = "";
  String userNumber = "";
  String? selectedMonth;
  String? selectedYear = DateTime.now().year.toString();
  bool _isInitialized = false;

  late ImageProvider profileImage =
      const AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG);

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final email =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.EMAILID);
    final name =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERNAME);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    final phone =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERMOBILE);
    final pic =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
    if (pic != null && pic.isNotEmpty) {
      profileImage = MemoryImage(base64Decode(pic));
    }
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userEmail = email;
      userName = name;
      userNumber = phone;
      userRole = role;
      _isInitialized = true;
    });

    if (_isInitialized) {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
      ref
          .read(booleanApprovedReuestProvider.notifier)
          .fetchBooleanApprovedData(petrolPumpId, loginUserId);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
    setState(() {
      if (profile != null && profile.isNotEmpty) {
        profileImage = MemoryImage(base64Decode(profile));
      } else {
        profileImage = const AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG);
      }
    });
  }

  int? _selectedMonthIndex;

  DateTime _focusedDay = DateTime.now();
  String _selectedMonth = DateFormat.MMMM().format(DateTime.now());
  bool _isLoading = false;
  List<DateTime> presentDays = [];
  List<DateTime> leaveDays = [];
  List<DateTime> approvedLeaveDays = [];

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.dboardNonFuelSaleUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardNonFuelSaleProvider(params));

    final params2 = jsonEncode({
      'userId': loginUserId,
      'year': selectedYear,
      'month': _selectedMonth,
      'partUrl': NetworkUrl.dboardAttendanceUrl,
    });

    final attendanceDetailsAsync =
        ref.watch(dashboardAttendanceProvider(params2));

    return WillPopScope(
      onWillPop: () async {
        Utils.showExitConfirmationDialog(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: SvgPicture.asset(
            ImageAndSvgUtils.LOGO_MAIN_GREEN,
            height: Constant.CONTAINER_SIZE_30,
          ),
          centerTitle: true,
          actions: [
            GestureDetector(
              onTap: () => {
                setState(() {
                  selectedImage = null;
                }),
                _showProfileDialog(),
              },
              child: CircleAvatar(
                  radius: Constant.CONTAINER_SIZE_16,
                  backgroundImage: profileImage),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                NavUtil.navigateToPushScreen(
                    context, const AdminNotificationScreen());
              },
              child: SvgPicture.asset(
                ImageAndSvgUtils.NOTIFICATION_SVG,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: SafeArea(
          child: Container(
            color: Constant.WHITE_SECONDARY,
            height: double.infinity,
            child: Stack(
              children: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12),
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.2,
                          children: [
                            _buildGridItem(
                                context,
                                "Shift",
                                ImageAndSvgUtils.PERSION_SHIFT_SVG,
                                const Color(0xFFCBDBFF),
                                const OnShiftScreen()),
                            _buildGridItem(
                                context,
                                "Credit",
                                ImageAndSvgUtils.CREDIT_CARD_SVG,
                                const Color(0xFFFFF1CB),
                                const CreditScreen()),
                            _buildGridItem(
                              context,
                              "Approved Request",
                              ImageAndSvgUtils.APPROVE1_SVG,
                              const Color(0xFFCBEAFF),
                              const ApprovedRequestList(),
                              showBadge: true,
                            ),
                            _buildGridItem(
                                context,
                                "Non-fuel Sale",
                                ImageAndSvgUtils.STORES_SVG,
                                const Color(0xFFFFE1CB),
                                const NonFuelSaleList()),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Attendance",
                            style: AppStyles.customTextStyle(
                                context,
                                const Color(0xFF000000),
                                FontWeight.w600,
                                Constant.CONTAINER_SIZE_24),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                      Container(
                        decoration: AppStyles.cardContainerDecoration(context),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Column(
                          children: [
                            _buildLegend(context),
                            const SizedBox(height: 5),
                            _buildCustomHeader(),
                            const SizedBox(height: 5),
                            attendanceDetailsAsync.when(
                              data: (attendanceData) {
                                final data = attendanceData.data;

                                presentDays.clear();
                                leaveDays.clear();
                                approvedLeaveDays.clear();

                                for (var status in data!.statusList!) {
                                  final parsedDate =
                                      DateTime.tryParse(status.date ?? '');
                                  if (parsedDate != null) {
                                    if (status.status == "Present") {
                                      presentDays.add(parsedDate);
                                    } else if (status.status == "Leave") {
                                      if (parsedDate.isAfter(DateTime.now())) {
                                        approvedLeaveDays.add(parsedDate);
                                      }
                                      if (parsedDate.isBefore(DateTime.now())) {
                                        leaveDays.add(parsedDate);
                                      }
                                    } else if (status.status ==
                                        "Approved Leave") {
                                      approvedLeaveDays.add(parsedDate);
                                    }
                                  }
                                }

                                return _buildCalendar();
                              },
                              loading: () => Center(child: ColorLoader3()),
                              error: (err, stack) => Text('Error: $err'),
                            )
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Non-fuel  Sales Overview",
                            style: AppStyles.customTextStyle(
                                context,
                                const Color(0xFF000000),
                                FontWeight.w600,
                                Constant.CONTAINER_SIZE_24),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ),
                      Container(
                        decoration: AppStyles.cardContainerDecoration(context),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 10),
                        child: Column(
                          children: [
                            SizedBox(height: Constant.CONTAINER_SIZE_16),
                            _buildFilterRow(context),
                            SizedBox(height: Constant.CONTAINER_SIZE_16),
                            Container(
                              child: profitAndLossAsyncValue.when(
                                data: (model) {
                                  final fullDataList =
                                      (model.data ?? []).where((e) {
                                    if (selectedMonth == null) {
                                      return true; // Show all if no filter
                                    }
                                    return e.month == selectedMonth;
                                  }).toList();
                                  // final fullDataList = model.data ?? [];

                                  final months = fullDataList
                                      .map((e) => e.month)
                                      .whereType<String>()
                                      .toList();

                                  final profitLossData = fullDataList
                                      .map((monthData) => monthData.product!
                                          .fold<double>(
                                              0,
                                              (sum, p) =>
                                                  sum + (p.totalAmount ?? 0)))
                                      .toList();

                                  final rawMaxY = profitLossData
                                      .reduce((a, b) => a > b ? a : b);
                                  final maxY = getRoundedMaxY(rawMaxY);

                                  return SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        Container(
                                          decoration:
                                              AppStyles.cardContainerDecoration(
                                                  context),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 16.0,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Column(
                                            children: [
                                              NonFuelSaleChart(
                                                months: months,
                                                profitLossData: profitLossData,
                                                maxY: maxY,
                                                selectedIndex:
                                                    _selectedMonthIndex,
                                                onMonthSelected: (index) {
                                                  setState(() =>
                                                      _selectedMonthIndex =
                                                          index);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                            height: Constant.CONTAINER_SIZE_16),
                                      ],
                                    ),
                                  );
                                },
                                loading: () => Center(child: ColorLoader3()),
                                error: (_, __) => _buildErrorWidget(context),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                if (_isLoading) Center(child: ColorLoader3())
              ],
            ),
          ),
        ),
      ),
    );
  }

  double getRoundedMaxY(double value) {
    if (value <= 0) return 10000;
    double rounded = (value / 10000).ceil() * 10000;
    return rounded > 50000 ? 50000 : rounded;
  }

  Widget _buildFilterRow(BuildContext context) {
    final allMonths = ListUtil.monthList;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: _buildSelectionField(
              context: context,
              title: "Month",
              items: ["All", ...allMonths],
              selectedValue: selectedMonth ?? "All",
              selectedFilter: selectedMonth != null,
              onItemSelected: (value) {
                setState(() {
                  selectedMonth = value == "All" ? null : value;
                  _selectedMonthIndex = null;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    bool? showBorder = true,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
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
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
              border: showBorder == true
                  ? Border.all(
                      color: Constant.BLACK_SECONDARY,
                      width: 0.3,
                    )
                  : null,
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
                GestureDetector(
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
                    height: Constant.SIZE_10,
                    width: Constant.SIZE_10,
                    child: SvgPicture.asset(
                      ImageAndSvgUtils.ARROW_DOWN_SVG,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showProfileDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        surfaceTintColor: Constant.WHITE_PRIMARY,
        insetPadding: EdgeInsets.all(Constant.SIZE_15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            Future<void> pickImage() async {
              final picker = ImagePicker();
              Utils.takePicture(
                context,
                picker,
                (cropped) {
                  setState(() {
                    selectedImage = File(cropped.path);
                  });
                },
              );
            }

            return Stack(
              children: [
                Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_12),
                            child: selectedImage != null
                                ? Stack(
                                    children: [
                                      Image.file(
                                        selectedImage!,
                                        height: 400,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                      if (_isLoading) ...[
                                        Positioned.fill(
                                          child: Container(
                                            color:
                                                Colors.black.withOpacity(0.4),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                      Positioned(
                                        bottom: 10,
                                        left: 0,
                                        right: 0,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 18.0),
                                          child: GestureDetector(
                                            onTap: () => pickImage(),
                                            child: Container(
                                              height: 35,
                                              width:
                                                  Constant.CONTAINER_SIZE_100,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFF3F3F3),
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(10)),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "Retake",
                                                    textAlign: TextAlign.center,
                                                    style: AppStyles
                                                        .customTextStyle(
                                                      context,
                                                      Constant.RED_PRIMARY,
                                                      FontWeight.w500,
                                                      Constant
                                                          .CONTAINER_SIZE_16,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : CircleAvatar(
                                    radius: Constant.CONTAINER_SIZE_50,
                                    backgroundImage: profileImage,
                                  ),
                          ),
                          Positioned(
                            top: -5,
                            right: -5,
                            child: GestureDetector(
                              onTap: () => pickImage(),
                              child: Container(
                                padding: EdgeInsets.all(Constant.SIZE_06),
                                decoration: BoxDecoration(
                                  color: Constant.WHITE_PRIMARY,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: SvgPicture.asset(
                                  ImageAndSvgUtils.EDIT_SVG,
                                  height: Constant.CONTAINER_SIZE_18,
                                  width: Constant.CONTAINER_SIZE_18,
                                  color: Constant.GREEN_PRIMARY,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (selectedImage == null) ...[
                        SizedBox(height: Constant.CONTAINER_SIZE_20),
                        SizedBox(height: Constant.SIZE_08),
                        Text(
                          userName,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                        Text(
                          "Customer Attendant",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                        Text(
                          userNumber,
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ],
                      SizedBox(height: Constant.CONTAINER_SIZE_20),
                      selectedImage != null
                          ? _buildUploadButton(setState)
                          : _buildLogoutButton(),
                    ],
                  ),
                ),
                Positioned(
                  top: Constant.SIZE_08,
                  right: Constant.SIZE_08,
                  child: GestureDetector(
                    onTap: () => {
                      setState(() => selectedImage = null),
                      NavUtil.onBackPressed(context),
                    },
                    child: Container(
                      padding: EdgeInsets.all(Constant.SIZE_05),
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildUploadButton(setState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _handleUploadImage,
            label: Text(
              'Upload Image',
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            style: AppStyles.alertBoxButtonStyle(),
          ),
        ),
      ],
    );
  }

  Future<void> _handleUploadImage() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'employeeKey': "employeedetails",
        'jsonEmployeeData': addEmployeeJsonData(),
        'url': NetworkUrl.updateEmployeeUrl
      };
      Utils.printLog("Json Params $params");
      final SuccessErrorMessageModel response =
          await ref.read(updateEmployeeDetailsProvider(params).future);
      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      SharedPreferenceUtils.removeValueFromSF(StringsUtil.USERPROFILE);
      ref.invalidate(getProfileDetailsProvider);
      // ignore: use_build_context_synchronously
      Utils.showToasts("Employee has been updated successfully", context,
          ToastGravity.CENTER);

      if (selectedImage != null && await selectedImage!.exists()) {
        final base64Image = await Utils.encodeFileToBase64(selectedImage!);

        await SharedPreferenceUtils.saveDataInSF(
          StringsUtil.USERPROFILE,
          base64Image,
        );

        final storedImage = await SharedPreferenceUtils.getStringValuesSF(
            StringsUtil.USERPROFILE);
        Utils.printLog("📦 Stored: ${storedImage?.substring(0, 50)}...");
      } else {}

      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.navigateToPushScreen(
            context, const CustomerAttendentDashboardScreen());
        // NavUtil.onBackPressed(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Map<String, dynamic> addEmployeeJsonData() {
    return {
      "employeeId": loginUserId,
      "profileBase64": convertToBase64(selectedImage),
    };
  }

  String? convertToBase64(File? file) {
    if (file == null) return null;
    final bytes = file.readAsBytesSync();
    final base64Str = base64Encode(bytes);
    return base64Str;
  }

  Widget _buildLogoutButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout, color: Constant.WHITE_PRIMARY),
            label: Text(
              'Logout',
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            style: AppStyles.alertBoxButtonStyle(),
          ),
        ),
      ],
    );
  }

  void _handleLogout() async {
    setState(() => _isLoading = true);

    try {
      final params = {'partUrl': NetworkUrl.logoutApiUrl};

      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message!, context, ToastGravity.CENTER);

        if (mounted) {
          setState(() => _isLoading = false);
          NavUtil.clearAndNavigateTo(context, const LoginScreen());
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildGridItem(context, String title, icon, Color color, screen,
      {bool showBadge = false}) {
    return GestureDetector(
      onTap: () {
        if (title == "Shift") {
          ref.invalidate(getShiftLitProvider);
        }
        ref.invalidate(selectedCreditRequestTypeProvider);
        ref.invalidate(selectedCreditStockProvider);
        ref.invalidate(selectedCreditMonthProvider);
        ref.invalidate(selectedFilterProvider);
        ref.invalidate(selectedStatusProvider);
        ref.invalidate(selectedsearchData);
        ref.invalidate(selectedPendingCreditProvider);
        Utils.printLog("message get approve invlidate before");
        ref.invalidate(getApprovedRequestProvider);

        Utils.printLog("message get approve invlidate after");
        NavUtil.navigateToPushScreen(context, screen);
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    icon,
                    width: title == "Credit" ? 25 : 38,
                    height: title == "Credit" ? 25 : 38,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ],
              ),
            ),
            if (showBadge) const BooleanApprovedIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildLegendItem(context, "Present", Constant.PRESENT_ATTEDANCE),
        const SizedBox(width: 12),
        _buildLegendItem(context, "Leave", Constant.LEAVE_ATTEDANCE),
        const SizedBox(width: 12),
        _buildLegendItem(
            context, "Approved leave", Constant.APPROVED_ATTEDANCE),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String text, Color color) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 5),
        Text(text,
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_PRIMARY, FontWeight.w400, 12)),
      ],
    );
  }

  Widget _buildCustomHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          flex: 1,
          child: SizedBox(
            height: Constant.CONTAINER_SIZE_40,
            child: _buildSelectionField(
              context: context,
              title: "Select Year",
              items: ListUtil.yearList,
              selectedValue: selectedYear,
              showBorder: false,
              selectedFilter: selectedYear != null ? true : false,
              onItemSelected: (value) {
                Utils.printLog("Selected Year $value");
                setState(() {
                  selectedYear = value;

                  _focusedDay = DateTime(
                      int.tryParse(selectedYear ?? '') ?? DateTime.now().year,
                      1,
                      1);

                  _selectedDay = null;
                  _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                });
              },
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                  child: const Icon(
                    Icons.chevron_left,
                    color: Constant.BLACK_PRIMARY,
                  ),
                  onTap: () {
                    setState(() {
                      _focusedDay =
                          DateTime(_focusedDay.year, _focusedDay.month - 1);
                      _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                    });
                  }),
              Padding(
                padding: const EdgeInsets.only(bottom: 1.0),
                child: Text(
                  _getMonthName(_focusedDay.month),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
              GestureDetector(
                child: const Icon(
                  Icons.chevron_right,
                  color: Constant.BLACK_PRIMARY,
                ),
                onTap: () {
                  setState(() {
                    _focusedDay =
                        DateTime(_focusedDay.year, _focusedDay.month + 1);
                    _selectedMonth = DateFormat.MMMM().format(_focusedDay);
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      daysOfWeekHeight: 32,
      rowHeight: 50,
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      // Disable day selection by always returning false here
      selectedDayPredicate: (_) => false,
      startingDayOfWeek: StartingDayOfWeek.sunday,
      headerVisible: false,
      // Disable all gestures (no tap, swipe, etc)
      availableGestures: AvailableGestures.none,
      daysOfWeekStyle: DaysOfWeekStyle(
        decoration: BoxDecoration(
          color: const Color(0xFFACE1C7),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey.shade300),
        ),
        weekdayStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            color: Constant.BLACK_PRIMARY,
            fontSize: 10),
        weekendStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            color: Constant.BLACK_PRIMARY,
            fontSize: 10),
      ),
      calendarStyle: CalendarStyle(
        cellMargin: EdgeInsets.zero,
        cellPadding: EdgeInsets.zero,
        // No selected decoration because no selection
        selectedDecoration: BoxDecoration(),
        selectedTextStyle: TextStyle(),
        outsideTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.GREYISH_BLUE,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        todayTextStyle: TextStyle(
          // Remove any special today text style
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        weekendTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        disabledTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.GREYISH_BLUE,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        defaultTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.BLACK_PRIMARY,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        todayDecoration: BoxDecoration(), // Remove today decoration
        defaultDecoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          // Show colors only for Present, Leave, Approved Leave days
          if (presentDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.PRESENT_ATTEDANCE);
          } else if (leaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.LEAVE_ATTEDANCE);
          } else if (approvedLeaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.APPROVED_ATTEDANCE);
          }
          // For all other days, just show default (no special decoration)
          return null;
        },
      ),
      // Remove onDaySelected callback to disable taps
    );
  }

// Custom function to build highlighted cells
  // Widget _buildCell(DateTime day, Color color) {
  //   return Center(
  //     child: Container(
  //       margin: EdgeInsets.zero,
  //       padding: EdgeInsets.zero,
  //       width: 50,
  //       height: 50,
  //       decoration: BoxDecoration(
  //         color: color,
  //         shape: BoxShape.rectangle,
  //         borderRadius: BorderRadius.circular(10),
  //       ),
  //       child: Center(
  //         child: Text(
  //           '${day.day}',
  //           style: AppStyles.customTextStyle(
  //             context,
  //             const Color(0xFFFFFFFF),
  //             FontWeight.w400,
  //             Constant.CONTAINER_SIZE_12,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

// Custom function to build highlighted cells
  Widget _buildCell(DateTime day, Color color, [bool isToday = false]) {
    return Center(
      child: Container(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.rectangle,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: isToday
                ? TextStyle(
                    fontFamily: 'outfit',
                    color: Colors.white,
                    fontSize: Constant.CONTAINER_SIZE_12,
                    fontWeight: FontWeight.w400,
                  )
                : AppStyles.customTextStyle(
                    context,
                    color == Constant.APPROVED_ATTEDANCE
                        ? Constant.BLACK_PRIMARY
                        : const Color(0xFFFFFFFF),
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_12,
                  ),
          ),
        ),
      ),
    );
  }

  // Helper method to get month name
  String _getMonthName(int month) {
    return ListUtil.monthList[month - 1];
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "No Non-fuel sale data available.",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}
