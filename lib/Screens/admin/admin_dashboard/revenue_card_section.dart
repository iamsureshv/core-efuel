import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/dotted_horizontal_line.dart';

class RevenueCard extends ConsumerWidget {
  final int petrolPumpId;
  final String selectedView;
  final BoxConstraints constraints;

  const RevenueCard({
    super.key,
    required this.petrolPumpId,
    required this.selectedView,
    required this.constraints,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenHeight = constraints.maxHeight;
    final screenWidth = constraints.maxWidth;

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.totalFuelRevenueUrl,
    });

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

        final openingBalance =
            Utils.formatAmountWithComma(revenue?.todayOpeningBalance) ?? 0;

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(getTotalRevenueProvider);
          },
          // onRefresh: () {
          //   return ref.refresh(getTotalRevenueProvider(params).future);
          // },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenHeight * 0.015,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly, // distribute nicely
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                ImageAndSvgUtils.RUPEE_SVG,
                                height: screenHeight * 0.015,
                                width: screenHeight * 0.015,
                              ),
                              Text(
                                "  Total Revenue",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_SECONDARY,
                                  Constant.FONT_WEIGHT_500,
                                  screenWidth * 0.035,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.005),
                          Text(
                            totalRevenue.toStringAsFixed(2),
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              screenWidth * 0.045,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    DottedVerticalDivider(
                      height: screenHeight * 0.07,
                      width: screenWidth * 0.002,
                      spacing: screenHeight * 0.009,
                      color: Constant.GREYISH_BLUE,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            "⛽ Total Fuel Sales",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_SECONDARY,
                              Constant.FONT_WEIGHT_500,
                              screenWidth * 0.035,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.005),
                          Text(
                            "${totalVolume.toStringAsFixed(2)} KL",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              screenWidth * 0.045,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: screenWidth * 0.4,
                    child: DottedHorizontalDivider(
                      height: screenHeight * 0.002,
                      spacing: screenWidth * 0.025,
                      color: Constant.GREYISH_BLUE,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Today’s Opening Balance",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          screenWidth * 0.035,
                        ),
                      ),
                      Text(
                        "₹ $openingBalance",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          screenWidth * 0.04,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("$err")),
    );
  }
}
