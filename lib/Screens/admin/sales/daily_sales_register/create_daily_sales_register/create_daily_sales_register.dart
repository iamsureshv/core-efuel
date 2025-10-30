import 'package:efuelsoft/common/app_imports.dart' hide MeterReading;
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';

class CreateDailySalesRegister extends ConsumerStatefulWidget {
  const CreateDailySalesRegister(
      {super.key, required this.isEdit, this.report, this.salesDate});

  final bool isEdit;
  final List<ViewDailySalesRegisterModel>? report;
  final String? salesDate;

  @override
  ConsumerState<CreateDailySalesRegister> createState() =>
      _CreateDailySalesRegisterState();
}

class ControllerRegistry {
  final Map<String, Map<int, TextEditingController>> _mapInt = {};
  final Map<String, Map<String, TextEditingController>> _mapStr = {};

  final Set<TextEditingController> _receiptListeners = {};

  TextEditingController _create() => TextEditingController();

  TextEditingController getIntController(String group, int key) {
    final m = _mapInt.putIfAbsent(group, () => {});
    return m.putIfAbsent(key, () => _create());
  }

  TextEditingController getStrController(String group, String key) {
    final m = _mapStr.putIfAbsent(group, () => {});
    return m.putIfAbsent(key, () => _create());
  }

  void attachReceiptTotalListener({
    required String group,
    required int tank,
    required void Function(double? receipt, double opening) onComputeTotal,
  }) {
    final receiptController = getIntController(group, tank);
    if (_receiptListeners.contains(receiptController)) return;

    void listener() {
      final receipt = double.tryParse(receiptController.text);
      final openingTxt = getIntController(group, tank).text;
      final opening = double.tryParse(openingTxt) ?? 0.0;
      onComputeTotal(receipt, opening);
    }

    receiptController.addListener(listener);
    _receiptListeners.add(receiptController);
  }

  void disposeAll() {
    for (final m in _mapInt.values) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    for (final m in _mapStr.values) {
      for (final c in m.values) {
        c.dispose();
      }
    }
    _mapInt.clear();
    _mapStr.clear();
    _receiptListeners.clear();
  }
}

