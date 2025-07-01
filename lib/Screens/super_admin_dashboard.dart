import 'package:efuelsoft/Screens/super_admin/excel_upload_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';

class SuperAdminDashboardScreen extends ConsumerStatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  ConsumerState<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends ConsumerState<SuperAdminDashboardScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  String userEmail = "";
  String userName = "";
  String userRole = "";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID) ?? 0;
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID) ??
            0;
    userEmail =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.EMAILID) ??
            '';
    userName =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERNAME) ??
            '';
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE) ??
            '';

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (_) => Utils.showExitConfirmationDialog(context),
      child: Scaffold(
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Container(
            color: Constant.WHITE_SECONDARY,
            child: Stack(
              children: [
                _buildDashboardGrid(context),
                if (_isLoading) Center(child: ColorLoader3()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      surfaceTintColor: Constant.transparent,
      backgroundColor: Constant.WHITE_SECONDARY,
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Text(
        "HOME",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w700,
          Constant.CONTAINER_SIZE_24,
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () => _showProfileDialog(),
          child: CircleAvatar(
            radius: Constant.CONTAINER_SIZE_16,
            backgroundImage: const NetworkImage(
                "https://randomuser.me/api/portraits/men/45.jpg"),
          ),
        ),
        SizedBox(width: Constant.CONTAINER_SIZE_12),
      ],
    );
  }

  Widget _buildDashboardGrid(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 2,
        crossAxisSpacing: Constant.CONTAINER_SIZE_16,
        mainAxisSpacing: Constant.CONTAINER_SIZE_16,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.2,
        children: [
          _buildGridItem(
            context,
            title: "Upload Excel",
            iconPath: ImageAndSvgUtils.EXCEL_SVG,
            color: const Color(0xFFCBDBFF),
            onTap: () => _openExcelUploadDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(BuildContext context,
      {required String title,
      required String iconPath,
      required Color color,
      required VoidCallback onTap,
      bool showBadge = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    iconPath,
                    colorFilter: const ColorFilter.mode(
                        Constant.BLACK_PRIMARY, BlendMode.srcIn),
                    width: Constant.CONTAINER_SIZE_38,
                    height: Constant.CONTAINER_SIZE_38,
                  ),
                  SizedBox(height: Constant.SIZE_08),
                  Text(
                    title,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            if (showBadge)
              Positioned(
                top: Constant.CONTAINER_SIZE_10,
                right: Constant.CONTAINER_SIZE_12,
                child: Container(
                  width: Constant.CONTAINER_SIZE_10,
                  height: Constant.CONTAINER_SIZE_10,
                  decoration: const BoxDecoration(
                    color: Constant.RED_PRIMARY,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openExcelUploadDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => FuelInputDialog(
        fuelType: '',
        child: ExcelUploadBottomSheet(header: "Upload Excel", isEdit: false),
      ),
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
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    // onTap: () => showCustomDialogueBox(context, () {}),
                    child: CircleAvatar(
                      radius: Constant.CONTAINER_SIZE_50,
                      backgroundImage: const NetworkImage(
                          "https://randomuser.me/api/portraits/men/45.jpg"),
                    ),
                  ),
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
                    userRole,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    "7892741730",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
                  _buildLogoutButton(),
                ],
              ),
            ),
            Positioned(
              top: Constant.SIZE_08,
              right: Constant.SIZE_08,
              child: GestureDetector(
                onTap: () => NavUtil.onBackPressed(context),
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
            )
          ],
        ),
      ),
    );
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

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);

    try {
      final params = {'partUrl': NetworkUrl.logoutApiUrl};
      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        if (mounted) {
          Utils.showToasts(message!, context, ToastGravity.CENTER);
          setState(() => _isLoading = false);
          NavUtil.clearAndNavigateTo(context, const LoginScreen());
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
