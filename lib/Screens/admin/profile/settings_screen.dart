import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(
            ImageAndSvgUtils.ARROW_BACKWORD_IOS,
            color: Constant.BLACK_PRIMARY,
          ),
        ),
        title: Text(
          "Settings",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        padding: EdgeInsets.all(10),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // List tiles
              SettingsTile(
                icon: ImageAndSvgUtils.NOTIFICATION_SVG,
                title: 'Notification',
                onTap: () {},
              ),
              const DividerWidget(),
              SettingsTile(
                icon: ImageAndSvgUtils.APPROVALS_ALERT_SVG,
                title: 'Approval',
                onTap: () {},
              ),
              const DividerWidget(),

              SettingsTile(
                icon: ImageAndSvgUtils.TRANSACTION_SVG,
                title: 'Transactions',
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;

  const SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SvgPicture.asset(icon),
      title: Text(
        title,
        style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
      ),
      trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
      onTap: onTap,
    );
  }
}
