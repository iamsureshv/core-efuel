import 'package:efuelsoft/Screens/admin/profit_and_loss/create_profit_and_loss.dart';
import 'package:efuelsoft/Screens/admin/profit_and_loss/view_profit_and_loss.dart';
import 'package:efuelsoft/common/app_imports.dart';

class ProfitAndLostList extends ConsumerStatefulWidget {
  const ProfitAndLostList({super.key});

  ProfitAndLostListState createState() => ProfitAndLostListState();
}

class ProfitAndLostListState extends ConsumerState<ProfitAndLostList> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getProfitLossUrl,
    });

    final nonFuelSaleDetails = ref.watch(getProfitAndLossProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () {
            NavUtil.navigateToWithReplacement(context, const DashboardScreen());
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Profit And Loss",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                isScrollControlled: true,
                builder: (context) =>
                    const DateRangeBottomSheet(screenFrom: "profitAndLoss"),
              );
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          children: [
            Expanded(
              child: nonFuelSaleDetails.when(
                data: (data) {
                  debugPrint("Audit Report data: $data");

                  if (data.availableMonths == null) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_18),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: data.availableMonths!.length,
                    padding: EdgeInsets.only(
                        top: Constant.SIZE_08, left: 5, right: 5),
                    itemBuilder: (context, monthIndex) {
                      final month = data.availableMonths![monthIndex];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 4.0, horizontal: Constant.SIZE_08),
                            child: GestureDetector(
                              onTap: () {
                                ref.invalidate(viewProfitAndLossProvider);
                                NavUtil.navigateToPushScreen(
                                    context,
                                    ViewProfitAndLossScreen(
                                        selectedMonth: month));
                              },
                              child: Container(
                                decoration:
                                    AppStyles.listCardContainerDecoration(
                                        context),
                                child: ListTile(
                                  title: Text(
                                    month ?? "",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                  trailing: SvgPicture.asset(
                                      ImageAndSvgUtils.ARROW_FORWARD_IOS),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
        child: FloatingActionButton(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          onPressed: () {
            // ref.invalidate(selectedImageProvider);
            // ref.invalidate(fuelListProvider);
            NavUtil.navigateToPushScreen(
              context,
              const CreatetProfitAndLossScreen(
                isEdit: false,
                // isSelected: StockTab.fuel,
              ),
            );
          },
          shape: const CircleBorder(),
          child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
        ),
      ),
    );
  }
}