class _CreateDailySalesRegisterState
    extends ConsumerState<CreateDailySalesRegister> {
  final ControllerRegistry _controllers = ControllerRegistry();

  int loginUserId = 0;
  int petrolPumpId = 0;

  String createdDate = '';
  String selectedTabName = 'MS';
  int selectedTabIndex = 0;
  List<String> fuelTypes = [];

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();

    if (widget.isEdit && widget.report != null && widget.report!.isNotEmpty) {
      final reports = widget.report!;
      for (final r in reports) {
        _prefillControllersFromSalesData(r);
      }
      createdDate = reports.first.saleDate ?? '';

      // store images (if present)
      for (final report in reports) {
        final base64Data = report.dailySalesReport;
        final fuelList = report.fuelTypes;
        if (base64Data != null && base64Data.isNotEmpty && fuelList != null) {
          for (final fuel in fuelList) {
            final fuelTypeName = fuel.group;
            if ((fuelTypeName ?? '').isNotEmpty) {
              _storeImageFromBase64(base64Data, fuelTypeName!);
            }
          }
        }
      }
    } else {
      createdDate = widget.salesDate ?? '';
    }
  }

  @override
  void dispose() {
    _controllers.disposeAll();
    super.dispose();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) {
      setState(() {
        loginUserId = userId;
        petrolPumpId = pumpId;
      });
    }
  }

  String _formatApiDate() {
    if (createdDate.isEmpty) return '';
    try {
      final parsed = DateFormat('dd/MM/yyyy').parse(createdDate);
      final yesterday = parsed.subtract(const Duration(days: 1));
      return DateFormat('dd-MM-yyyy').format(yesterday);
    } catch (e) {
      Utils.printLog('Date parsing failed: $e');
      return createdDate;
    }
  }

  Future<void> _storeImageFromBase64(String base64Data, String fuelType) async {
    try {
      final bytes = base64Decode(base64Data);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fuelType.jpg');
      await file.writeAsBytes(bytes);
      ref.read(fuelTypeImageProvider.notifier).setImage(fuelType, file);
    } catch (e) {
      Utils.printLog('Error decoding base64 image: $e');
    }
  }

  void _prefillControllersFromSalesData(ViewDailySalesRegisterModel data) {
    for (final entry in data.fuelTypes ?? []) {
      final fuelType = entry.group ?? '';

      for (final dip in entry.dipLists ?? []) {
        final tankNumber = dip.tankNumber ?? 0;
        _controllers.getIntController(fuelType, tankNumber).text =
            dip.dip?.toString() ?? '';
        _controllers.getIntController(fuelType + '_water', tankNumber).text =
            dip.waterDip?.toString() ?? '';
      }

      for (final stock in entry.stockList ?? []) {
        final tankNumber = stock.tankNumber ?? 0;
        _controllers.getIntController(fuelType + '_opening', tankNumber).text =
            stock.openingStock?.toString() ?? '';
        final receiptCtrl =
            _controllers.getIntController(fuelType + '_receipt', tankNumber);
        receiptCtrl.text = stock.receipt?.toString() ?? '';
        _controllers.getIntController(fuelType + '_total', tankNumber).text =
            stock.closingStock?.toString() ?? '';

        // attach total listener only once per receipt controller
        _controllers.attachReceiptTotalListener(
          group: fuelType + '_receipt',
          tank: tankNumber,
          onComputeTotal: (receipt, opening) {
            final totalCtrl =
                _controllers.getIntController(fuelType + '_total', tankNumber);
            if (receipt != null) {
              totalCtrl.text = (opening + receipt).toStringAsFixed(2);
            } else {
              totalCtrl.text = '';
            }
          },
        );
      }

      for (final sales in entry.salesList ?? []) {
        final tankNumber = sales.tankNumber ?? 0;

        _controllers.getIntController(fuelType + '_today', tankNumber).text =
            sales.todaysSales?.toString() ?? '';
        _controllers.getIntController(fuelType + '_testing', tankNumber).text =
            sales.testingQuantity?.toString() ?? '';
        _controllers
            .getIntController(fuelType + '_yesterday', tankNumber)
            .text = sales.yesterdaysSales?.toString() ?? '';
        _controllers
            .getIntController(fuelType + '_cumulative', tankNumber)
            .text = sales.cumulativeSales?.toString() ?? '';
      }
    }
  }

  void _updateSalesForSelectedTab() {
    final tab = selectedTabName;
    final dipMap = _collectDipDetails(tab);
    final stockMap = _collectStockDetails(tab);
    final salesMap = _collectSalesDetails(tab);

    ref.read(fuelDipProvider.notifier).replaceSalesEntry(
          fuelType: tab,
          newDipList: dipMap,
          newStockList: stockMap,
          newSalesList: salesMap,
        );
  }

  List<DipDetails> _collectDipDetails(String tab) {
    final entries = _controllers._mapInt[tab] ?? {};
    return entries.entries.map((e) {
      final tank = e.key;
      final dip = double.tryParse(e.value.text) ?? 0.0;
      final water = double.tryParse(
              _controllers.getIntController('${tab}_water', tank).text) ??
          0.0;
      return DipDetails(tankNumber: tank, dip: dip, waterDip: water);
    }).toList();
  }

  List<StockDetails> _collectStockDetails(String tab) {
    final openingMap = _controllers._mapInt['${tab}_opening'] ?? {};
    return openingMap.entries.map((e) {
      final tank = e.key;
      final opening = double.tryParse(e.value.text) ?? 0.0;
      final receipt = double.tryParse(
              _controllers.getIntController('${tab}_receipt', tank).text) ??
          0.0;
      final total = double.tryParse(
              _controllers.getIntController('${tab}_total', tank).text) ??
          0.0;
      return StockDetails(
        tankNumber: tank,
        openingStock: opening,
        receipt: receipt,
        currentStock: total,
        id: 2,
        petrolPumpId: 2,
      );
    }).toList();
  }

  List<SalesDetails> _collectSalesDetails(String tab) {
    final yesterdayMap = _controllers._mapInt['${tab}_yesterday'] ?? {};
    return yesterdayMap.entries.map((e) {
      final tank = e.key;
      final yesterday = double.tryParse(e.value.text) ?? 0.0;
      final today = double.tryParse(
              _controllers.getIntController('${tab}_today', tank).text) ??
          0.0;
      final testing = double.tryParse(
              _controllers.getIntController('${tab}_testing', tank).text) ??
          0.0;
      final cumulative = double.tryParse(
              _controllers.getIntController('${tab}_cumulative', tank).text) ??
          0.0;
      return SalesDetails(
        tankNumber: tank,
        testingQuantity: testing,
        yesterdaySales: yesterday,
        todaysSales: today,
        cumulativeSales: cumulative,
      );
    }).toList();
  }

  Future<void> _takePicture(String fuelType) async {
    FocusScope.of(context).unfocus();
    final imagePicker = ImagePicker();
    await Utils.takePicture(context, imagePicker, (croppedImage) {
      ref
          .read(fuelTypeImageProvider.notifier)
          .setImage(fuelType, File(croppedImage.path));
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getAllSalesCalculationDetailsUrl,
      'yesterDayDate': _formatApiDate(),
    });

    final selectedImage = ref.watch(fuelTypeImageProvider)[selectedTabName];
    final getSalesRegisterData =
        ref.watch(getAllDailySalesRegisterProvider(params));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit
            ? 'Edit Daily Sales Register'
            : 'Create Daily Sales Register',
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            getSalesRegisterData.when(
              data: (salesData) {
                final fuels = salesData.fuels ?? [];
                if (fuels.isNotEmpty) {
                  fuelTypes = fuels
                      .map((e) => e.fuelType ?? '')
                      .where((s) => s.isNotEmpty)
                      .toList();
                  fuelTypes.sort((a, b) {
                    if (a == 'MS') return -1;
                    if (b == 'MS') return 1;
                    return a.compareTo(b);
                  });

                  if (!fuelTypes.contains(selectedTabName)) {
                    selectedTabIndex = 0;
                    selectedTabName =
                        fuelTypes.isNotEmpty ? fuelTypes[0] : selectedTabName;
                  }
                }

                final selectedFuel = fuels.firstWhere(
                    (f) => f.fuelType == selectedTabName,
                    orElse: () => Fuels());
                final tankAndStock = selectedFuel.tankAndStock ?? [];
                final meterReading = selectedFuel.meterReading ?? [];
                final yesterdaySale = selectedFuel.yesterdaySale ?? [];

                return SingleChildScrollView(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FuelTabButtons(
                        fuelTabs: fuelTypes,
                        selectedTabIndex: selectedTabIndex,
                        onTabSelected: (index) {
                          setState(() {
                            selectedTabIndex = index;
                            selectedTabName = fuelTypes[index];
                          });
                        },
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_16),
                      DipDetailsSection(
                        data: tankAndStock,
                        selectedTabName: selectedTabName,
                        controllers: _controllers,
                        onChanged: _updateSalesForSelectedTab,
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_16),
                      MeterReadingSection(
                        data: meterReading,
                        controllers: _controllers,
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_16),
                      SalesCalculationSection(
                        data: yesterdaySale,
                        selectedTabName: selectedTabName,
                        controllers: _controllers,
                        onChanged: _updateSalesForSelectedTab,
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_16),
                      _buildImageCard(selectedImage),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Text(
                  '$err',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildImageCard(File? selectedImage) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Image',
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          DottedBoxCaptureButton(
            onPressed: () => _takePicture(selectedTabName),
            title: 'Capture and upload physical daily sales report',
            buttonText: 'Capture Receipt',
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          if (selectedImage != null)
            GestureDetector(
              onTap: () => NavUtil.navigateToPushScreen(
                  context, ImagePreviewPage(imageUrls: [selectedImage])),
              child: Container(
                padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12)),
                child: Row(
                  children: [
                    SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                    SizedBox(width: Constant.SIZE_10),
                    Expanded(
                        child: Text(selectedImage.path.split('/').last,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14))),
                    Utils.buildPopupMenu(
                        context: context,
                        onRemove: () => ref.invalidate(selectedImageProvider)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Constant.SIZE_00),
      color: Constant.WHITE_PRIMARY,
      height: Constant.CONTAINER_SIZE_50,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_15, vertical: Constant.SIZE_05),
        child: ElevatedButton(
          onPressed: _onContinuePressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            foregroundColor: Constant.WHITE_PRIMARY,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10)),
            padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
          ),
          child: Text('Continue',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        ),
      ),
    );
  }

  Future<void> _onContinuePressed() async {
    final dips = ref.watch(fuelDipProvider);
    final images = ref.read(fuelTypeImageProvider);
    final List<SalesEntry> salesEntries = [];

    for (final fuel in dips) {
      final dipEmpty = (fuel.dipDetails == null || fuel.dipDetails.isEmpty);
      final stockEmpty =
          (fuel.stockDetails == null || fuel.stockDetails.isEmpty);
      final salesEmpty = (fuel.sales == null || fuel.sales.isEmpty);
      final imageFile = images[fuel.fuelType];

      final bool anyFieldFilled =
          !dipEmpty || !stockEmpty || !salesEmpty || imageFile != null;
      final bool allFieldsFilled =
          !dipEmpty && !stockEmpty && !salesEmpty && imageFile != null;

      if (anyFieldFilled && !allFieldsFilled) {
        Utils.showToasts(
            'Please complete all fields for fuel type: ${fuel.fuelType}',
            // ignore: use_build_context_synchronously
            context,
            ToastGravity.CENTER);
        return;
      }

      if (allFieldsFilled) {
        String base64Image = '';
        if (imageFile != null) {
          final bytes = await imageFile.readAsBytes();
          base64Image = base64Encode(bytes);
        }

        final entry = SalesEntry(
          fuelType: fuel.fuelType,
          dipDetails: fuel.dipDetails,
          stockDetails: fuel.stockDetails,
          sales: fuel.sales,
          date: widget.salesDate ?? "",
          dailySalesReportImage: base64Image,
        );

        salesEntries.add(entry);
      }
    }

    if (salesEntries.isEmpty) {
      Utils.showToasts(
          'Please fill at least one complete fuel type entry.',
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER);
      return;
    }

    NavUtil.navigateToPushScreen(
        // ignore: use_build_context_synchronously
        context,
        PreviewDailySalesScreen(
            salesDataList: salesEntries,
            isEdit: widget.isEdit,
            createdDate: _formatApiDate()));
  }
}
