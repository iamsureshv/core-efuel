import 'package:efuelsoft/common/app_imports.dart';

class DashboardGrid extends StatelessWidget {
  final WidgetRef ref;
  const DashboardGrid({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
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
            color: color, borderRadius: BorderRadius.circular(20)),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(icon, width: 38, height: 38),
                  const SizedBox(height: 8),
                  Text(title,
                      style: AppStyles.customTextStyle(
                          context, Colors.black, FontWeight.w500, 14)),
                ],
              ),
            ),
            if (showBadge)
              const Positioned(
                  top: 10,
                  right: 12,
                  child: CircleAvatar(radius: 5, backgroundColor: Colors.red)),
          ],
        ),
      ),
    );
  }
}
