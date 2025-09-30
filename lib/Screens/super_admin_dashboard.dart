import 'package:efuelsoft/Screens/Customer_Attedent/customer_attendant_dashboard/profile_dialog.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';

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
  String userNumber = "";

  bool _isLoading = false;
  File? selectedImage;

  late String profileImage = "";

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    Utils.printLog("Loading");
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
    final baseImageIssueApi = BaseApiImage.baseImageUrl(profile);

    Utils.printLog("Profile Image $baseImageIssueApi");

    setState(() {
      if (profile != null && profile.isNotEmpty) {
        profileImage = baseImageIssueApi;
      }
    });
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
    userNumber =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERMOBILE);
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE) ??
            '';
    final pic =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);

    profileImage = BaseApiImage.baseImageUrl(pic);

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Utils.showExitConfirmationDialog(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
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
      title: SvgPicture.asset(
        ImageAndSvgUtils.LOGO_MAIN_GREEN,
        height: Constant.CONTAINER_SIZE_30,
      ),
      actions: [
        GestureDetector(
          onTap: () => {
            setState(() {
              selectedImage = null;
            }),
            _showProfileDialog(),
          },
          child: CircleAvatar(
            radius: 16,
            backgroundImage:
                profileImage.isNotEmpty ? NetworkImage(profileImage) : null,
            child: profileImage.isEmpty
                ? const Icon(Icons.person, size: 16)
                : null,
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
      builder: (_) => const FuelInputDialog(
        fuelType: '',
        child: ExcelUploadBottomSheet(header: "Upload Excel", isEdit: false),
      ),
    );
  }

  Future<void> _showProfileDialog() async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Constant.WHITE_PRIMARY,
        surfaceTintColor: Constant.WHITE_PRIMARY,
        insetPadding: EdgeInsets.all(Constant.SIZE_15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height / 2.5,
          child: Center(
            child: ProfileScreen(
              userName: userName,
              userNumber: userNumber,
              profileImage: profileImage,
              loginUserId: loginUserId,
              userRole: userRole,
            ),
          ),
        ),
      ),
    );
    ref.invalidate(getProfileDetailsProvider);
  }
}
