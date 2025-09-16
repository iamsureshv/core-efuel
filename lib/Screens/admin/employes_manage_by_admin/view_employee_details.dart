import 'package:efuelsoft/Screens/CommonScreens/first_time_user_create_password.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/add_employe_screen.dart';
import 'package:efuelsoft/Screens/admin/employes_manage_by_admin/employee_attendance_list.dart';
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

  @override
  void initState() {
    super.initState();
    employeeId = widget.employeeDetail.id ?? 0;

    Utils.printLog("Employee Details ${widget.employeeDetail.toString()}");
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userType = "";

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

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
        elevation: 0,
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
              padding: const EdgeInsets.only(right: 6.0),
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
                                employeeDoc: data),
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
                                    // ignore: use_build_context_synchronously
                                    context,
                                    ToastGravity.CENTER,
                                  );
                                  ref.invalidate(getEmployeeListProvider);
                                  setState(() => _isLoading = false);
                                  // ignore: use_build_context_synchronously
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
                              userId: employeeId ?? 0,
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
                  // Fixed Header (non-scrollable)
                  _buildHeader(context),

                  const SizedBox(height: 8),

                  // Scrollable Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 16),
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
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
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
                                  _documentTile(context, "Aadhar Card",
                                      aadhar?.aadharBase64),
                                  _documentTile(
                                      context, "Pan Card", pan?.panBase64),
                                  _documentTile(context, "Bank Passbook",
                                      passbook?.bankBase64),
                                  _documentTile(context, "Police Verification",
                                      police?.policeVerificationDoc),
                                ],
                              );
                            },
                            loading: () => Center(child: ColorLoader3()),
                            error: (err, _) => Center(child: Text("$err")),
                          ),
                          const SizedBox(height: 16),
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
                                      FontWeight.w500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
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
                                          padding: const EdgeInsets.only(  right:  14.0),
                                          child: GestureDetector(
                                            onTap: () {
                                              NavUtil.navigateToPushScreen(
                                                  context,
                                                  EmployeeAttendanceListScreen(
                                                    employeeDetail:
                                                        widget.employeeDetail,
                                                  ));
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
                            loading: () => Center(child: ColorLoader3()),
                            error: (err, _) => Center(child: Text("$err")),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _documentTile(BuildContext context, String title, String? base64) {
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
          if (base64?.isNotEmpty == true) {
            NavUtil.navigateToPushScreen(
              context,
              ImagePreviewPage(imageUrls: [base64!]),
            );
          } else {
            Utils.showToasts(
                "$title Details not available", context, ToastGravity.CENTER);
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

  Widget _buildEmployeeCard(AttendanceList employee) {
    final name = employee.date ?? '';
    final designation = employee.startDate ?? '';
    final shiftStatus = employee.status ?? '';

    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        title: Text(
          Utils.toSlashDateFormat(name ?? ""),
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
        onTap: () {},
        // trailing:
        //  Row(
        //   mainAxisSize: MainAxisSize.min,
        //   children: [
        //     Container(
        //       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        //       decoration: BoxDecoration(
        //         color: shiftStatus != 'OffShift'
        //             ? Constant.TINT_COLOR
        //             : Constant.WHITE_SECONDARY_2,
        //         borderRadius: BorderRadius.circular(5),
        //       ),
        //       child: Text(
        //         shiftStatus,
        //         style: AppStyles.customTextStyle(
        //           context,
        //           shiftStatus != 'OffShift'
        //               ? Constant.WHITE_PRIMARY
        //               : Constant.BLACK_PRIMARY,
        //           FontWeight.w400,
        //           Constant.CONTAINER_SIZE_12,
        //         ),
        //       ),
        //     ),
        //     const SizedBox(width: 15),
        //     SvgPicture.asset(
        //       ImageAndSvgUtils.ARROW_FORWARD_IOS,
        //       height: 14,
        //       width: 14,
        //       color: Constant.BLACK_SECONDARY,
        //     ),
        //     const SizedBox(width: 10),
        //   ],
        // ),
        trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
           Text(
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
            
             
            ],
          ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final profileImage = widget.employeeDetail.base64Image;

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
            child: (profileImage != null && profileImage.isNotEmpty)
                ? _buildProfileImage(profileImage)
                : _placeholderImage(),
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
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 2,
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

  Widget _buildProfileImage(String base64Image) {
    try {
      // Remove metadata if present (e.g., "data:image/png;base64,")
      String cleaned =
          base64Image.contains(',') ? base64Image.split(',').last : base64Image;

      // Remove whitespaces and newlines
      cleaned = cleaned.replaceAll(RegExp(r'\s+'), '');

      // Fix padding (Base64 must be length multiple of 4)
      while (cleaned.length % 4 != 0) {
        cleaned += '=';
      }

      final bytes = base64Decode(cleaned);

      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        height: 75,
        width: 75,
        errorBuilder: (context, error, stackTrace) {
          debugPrint("Image decode error: $error");
          return _placeholderImage();
        },
      );
    } catch (e) {
      debugPrint("Base64 decode failed: $e");
      return _placeholderImage();
    }
  }

  Widget _placeholderImage() {
    return Container(
      height: 75,
      width: 75,
      decoration: AppStyles.listCardHeaderContainerDecoration(context),
    );
  }

  Widget _viewTextRow(String label, dynamic value) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14)),
            Text(
              value.toString() ?? "-",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewSection({
    required String title,
    required Widget content,
    bool initiallyExpanded = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Constant.transparent),
        ),
        children: [content],
      ),
    );
  }
}
