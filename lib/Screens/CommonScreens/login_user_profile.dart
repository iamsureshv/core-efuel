import 'package:efuelsoft/Screens/CommonScreens/LoginScreen.dart';
import 'package:efuelsoft/Screens/admin/profile/settings_screen.dart';
import 'package:efuelsoft/Screens/admin/profile/update_profile_details_bottom_sheet.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class LoginUserProfileScreen extends ConsumerStatefulWidget {
  @override
  _LoginUserProfileScreenState createState() => _LoginUserProfileScreenState();
}

class _LoginUserProfileScreenState
    extends ConsumerState<LoginUserProfileScreen> {
  @override
  Widget build(BuildContext context) {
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
        child: Column(
          children: [
            Container(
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
                        const CircleAvatar(
                          radius: 48,
                          backgroundImage:
                              AssetImage(ImageAndSvgUtils.PLASEHOLDER_JPG),
                        ),
                        GestureDetector(
                          onTap: () {
                            Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "Edit Profile",
                              child: UpdateProfileBottomSheet(
                                header: "Edit Profile",
                              ),
                            );
                          },
                          child: CircleAvatar(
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
                    'Suresh Kumar',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20),
                  ),
                  Text(
                    'Admin',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_16),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoCard('Personal Information', {
                      'Company Email Address': 'xyz123@gmail.com',
                      'Phone Number': '9876543219'
                    }),
                    _buildInfoCard('Operational Details', {
                      'Petrol Pump Name': 'xyz',
                      'Station Address':
                          'Gunjur palaya, Gunjur, Karnatakt-565645'
                    }),
                    _buildInfoCard(
                        'Subscription Details',
                        {
                          'Subscription Plan': 'Basic ₹499 /month plan.',
                          'Subscription Start Date': '01/12/2024',
                          'Subscription End Date': '01/3/2025',
                        },
                        includeRenewButton: true),
                  ],
                ),
              ),
            ),
            Padding(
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
                        });
                  },
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text('Logout',
                      style: TextStyle(color: Colors.white)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, Map<String, String> data,
      {bool includeRenewButton = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.listCardContainerDecoration(context),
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
                        Constant.CONTAINER_SIZE_14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.value,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                  const DividerWidget(),
                ],
              ),
            );
          }).toList(),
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
