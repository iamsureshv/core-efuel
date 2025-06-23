import 'package:efuelsoft/Screens/CommonScreens/first_time_user_create_password.dart';
import 'package:efuelsoft/common/app_imports.dart';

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

  @override
  void initState() {
    super.initState();
    getDevice();
  }

  Future<void> getDevice() async {
    final deviceToken = await Utils.getDeviceToken();
    await SharedPreferenceUtils.deleteValueFromSF();

    setState(() {
      token = deviceToken ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        height: screenHeight,
        child: Stack(
          children: [
            _buildHeader(context, screenHeight),
            _buildLoginForm(context),
            if (_isLoading) Center(child: ColorLoader3()),
          ],
        ),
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
                horizontal: Constant.CONTAINER_SIZE_10, vertical: 20),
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
                SizedBox(height: Constant.CONTAINER_SIZE_10),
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
    return Column(
      children: [
        CommonTextFieldWidget(
          header: "Mobile Number / Email*",
          placeholder: "Enter Mobile Number / Email",
          errorText: null,
          controller: _phoneNumberController,
          onChanged: (_) {},
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_15),
        CommonTextFieldWidget(
          header: "Password*",
          placeholder: "Enter Password",
          errorText: null,
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          onChanged: (_) {},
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
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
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

      if (responseData.token?.isNotEmpty == true) {
        // if (responseData.isFirstTimeLogin!) {
        //   Utils.showAnimatedBottomDialog(
        //     // ignore: use_build_context_synchronously
        //     context: context,
        //     header: "",
        //     child: const FirstTimeUserCreatePassword(
        //       header:
        //           "You've successfully logged in. Now set a new password to secure your account",
        //     ),
        //   );
        // } else {
          await _saveUserData(responseData);

          _navigateBasedOnRole(responseData.role);
        // }

        setState(() => _isLoading = false);
        // ignore: use_build_context_synchronously
        Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
      } else {
        // ignore: use_build_context_synchronously
        Utils.showToasts(responseData.message!, context, ToastGravity.CENTER);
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
    await SharedPreferenceUtils.saveDataInSF('token', response.token);
    await SharedPreferenceUtils.saveDataInSF(
        'PETROLPUMPID', response.petrolpumpId);
    await SharedPreferenceUtils.saveDataInSF('USERID', response.userId);
    await SharedPreferenceUtils.saveDataInSF('EMAILID', response.email);
    await SharedPreferenceUtils.saveDataInSF('NAME', response.name);
    await SharedPreferenceUtils.saveDataInSF('ROLE', response.role);
    await SharedPreferenceUtils.saveDataInSF(
        'ISSUBCRIBED', response.isSubscribed);
    await SharedPreferenceUtils.saveDataInSF(
        'ISFIRSTTIME', response.isFirstTimeLogin);
    await SharedPreferenceUtils.saveDataInSF(
        'PROFILE', response.profilePicture);
  }

  void _navigateBasedOnRole(String? role) {
    if (role == "ADMIN" || role == "MANAGER") {
      NavUtil.navigateToPushScreen(context, DashboardScreen());
    } else {
      //"CUSTOMER_ATTENDANT"
      NavUtil.navigateToPushScreen(
        context,
        const CustomerAttendentDashboardScreen(),
      );
    }
  }
}

class PasswordResetSheet extends StatefulWidget {
  const PasswordResetSheet({super.key});

  @override
  State<PasswordResetSheet> createState() => _PasswordResetSheetState();
}

class _PasswordResetSheetState extends State<PasswordResetSheet> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _isPasswordVisible = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: Constant.CONTAINER_SIZE_24,
        left: Constant.CONTAINER_SIZE_24,
        right: Constant.CONTAINER_SIZE_24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You've successfully logged in. Now set a new password to secure your account",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_20),
            CommonTextFieldWidget(
              header: "Enter Password",
              placeholder: "Enter Password",
              errorText: null,
              controller: _passwordController,
              obscureText: !_obscurePassword,
              onChanged: (_) {},
              onToggleObscureText: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              isPasswordField: true,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            CommonTextFieldWidget(
              header: "Confirm Password",
              placeholder: "Repeat Password Again",
              errorText: null,
              controller: _confirmPasswordController,
              obscureText: !_isPasswordVisible,
              onChanged: (_) {},
              onToggleObscureText: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              isPasswordField: true,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
            SizedBox(
              width: double.infinity,
              height: Constant.CONTAINER_SIZE_50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      Constant.CONTAINER_SIZE_10,
                    ),
                  ),
                ),
                onPressed: () {
                  NavUtil.navigateToPushScreen(
                      context, const InitialSetupScreen());
                },
                child: Text(
                  StringsUtil.SUBMIT_TEXT,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_24),
          ],
        ),
      ),
    );
  }
}
//359
