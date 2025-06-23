import 'package:efuelsoft/common/app_imports.dart';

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
  bool isTabControllerInitialized = false;
  int currentTabIndex = 0;

  @override
  void dispose() {
    if (isTabControllerInitialized) _tabController.dispose();
    super.dispose();
  }

  void _initializeTabController(List<String> tabs) {
    if (!isTabControllerInitialized) {
      subTabs = [...tabs, 'Closing Volume'];
      _tabController = TabController(length: subTabs.length, vsync: this);
      _tabController.addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() => currentTabIndex = _tabController.index);
        }
      });
      isTabControllerInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl': "efuel/salesCalculation/dispensing-units?petrolPumpId=2",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return dispensingUnitList.when(
      data: (response) {
        final data = response.data ?? [];
        if (data.isEmpty) {
          return Scaffold(
            body: _errorTextWidget("No dispensing units found."),
          );
        }

        _initializeTabController(data);

        return Scaffold(
          body: Container(
            color:Constant.WHITE_SECONDARY,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTabBar(context),
                const SizedBox(height: 10),
                Expanded(child: _buildTabBarViews()),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(body: Center(child: ColorLoader3())),
      error: (err, _) => Scaffold(
        body: _errorTextWidget(err.toString()),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return SingleChildScrollView(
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
            tabs: subTabs.map((tab) {
              final isSelected = subTabs.indexOf(tab) == currentTabIndex;
              return Tab(
                child: Text(
                  tab,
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
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBarViews() {
    return TabBarView(
      controller: _tabController,
      children: List.generate(subTabs.length, (index) {
        if (index != currentTabIndex) {
          // Just show a placeholder for unselected tabs
          return const SizedBox();
        }

        final tab = subTabs[index];
        final inputDate = DateFormat('dd/MM/yyyy').parse(widget.saleDate);

        final baseUrl =
            "efuel/salesCalculation/fuelsale?petrolPumpId=2&date=${getFormattedDate(inputDate)}";
        final url = tab == 'Closing Volume'
            ? "$baseUrl&filter=closing"
            : "$baseUrl&dispensingUnit=$tab";

        final params = jsonEncode({'partUrl': url});
        final data = ref.watch(getFuelSaleDetailsProvider(params));

        return tab == 'Closing Volume'
            ? _buildClosingVolumeTab(data)
            : _buildSalesVolume(data);
      }),
    );
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  Widget _buildSalesVolume(AsyncValue<ViewFuelSalesCalcualtionModel> data) {
    return data.when(
      data: (model) {
        final sales = model.data?.sales ?? [];

        if (sales.isEmpty) {
          return _errorTextWidget("No nozzle data available.");
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: sales.length,
          itemBuilder: (context, index) {
            final item = sales[index];
            return Column(
              children: [
                _buildNozzleSection(
                  nozzleId: item.nozzleId?.toString() ?? "",
                  closingNozzleReading: item.closingNozzleReading.toString(),
                  openingNozzleReading: item.openingNozzleReading.toString(),
                  salesVolume: item.salesVolume ?? 0,
                  salesAmount: item.salesAmount ?? 0,
                  cumulativeVolume: item.cumulativeVolume ?? 0,
                  dispensingUnit: model.data?.dispensingUnitNo ?? "",
                ),
                const Divider(height: 30),
              ],
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => _errorTextWidget(err.toString()),
    );
  }

  Widget _buildNozzleSection({
    required String nozzleId,
    required String closingNozzleReading,
    required String openingNozzleReading,
    required double salesVolume,
    required double salesAmount,
    required double cumulativeVolume,
    required String dispensingUnit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _readOnlyField("Dispensing Unit SNo*", dispensingUnit),
        Row(
          children: [
            Expanded(child: _readOnlyField("Nozzle*", nozzleId)),
            const SizedBox(width: 12),
            Expanded(
                child: _readOnlyField(
                    "Opening Nozzle Reading", openingNozzleReading)),
          ],
        ),
        Row(
          children: [
            Expanded(
                child: _readOnlyField(
                    "Closing Nozzle Reading*", closingNozzleReading)),
            const SizedBox(width: 12),
            Expanded(
                child: _readOnlyField(
                    "Calculated Sales Volume", salesVolume.toString())),
          ],
        ),
        Row(
          children: [
            Expanded(
                child: _readOnlyField("Sales Amount", salesAmount.toString())),
            const SizedBox(width: 12),
            Expanded(
                child: _readOnlyField(
                    "Cumulative Volume", cumulativeVolume.toString())),
          ],
        ),
      ],
    );
  }

  Widget _readOnlyField(String header, String value) {
    return CommonTextFieldWidget(
      header: header,
      controller: TextEditingController(text: value),
      isReadOnly: true,
    );
  }

  Widget _buildClosingVolumeTab(
      AsyncValue<ViewFuelSalesCalcualtionModel> data) {
    return data.when(
      data: (model) {
        final sales = model.data?.sales ?? [];
        if (sales.isEmpty) {
          return _errorTextWidget("No closing volume data.");
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: sales.length,
          itemBuilder: (context, index) {
            final item = sales[index];
            return Column(
              children: [
                _buildNozzleSection(
                  nozzleId: item.nozzleId?.toString() ?? "",
                  closingNozzleReading: item.closingNozzleReading.toString(),
                  openingNozzleReading: item.openingNozzleReading.toString(),
                  salesVolume: item.salesVolume ?? 0,
                  salesAmount: item.salesAmount ?? 0,
                  cumulativeVolume: item.cumulativeVolume ?? 0,
                  dispensingUnit: model.data?.dispensingUnitNo ?? "",
                ),
                const Divider(height: 30),
              ],
            );
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, _) => _errorTextWidget("$err"),
    );
  }

  Widget _errorTextWidget(String msg) {
    return Center(
      child: Text(
        msg,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }
}
