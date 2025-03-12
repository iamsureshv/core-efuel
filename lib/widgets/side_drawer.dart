import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/Avtar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class DrawerScreen extends ConsumerStatefulWidget {
  const DrawerScreen({
    Key? key,
    required this.buildRef,
  }) : super(key: key);

  final WidgetRef buildRef;

  static const double drawerWidth = 290;

  @override
  ConsumerState<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends ConsumerState<DrawerScreen> {
  int apartmentId = 0;
  String imageUrl = '';
  String baseImageIssueApi = '';
  String userName = "";
  String userType = "";
  String? userEmailId;
  int userId = 0;
  String parsedRoles = '';
  var registrationState;

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _getUserProfile() async {
    final roles = await SharedPreferenceUtils.getStringValuesSF(StringsUtil.ROLE);
    final name = await SharedPreferenceUtils.getStringValuesSF("USERNAME");

    if (mounted) {
      setState(() {
        userType = roles ?? '';
        userName = name ?? "";
      });
    }
  }

  final List<DrawerOption> options = [
    DrawerOption(label: "shift", svgPath: "assets/shift_man_icon.svg"),
    DrawerOption(label: "Profile", svgPath: "assets/icons/profile.svg"),
    DrawerOption(label: "Settings", svgPath: "assets/icons/settings.svg"),
    DrawerOption(label: "Logout", svgPath: "assets/icons/logout.svg"),
  ];

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return SizedBox(
      width: width / 1.2,
      child: Drawer(
        child: Container(
          padding: EdgeInsets.fromLTRB(Constant.SIZE_10, Constant.SIZE_03, Constant.SIZE_03, Constant.SIZE_03),
          color: Constant.WHITE_PRIMARY,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    AvatarScreen(),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            userName.isNotEmpty ? userName : "Suresh Kumar",
                            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Valid until: 10/10/2025",
                            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Use ListView.builder directly without wrapping it in Expanded
              ListView.builder(
                shrinkWrap: true, // Makes ListView take only the necessary space
                itemCount: options.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    // leading: SvgPicture.asset(
                    //   options[index].svgPath,
                   
                    // ),
                    title: Column(
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset(
                      options[index].svgPath,
                   
                    ),
                            Text(
                              options[index].label,
                              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
                            ),
                          ],
                        ),
                        Divider()
                      ],
                    ),
                    onTap: () {
                      // Handle navigation or action on tap
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Model class for Drawer Option
class DrawerOption {
  final String label;
  final String svgPath;

  DrawerOption({required this.label, required this.svgPath});
}
