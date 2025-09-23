import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/fuel_stock_section.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/non_fuel_stock_section.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/revenue_card_section.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/Screens/admin/profile/login_user_profile.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';
import 'package:efuelsoft/widgets/side_drawer.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int loginUserId = 0;
  int petrolPumpId = 0;
  String mobileNumber = '';
  bool _isInitialized = true;

  late String profileImage = "";

  final revenueViewTypeProvider = StateProvider<String>((ref) => 'Month');

  @override
  void initState() {
    super.initState();
    Utils.printLog("INIT CHANGED CALED");

    _initUserData();
  }

  Future<void> _initUserData() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);

    final baseImageIssueApi = BaseApiImage.baseImageUrl(profile);

    if (!mounted) return;
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;

      if (profile != null && profile.isNotEmpty) {
        profileImage = baseImageIssueApi;
      }
    });

    ref.read(dropdownProvider.notifier).fetchDropdownData(pumpId);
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

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    return WillPopScope(
      onWillPop: () async {
        Utils.showExitConfirmationDialog(context);
        return false;
      },
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: _buildAppBar(),
        bottomNavigationBar: Utils.buildBottomNavigationBar(0, ref, context),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final sectionSpacing = constraints.maxHeight * 0.02;
            final smallSpacing = constraints.maxHeight * 0.0125;

            return SizedBox(
              height: constraints.maxHeight,
              width: constraints.maxWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    height: constraints.maxHeight * 0.25,
                    width: double.infinity,
                    child: Column(
                      children: [
                        _buildTopSection(constraints, ref),
                        SizedBox(height: smallSpacing),
                      ],
                    ),
                  ),
                  Container(
                    height: constraints.maxHeight * 0.46,
                    width: double.infinity,
                    child: Column(
                      children: [
                        SizedBox(height: sectionSpacing),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: constraints.maxHeight * 0.01,
                          ),
                          child: _buildFeatureButtons(constraints),
                        ),
                        SizedBox(height: sectionSpacing),
                        FuelStockSection(
                            petrolPumpId: petrolPumpId,
                            constraints: constraints),
                      ],
                    ),
                  ),
                  Container(
                    height: constraints.maxHeight * 0.29,
                    width: double.infinity,
                    child: Column(
                      children: [
                        SizedBox(height: sectionSpacing),
                        NonFuelStockSection(
                            petrolPumpId: petrolPumpId,
                            constraints: constraints),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Padding(
      padding: EdgeInsets.all(Constant.SIZE_08),
      child: SvgPicture.asset(ImageAndSvgUtils.PROFILE_PLACEHOLDER_SVG),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Constant.WHITE_PRIMARY),
        onPressed: () {
          NavUtil.navigateToPushScreen(context, const DrawerScreen());
        },
      ),
      surfaceTintColor: Constant.transparent,
      backgroundColor: Constant.GREEN_PRIMARY,
      elevation: 0,
      title: SvgPicture.asset(
        ImageAndSvgUtils.LOGO_IMG_SVG,
        height: Constant.CONTAINER_SIZE_30,
      ),
      centerTitle: true,
      actions: [
        GestureDetector(
          onTap: () {
            ref.invalidate(getProfileDetailsProvider);
            NavUtil.navigateToPushScreen(
                context, const LoginUserProfileScreen());
          },
          child: CircleAvatar(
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
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _placeholderImage();
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: () => NavUtil.navigateToPushScreen(
              context, const AdminNotificationScreen()),
          child: SvgPicture.asset(
            ImageAndSvgUtils.NOTIFICATION_SVG,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildTopSection(BoxConstraints constraints, WidgetRef ref) {
    return SizedBox(
      height: constraints.maxHeight * 0.22,
      child: Stack(
        children: [
          Container(
            height: constraints.maxHeight * 0.13,
            color: Constant.GREEN_PRIMARY,
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            top: 2,
            child: _buildRevenueCard(context, constraints),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureButtons(BoxConstraints constraints) {
    final buttonSize = constraints.maxHeight * 0.11;
    final iconSize = constraints.maxHeight * 0.04;
    final fontSize = constraints.maxHeight * 0.025;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: ListUtil.featureItems.map((feature) {
        return Column(
          children: [
            Container(
              height: buttonSize,
              width: buttonSize * 1.16,
              decoration: BoxDecoration(
                color: feature['color']!,
                borderRadius: BorderRadius.circular(buttonSize * 0.3),
              ),
              child: IconButton(
                icon: SvgPicture.asset(
                  feature['icon']!,
                  height: iconSize,
                  width: iconSize,
                ),
                onPressed: () => _navigateToFeature(feature['label']!),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              feature['label']!,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                fontSize,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  void _navigateToFeature(String label) {
    switch (label) {
      case "Density":
        NavUtil.navigateToPushScreen(context, const RegisteredDensityList());
        break;
      case "Stock":
        {
          ref.invalidate(getFuelStockLevelsProvider);
          ref.invalidate(getNonFuelStockLevelsProvider);
          NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
        }
        break;
      case "Sales":
        NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
        break;
      default:
        {
          ref.invalidate(getCreditAndSalaryApprovalListProvider);
          NavUtil.navigateToPushScreen(context, const AdminApprovalScreen());
        }
    }
  }

  Widget _buildRevenueCard(BuildContext context, BoxConstraints constraints) {
    final selectedView = ref.watch(revenueViewTypeProvider);
    double cardPadding = constraints.maxWidth < 400 ? 12.0 : 24.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: cardPadding, vertical: Constant.SIZE_02),
      decoration: AppStyles.loginContainer(context),
      child: Column(
        children: [
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          _buildToggleButtons(context, selectedView),
          Expanded(
            child: RevenueCard(
              petrolPumpId: petrolPumpId,
              selectedView: selectedView,
              constraints: constraints,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButtons(BuildContext context, String selectedView) {
    final options = ['Month', 'Week', 'Day'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: options.map((option) {
        final isSelected = selectedView == option;
        return GestureDetector(
          onTap: () =>
              ref.read(revenueViewTypeProvider.notifier).state = option,
          child: Container(
            padding: EdgeInsets.symmetric(
                vertical: Constant.SIZE_05,
                horizontal: Constant.CONTAINER_SIZE_25),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color:
                      isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                  width: Constant.SIZE_01,
                ),
              ),
            ),
            child: Text(
              option,
              style: AppStyles.customTextStyle(
                context,
                isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_12,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
