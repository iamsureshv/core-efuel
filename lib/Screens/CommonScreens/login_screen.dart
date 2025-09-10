import 'package:efuelsoft/Screens/CommonScreens/first_time_user_create_password.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'dart:async';

/**
 * class LoginScreen
 * Copy right @Ksnalabs
 * This is the second screen after successful registration of user. Which will validate the credentials of registered user .
 */

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  String token = '';
  bool _showWatchDemo = true;
  Timer? _demoTimer;
  bool _showDemoVideo = false;
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;
  @override
  void initState() {
    super.initState();
    getDevice();
    _startDemoToggleTimer();
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/sample.mp4');
    await _videoController.initialize();
    setState(() {
      _isVideoInitialized = true;
    });
  }

  Future<void> getDevice() async {
    final deviceToken = await Utils.getDeviceToken();
    await SharedPreferenceUtils.deleteValueFromSF();

    setState(() {
      token = deviceToken ?? "";
    });
  }

  void _startDemoToggleTimer() {
    _demoTimer = Timer.periodic(const Duration(milliseconds: 1000), (_) {
      setState(() {
        _showWatchDemo = !_showWatchDemo;
      });
    });
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      resizeToAvoidBottomInset: false,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight,
        child: Stack(
          children: [
            _buildHeader(context, screenHeight),
            _buildLoginForm(context),
            if (_showDemoVideo) _buildDemoPopup(context),
            _buildFooter(context, screenHeight),
            if (_isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoPopup(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF5B5B5B),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: Constant.SIZE_10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          width: double.infinity,
          height: Constant.CONTAINER_SIZE_420,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: Constant.CONTAINER_SIZE_300,
                  width: double.infinity,
                  color: Constant.BLACK_PRIMARY,
                  child: _isVideoInitialized
                      ? AspectRatio(
                          aspectRatio: _videoController.value.aspectRatio,
                          child: VideoPlayer(_videoController),
                        )
                      : Center(child: ColorLoader3()),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: _isVideoInitialized
                    ? IconButton(
                        icon: Icon(
                          _videoController.value.isPlaying
                              ? Icons.pause_circle_outline
                              : Icons.play_circle_outline,
                          color: Constant.WHITE_PRIMARY,
                          size: Constant.CONTAINER_SIZE_60,
                        ),
                        onPressed: () {
                          setState(() {
                            _videoController.value.isPlaying
                                ? _videoController.pause()
                                : _videoController.play();
                          });
                        },
                      )
                    : const SizedBox(),
              ),
              Positioned(
                top: Constant.SIZE_05,
                right: Constant.SIZE_00,
                child: IconButton(
                  icon: SvgPicture.asset(
                    ImageAndSvgUtils.CLOSE_SVG,
                    color: Constant.WHITE_PRIMARY,
                  ),
                  onPressed: () {
                    setState(() {
                      _showDemoVideo = false;
                      _videoController.pause(); // Pause when closing
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, double screenHeight) {
    return Positioned(
      bottom: Constant.SIZE_10,
      left: Constant.SIZE_00,
      right: Constant.SIZE_00,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Need Assistance? Contact Us!',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_14,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Constant.SIZE_04),
          Text(
            '+91 98765 43210',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_16,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_12),
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
            child: Text(
              'New to PetroPeek? Watch our quick demo and get started with confidence.',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_13,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_12),

          // This section will toggle visibility
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1000),
            child: _showWatchDemo
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _initVideo();
                        _showDemoVideo = true;
                      });
                    },
                    child: Column(
                      key: const ValueKey("watch_demo_visible"),
                      children: [
                        Text(
                          "Product Journey",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                        Container(
                          width: Constant.CONTAINER_SIZE_110,
                          height: 0.8,
                          decoration: BoxDecoration(
                            color: Constant.GREEN_PRIMARY,
                            borderRadius:
                                BorderRadius.circular(Constant.SIZE_04),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    key: const ValueKey("watch_demo_hidden"),
                    children: [
                      SizedBox(height: Constant.CONTAINER_SIZE_18),
                      const SizedBox(
                        height: 0.8,
                      ),
                    ],
                  ),
          ),

          SizedBox(height: Constant.CONTAINER_SIZE_16),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double screenHeight) {
    return Container(
      height: screenHeight * 0.5,
      width: double.infinity,
      padding: EdgeInsets.only(bottom: screenHeight * 0.20),
      decoration: BoxDecoration(
        color: Constant.GREEN_PRIMARY,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Constant.CONTAINER_SIZE_15),
          bottomRight: Radius.circular(Constant.CONTAINER_SIZE_15),
        ),
      ),
      child: Center(
        child: SvgPicture.asset(
          ImageAndSvgUtils.LOGO_IMG_SVG,
          height: Constant.CONTAINER_SIZE_50,
        ),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.center,
        child: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.symmetric(
                horizontal: Constant.SIZE_10, vertical: 20),
            padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_40,
                horizontal: Constant.CONTAINER_SIZE_20),
            decoration: AppStyles.loginContainer(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeText(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildTextFields(),
                _buildForgotPasswordLink(context),
                SizedBox(height: Constant.SIZE_10),
                _buildLoginButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeText(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            "Welcome",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w700,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          SizedBox(height: Constant.SIZE_05),
          SizedBox(
            width: Constant.CONTAINER_SIZE_430,
            child: Text(
              "Log in to complete the setup and explore the features.",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFields() {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Mobile Number / Email*",
          placeholder: "Enter Mobile Number / Email",
          errorText: validationState.firstFieldError,
          controller: _phoneNumberController,
          onChanged: (value) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setfirstField(value),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_15),
        CommonTextFieldWidget(
          header: "Password*",
          placeholder: "Enter Password",
          errorText: validationState.secondFieldError,
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          onChanged: (value) => ref
              .read(commonFormFieldsValidationProvider.notifier)
              .setsecondField(value),
          onToggleObscureText: () {
            setState(() => _isPasswordVisible = !_isPasswordVisible);
          },
          isPasswordField: true,
        ),
      ],
    );
  }

  Widget _buildForgotPasswordLink(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () =>
            NavUtil.navigateToPushScreen(context, const ForgetPasswordScreen()),
        child: Text(
          "Forgot Password?",
          style: AppStyles.customTextStyle(
            context,
            Constant.GREEN_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
        ),
        onPressed: _handleLogin,
        child: Text(
          "Login",
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  void _showAlreadyLoggedInDialog({
    required BuildContext context,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent tap outside to dismiss
      builder: (context) {
        return Dialog(
          insetPadding: EdgeInsets.all(16),
          backgroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Already Logged In',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_20),
                ),
                const SizedBox(height: 12),
                Text(
                  'You are already logged in on another device,Logging in here will automatically log out your previous session, Do you want to continue?',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_16),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Cancel Button
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Constant.GREEN_PRIMARY,
                        side: BorderSide(color: Constant.GREEN_PRIMARY),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Continue Button
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Constant.GREEN_PRIMARY,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        // elevation: 4,
                      ),
                      child: Text(
                        'Continue & Log In',
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.WHITE_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).requestFocus(FocusNode());

    final isValid = ref
        .read(commonFormFieldsValidationProvider.notifier)
        .validateTwoFiels(
            context, _phoneNumberController.text, _passwordController.text);

    if (!isValid) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
      return;
    }
    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonData': {
          "emailOrMobile": _phoneNumberController.text,
          "password": _passwordController.text,
          "deviceId": token,
        },
        'url': NetworkUrl.loginUrl,
      };

      final responseData = await ref.read(loginDetailProvider(params).future);
      Utils.printLog(
          "Duplicate :::::::::::${responseData.alreadyLoggedInDeviceId ?? ""}");
      if (responseData.anotherDeviceLoggedIn == true) {
        _showAlreadyLoggedInDialog(
            // ignore: use_build_context_synchronously
            context: context,
            onConfirm: () {
              _handleduplicateLogin(responseData.userId ?? 0);
            });



        Utils.printLog(
            "Duplicate :::${responseData.anotherDeviceLoggedIn ?? ""}");
      } else {
        if (responseData.token?.isNotEmpty == true) {
          await _saveUserData(responseData);

          _navigateBasedOnRole(responseData.role, responseData.isSubscribed,
              responseData.isFirstTimeLogin, responseData.userId!);

          setState(() => _isLoading = false);
          // ignore: use_build_context_synchronously
          Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
        } else {
          // ignore: use_build_context_synchronously
          Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
        }
      }
    } catch (e) {
      Utils.printLog('Error in Login: $e');
      setState(() => _isLoading = false);
      // ignore: use_build_context_synchronously
      Utils.showToasts(e.toString(), context, ToastGravity.CENTER);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleduplicateLogin(int userID) async {
    FocusScope.of(context).requestFocus(FocusNode());

    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonData': {
          "deviceId": token,
          "userId": userID,
        },
        'url': NetworkUrl.duplicatedeviceLogout,
      };

      final responseData = await ref.read(loginDetailProvider(params).future);
      Utils.printLog(
          "Duplicate :::::::::::${responseData.alreadyLoggedInDeviceId ?? ""}");
      if (responseData.anotherDeviceLoggedIn == true) {
        _showAlreadyLoggedInDialog(
            // ignore: use_build_context_synchronously
            context: context,
            onConfirm: () {});
        Utils.printLog(
            "Duplicate :::${responseData.anotherDeviceLoggedIn ?? ""}");
      } else {
        if (responseData.token?.isNotEmpty == true) {
          await _saveUserData(responseData);

          _navigateBasedOnRole(responseData.role, responseData.isSubscribed,
              responseData.isFirstTimeLogin, responseData.userId!);

          setState(() => _isLoading = false);
          // ignore: use_build_context_synchronously
          Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
        } else {
          // ignore: use_build_context_synchronously
          Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
        }
      }
    } catch (e) {
      Utils.printLog('Error in Login: $e');
      setState(() => _isLoading = false);
      // ignore: use_build_context_synchronously
      Utils.showToasts(e.toString(), context, ToastGravity.CENTER);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveUserData(Login response) async {
    await SharedPreferenceUtils.saveDataInSF(StringsUtil.TOKEN, response.token);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.PETROLPUMPID, response.petrolpumpId);
    ref.read(storePetrolPumpIdProvider.notifier).state =
        response.petrolpumpId ?? 0;
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERID, response.userId);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.EMAILID, response.email);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERNAME, response.name);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERROLE, response.role);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.ISSUBCRIBED, response.isSubscribed);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.ISFIRSTTIME, response.isFirstTimeLogin);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERPROFILE, response.profilePicture);
    await SharedPreferenceUtils.saveDataInSF(
        StringsUtil.USERMOBILE, response.mobileNumber);
    await SharedPreferenceUtils.saveDataInSF(
        "lastLogin", DateTime.now().toIso8601String());
  }

  void _navigateBasedOnRole(
      String? role, isSubscribed, isFirstTime, int? userId) {
    Utils.printLog('Is First Time Login $isFirstTime');
bool isinitialSetup=true;
    if (isFirstTime) {
      Utils.showAnimatedBottomDialog(
        context: context,
        header: "",
        child: FirstTimeUserCreatePassword(
          header:
              "You've successfully logged in. Now set a new password to secure your account",
          userId: userId ?? 0,
          isEdit: false,
          isSubscribed: isSubscribed,
          isFirstTime: isFirstTime,
          role: role,
        ),
      );
    } else if (role == "ADMIN" && isinitialSetup == false ) {
      NavUtil.navigateToPushScreen(context, const InitialSetupScreen());
    } else if (role == "SUPER_ADMIN") {
      NavUtil.navigateToPushScreen(context, const SuperAdminDashboardScreen());
    } else if (role == "CUSTOMER_ATTENDANT") {
      NavUtil.navigateToPushScreen(
          context, const CustomerAttendentDashboardScreen());
    } else {
      NavUtil.navigateToPushScreen(context, const DashboardScreen());
    }

    // if (isFirstTime && !isSubscribed) {
    //   Utils.showAnimatedBottomDialog(
    //     // ignore: use_build_context_synchronously
    //     context: context,
    //     header: "",
    //     child: FirstTimeUserCreatePassword(
    //       header:
    //           "You've successfully logged in. Now set a new password to secure your account",
    //       userId: userId ?? 0,
    //       isEdit: false,
    //       isSubscribed: isSubscribed,
    //       isFirstTime: isFirstTime,
    //       role: role,
    //     ),
    //   );
    // } else if (role == "ADMIN" && !isFirstTime && !isSubscribed) {
    //   NavUtil.navigateToPushScreen(context, const InitialSetupScreen());
    // } else if (role == "SUPER_ADMIN") {
    //   NavUtil.navigateToPushScreen(context, const SuperAdminDashboardScreen());
    // } else if (role == "CUSTOMER_ATTENDANT") {
    //   NavUtil.navigateToPushScreen(
    //       context, const CustomerAttendentDashboardScreen());
    // } else {
    //   NavUtil.navigateToPushScreen(context, const DashboardScreen());
    // }
  }
}
