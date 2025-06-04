import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/user_profile_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';

class UpdateProfileBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final ProfileResponse? profile;

  const UpdateProfileBottomSheet({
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
  late final TabController _tabController;
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  File? imageFile;
  bool _isLoading = false;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _fullNameController.text = widget.profile?.fullName ?? "";
    _phoneController.text = widget.profile?.mobileNo ?? "";
    _emailController.text = widget.profile?.companyEmail ?? "";

    if (widget.profile?.base64Image?.isNotEmpty == true) {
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
    final bytes = base64Decode(base64String);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  Future<void> captureReceipt() async {
    Utils.takePicture(context, picker, (croppedImage) {
      setState(() {
        imageFile = File(croppedImage.path);
      });
    });
  }

  int selectedTab = 0; // 0 = Profile Image, 1 = Other Info

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min, // Let height adapt to content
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
              const SizedBox(height: 12),

              // 🔹 Custom Tab Buttons
              Row(
                children: [
                  _buildTabButton("Profile Image", 0),
                  const SizedBox(width: 8),
                  _buildTabButton("Other Information", 1),
                ],
              ),

              const SizedBox(height: 16),

              // 🔹 Tab Content Based on Selection
              if (selectedTab == 0) _buildProfileImageTab(),
              if (selectedTab == 1) _buildOtherInformationTab(),
            ],
          ),
          if (_isLoading)
            Positioned.fill(
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          // decoration: BoxDecoration(
          //   color: isSelected ? Constant.GREEN_PRIMARY : Colors.grey[300],
          //   borderRadius: BorderRadius.circular(8),
          // ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                width: 2.0,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.GREEN_PRIMARY : Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImageTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: imageFile != null
                ? Image.file(imageFile!,
                    height: 250, width: double.infinity, fit: BoxFit.cover)
                : Image.asset(ImageAndSvgUtils.PLASEHOLDER_JPG,
                    height: 250, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: captureReceipt,
              child: Text(
                'Upload',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherInformationTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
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
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _submitUpdate,
                child: Text(
                  'Update',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitUpdate() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonKey1': "userData",
        'jsonData': getUpdateCertificateJsonData(),
        'filekeyname1': "file",
        "image1": imageFile,
        'url': NetworkUrl.updateProfileUrl
      };

      final response =
          await ref.read(updateAdminProfileProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message!, context, ToastGravity.CENTER);
        ref.invalidate(getProfileDetailsProvider);

        if (mounted) {
          setState(() => _isLoading = false);
          NavUtil.onBackPressed(context);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Map<String, dynamic> getUpdateCertificateJsonData() {
    return {
      "userId": 1,
      "petrolPumpId": 2,
      "fullName": _fullNameController.text.trim(),
      "mobile": _phoneController.text.trim(),
      "companyEmail": _emailController.text.trim()
    };
  }
}
