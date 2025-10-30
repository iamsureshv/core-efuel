import 'package:efuelsoft/common/app_imports.dart';

class ViewEmployeeScreen extends ConsumerStatefulWidget {
  const ViewEmployeeScreen({super.key, required this.employeeDetail});
  final EmployeeList employeeDetail;

  @override
  ViewEmployeeScreenState createState() => ViewEmployeeScreenState();
}

class ViewEmployeeScreenState extends ConsumerState<ViewEmployeeScreen> {
  final _dateController = TextEditingController();
  bool _isLoading = false;
  int employeeId = 0;

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userType = "";

  @override
  void initState() {
    super.initState();
    employeeId = widget.employeeDetail.id ?? 0;
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    if (!mounted) return;
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userType = roles;
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var param1 = jsonEncode({
      'userId': employeeId,
      'partUrl': NetworkUrl.viewEmployeeUrl,
    });

    var param2 = jsonEncode({
      'userId': employeeId,
      'partUrl': NetworkUrl.employeeAttendanceUrl,
    });

    final employeeList = ref.watch(getEmployeeDetailsProvider(param1));
    final employeeAttendanceList =
        ref.watch(getEmployeeAttendanceProvider(param2));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.GREEN_PRIMARY,
        elevation: Constant.SIZE_00,
        automaticallyImplyLeading: false,
        title: Text(
          "Employees Details",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        actions: [
          if (userType == "ADMIN")
            Padding(
              padding: EdgeInsets.only(right: Constant.SIZE_06),
              child: employeeList.whenOrNull(
                data: (data) {
                  return Utils.buildPopupMenus(
                    context: context,
                    color: Constant.WHITE_PRIMARY,
                    menuItems: [
                      PopupMenuEntryData(
                        label: 'Edit',
                        iconAsset: ImageAndSvgUtils.EDIT_SVG,
                        value: 'edit',
                        onTap: () {
                          NavUtil.navigateToPushScreen(
                            context,
                            AddEmployeeScreen(
                              isEdit: true,
                              employeeDetails: widget.employeeDetail,
                              employeeDoc: data,
                            ),
                          );
                        },
                      ),
                      PopupMenuEntryData(
                        label: 'Remove',
                        iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                        value: 'remove',
                        onTap: () {
                          Utils.showCustomDialogueBox(
                            context: context,
                            title: "Remove User",
                            isYesbutton: true,
                            isRemove: false,
                            message:
                                "Are you sure want to remove ${widget.employeeDetail.fullName ?? ""} (${widget.employeeDetail.designation ?? ""})",
                            onConfirm: () async {
                              if (mounted) setState(() => _isLoading = true);

                              final params = {
                                'selectedId': employeeId,
                                'partUrl': NetworkUrl.deleteEmployeeUrl
                              };

                              final responseData = await ref
                                  .read(deleteEmployeeProvider(params).future);

                              final message =
                                  responseData.message?.isNotEmpty == true
                                      ? responseData.message
                                      : responseData.error;

                              if (message != null && message.isNotEmpty) {
                                if (mounted) {
                                  Utils.showToasts(
                                    message,
                                    context,
                                    ToastGravity.CENTER,
                                  );
                                  ref.invalidate(getEmployeeListProvider);
                                  setState(() => _isLoading = false);
                                  NavUtil.onBackPressed(context);
                                }
                              } else {
                                if (mounted) setState(() => _isLoading = false);
                              }
                            },
                          );
                        },
                      ),
                      PopupMenuEntryData(
                        label: 'Change Password',
                        iconAsset: ImageAndSvgUtils.PASSWORD_IOS,
                        value: 'password',
                        onTap: () {
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: FirstTimeUserCreatePassword(
                              header: "Change Password",
                              userId: employeeId,
                              isInitialSetupComplete: true,
                              isEdit: true,
                              isFirstTime: false,
                              role: "ADMIN",
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Container(
              color: Constant.WHITE_SECONDARY,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  SizedBox(height: Constant.SIZE_08),
                  Expanded(
                    child: SingleChildScrollView(
                      padding:
                          EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          employeeList.when(
                            data: (data) {
                              final docList = data.employeeDocList;
                              final aadhar = docList?.aadharResponse;
                              final pan = docList?.panResponse;
                              final police =
                                  docList?.policeVerificationResponse;
                              final passbook = docList?.bankPassbookResponse;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _viewSection(
                                    title: "Personal Information",
                                    content: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal:
                                              Constant.CONTAINER_SIZE_12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _viewTextRow(
                                              "Email",
                                              Utils.displayValue(widget
                                                  .employeeDetail.emailId)),
                                          const DividerWidget(),
                                          _viewTextRow(
                                              "Phone Number",
                                              Utils.displayValue(widget
                                                  .employeeDetail
                                                  .primaryContact)),
                                          const DividerWidget(),
                                          _viewTextRow(
                                              "Secondary Contact",
                                              Utils.displayValue(widget
                                                  .employeeDetail
                                                  .secondaryContact)),
                                          const DividerWidget(),
                                          _viewTextRow(
                                              "Blood Group",
                                              Utils.displayValue(widget
                                                  .employeeDetail.bloodGroup)),
                                          const DividerWidget(),
                                          _viewTextRow(
                                              "Date of Joining",
                                              Utils.displayValue(widget
                                                  .employeeDetail
                                                  .dateOfJoining)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _documentTile(
                                      context, "Aadhar Card", aadhar?.docName),
                                  _documentTile(
                                      context, "Pan Card", pan?.docName),
                                  _documentTile(context, "Bank Passbook",
                                      passbook?.docName),
                                  _documentTile(context, "Police Verification",
                                      police?.docName),
                                ],
                              );
                            },
                            loading: () => const Center(child: ColorLoader3()),
                            error: (err, _) => Center(child: Text("$err")),
                          ),
                          SizedBox(height: Constant.CONTAINER_SIZE_16),
                          employeeAttendanceList.when(
                            data: (data) {
                              final docList = data.attendanceList;

                              if (docList == null || docList.isEmpty) {
                                return Center(
                                  child: Text(
                                    "Haven’t worked yet",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: Constant.CONTAINER_SIZE_16,
                                        vertical: Constant.SIZE_08),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Attendance Details",
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            FontWeight.w700,
                                            Constant.CONTAINER_SIZE_24,
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              right:
                                                  Constant.CONTAINER_SIZE_14),
                                          child: GestureDetector(
                                            onTap: () {
                                              NavUtil.navigateToPushScreen(
                                                context,
                                                EmployeeAttendanceListScreen(
                                                    employeeDetail:
                                                        widget.employeeDetail,
                                                    loginUserId: loginUserId),
                                              );
                                            },
                                            child: Text(
                                              StringsUtil.VIEW_ALL,
                                              style: AppStyles
                                                  .customUnderLinedTextStyle(
                                                context,
                                                Constant.GREEN_PRIMARY,
                                                FontWeight.w400,
                                                Constant.CONTAINER_SIZE_14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: docList.length,
                                    itemBuilder: (context, index) =>
                                        _buildEmployeeCard(docList[index]),
                                  ),
                                ],
                              );
                            },
                            loading: () => const Center(child: ColorLoader3()),
                            error: (err, _) => Center(child: Text("$err")),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading) const Center(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  /// ----------  IMAGE HANDLER ----------
  bool _isValidImage(String? image) {
    return image != null &&
        image.isNotEmpty &&
        image != '-' &&
        image.toLowerCase() != 'null';
  }

  Widget _buildProfileImage(String? imagePath) {
    if (_isValidImage(imagePath)) {
      final url = BaseApiImage.baseImageUrl(imagePath!);
      return Image.network(
        url,
        fit: BoxFit.cover,
        height: Constant.CONTAINER_SIZE_75,
        width: Constant.CONTAINER_SIZE_75,
        errorBuilder: (context, error, stackTrace) {
          debugPrint("Image load error: $error");
          return _placeholderImage();
        },
      );
    }
    return _placeholderImage();
  }

  Widget _placeholderImage() {
    return Container(
      height: Constant.CONTAINER_SIZE_75,
      width: Constant.CONTAINER_SIZE_75,
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
    );
  }

  /// ---------- HEADER ----------
  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 180,
      decoration: const BoxDecoration(
        color: Constant.GREEN_PRIMARY,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: _buildProfileImage(widget.employeeDetail.profilePicture),
          ),
          Text(
            widget.employeeDetail.fullName ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          Text(
            widget.employeeDetail.designation ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.WHITE_SECONDARY,
              foregroundColor: Constant.GREEN_SECONDARY,
              minimumSize: const Size(48, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              elevation: Constant.SIZE_02,
            ),
            child: Text(
              widget.employeeDetail.shiftStatus ?? "",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- DOCUMENT TILE ----------
  Widget _documentTile(BuildContext context, String title, String? image) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        title: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        onTap: () {
          if (_isValidImage(image)) {
            NavUtil.navigateToPushScreen(
              context,
              ImagePreviewPage(imageUrls: [image]),
            );
          } else {
            Utils.showToasts(
              "$title Details not available",
              context,
              ToastGravity.CENTER,
            );
          }
        },
        trailing: SvgPicture.asset(
          ImageAndSvgUtils.ARROW_FORWARD_IOS,
          height: 14,
          width: 14,
          color: Constant.BLACK_SECONDARY,
        ),
      ),
    );
  }

  /// ---------- ATTENDANCE CARD ----------
  Widget _buildEmployeeCard(AttendanceList employee) {
    final attandanceId = employee.id ?? 0;
    final name = employee.date ?? '';
    final designation = employee.startDate ?? '';
    final shiftStatus = employee.status ?? '';
    final date = employee.date ?? '';
    final startDate = employee.startDate ?? '';

    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      margin: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(
          Utils.toSlashDateFormat(name),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        subtitle: Text(
          designation,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        trailing: Text(
          shiftStatus,
          style: AppStyles.customTextStyle(
            context,
            shiftStatus == 'Present'
                ? Constant.GREEN_PRIMARY
                : shiftStatus == 'Leave'
                    ? Constant.RED_PRIMARY
                    : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        onTap: () {
          if (shiftStatus == "InShift" || shiftStatus == "Present") {
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "",
              child: Viewemployeebottomsheet(
                id: employeeId,
                startDate: date,
                starttime: startDate,
              ),
            );
          } else {
            Utils.showAnimatedBottomDialog(
              context: context,
              header: "Leave Request",
              child: ViewLeavePendingBottomSheet(
                id: attandanceId,
                userId: loginUserId,
                startDate: startDate,
                status: shiftStatus,
              ),
            );
          }
        },
      ),
    );
  }

  /// ---------- INFO ROW ----------
  Widget _viewTextRow(String label, dynamic value) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: Constant.SIZE_04, horizontal: Constant.SIZE_06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Text(
            value?.toString() ?? "-",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- EXPANDABLE SECTION ----------
  Widget _viewSection({
    required String title,
    required Widget content,
    bool initiallyExpanded = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: Constant.SIZE_08),
      child: ExpansionTile(
        title: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        initiallyExpanded: initiallyExpanded,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
          side: const BorderSide(color: Constant.transparent),
        ),
        children: [content],
      ),
    );
  }
}
