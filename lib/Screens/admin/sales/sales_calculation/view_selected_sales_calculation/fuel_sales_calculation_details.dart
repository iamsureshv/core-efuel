import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';

class FuelSalescalculationDetails extends ConsumerStatefulWidget {
  const FuelSalescalculationDetails({super.key, required this.saleDate});
  final String saleDate;

  @override
  ConsumerState<FuelSalescalculationDetails> createState() =>
      _FuelSalescalculationDetailsState();
}

class _FuelSalescalculationDetailsState
    extends ConsumerState<FuelSalescalculationDetails>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<String> subTabs = [];
  bool _tabInit = false;
  int currentTabIndex = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      petrolPumpId = pumpId;
    });
  }

  @override
  void dispose() {
    if (_tabInit) _tabController.dispose();
    super.dispose();
  }

  void _initTabs(List<String> unitList) {
    if (!_tabInit) {
      subTabs = [...unitList, 'Closing Volume'];
      _tabController = TabController(length: subTabs.length, vsync: this);
      _tabController.addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() => currentTabIndex = _tabController.index);
        }
      });
      _tabInit = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (petrolPumpId == 0) {
      return Scaffold(
        body: Center(child: ColorLoader3()),
      );
    }

    final parsedDate = DateFormat('dd/MM/yyyy').parse(widget.saleDate);
    final formattedDate = getFormattedDate(parsedDate);
    final apiUrl =
        "efuel/salesCalculation/fuelsale?petrolPumpId=$petrolPumpId&date=$formattedDate";

    final provider =
        ref.watch(getFuelSaleDetailsProvider(jsonEncode({'partUrl': apiUrl})));

    return provider.when(
        data: (model) {
          final unitResponses =
              model.data?.dispensingUnitSalesDetailResponses ?? [];
          final closingResponses = model.data?.closingVolumeResponses ?? [];

          final unitTabs = unitResponses
              .map((e) => e.dispensingUnit)
              .whereType<String>()
              .toList();

          Future.microtask(() {
            ref.read(salesCalculationCacheProvider.notifier).setData(
                  unitTabs: unitTabs,
                  unitResponses: unitResponses,
                  closingResponses: closingResponses,
                );
          });

          _initTabs(unitTabs);

          return Scaffold(
            backgroundColor: Constant.WHITE_SECONDARY,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildTabBar(context),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      ...unitTabs.map((unit) {
                        final unitData = unitResponses.firstWhere(
                          (e) => e.dispensingUnit == unit,
                          orElse: () => DispensingUnitSalesDetailResponses(),
                        );
                        return _buildUnitTab(unitData);
                      }),
                      _buildClosingTab(closingResponses),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => Scaffold(body: Center(child: ColorLoader3())),
        error: (e, _) {
          Utils.printLog("");
          return Scaffold(
            body: Center(
              child: Text(e.toString(),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.RED_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  )),
            ),
          );
        });
  }

  Widget _buildTabBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        dragStartBehavior: DragStartBehavior.start,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TabBar(
              controller: _tabController,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              indicatorColor: Constant.GREEN_PRIMARY,
              dividerHeight: 0,
              indicatorWeight: 2.5,
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              tabs: List.generate(subTabs.length, (index) {
                final isSelected = _tabController.index == index;
                return Tab(
                  child: Text(
                    subTabs[index],
                    style: AppStyles.customTextStyle(
                      context,
                      isSelected
                          ? Constant.GREEN_PRIMARY
                          : Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      14,
                    ),
                  ),
                );
              }),
              onTap: (index) {
                setState(() {
                  _tabController.index = index;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitTab(DispensingUnitSalesDetailResponses resp) {
    final unit = resp.dispensingUnit ?? 'Unknown';
    final base64Image = resp.receiptCopy;
    final reciptFileName = resp.receiptCopyFilePath;
    final receiptDate = resp.date ?? '';
    final receiptTime = resp.time ?? '';

    final dateControllers =
        TextEditingController(text: receiptDate.isNotEmpty ? receiptDate : '');

    final timeControllers =
        TextEditingController(text: receiptTime.isNotEmpty ? receiptTime : '');

    final salesList = resp.dispensingUnitSales ?? [];

    return ListView(
      // padding: const EdgeInsets.all(12),
      children: [
        if (base64Image != null && base64Image.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12.0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: AppStyles.cardContainerDecoration(context),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Image",
                        style: AppStyles.customTextStyle(context,
                            Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (reciptFileName != null)
                      GestureDetector(
                        onTap: () async {
                          if (base64Image.isNotEmpty) {
                            NavUtil.navigateToPushScreen(
                              context,
                              ImagePreviewPage(
                                imageUrls: [base64Image],
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Image not available')),
                            );
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8.0, vertical: 5),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  reciptFileName,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                decoration: AppStyles.cardContainerDecoration(context),
                margin: const EdgeInsets.all(12.0),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: CommonDateFieldWidget(
                          header: "Date*",
                          errorText: null,
                          controller: dateControllers,
                          onTaped: (value) => {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CommonDateFieldWidget(
                          header: "Time",
                          errorText: null,
                          controller: timeControllers,
                          onTaped: (value) => {},
                          isTransparent: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        if (salesList.isEmpty)
          _errorTextWidget("No nozzle data for unit $unit.")
        else
          Container(
            decoration: AppStyles.cardContainerDecoration(context),
            margin: const EdgeInsets.all(12.0),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Sales Volume",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20)),
                  ),
                  const SizedBox(height: 10),
                  ...salesList.map((nozzle) {
                    return Column(
                      children: [
                        Column(
                          children: [
                            _buildNozzleSection(
                              dispensingUnit: unit,
                              nozzleId: nozzle.nozzleNumber?.toString() ?? '',
                              openingReading:
                                  nozzle.openingNozzleReading?.toString() ??
                                      '0.0',
                              closingReading:
                                  nozzle.closingNozzleReading?.toString() ??
                                      '0.0',
                              salesVolume: nozzle.salesVolume ?? 0.0,
                              salesAmount: nozzle.salesAmount ?? 0.0,
                              cumulativeVolume: nozzle.cumulativeVolume ?? 0.0,
                            ),
                            const DividerWidget(),
                          ],
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildClosingTab(List<ClosingVolumeResponses> closingVolumeData) {
    final rows = <Widget>[];

    for (final fuelItem in closingVolumeData) {
      final fuelType = fuelItem.fuelType ?? 'Unknown';
      final tanks = fuelItem.tankNumbers ?? [];
      final volumes = fuelItem.closingVolume ?? [];

      for (int i = 0; i < tanks.length; i++) {
        final tankNumber = tanks[i];
        final volume = (i < volumes.length) ? volumes[i] : null;

        rows.add(
          Column(
            children: [
              _buildRow(
                context,
                "$fuelType - Tank $tankNumber",
                volume?.toString() ?? "N/A",
              ),
              if (!(fuelItem == closingVolumeData.last &&
                  i == tanks.length - 1))
                const DividerWidget(),
            ],
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Column(children: rows),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                )),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(value,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNozzleSection({
    required String dispensingUnit,
    required String nozzleId,
    required String openingReading,
    required String closingReading,
    required double salesVolume,
    required double salesAmount,
    required double cumulativeVolume,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _readOnlyField("Dispensing Unit SNo*", dispensingUnit),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _readOnlyField("Nozzle*", nozzleId)),
            const SizedBox(width: 12),
            Expanded(child: _readOnlyField("Opening Reading", openingReading)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _readOnlyField("Closing Reading", closingReading)),
            const SizedBox(width: 12),
            Expanded(child: _readOnlyField("Sales Volume", "$salesVolume")),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _readOnlyField("Sales Amount", "$salesAmount")),
            SizedBox(width: Constant.CONTAINER_SIZE_12),
            Expanded(
              child: Container(),
            )
          ],
        ),
      ],
    );
  }

  Widget _readOnlyField(String label, String value) {
    return CommonTextFieldWidget(
      header: label,
      controller: TextEditingController(text: value),
      isReadOnly: true,
    );
  }

  Widget _errorTextWidget(String message) {
    return Center(
      child: Text(
        message,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  String getFormattedDate(DateTime dt) => DateFormat('dd-MM-yyyy').format(dt);
}
