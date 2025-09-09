import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_profit_and_loss_model.dart';
import 'package:efuelsoft/provider/CreateProfitAndLossProvider/create_profit_loss_provider.dart';

class ViewProfitAndLossScreen extends ConsumerStatefulWidget {
  final String selectedMonth;
  const ViewProfitAndLossScreen({super.key, required this.selectedMonth});

  @override
  ConsumerState<ViewProfitAndLossScreen> createState() =>
      _ViewProfitAndLossScreenState();
}

class _ViewProfitAndLossScreenState
    extends ConsumerState<ViewProfitAndLossScreen> {
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchPumpId();
  }

  Future<void> _fetchPumpId() async {
    final id =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) setState(() => petrolPumpId = id);
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'monthYear': widget.selectedMonth,
      'partUrl': NetworkUrl.viewProfitLossUrl,
    });

    final fuelTypes = ref.watch(viewProfitAndLossProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: _buildAppBar(context, fuelTypes),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: fuelTypes.when(
            data: (profitAndLossData) {
              final data = profitAndLossData.data;
              return data == null
                  ? _buildEmptyText(context)
                  : ViewCSOReportScreen(fuelData: data);
            },
            loading: () => Center(child: ColorLoader3()),
            error: (e, _) => _buildErrorText(context),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, AsyncValue<ViewProfitAndLossModel> fuelTypes) {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () => NavUtil.onBackPressed(context),
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: "Profit and Loss Details",
      backgroundColor: Constant.WHITE_SECONDARY,
      actions: [
        IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
          onPressed: () {
            fuelTypes.whenOrNull(data: (data) {
              ref.invalidate(getProfitAndLossByMonthProvider);
              ref.invalidate(createProfitLossFormProvider);
              NavUtil.navigateToPushScreen(
                context,
                CreatetProfitAndLossScreen(
                  profitAndLossData: data,
                  isEdit: true,
                  selectedMonth: widget.selectedMonth,
                ),
              );
            });
          },
        ),
      ],
    );
  }

  Widget _buildEmptyText(BuildContext context) {
    return Center(
      child: Text(
        "No Data Found",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildErrorText(BuildContext context) {
    return Center(
      child: Text(
        "Error loading data",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}

class ViewCSOReportScreen extends StatelessWidget {
  final Data? fuelData;
  const ViewCSOReportScreen({super.key, required this.fuelData});

  @override
  Widget build(BuildContext context) {
    final fuelInputs = fuelData?.fuelResponseForProfitLosses ?? [];
    final nonFuelInputs = fuelData?.nonFuelResponseForProfitLosses ?? [];
    final expenseInputs = fuelData?.expenseResponseForProfitLosses ?? [];

    final totalFuelRevenue = fuelData?.totalFuelRevenue ?? 0.0;
    final nonFuelRevenue = fuelData?.totalNonFuelRevenue ?? 0.0;
    final miscellaneous = fuelData?.miscellaneous ?? 0.0;
    final dealerMargin = fuelData?.dealerMargin ?? 0.0;
    final totalExpense = fuelData?.totalExpense ?? 0.0;
    final totalProfitAndLoss = fuelData?.profitAndLoss ?? 0.0;

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildCard(context, "Fuel", [
              _buildAmountRow(context, "Dealer Margin", dealerMargin),
              ...fuelInputs.map((item) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: Constant.SIZE_08),
                      Text(item.fuelType ?? '',
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_16)),
                      _buildAmountRow(
                          context, "Sales Volume", "${item.saleVolume} KL"),
                      const DividerWidget(),
                      _buildAmountRow(
                          context, "Sales Margin", item.sellerMargin),
                    ],
                  )),
            ]),
            _buildCard(context, "Non-fuel", [
              ...nonFuelInputs.asMap().entries.map((entry) {
                final item = entry.value;
                return Column(
                  children: [
                    _buildAmountRow(
                        context, item.productCategory ?? '', item.totalPrice),
                    if (entry.key != nonFuelInputs.length - 1)
                      const DividerWidget(),
                  ],
                );
              }),
            ]),
            _buildCard(context, "Miscellaneous", [
              _buildAmountRow(context, "Miscellaneous", miscellaneous),
            ]),
            _buildCard(context, "Expense", [
              ...expenseInputs.asMap().entries.map((entry) {
                final item = entry.value;
                return Column(
                  children: [
                    _buildAmountRow(
                        context, item.expenseType ?? '', item.totalAmount),
                    if (entry.key != expenseInputs.length - 1)
                      const DividerWidget(),
                  ],
                );
              }),
            ]),
            _buildCard(context, "Total", [
              _buildAmountRow(context, "Dealer Margin", dealerMargin),
              const DividerWidget(),
              _buildAmountRow(context, "Total Fuel Revenue", totalFuelRevenue),
              const DividerWidget(),
              _buildAmountRow(
                  context, "Total Non-fuel Revenue", nonFuelRevenue),
              const DividerWidget(),
              _buildAmountRow(context, "Total Expense", totalExpense),
              const DividerWidget(),
              _buildAmountRow(context, "Miscellaneous", miscellaneous),
            ]),
            SizedBox(height: Constant.CONTAINER_SIZE_70),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, totalProfitAndLoss),
    );
  }

  Widget _buildCard(BuildContext context, String title, List<Widget> children) {
    final bool isEmpty = children.isEmpty;

    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(context, title),
          SizedBox(height: Constant.SIZE_08),
          if (isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: Constant.CONTAINER_SIZE_18,
                ),
                child: Text(
                  "No $title Data Found",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              ),
            )
          else
            ...children,
        ],
      ),
    );
  }

  // Widget _buildCard(BuildContext context, String title, List<Widget> children) {
  //   return Container(
  //     margin: EdgeInsets.symmetric(
  //         horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
  //     padding: EdgeInsets.symmetric(
  //         horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_08),
  //     decoration: AppStyles.cardContainerDecoration(context),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _buildTitle(context, title),
  //         SizedBox(height: Constant.SIZE_08),
  //         ...children,
  //       ],
  //     ),
  //   );
  // }

  Widget _buildTitle(BuildContext context, String title) {
    return Text(
      title,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
        Constant.CONTAINER_SIZE_18,
      ),
    );
  }

  Widget _buildAmountRow(BuildContext context, String label, dynamic amount) {
    double? parsedAmount;

    if (amount is num) {
      parsedAmount = amount.toDouble();
    } else if (amount is String) {
      final match = RegExp(r'-?\d+(\.\d+)?').firstMatch(amount);
      if (match != null) {
        parsedAmount = double.tryParse(match.group(0)!);
      }
    }

    final isNegative = parsedAmount != null && parsedAmount < 0;
    final formatted = parsedAmount != null
        ? NumberFormat.currency(locale: 'en_IN', symbol: '₹')
            .format(parsedAmount)
        : amount.toString();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(
            formatted,
            style: AppStyles.customTextStyle(
              context,
              isNegative ? Constant.RED_PRIMARY : Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, double totalProfitAndLoss) {
    return Container(
      height: Constant.CONTAINER_SIZE_55,
      color: Constant.WHITE_PRIMARY,
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_15, vertical: Constant.SIZE_05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Profit/Loss",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_18)),
          Text("₹ ${totalProfitAndLoss.toStringAsFixed(2)}",
              style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_20)),
        ],
      ),
    );
  }
}
