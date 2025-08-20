import 'package:efuelsoft/common/app_imports.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String userName;
  final String userNumber;
  final ImageProvider profileImage;
  final int loginUserId;

  const ProfileScreen({
    super.key,
    required this.userName,
    required this.userNumber,
    required this.profileImage,
    required this.loginUserId,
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
        setState(() {
          selectedImage = File(cropped.path);
        });
      },
    );
  }

  Future<void> _handleUploadImage() async {
    setState(() => _isLoading = true);

    try {
      final params = {
        'employeeKey': "employeedetails",
        'jsonEmployeeData': _addEmployeeJsonData(),
        'url': NetworkUrl.updateEmployeeUrl
      };

      final SuccessErrorMessageModel response =
          await ref.read(updateEmployeeDetailsProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      SharedPreferenceUtils.removeValueFromSF(StringsUtil.USERPROFILE);
      ref.invalidate(getProfileDetailsProvider);

      Utils.showToasts("Employee has been updated successfully", context,
          ToastGravity.CENTER);

      if (selectedImage != null && await selectedImage!.exists()) {
        final base64Image = await Utils.encodeFileToBase64(selectedImage!);

        await SharedPreferenceUtils.saveDataInSF(
          StringsUtil.USERPROFILE,
          base64Image,
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);
        NavUtil.onBackPressed(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Map<String, dynamic> _addEmployeeJsonData() {
    return {
      "employeeId": widget.loginUserId,
      "profileBase64": _convertToBase64(selectedImage),
    };
  }

  String? _convertToBase64(File? file) {
    if (file == null) return null;
    final bytes = file.readAsBytesSync();
    return base64Encode(bytes);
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

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                    child: selectedImage != null
                        ? Image.file(
                            selectedImage!,
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : CircleAvatar(
                            radius: Constant.CONTAINER_SIZE_50,
                            backgroundImage: widget.profileImage,
                          ),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: EdgeInsets.all(Constant.SIZE_06),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit,
                            color: Constant.GREEN_PRIMARY),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),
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
                "Customer Attendant",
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
              const Spacer(),
              if (selectedImage != null)
                ElevatedButton(
                  onPressed: _handleUploadImage,
                  style: AppStyles.alertBoxButtonStyle(),
                  child: const Text("Upload Image"),
                )
              else
                ElevatedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text("Logout"),
                  style: AppStyles.alertBoxButtonStyle(),
                ),
            ],
          ),
        ),
        if (_isLoading) Center(child: ColorLoader3()),
      ],
    );
  }
}
