import 'package:efuelsoft/common/app_imports.dart';

class ViewDailySalesRegister extends ConsumerStatefulWidget {
  const ViewDailySalesRegister({super.key, required this.salesDate});

  final String salesDate;

  @override
  ConsumerState<ViewDailySalesRegister> createState() =>
      _ViewDailySalesRegisterState();
}

class _ViewDailySalesRegisterState
    extends ConsumerState<ViewDailySalesRegister> {
  int selectedTabIndex = 0;
  int loginUserId = 0;
  int petrolPumpId = 0;

  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateFormat("dd/MM/yyyy").parse(date);
      return DateFormat("dd-MM-yyyy").format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      "petrolPumpId": petrolPumpId,
      "saleDate": _formatDate(widget.salesDate),
      "partUrl": NetworkUrl.viewDsrUrl,
    });

    final nonFuelSaleDetailsAsync =
        ref.watch(viewDailyRegisterProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        title: "Daily Sales Register Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              nonFuelSaleDetailsAsync.whenOrNull(data: (data) {
                if (data.isNotEmpty) {
                  NavUtil.navigateToPushScreen(
                    context,
                    CreateDailySalesRegister(isEdit: true, report: data),
                  );
                }
              });
            },
          )
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: nonFuelSaleDetailsAsync.when(
          data: (data) => _buildSalesRegisterContent(context, data),
          loading: () => const Center(child: ColorLoader3()),
          error: (e, _) => Center(child: Text("$e")),
        ),
      ),
    );
  }

  Widget _buildSalesRegisterContent(BuildContext context, List<dynamic> data) {
    final grouped = <String, List<Map<String, dynamic>>>{};

    for (var report in data) {
      for (var fuel in report.fuelTypes ?? []) {
        grouped.putIfAbsent(fuel.group, () => []).add({
          "id": report.id,
          "saleDate": report.saleDate,
          "createdBy": report.createdBy,
          "dailySalesReport": report.dailySalesReport,
          ...fuel.toJson(),
        });
      }
    }

    final groupKeys = grouped.keys.toList();

    return Column(
      children: [
        _buildHeader(grouped[groupKeys[selectedTabIndex]] ?? [], context),
        _buildTabs(groupKeys),
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
            children: grouped[groupKeys[selectedTabIndex]]!
                .map((item) => _buildTabContent(item, context))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(List<Map<String, dynamic>> items, BuildContext context) {
    final item = items.first;
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Utils.toSlashDateFormat(item['saleDate'] ?? ''),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_24,
                ),
              ),
              Text(
                item['createdBy'] ?? '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            ],
          ),
          // Right-aligned "View Photo" button
          TextButton(
            onPressed: () {
              final base64String = item["dailySalesReport"];
              if (base64String != null) {
                NavUtil.navigateToPushScreen(
                    context, ImagePreviewPage(imageUrls: [base64String]));
              } else {
                Utils.showToasts(
                  "No photo available",
                  context,
                  ToastGravity.CENTER,
                );
              }
            },
            child: Text(
              "View Photo",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(List<String> groupKeys) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: groupKeys.length,
        itemBuilder: (context, index) {
          final isSelected = selectedTabIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTabIndex = index),
            child: Container(
              margin: EdgeInsets.symmetric(
                  horizontal: Constant.SIZE_05, vertical: Constant.SIZE_06),
              padding: EdgeInsets.symmetric(
                  horizontal: Constant.CONTAINER_SIZE_13,
                  vertical: Constant.SIZE_08),
              decoration: BoxDecoration(
                color:
                    isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
                border: Border.all(
                  color: Constant.GREYISH_BLUE,
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Text(
                  groupKeys[index],
                  style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.WHITE_PRIMARY
                          : Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent(Map<String, dynamic> item, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item['dipLists'] != null) _buildDipList(item['dipLists'], context),
        SizedBox(height: Constant.SIZE_08),
        if (item['stockList'] != null)
          _buildStockList(item['stockList'], context),
        SizedBox(height: Constant.SIZE_08),
        if (item['meterList'] != null)
          _buildMeterList(item['meterList'], context),
        SizedBox(height: Constant.SIZE_08),
        if (item['salesList'] != null)
          _buildSalesList(item['salesList'], context),
        SizedBox(height: Constant.SIZE_08),
      ],
    );
  }

  Widget _buildDipList(List dipLists, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Dip Details",
      children: dipLists.map<Widget>((dip) {
        return Column(
          children: [
            _buildKeyValueRow("Dip", dip['dip'].toString(), context),
            const DividerWidget(),
            _buildKeyValueRow("Water Dip", dip['waterDip'].toString(), context),
            const DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildSalesList(List salesList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Sales Details",
      children: salesList.map<Widget>((sale) {
        return Column(
          children: [
            _buildKeyValueRow("Testing Quantity",
                sale['testingQuantity'].toString(), context),
            const DividerWidget(),
            _buildKeyValueRow("Sales", sale['todaysSales'].toString(), context),
            const DividerWidget(),
            _buildKeyValueRow("Cumulative Sales",
                sale['cumulativeSales'].toString(), context),
            const DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMeterList(List meterList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Meter Details",
      children: meterList.map<Widget>((meter) {
        final dispensingUnitSNo = meter['dispensingUnitSNo'] ?? 'N/A';
        final nozzles = meter['nozzles'] as List<dynamic>? ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildKeyValueRow(
                "Dispensing Unit SNo", dispensingUnitSNo.toString(), context),
            const DividerWidget(),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: nozzles.length,
              itemBuilder: (context, index) {
                final nozzle = nozzles[index];
                final nozzleNumber = nozzle['nozzle']?['nozzleNumber'] ?? 'N/A';
                final fuelType = nozzle['nozzle']?['fuelType'] ?? 'N/A';
                final openingReading =
                    nozzle['openingReading']?.toString() ?? 'N/A';
                final closingReading =
                    nozzle['closingReading']?.toString() ?? 'N/A';
                final saleVolume = nozzle['saleVolume']?.toString() ?? 'N/A';
                final saleAmount = nozzle['saleAmount']?.toString() ?? 'N/A';

                return Padding(
                  padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildKeyValueRow(
                          "Nozzle", nozzleNumber.toString(), context),
                      const DividerWidget(),
                      _buildKeyValueRow(
                          "Fuel Type", fuelType.toString(), context),
                      const DividerWidget(),
                      _buildKeyValueRow("Opening Reading",
                          openingReading.toString(), context),
                      const DividerWidget(),
                      _buildKeyValueRow("Closing Reading",
                          closingReading.toString(), context),
                      const DividerWidget(),
                      _buildKeyValueRow(
                          "Sale Volume", saleVolume.toString(), context),
                      const DividerWidget(),
                      _buildKeyValueRow(
                          "Sale Amount", saleAmount.toString(), context),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildStockList(List salesList, BuildContext context) {
    return _buildCardSection(
      context: context,
      title: "Stock Details",
      children: salesList.map<Widget>((sale) {
        return Column(
          children: [
            SizedBox(height: Constant.SIZE_05),
            _buildKeyValueRow("Tank ${sale['tankNumber']}", "", context,
                isHighlight: true),
            SizedBox(height: Constant.SIZE_05),
            _buildKeyValueRow(
                "Opening Stock", sale['openingStock'].toString(), context),
            const DividerWidget(),
            _buildKeyValueRow("Receipt", sale['receipt'].toString(), context),
            const DividerWidget(),
            _buildKeyValueRow(
                "Total Stock", sale['totalStock'].toString(), context),
            const DividerWidget(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildCardSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: AppStyles.cardContainerDecoration(context),
      padding: EdgeInsets.all(Constant.SIZE_08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          SizedBox(height: Constant.SIZE_10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String key, String value, BuildContext context,
      {isHighlight = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            key,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              isHighlight ? Constant.FONT_WEIGHT_600 : Constant.FONT_WEIGHT_400,
              isHighlight
                  ? Constant.CONTAINER_SIZE_18
                  : Constant.CONTAINER_SIZE_14,
            ),
          ),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: Text(
              value,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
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
