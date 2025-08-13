import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/boolean_approved_notifier.dart';
import 'package:efuelsoft/widgets/shimmer_arrow_widget.dart';

class CustomerAttendentDashboardScreen extends ConsumerStatefulWidget {
  const CustomerAttendentDashboardScreen({super.key});

  @override
  ConsumerState<CustomerAttendentDashboardScreen> createState() =>
      _CustomerAttendentDashboardScreenState();
}

class _CustomerAttendentDashboardScreenState
    extends ConsumerState<CustomerAttendentDashboardScreen> {
  DateTime _selectedDay = DateTime.now();

  final CalendarFormat _calendarFormat = CalendarFormat.month;

  final List<int> _years = List.generate(11, (index) => 2020 + index);
  File? selectedImage;
  int loginUserId = 0;
  int petrolPumpId = 0;
  String userEmail = "";
  String userName = "";
  String userRole = "";
  String userNumber = "";
  String? selectedMonth;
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
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
      ref
          .read(booleanApprovedReuestProvider.notifier)
          .fetchBooleanApprovedData(petrolPumpId, loginUserId);
    });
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
  final int _selectedYear = DateTime.now().year;
  bool _isLoading = false;
  List<DateTime> presentDays = [];
  List<DateTime> leaveDays = [];
  List<DateTime> approvedLeaveDays = [];

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.dboardNonFuelSaleUrl,
    });

    final profitAndLossAsyncValue =
        ref.watch(dashboardNonFuelSaleProvider(params));

    final params2 = jsonEncode({
      'userId': loginUserId,
      'year': _selectedYear.toString(),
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
                                    } else if (status.status ==
                                        "Leave Pending") {
                                      leaveDays.add(parsedDate);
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

                                  // final maxY = profitLossData
                                  //     .reduce((a, b) => a > b ? a : b);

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
                                              // SizedBox(
                                              //     height: Constant
                                              //         .CONTAINER_SIZE_12),
                                              _ProfitLossChart(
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
              items: ["All", ...allMonths], // "All" option added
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
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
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
        ref.invalidate(selectedCreditRequestTypeProvider);
        ref.invalidate(selectedCreditStockProvider);
        ref.invalidate(selectedCreditMonthProvider);
        ref.invalidate(selectedFilterProvider);
        ref.invalidate(selectedStatusProvider);
        ref.invalidate(selectedsearchData);
        ref.invalidate(selectedPendingCreditProvider);
        ref.invalidate(getApprovedRequestProvider);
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
            if (showBadge)
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildLegendItem(context, "Present",  Constant.PRESENT_ATTEDANCE),
        const SizedBox(width: 12),
        _buildLegendItem(context, "Leave", Constant.LEAVE_ATTEDANCE),
        const SizedBox(width: 12),
        _buildLegendItem(context, "Approved leave", Constant.APPROVED_ATTEDANCE),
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
          child: Align(
            alignment: Alignment.topLeft,
            child: RoleDropdown<int>(
              roles: _years,
              placeholder: DateTime.now().year.toString(),
              display: (year) => year.toString(),
              getId: (year) => year.toString(),
              selectedValueProvider: selectedYearProvider,
            ),
          ),
        ),
        Row(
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
                });
              },
            ),
          ],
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
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      startingDayOfWeek: StartingDayOfWeek.sunday,
      headerVisible: false,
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
        selectedDecoration: const BoxDecoration(
          color: Color(0xFF268F5D),
          shape: BoxShape.rectangle,
        ),
        selectedTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFFFFFFF),
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        outsideTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: Constant.GREYISH_BLUE,
          fontSize: Constant.CONTAINER_SIZE_12,
          fontWeight: FontWeight.w400,
        ),
        todayTextStyle: TextStyle(
          fontFamily: 'outfit',
          color: const Color(0xFFFFFFFF),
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
        todayDecoration: const BoxDecoration(
          color: Constant.blue,
          shape: BoxShape.rectangle,
        ),
        defaultDecoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          if (isSameDay(day, DateTime.now())) {
            // If today, apply the todayTextStyle and todayDecoration manually
            return _buildCell(day, const Color(0xFF268F5D), true);
          } else if (presentDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.PRESENT_ATTEDANCE); // Present days
          } else if (leaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.LEAVE_ATTEDANCE); // Leave days
          } else if (approvedLeaveDays.any((d) => isSameDay(d, day))) {
            return _buildCell(day, Constant.APPROVED_ATTEDANCE); // Approved leave
          }
          return null;
        },
      ),
      onDaySelected: (selectedDay, focusedDay) {
        setState(() {
          _selectedDay = selectedDay;
          _focusedDay = focusedDay;
        });
      },
    );
  }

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
                    const Color(0xFFFFFFFF),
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

