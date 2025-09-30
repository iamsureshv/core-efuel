import 'package:efuelsoft/common/app_imports.dart';

class DashboardGrid extends StatelessWidget {
  final WidgetRef ref;
  const DashboardGrid({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: Constant.CONTAINER_SIZE_16,
        mainAxisSpacing: Constant.CONTAINER_SIZE_16,
        childAspectRatio: 1.2,
        children: [
          _buildGridItem(context, "Shift", ImageAndSvgUtils.PERSION_SHIFT_SVG,
              const Color(0xFFCBDBFF), const OnShiftScreen()),
          _buildGridItem(context, "Credit", ImageAndSvgUtils.CREDIT_CARD_SVG,
              const Color(0xFFFFF1CB), const CreditScreen()),
          _buildGridItem(
              context,
              "Approved Request",
              ImageAndSvgUtils.APPROVE1_SVG,
              const Color(0xFFCBEAFF),
              const ApprovedRequestList(),
              showBadge: true),
          _buildGridItem(context, "Non-fuel Sale", ImageAndSvgUtils.STORES_SVG,
              const Color(0xFFFFE1CB), const NonFuelSaleList()),
        ],
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, String title, String icon,
      Color color, Widget screen,
      {bool showBadge = false}) {
    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(context, screen),
      child: Container(
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_20)),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    icon,
                    width: Constant.CONTAINER_SIZE_38,
                    height: Constant.CONTAINER_SIZE_38,
                  ),
                  SizedBox(height: Constant.SIZE_08),
                  Text(title,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      )),
                ],
              ),
            ),
            if (showBadge)
              Positioned(
                  top: Constant.SIZE_10,
                  right: Constant.CONTAINER_SIZE_12,
                  child: CircleAvatar(
                    radius: Constant.SIZE_05,
                    backgroundColor: Constant.RED_PRIMARY,
                  )),
          ],
        ),
      ),
    );
  }
}
