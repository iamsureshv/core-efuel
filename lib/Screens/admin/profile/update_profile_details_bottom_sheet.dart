import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/user_profile_model.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

class UpdateProfileBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final ProfileResponse? profile;

  UpdateProfileBottomSheet({
    super.key,
    required this.header,
    this.profile,
  });

  @override
  ConsumerState<UpdateProfileBottomSheet> createState() =>
      _UpdateProfileBottomSheetState();
}

class _UpdateProfileBottomSheetState
    extends ConsumerState<UpdateProfileBottomSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  File? imageFile;

  @override
  void initState() {
    super.initState();

    _fullNameController.text = widget.profile?.fullName ?? "";
    _phoneController.text = widget.profile?.mobileNo ?? "";
    _emailController.text = widget.profile?.companyEmail ?? "";
    if (widget.profile?.base64Image != null &&
        widget.profile!.base64Image!.isNotEmpty) {
      base64ToFile(widget.profile!.base64Image!, "profile_image.jpg")
          .then((file) {
        setState(() {
          imageFile = file;
        });
      });
    }
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<File> base64ToFile(String base64String, String fileName) async {
    try {
      final bytes = base64Decode(base64String);
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      return await file.writeAsBytes(bytes);
    } catch (e) {
      throw Exception("Failed to convert base64 to file: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding:
            const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Important: allow shrinking
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              'Edit Profile',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              labelColor: Constant.GREEN_PRIMARY,
              unselectedLabelColor: Constant.BLACK_SECONDARY,
              indicator: const UnderlineTabIndicator(
                borderSide: BorderSide(width: 2, color: Constant.GREEN_PRIMARY),
                insets: EdgeInsets.zero,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
              unselectedLabelStyle: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
              tabs: const [
                Tab(text: 'Profile Image'),
                Tab(text: 'Other Information'),
              ],
            ),
            const SizedBox(height: 12),

            // Use ConstrainedBox to let TabBarView size itself
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 0,
                maxHeight: double.infinity,
              ),
              child: SizedBox(
                height: _tabController.index == 0 ? 350 : null,
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildProfileImageTab(),
                    _buildOtherInformationTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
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
                // NavUtil.clearAndNavigateTo(context, LoginScreen());
              },
            );
          },
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text('Logout', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildProfileImageTab() {
    return Column(
      children: [
        const SizedBox(height: 16),
        if (imageFile != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              imageFile!,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              ImageAndSvgUtils.PLASEHOLDER_JPG,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              // Upload logic
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
            child: const Text(
              'Upload',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildOtherInformationTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 12),
          CommonTextFieldWidget(
            header: "Full Name*",
            placeholder: 'Enter Text',
            controller: _fullNameController,
            onChanged: (val) {},
          ),
          const SizedBox(height: 12),
          CommonTextFieldWidget(
            header: "Mobile Number*",
            placeholder: 'Enter Text',
            controller: _phoneController,
            onChanged: (val) {},
          ),
          const SizedBox(height: 12),
          CommonTextFieldWidget(
            header: "Company Email*",
            placeholder: 'Enter Text',
            controller: _emailController,
            onChanged: (val) {},
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                // Update logic
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: const Text(
                'Update',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
