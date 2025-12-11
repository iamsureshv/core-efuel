import 'package:efuelsoft/Screens/admin/profile/settings_screen.dart';
import 'package:efuelsoft/Screens/admin/profile/update_profile_details_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';

class LoginUserProfileScreen extends ConsumerStatefulWidget {
  const LoginUserProfileScreen({super.key});

  @override
  LoginUserProfileScreenState createState() => LoginUserProfileScreenState();
}

class LoginUserProfileScreenState
    extends ConsumerState<LoginUserProfileScreen> {
  bool _isLoading = false;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userRole = '';

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userRole = role;

      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    var params = jsonEncode({
      'partUrl':
          "${NetworkUrl.profileUrl}?userId=$loginUserId&petrolPumpId=$petrolPumpId",
    });

    final userProfileDetails = ref.watch(getProfileDetailsProvider(params));

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getProfileDetailsProvider);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () =>
                NavUtil.navigateToPushScreen(context, const DashboardScreen()),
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
            "Profile",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          // centerTitle: true,
          actions: [
            if (userRole == StringsUtil.ROLE_ADMIN)
              Padding(
                padding: EdgeInsets.only(right: Constant.SIZE_06),
                child: userProfileDetails.whenOrNull(
                  data: (data) {
                    if (data.userProfileResponse?.profileResponse == null) {
                      return Container();
                    }

                    final profileResponse =
                        data.userProfileResponse?.profileResponse;
                    return IconButton(
                      onPressed: () {
                        NavUtil.navigateToPushScreen(
                          context,
                          SettingsScreen(
                              notificationType:
                                  profileResponse?.notificationType ?? ""),
                        );
                      },
                      icon: SvgPicture.asset(
                        ImageAndSvgUtils.SETTING_SVG,
                        color: Constant.WHITE_PRIMARY,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              userProfileDetails.when(
                data: (userDetails) {
                  final profile =
                      userDetails.userProfileResponse?.profileResponse;
                  final pump =
                      userDetails.userProfileResponse?.petrolPumpResponse;
                  final subscription =
                      userDetails.userProfileResponse?.subscriptionResponse;

                  return Column(
                    children: [
                      _buildProfileHeader(profile),
                      Expanded(
                        child: Container(
                          color: Constant.WHITE_SECONDARY,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildInfoCard(
                                  'Personal Information',
                                  _convertProfileToMap(profile),
                                ),
                                _buildInfoCard(
                                  'Outlet details',
                                  _convertPumpToMap(pump),
                                ),
                                _buildInfoCard(
                                  'Subscription Details',
                                  _convertSubToMap(subscription),
                                  includeRenewButton: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _buildLogoutButton(context),
                    ],
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
              if (_isLoading)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: ColorLoader3(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(ProfileResponse? profile) {
    // File profileImage;

    // try {
    //   if (profile?.base64Image != null && profile.base64Image!.isNotEmpty) {
    //     final decodedBytes = base64Decode(profile.base64Image!);
    //     profileImage = MemoryImage(decodedBytes);
    //   } else {
    //     profileImage = const AssetImage(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG);
    //   }
    // } catch (e) {
    //   // Fallback to placeholder on error
    //   profileImage = const AssetImage(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG);
    // }
    final image = profile?.base64Image ?? '';

    final hasValidImage =
        image.isNotEmpty && image != '-' && image.toLowerCase() != 'null';
    final profileImage = hasValidImage ? BaseApiImage.baseImageUrl(image) : '';

    return Container(
      decoration: const BoxDecoration(
        color: Constant.GREEN_PRIMARY,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Center(
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.all(16.0),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: Constant.WHITE_SECONDARY,
                    child: ClipOval(
                      child: hasValidImage
                          ? Image.network(
                              profileImage,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) =>
                                  _placeholderImage(),
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return _placeholderImage();
                              },
                            )
                          : _placeholderImage(),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  left: 0,
                  child: GestureDetector(
                    onTap: () {
                      ref.invalidate(addEmployeeProvider);
                      Utils.showAnimatedBottomDialog(
                        context: context,
                        header: "Edit Profile",
                        child: UpdateProfileBottomSheet(
                          header: "Edit Profile",
                          profile: profile,
                        ),
                      );
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      radius: 16,
                      child: SvgPicture.asset(
                        ImageAndSvgUtils.EDIT_SVG,
                        color: Constant.GREEN_PRIMARY,
                        height: 14,
                        width: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Center(
          //   child: Stack(
          //     alignment: Alignment.bottomRight,
          //     children: [
          //       CircleAvatar(
          //         radius: 48,
          //         backgroundImage: profileImage,
          //       ),
          //       GestureDetector(
          //         onTap: () {
          //           ref.invalidate(addEmployeeProvider);
          //           Utils.showAnimatedBottomDialog(
          //             context: context,
          //             header: "Edit Profile",
          //             child: UpdateProfileBottomSheet(
          //               header: "Edit Profile",
          //               profile: profile,
          //             ),
          //           );
          //         },
          //         child: CircleAvatar(
          //           backgroundColor: Colors.white,
          //           radius: 16,
          //           child: SvgPicture.asset(
          //             ImageAndSvgUtils.EDIT_SVG,
          //             color: Constant.GREEN_PRIMARY,
          //             height: 14,
          //             width: 14,
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),

          const SizedBox(height: 10),
          Text(
            profile?.fullName ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          Text(
            profile?.role ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _placeholderImage() {
    return Padding(
      padding: EdgeInsets.all(Constant.SIZE_08),
      child: SvgPicture.asset(ImageAndSvgUtils.PROFILE_PLACEHOLDER_SVG),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            padding: const EdgeInsets.symmetric(vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            Utils.showCustomDialogueBox(
              context: context,
              title: "Confirm Logout?",
              message: "Are you sure you want to logout?",
              onConfirm: _submitUpdate,
            );
          },
          icon: const Icon(Icons.logout, color: Colors.white),
          label: Text(
            'Logout',
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      ),
    );
  }

  void _submitUpdate() async {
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

  Map<String, String> _convertProfileToMap(profile) {
    if (profile == null) return {};
    return {
      "Mobile No": profile.mobileNo ?? "-",
      "Email ID": profile.companyEmail ?? "-",
    };
  }

  Map<String, String> _convertPumpToMap(pump) {
    if (pump == null) return {};
    return {
      "Retail Outlet Name": pump.petrolPumpName ?? "-",
      "Retail Outlet Address": pump.petrolPumpAddress ?? "-",
    };
  }

  Map<String, String> _convertSubToMap(sub) {
    if (sub == null) return {};
    return {
      "Subscription Plan": sub.subscriptionType ?? "-",
      "Subscription Start Date":
          Utils.toSlashDateFormat(sub.subscriptionStartDate ?? "-"),
      "Subscription End Date":
          Utils.toSlashDateFormat(sub.subscriptionEndDate ?? "-"),
    };
  }

  Widget _buildInfoCard(String title, Map<String, String> data,
      {bool includeRenewButton = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
          const SizedBox(height: 12),
          ...data.entries.toList().asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;

            final isLast = index == data.length - 1;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.key,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Utils.displayValue(item.value),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  if (!isLast) const DividerWidget(),
                ],
              ),
            );
          }),
          if (includeRenewButton)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {},
                child: const Text('Renew',
                    style: TextStyle(color: Constant.GREEN_PRIMARY)),
              ),
            )
        ],
      ),
    );
  }
}
