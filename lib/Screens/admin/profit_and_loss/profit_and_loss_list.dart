import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/CreateProfitAndLossProvider/create_profit_loss_provider.dart';

class ProfitAndLostList extends ConsumerStatefulWidget {
  const ProfitAndLostList({super.key});

  @override
  ProfitAndLostListState createState() => ProfitAndLostListState();
}

class ProfitAndLostListState extends ConsumerState<ProfitAndLostList> {
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        petrolPumpId = pumpId;
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getProfitLossUrl,
    });

    final profitLossAsync = ref.watch(getProfitAndLossProvider(params));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getProfitAndLossProvider);
        },
        child: Scaffold(
          appBar: _buildAppBar(context),
          body: Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                Expanded(
                  child: profitLossAsync.when(
                    data: (data) =>
                        _buildMonthList(context, data.availableMonths),
                    loading: () => Center(child: ColorLoader3()),
                    error: (error, _) {
                      Utils.printLog("ERROR MESSAGE :: ${error.toString()}");
                      return _buildErrorText(
                        context,
                        error.toString(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          floatingActionButton: _buildFAB(context),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return CustomAppBar(
      leading: IconButton(
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        onPressed: () =>
            NavUtil.navigateToWithReplacement(context, const DrawerScreen()),
      ),
      title: "Profit And Loss",
      backgroundColor: Constant.WHITE_SECONDARY,
      actions: [
        IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.DOWNLOAD_IOS),
          onPressed: () => showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            isScrollControlled: true,
            builder: (context) =>
                const DateRangeBottomSheet(screenFrom: "profitAndLoss"),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthList(BuildContext context, List<String?>? months) {
    if (months == null || months.isEmpty) {
      return _buildErrorText(context, "No Data Found");
    }

    return ListView.builder(
      itemCount: months.length,
      padding: const EdgeInsets.only(top: 8, left: 5, right: 5),
      itemBuilder: (context, index) {
        final month = months[index];
        return month != null
            ? _buildMonthTile(context, month)
            : const SizedBox.shrink();
      },
    );
  }

  Widget _buildMonthTile(BuildContext context, String month) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8),
      child: GestureDetector(
        onTap: () {
          ref.invalidate(viewProfitAndLossProvider);
          NavUtil.navigateToPushScreen(
            context,
            ViewProfitAndLossScreen(selectedMonth: month),
          );
        },
        child: Container(
          decoration: AppStyles.listCardContainerDecoration(context),
          child: ListTile(
            title: Text(
              month,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorText(BuildContext context, String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {
          ref.invalidate(createProfitLossFormProvider);
          NavUtil.navigateToPushScreen(
            context,
            const CreatetProfitAndLossScreen(isEdit: false),
          );
        },
        shape: const CircleBorder(),
        child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
      ),
    );
  }
}
