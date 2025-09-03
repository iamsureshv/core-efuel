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
      'url': NetworkUrl.updateEmployeeUrl,
    };

    final SuccessErrorMessageModel response =
        await ref.read(updateEmployeeDetailsProvider(params).future);

    final message = response.message?.isNotEmpty == true
        ? response.message
        : response.error;

    if (selectedImage != null && await selectedImage!.exists()) {
      final base64Image = await Utils.encodeFileToBase64(selectedImage!);

      // Save new image first
      await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERPROFILE,
        base64Image,
      );
    }

    ref.invalidate(getProfileDetailsProvider);

    Utils.showToasts(message ?? "", context, ToastGravity.CENTER);

    if (mounted) {
      setState(() {
        _isLoading = false;
        selectedImage = null; 
      });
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
    return 
       Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Constant.SIZE_08),
                      child: selectedImage != null
                          ? Stack(
                              children: [
                                Image.file(
                                  selectedImage!,
                                  height: MediaQuery.of(context).size.height/3.5,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                // if (_isLoading)
                                //   Positioned.fill(
                                //     child: Container(
                                //       color: Colors.black.withOpacity(0.4),
                                //       child: const Center(
                                //         child: CircularProgressIndicator(
                                //           valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                //         ),
                                //       ),
                                //     ),
                                //   ),
                                Positioned(
                                  bottom: 10,
                                  left: 0,
                                  right: 0,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                                    child: GestureDetector(
                                      onTap: _pickImage,
                                      child: Container(
                                        height: 35,
                                        width: Constant.CONTAINER_SIZE_100,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFF3F3F3),
                                          borderRadius: BorderRadius.all(Radius.circular(10)),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Retake",
                                              style: AppStyles.customTextStyle(
                                                context,
                                                Constant.RED_PRIMARY,
                                                FontWeight.w500,
                                                Constant.CONTAINER_SIZE_16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                
                              ],
                            )
                          : Center(
                            child: CircleAvatar(
                                radius: Constant.CONTAINER_SIZE_50,
                                backgroundImage: widget.profileImage,
                              ),
                          ),
                    ),
                 if( selectedImage == null)   Positioned(
                      top: 0,
                      right: 110,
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
                                blurRadius: 4,
                                offset: const Offset(0, 2),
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
                    ),

                if( selectedImage == null)      Positioned(
                                  top: 5,
                                  // left: 0,
                                  right: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: GestureDetector(
                                      onTap: (){
                                        NavUtil.onBackPressed(context);
                                      },
                                      child:SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG , color: Constant.BLACK_PRIMARY,),
                                    ),
                                  ),
                                ),
                  ],
                ),
       
                if (selectedImage == null) ...[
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
                ],
       
            // selectedImage == null ?      const SizedBox(height: 20):
                Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedImage != null ? _handleUploadImage : _handleLogout,
                    style: AppStyles.alertBoxButtonStyle(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                       Icon(Icons.logout , color: Constant.WHITE_PRIMARY,),
                       SizedBox(width: Constant.CONTAINER_SIZE_10,),
                    
                        Text(
                          selectedImage != null ? "Upload Image" : "Logout",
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
                ),
              ],
            ),
          ),
       
          if (selectedImage != null)
            Positioned(
              top: Constant.SIZE_08,
              right: Constant.SIZE_08,
              child: GestureDetector(
                onTap: () {
                  setState(() => selectedImage = null);
                  NavUtil.onBackPressed(context);
                },
                child: Container(
                  padding: EdgeInsets.all(Constant.SIZE_05),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_PRIMARY,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Constant.BLACK_PRIMARY,
                        blurRadius: Constant.SIZE_05,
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
       
          if (_isLoading)
             Center(
              child: ColorLoader3(), 
            ),
        ],
             );
    
  }
}
