import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_stock_variation_model.dart';

class ViewStockVariationDetails extends ConsumerStatefulWidget {
  const ViewStockVariationDetails({super.key, required this.salesDate});

  final String salesDate;

  @override
  ConsumerState<ViewStockVariationDetails> createState() =>
      _ViewStockVariationDetailsState();
}

class _ViewStockVariationDetailsState
    extends ConsumerState<ViewStockVariationDetails> {
  int selectedTabIndex = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    _isInitialized = true;
    setState(() {});
  }

  String _formatDate(String date) {
    try {
      final parsedDate = DateFormat("dd/MM/yyyy").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      "petrolPumpId": petrolPumpId,
      "saleDate": _formatDate(widget.salesDate),
      "partUrl": NetworkUrl.getStockVariationUrl,
    });

    final stockVariationAsync = ref.watch(viewStockVariationProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Stock Variations Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: stockVariationAsync.when(
          data: (data) {
            final fuelDataList = data.data ?? [];
            if (fuelDataList.isEmpty) {
              return Utils.buildErrorMessage(
                  context, StringsUtil.NO_DATA_AVAILABLE);
            }
            return _buildCustomTabContent(context, fuelDataList);
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (e, _) => Center(child: Text("$e")),
        ),
      ),
    );
  }

  Widget _buildCustomTabContent(BuildContext context, List<Data> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_16),
          child: Text(
            widget.salesDate,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
        ),
        // Tab Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
              horizontal: Constant.SIZE_08,
              vertical: Constant.CONTAINER_SIZE_10),
          child: Row(
            children: List.generate(data.length, (index) {
              final isSelected = index == selectedTabIndex;
              return GestureDetector(
                onTap: () => setState(() => selectedTabIndex = index),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_06),
                  padding: EdgeInsets.symmetric(
                      horizontal: Constant.CONTAINER_SIZE_14,
                      vertical: Constant.SIZE_08),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Constant.BLACK_PRIMARY
                        : Constant.transparent,
                    borderRadius: BorderRadius.circular(Constant.SIZE_10),
                    border: Border.all(
                        color: Constant.GREYISH_BLUE, width: Constant.SIZE_005),
                  ),
                  child: Text(
                    data[index].fuelType ?? '',
                    style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.WHITE_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        // Content
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
            child: ListView(
              children: [
                _buildDataSection(
                  context,
                  title: "Opening Details",
                  children: data[selectedTabIndex]
                          .fuelOpeningDetails
                          ?.map(_buildOpeningDetail)
                          .toList() ??
                      [const Center(child: Text("No opening details"))],
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildDataSection(
                  context,
                  title: "Closing & Variation Details",
                  children: data[selectedTabIndex]
                          .closingAndVariationDetails
                          ?.map(_buildClosingDetail)
                          .toList() ??
                      [const Center(child: Text("No closing details"))],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      padding: EdgeInsets.only(bottom: Constant.SIZE_08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionTitle(title),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildOpeningDetail(FuelOpeningDetails detail) {
    return ListTile(
      title: Text(
        "Tank ${detail.tankNo ?? '-'}",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKeyValueRow("Opening Volume", detail.openingVolume?.toString()),
          const DividerWidget(),
          _buildKeyValueRow("Receipt", detail.receipt?.toString()),
          const DividerWidget(),
          _buildKeyValueRow("Total Stock", detail.totalStock?.toString()),
        ],
      ),
    );
  }

  Widget _buildClosingDetail(ClosingAndVariationDetails detail) {
    return ListTile(
      title: Text(
        "Tank ${detail.tankNo ?? '-'}",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKeyValueRow("Closing Volume", detail.closingVolume?.toString()),
          const DividerWidget(),
          _buildKeyValueRow(
            "Variation",
            detail.variation?.toString(),
            isVariation: (detail.variation ?? 0) < 0,
          )
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String? value,
      {bool isVariation = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: Text(
              value ?? '-',
              style: AppStyles.customTextStyle(
                context,
                (isVariation) ? Constant.RED_PRIMARY : Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
