import 'package:efuelsoft/common/app_imports.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String userName;
  final String userNumber;
  final String profileImage;
  final int loginUserId;
  final String userRole;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userNumber,
    required this.profileImage,
    required this.loginUserId,
    required this.userRole,
  });

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  File? selectedImage;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    Utils.takePicture(
      context,
      picker,
      (cropped) {
        if (cropped.path.isNotEmpty) {
          setState(() {
            selectedImage = File(cropped.path);
          });
        }
      },
    );
  }

  Future<void> _handleUploadImage() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'employeeKey': "employeedetails",
        'jsonEmployeeData': _addEmployeeJsonData(),
        'profileImageKey': 'profileImage',
        'selectedProfileImage': Utils.getValidFile(selectedImage),
        'url': NetworkUrl.updateEmployeeUrl,
      };

      final response =
          await ref.read(updateEmployeeDetailsProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        SharedPreferenceUtils.removeValueFromSF(StringsUtil.USERPROFILE);
        ref.invalidate(getProfileDetailsProvider);

        if (mounted) {
          Utils.showToasts(message!, context, ToastGravity.CENTER);
        }

        if (selectedImage != null && await selectedImage!.exists()) {
          await SharedPreferenceUtils.saveDataInSF(
            StringsUtil.USERPROFILE,
            response.updatedImageName ?? "",
          );
        }

        if (mounted) {
          setState(() => _isLoading = false);

          if (widget.userRole == StringsUtil.ROLE_CUSTOMER_ATTENDANT) {
            NavUtil.navigateToPushScreen(
              context,
              const CustomerAttendentDashboardScreen(),
            );
          } else {
            NavUtil.navigateToPushScreen(
              context,
              const SuperAdminDashboardScreen(),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _addEmployeeJsonData() {
    return {
      "employeeId": widget.loginUserId,
    };
  }

  Future<void> _handleLogout() async {
    setState(() => _isLoading = true);

    try {
      final params = {'partUrl': NetworkUrl.logoutApiUrl};
      final response = await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true && mounted) {
        Utils.showToasts(message!, context, ToastGravity.CENTER);
        setState(() => _isLoading = false);
        NavUtil.clearAndNavigateTo(context, const LoginScreen());
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildProfileImageSection(context),
              if (selectedImage == null) ...[
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildUserInfo(context),
              ],
              const Spacer(),
              _buildActionButton(context),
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
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: Constant.SIZE_06,
                    offset: Offset(Constant.SIZE_00, Constant.SIZE_02),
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
        ),
        if (_isLoading) const Center(child: ColorLoader3()),
      ],
    );
  }

  Widget _buildProfileImageSection(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Constant.SIZE_08),
          child: selectedImage != null
              ? Stack(
                  children: [
                    Image.file(
                      selectedImage!,
                      height: MediaQuery.of(context).size.height / 3.5,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      bottom: Constant.SIZE_10,
                      left: Constant.SIZE_00,
                      right: Constant.SIZE_00,
                      child: Center(
                        child: _buildRetakeButton(),
                      ),
                    ),
                  ],
                )
              : _buildProfileAvatar(),
        ),
        if (selectedImage == null) _buildEditButton(),
      ],
    );
  }

  Widget _buildRetakeButton() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: Constant.CONTAINER_SIZE_33,
        width: Constant.CONTAINER_SIZE_200,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.all(Radius.circular(Constant.SIZE_10)),
        ),
        child: Center(
          child: Text(
            StringsUtil.RETAKE_LABEL,
            style: AppStyles.customTextStyle(
              context,
              Constant.RED_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Center(
      child: Container(
        height: Constant.CONTAINER_SIZE_120,
        width: Constant.CONTAINER_SIZE_120,
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          border: Border.all(
              width: Constant.SIZE_01, color: Constant.WHITE_SECONDARY),
          borderRadius:
              BorderRadius.all(Radius.circular(Constant.CONTAINER_SIZE_100)),
        ),
        child: CircleAvatar(
          radius: Constant.CONTAINER_SIZE_50,
          backgroundImage: widget.profileImage.isNotEmpty
              ? NetworkImage(widget.profileImage)
              : null,
          child: widget.profileImage.isEmpty
              ? Icon(Icons.person, size: Constant.CONTAINER_SIZE_70)
              : null,
        ),
      ),
    );
  }

  Widget _buildEditButton() {
    return Positioned(
      top: Constant.SIZE_00,
      right: Constant.CONTAINER_SIZE_110,
      child: GestureDetector(
        onTap: _pickImage,
        child: Container(
          padding: EdgeInsets.all(Constant.SIZE_06),
          decoration: BoxDecoration(
            color: Constant.WHITE_PRIMARY,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: Constant.SIZE_04,
                offset: Offset(Constant.SIZE_00, Constant.SIZE_02),
              )
            ],
          ),
          child: SvgPicture.asset(
            ImageAndSvgUtils.EDIT_SVG,
            height: Constant.CONTAINER_SIZE_18,
            width: Constant.CONTAINER_SIZE_18,
            color: Constant.GREEN_PRIMARY,
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context) {
    return Column(
      children: [
        Text(
          widget.userName,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        Text(
          Utils.formattedText(widget.userRole),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        Text(
          widget.userNumber,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final isUploading = selectedImage != null;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isUploading ? _handleUploadImage : _handleLogout,
        style: AppStyles.alertBoxButtonStyle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUploading ? Icons.file_upload_outlined : Icons.logout,
              color: Constant.WHITE_PRIMARY,
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Text(
              isUploading ? StringsUtil.UPLOAD_IMAGE_LABEL : StringsUtil.LOGOUT,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