class _ProfitLossChart extends StatefulWidget {
  final List<String> months;
  final List<double?> profitLossData;
  final double maxY;
  final int? selectedIndex;
  final Function(int) onMonthSelected;

  _ProfitLossChart({
    required this.months,
    required this.profitLossData,
    required this.maxY,
    required this.selectedIndex,
    required this.onMonthSelected,
  });

  @override
  State<_ProfitLossChart> createState() => _ProfitLossChartState();
}

class _ProfitLossChartState extends State<_ProfitLossChart> {
  final ScrollController _scrollController = ScrollController();

  bool _atEnd = false;

  void _toggleScroll() {
    final double scrollAmount = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      _atEnd ? 0 : scrollAmount,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    setState(() {
      _atEnd = !_atEnd;
    });
  }

  @override
  Widget build(BuildContext context) {
    const barWidth = 40.0;
    final baseMaxY = widget.maxY == 0 ? 10000 : widget.maxY;
    final roundedMaxY = ((baseMaxY / 30000).ceil()) * 30000;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rotated Y-axis label
            Container(
              height: Constant.CONTAINER_SIZE_200,
              alignment: Alignment.center,
              child: RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'Amount',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
            SizedBox(width: Constant.SIZE_05),

            // Horizontal scrollable chart with arrow icon
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    child: Container(
                      width: widget.months.length * barWidth,
                      height: Constant.CONTAINER_SIZE_220,
                      padding: const EdgeInsets.only(top: 8, left: 8),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: roundedMaxY.toDouble(),
                          minY: 0,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(),
                            touchCallback: (event, response) {
                              if (!event.isInterestedForInteractions ||
                                  response?.spot == null) return;
                              final index =
                                  response!.spot!.touchedBarGroupIndex;
                              if (index >= 0 && index < widget.months.length) {
                                widget.onMonthSelected(index);
                              }
                            },
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                // reservedSize: 40,
                                interval: 30000,
                                getTitlesWidget: (value, _) {
                                  if (value == 0) {
                                    return Text(
                                      '0',
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_12,
                                      ),
                                    );
                                  } else if (value % 30000 == 0) {
                                    return Text(
                                      '${(value / 1000).toInt()}k',
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_12,
                                      ),
                                    );
                                  } else {
                                    return const SizedBox.shrink();
                                  }
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize:
                                    20, // Add space even if not showing

                                getTitlesWidget: (value, _) {
                                  final index = value.toInt();
                                  if (index >= widget.months.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final isSelected =
                                      widget.selectedIndex == index;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      widget.months[index].substring(0, 3),
                                      style: TextStyle(
                                        fontSize: Constant.CONTAINER_SIZE_12,
                                        fontWeight: isSelected
                                            ? Constant.FONT_WEIGHT_500
                                            : Constant.FONT_WEIGHT_500,
                                        color: isSelected
                                            ? Constant.GREEN_PRIMARY
                                            : Constant.BLACK_PRIMARY,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: List.generate(
                            widget.months.length,
                            (i) {
                              final value = widget.profitLossData[i];
                              final isSelected = i == widget.selectedIndex;
                              final isProfit = (value ?? 0) >= 0;

                              return BarChartGroupData(
                                x: i,
                                barsSpace: 4,
                                barRods: [
                                  BarChartRodData(
                                    toY: value ?? 0,
                                    width: isSelected ? 14 : 10,
                                    borderRadius: BorderRadius.circular(4),
                                    color: isProfit
                                        ? Constant.GREEN_PRIMARY
                                        : Constant.RED_PRIMARY,
                                    rodStackItems: isSelected
                                        ? [
                                            BarChartRodStackItem(
                                              0,
                                              value ?? 0,
                                              Colors.black.withOpacity(
                                                  0.1), // light highlight underlay
                                            ),
                                          ]
                                        : [],
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Toggle scroll button

                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _toggleScroll,
                      child: _atEnd
                          ? const ShimmerArrows(
                              spacing: 1,
                              direction: ShimmerArrowDirection.backward)
                          : const ShimmerArrows(
                              spacing: 1,
                              direction: ShimmerArrowDirection.forward),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(
          height: Constant.CONTAINER_SIZE_30,
          child: Center(
            child: Text(
              'Months',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
