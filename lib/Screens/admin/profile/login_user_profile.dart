import 'dart:convert';

import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/Screens/admin/profile/settings_screen.dart';
import 'package:efuelsoft/Screens/admin/profile/update_profile_details_bottom_sheet.dart';
import 'package:efuelsoft/model/user_profile_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class LoginUserProfileScreen extends ConsumerStatefulWidget {
  @override
  _LoginUserProfileScreenState createState() => _LoginUserProfileScreenState();
}

class _LoginUserProfileScreenState
    extends ConsumerState<LoginUserProfileScreen> {
  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'userId': 1,
      'petrolPumpId': '2',
      'partUrl': "${NetworkUrl.profileUrl}?userId=1&petrolPumpId=2",
    });

    final userProfileDetails = ref.watch(getProfileDetailsProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.WHITE_PRIMARY,
          ),
        ),
        title: Center(
          child: Text(
            "Profile",
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
          ),
        ),
        backgroundColor: Constant.GREEN_PRIMARY,
        actions: [
          IconButton(
            onPressed: () {
              NavUtil.navigateToPushScreen(context, SettingsScreen());
            },
            icon: SvgPicture.asset(
              ImageAndSvgUtils.SETTING_SVG,
              color: Constant.WHITE_PRIMARY,
            ),
          )
        ],
      ),
      body: SafeArea(
        child: userProfileDetails.when(
          data: (userDetails) {
            final profile = userDetails.userProfileResponse?.profileResponse;
            final pump = userDetails.userProfileResponse?.petrolPumpResponse;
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
                            'Operational Details',
                            _convertPumpToMap(pump),
                          ),
                          _buildInfoCard(
                            'Subscription Details',
                            _convertSubToMap(subscription),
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
      ),
    );
  }

  // Widget _buildProfileHeader(profile) {
  //   return Container(
  //     decoration: const BoxDecoration(
  //       color: Constant.GREEN_PRIMARY,
  //       borderRadius: BorderRadius.only(
  //         bottomLeft: Radius.circular(30),
  //         bottomRight: Radius.circular(30),
  //       ),
  //     ),
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  //     child: Column(
  //       children: [
  //         Center(
  //           child: Stack(
  //             alignment: Alignment.bottomRight,
  //             children: [
  //               const CircleAvatar(
  //                 radius: 48,
  //                 backgroundImage: AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG),
  //               ),
  //               GestureDetector(
  //                 onTap: () {
  //                   Utils.showAnimatedBottomDialog(
  //                     context: context,
  //                     header: "Edit Profile",
  //                     child: UpdateProfileBottomSheet(
  //                       header: "Edit Profile",
  //                       profile:profile
  //                     ),
  //                   );
  //                 },
  //                 child: const CircleAvatar(
  //                   backgroundColor: Colors.white,
  //                   radius: 16,
  //                   child: Icon(Icons.edit,
  //                       size: 18, color: Constant.GREEN_PRIMARY),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         const SizedBox(height: 10),
  //         Text(
  //           profile?.fullName ?? "",
  //           style: AppStyles.customTextStyle(
  //             context,
  //             Constant.WHITE_PRIMARY,
  //             Constant.FONT_WEIGHT_600,
  //             Constant.CONTAINER_SIZE_20,
  //           ),
  //         ),
  //         Text(
  //           profile?.role ?? "",
  //           style: AppStyles.customTextStyle(
  //             context,
  //             Constant.WHITE_PRIMARY,
  //             Constant.FONT_WEIGHT_400,
  //             Constant.CONTAINER_SIZE_16,
  //           ),
  //         ),
  //         const SizedBox(height: 20),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildProfileHeader(profile) {
    ImageProvider profileImage;

    try {
      if (profile?.base64Image != null && profile.base64Image!.isNotEmpty) {
        final decodedBytes = base64Decode(profile.base64Image!);
        profileImage = MemoryImage(decodedBytes);
      } else {
        profileImage = const AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG);
      }
    } catch (e) {
      // Fallback to placeholder on error
      profileImage = const AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG);
    }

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
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundImage: profileImage,
                ),
                GestureDetector(
                  onTap: () {
                    Utils.showAnimatedBottomDialog(
                      context: context,
                      header: "Edit Profile",
                      child: UpdateProfileBottomSheet(
                        header: "Edit Profile",
                        profile: profile,
                      ),
                    );
                  },
                  child: const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 16,
                    child: Icon(Icons.edit,
                        size: 18, color: Constant.GREEN_PRIMARY),
                  ),
                ),
              ],
            ),
          ),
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
              onConfirm: () {
                NavUtil.clearAndNavigateTo(context, LoginScreen());
              },
            );
          },
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text('Logout', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Map<String, String> _convertProfileToMap(profile) {
    if (profile == null) return {};
    return {
      "Full Name": profile.fullName ?? "",
      "Mobile No": profile.mobileNo ?? "",
      "Company Email": profile.companyEmail ?? "",
    };
  }

  Map<String, String> _convertPumpToMap(pump) {
    if (pump == null) return {};
    return {
      "Petrol Pump Name": pump.petrolPumpName ?? "",
      "Petrol Pump Address": pump.petrolPumpAddress ?? "",
    };
  }

  Map<String, String> _convertSubToMap(sub) {
    if (sub == null) return {};
    return {
      "Subscription Plan": sub.subscriptionType ?? "",
      "Subscription Start Date": sub.subscriptionStartDate ?? "",
      "Subscription End Date": sub.subscriptionEndDate ?? "",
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
          ...data.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.value,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  const DividerWidget(),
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
