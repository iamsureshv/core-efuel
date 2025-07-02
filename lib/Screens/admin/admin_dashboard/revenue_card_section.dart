import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/dotted_horizontal_line.dart';

class RevenueCard extends ConsumerWidget {
  final int petrolPumpId;
  final String selectedView;

  const RevenueCard({
    super.key,
    required this.petrolPumpId,
    required this.selectedView,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.totalFuelRevenueUrl,
    });

    // Utils.printLog("LOG : $params");

    final revenueAsync = ref.watch(getTotalRevenueProvider(params));

    return revenueAsync.when(
      data: (revenueData) {
        final revenue = revenueData.revenue;

        double totalRevenue = 0;
        double totalVolume = 0;

        if (selectedView == "Month") {
          final month = revenue?.month;
          totalRevenue = month?.totalRevenue ?? 0;
          totalVolume = month?.totalVolume ?? 0;
        } else if (selectedView == "Week") {
          final week = revenue?.week;
          totalRevenue = week?.totalRevenue ?? 0;
          totalVolume = week?.totalVolume ?? 0;
        } else {
          final today = revenue?.today;
          totalRevenue = today?.totalRevenue ?? 0;
          totalVolume = today?.totalVolume ?? 0;
        }

        final openingBalance = revenue?.todayOpeningBalance ?? 0;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "₹ Total Revenue",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_14),
                        ),
                        Text(
                          totalRevenue.toStringAsFixed(2),
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_16),
                        ),
                      ],
                    ),
                  ),
                ),
                DottedVerticalDivider(
                  height: Constant.CONTAINER_SIZE_50,
                  width: Constant.SIZE_01,
                  spacing: Constant.SIZE_07,
                  color: Constant.GREYISH_BLUE,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "⛽ Total Fuel Sales",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_14),
                      ),
                      Text(
                        "${totalVolume.toStringAsFixed(2)} KL",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: Constant.CONTAINER_SIZE_150,
                child: DottedHorizontalDivider(
                  height: Constant.SIZE_01,
                  spacing: Constant.CONTAINER_SIZE_10,
                  color: Constant.GREYISH_BLUE,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today’s Opening Balance",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                  Text(
                    "₹ ${openingBalance.toStringAsFixed(2) ?? '0.00'}",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_16),
                  ),
                ],
              ),
            ),
          ],
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("$err")),
    );
  }
}
