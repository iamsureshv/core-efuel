import 'package:efuelsoft/Screens/admin/admin_approvals_list.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/fuel_stock_section.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/non_fuel_stock_section.dart';
import 'package:efuelsoft/Screens/admin/admin_dashboard/revenue_card_section.dart';
import 'package:efuelsoft/Screens/admin/admin_notification.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/Screens/admin/profile/login_user_profile.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_level_tabs_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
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
  bool _isInitialized = false;

  late ImageProvider profileImage =
      const AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG);

  final revenueViewTypeProvider = StateProvider<String>((ref) => 'Month');

  @override
  void initState() {
    super.initState();
    _initUserData();
  }

  Future<void> _initUserData() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final profile =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERPROFILE);
  
    if (!mounted) return;
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      // mobileNumber = mobile ?? '';
      _isInitialized = true;

      if (profile != null && profile.isNotEmpty) {
        profileImage = MemoryImage(base64Decode(profile));
      }
    });

    // Only call dropdownProvider after petrolPumpId is set
    ref.read(dropdownProvider.notifier).fetchDropdownData(pumpId);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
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
        appBar: _buildAppBar(),
        drawer: DrawerScreen(buildRef: ref),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Column(
            children: [
              _buildTopSection(screenHeight, ref),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      _buildFeatureButtons(),
                      const SizedBox(height: 16),
                      FuelStockSection(petrolPumpId: petrolPumpId),
                      NonFuelStockSection(petrolPumpId: petrolPumpId),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Utils.buildBottomNavigationBar(0, ref, context),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.white),
        onPressed: () {
          if (_scaffoldKey.currentState!.isDrawerOpen) {
            _scaffoldKey.currentState!.openEndDrawer();
          } else {
            _scaffoldKey.currentState!.openDrawer();
          }
        },
      ),
      surfaceTintColor: Constant.transparent,
      backgroundColor: Constant.GREEN_PRIMARY,
      elevation: 0,
      title: SvgPicture.asset(
        ImageAndSvgUtils.LOGO_IMG_SVG,
        height: Constant.CONTAINER_SIZE_30,
      ),
      //TODO
      // Text(
      //   "HOME",
      //   style: AppStyles.customTextStyle(
      //     context,
      //     Constant.WHITE_PRIMARY,
      //     FontWeight.w700,
      //     Constant.CONTAINER_SIZE_18,
      //   ),
      // ),
      centerTitle: true,
      actions: [
        GestureDetector(
          onTap: () => NavUtil.navigateToPushScreen(
              context, const LoginUserProfileScreen()),
          child: CircleAvatar(radius: 16, backgroundImage: profileImage),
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

  Widget _buildTopSection(double screenHeight, WidgetRef ref) {
    return SizedBox(
      height: screenHeight * 0.22,
      child: Stack(
        children: [
          Container(
            height: screenHeight * 0.13,
            color: Constant.GREEN_PRIMARY,
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            top: 2,
            child: _buildRevenueCard(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureButtons() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: ListUtil.featureItems.map((feature) {
          return Column(
            children: [
              Container(
                height: Constant.CONTAINER_SIZE_70,
                width: Constant.CONTAINER_SIZE_75,
                decoration: BoxDecoration(
                  color: feature['color']!,
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_20),
                ),
                child: IconButton(
                  icon: SvgPicture.asset(
                    feature['icon']!,
                    height: 28,
                    width: 28,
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
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ],
          );
        }).toList(),
      );

  void _navigateToFeature(String label) {
    ref.invalidate(getCreditAndSalaryApprovalListProvider);
    switch (label) {
      case "Density":
        NavUtil.navigateToPushScreen(context, const RegisteredDensityList());
        break;
      case "Stock":
        NavUtil.navigateToPushScreen(context, const StockLevelsScreen());
        break;
      case "Sales":
        NavUtil.navigateToPushScreen(context, const SalesListTabScreen());
        break;
      default:
        NavUtil.navigateToPushScreen(context, const AdminApprovalScreen());
    }
  }

  Widget _buildRevenueCard(BuildContext context) {
    final selectedView = ref.watch(revenueViewTypeProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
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
                ),
              ),
            ],
          ),
        );
      },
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
                  width: 1.0,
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
