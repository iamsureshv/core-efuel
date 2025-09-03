import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/AddEmployeeProvider/add_employee_provider.dart';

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
    extends ConsumerState<UpdateProfileBottomSheet> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  File? imageFile;
  File? oldFileImage;
  bool _isLoading = false;

  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    _fullNameController.text = widget.profile?.fullName ?? "";
    _phoneController.text = widget.profile?.mobileNo ?? "";
    _emailController.text = widget.profile?.companyEmail ?? "";

    if (widget.profile?.base64Image?.isNotEmpty == true) {
      base64ToFile(widget.profile!.base64Image!, "profile_image.jpg")
          .then((file) {
        setState(() {
          imageFile = file;
          oldFileImage = file;
        });
      });
    }
  }

  Future<File> base64ToFile(String base64String, String fileName) async {
    final bytes = base64Decode(base64String);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  Future<void> captureReceipt() async {
    Utils.takePicture(context, picker, (croppedImage) {
      setState(() {
        imageFile = File(croppedImage.path);
      });
    });
  }

  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16,
        ),
        child: SingleChildScrollView(
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DragIndicatorWidget(),

                  Text(
                    'Edit Profile',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  SizedBox(height: Constant.CONTAINER_SIZE_12),

                  // Tabs
                  Row(
                    children: [
                      _buildTabButton("Profile Image", 0),
                      SizedBox(width: Constant.SIZE_08),
                      _buildTabButton("Other Information", 1),
                    ],
                  ),

                  SizedBox(height: Constant.CONTAINER_SIZE_16),

                  // Tab body
                  selectedTab == 0
                      ? _buildProfileImageTab()
                      : _buildOtherInformationTab(),
                ],
              ),
              if (_isLoading)
                Positioned.fill(child: Center(child: ColorLoader3())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color:
                    isSelected ? Constant.GREEN_PRIMARY : Constant.transparent,
                width: Constant.SIZE_02,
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

  // Widget _buildProfileImageTab() {
  //   return SingleChildScrollView(
  //     child: Column(
  //       children: [
  //         SizedBox(height: Constant.CONTAINER_SIZE_16),
  //         ClipRRect(
  //           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_16),
  //           child: imageFile != null
  //               ? Stack(
  //                   children: [
  //                     Image.file(imageFile!,
  //                         height: Constant.CONTAINER_SIZE_250,
  //                         width: double.infinity,
  //                         fit: BoxFit.cover),
  //                     Positioned(
  //                       bottom: 10,
  //                       left: 0,
  //                       right: 0,
  //                       child: Padding(
  //                         padding: const EdgeInsets.symmetric(horizontal: 18.0),
  //                         child: GestureDetector(
  //                           onTap: () {
  //                             setState(() {
  //                               imageFile = null;
  //                             });
  //                           },
  //                           child: Container(
  //                             height: 35,
  //                             width: Constant.CONTAINER_SIZE_100,
  //                             decoration: const BoxDecoration(
  //                               color: Color(0xFFF3F3F3),
  //                               borderRadius:
  //                                   BorderRadius.all(Radius.circular(10)),
  //                             ),
  //                             child: Row(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 Text(
  //                                   "Remove",
  //                                   textAlign: TextAlign.center,
  //                                   style: AppStyles.customTextStyle(
  //                                     context,
  //                                     Constant.BLACK_PRIMARY,
  //                                     FontWeight.w500,
  //                                     Constant.CONTAINER_SIZE_16,
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 )
  //               : Stack(
  //                   children: [
  //                     Image.asset(ImageAndSvgUtils.PLASEHOLDER_JPG,
  //                         height: Constant.CONTAINER_SIZE_250,
  //                         width: double.infinity,
  //                         fit: BoxFit.cover),
  //                   ],
  //                 ),
  //         ),
  //         SizedBox(height: Constant.CONTAINER_SIZE_24),
  //         SizedBox(
  //           width: double.infinity,
  //           height: Constant.CONTAINER_SIZE_50,
  //           child: ElevatedButton(
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: Constant.GREEN_PRIMARY,
  //               padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius:
  //                     BorderRadius.circular(Constant.CONTAINER_SIZE_12),
  //               ),
  //             ),
  //             onPressed: imageFile != null ? _submitUpdate : captureReceipt,
  //             child: Text(
  //               imageFile != null ? "Save" : 'Upload',
  //               style: AppStyles.customTextStyle(
  //                 context,
  //                 Constant.WHITE_PRIMARY,
  //                 Constant.FONT_WEIGHT_500,
  //                 Constant.CONTAINER_SIZE_16,
  //               ),
  //             ),
  //           ),
  //         ),
  //         SizedBox(height: Constant.SIZE_10),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildProfileImageTab() {
    final bool isUsingOldImage = imageFile?.path == oldFileImage?.path;
    final bool hasNewImage = imageFile != null && !isUsingOldImage;

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          ClipRRect(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_16),
            child: Stack(
              children: [
                if (imageFile != null)
                  Image.file(
                    imageFile!,
                    height: Constant.CONTAINER_SIZE_350,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                else
                  Image.asset(
                    ImageAndSvgUtils.PLASEHOLDER_JPG,
                    height: Constant.CONTAINER_SIZE_350,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                if (hasNewImage)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            imageFile = null; // reset to placeholder
                          });
                        },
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
                                "Remove",
                                textAlign: TextAlign.center,
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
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
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_24),
          SizedBox(
            width: double.infinity,
            height: Constant.CONTAINER_SIZE_50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                ),
              ),
              onPressed: hasNewImage ? _submitUpdate : captureReceipt,
              child: Text(
                hasNewImage ? "Save" : "Upload",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
          SizedBox(height: Constant.SIZE_10),
        ],
      ),
    );
  }

  Widget _buildOtherInformationTab() {
    final formState = ref.watch(addEmployeeProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_24),
        child: Column(
          children: [
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            CommonTextFieldWidget(
              header: "Full Name*",
              placeholder: 'Enter Text',
              errorText: formState.fullNameError,
              controller: _fullNameController,
              onChanged: (val) {
                ref.read(addEmployeeProvider).setFullName(val);
              },
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            CommonTextFieldWidget(
              header: "Mobile Number*",
              placeholder: 'Enter Text',
              controller: _phoneController,
              errorText: formState.phoneNumberError,
              onChanged: (val) {
                ref.read(addEmployeeProvider).setPhoneNumber(val);
              },
              isNumberEnable: true,
              maxLength: 10,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            CommonTextFieldWidget(
              header: "Company Email*",
              placeholder: 'Enter Text',
              controller: _emailController,
              errorText: formState.emailError,
              onChanged: (val) {
                ref.read(addEmployeeProvider).setEmail(val);
              },
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            SizedBox(
              width: double.infinity,
              height: Constant.CONTAINER_SIZE_50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12),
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
    bool validation = ref.read(addEmployeeProvider).validateUserProfile(
          context,
          _fullNameController.text,
          _phoneController.text,
          _emailController.text,
        );

    if (validation) {
      final hasChanged = _fullNameController.text.trim() !=
              (widget.profile?.fullName ?? "").trim() ||
          _phoneController.text.trim() !=
              (widget.profile?.mobileNo ?? "").trim() ||
          _emailController.text.trim() !=
              (widget.profile?.companyEmail ?? "").trim() ||
          imageFile?.path != null &&
              imageFile?.path !=
                  (widget.profile?.base64Image?.isNotEmpty == true
                      ? "profile_image.jpg"
                      : null);

      if (!hasChanged) {
        Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
        return;
      }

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
          SharedPreferenceUtils.removeValueFromSF(StringsUtil.USERPROFILE);
          ref.invalidate(getProfileDetailsProvider);
          // ignore: use_build_context_synchronously
          Utils.showToasts(message!, context, ToastGravity.CENTER);

          if (imageFile != null && await imageFile!.exists()) {
            final base64Image = await Utils.encodeFileToBase64(imageFile!);
            // print("✅ Encoded: ${base64Image.substring(0, 50)}...");

            await SharedPreferenceUtils.saveDataInSF(
              StringsUtil.USERPROFILE,
              base64Image,
            );

            final storedImage = await SharedPreferenceUtils.getStringValuesSF(
                StringsUtil.USERPROFILE);
            Utils.printLog("📦 Stored: ${storedImage?.substring(0, 50)}...");
          } else {
            // print("⚠️ imageFile is null or does not exist.");
          }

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
    } else {
      Utils.showToasts(
          "Please Fill Mandatory Fields", context, ToastGravity.CENTER);
    }
  }

  Map<String, dynamic> getUpdateCertificateJsonData() {
    return {
      "userId": loginUserId,
      "petrolPumpId": petrolPumpId,
      "fullName": _fullNameController.text.trim(),
      "mobile": _phoneController.text.trim(),
      "companyEmail": _emailController.text.trim()
    };
  }
}
