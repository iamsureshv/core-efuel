import 'package:efuelsoft/Screens/admin/sales/create_dsr_notifier.dart';
import 'package:efuelsoft/Screens/admin/sales/preview_daily_sales_register.dart';
import 'package:efuelsoft/common/app_imports.dart' hide MeterReading;
import 'package:efuelsoft/model/create_dsr_api_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/selectImageProvider.dart';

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

class _CreateDailySalesRegisterState
    extends ConsumerState<CreateDailySalesRegister> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  Map<String, Map<int, TextEditingController>> dippingControllers = {};
  Map<String, Map<int, TextEditingController>> waterdippingControllers = {};

  Map<String, Map<int, TextEditingController>> openingController = {};
  Map<String, Map<int, TextEditingController>> receiptController = {};
  Map<String, Map<int, TextEditingController>> totalController = {};
  Map<String, Map<int, TextEditingController>> testingQuantitySalesController =
      {};

  Map<String, Map<int, TextEditingController>> yesterDaySalesController = {};
  Map<String, Map<int, TextEditingController>> toDaySalesController = {};
  Map<String, Map<int, TextEditingController>> coumlativeSalesController = {};

  final Map<String, TextEditingController> dispenserControllers = {};
  final Map<String, TextEditingController> nozzleControllers = {};
  List<String> fuelTypes = [];

  TextEditingController getDippingController(String tab, int tank) {
    dippingControllers.putIfAbsent(tab, () => {});
    return dippingControllers[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getWaterDippingController(String tab, int tank) {
    waterdippingControllers.putIfAbsent(tab, () => {});
    return waterdippingControllers[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getOpeningStockController(String tab, int tank) {
    openingController.putIfAbsent(tab, () => {});
    return openingController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getReceiptController(String tab, int tank) {
    receiptController.putIfAbsent(tab, () => {});
    return receiptController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getTotalStockController(String tab, int tank) {
    totalController.putIfAbsent(tab, () => {});
    return totalController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getDispenserController(String serialNo) {
    return dispenserControllers.putIfAbsent(
        serialNo, () => TextEditingController());
  }

  TextEditingController getYesterdaySalesController(String tab, int tank) {
    yesterDaySalesController.putIfAbsent(tab, () => {});
    return yesterDaySalesController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getTestingQuantitySalesController(
      String tab, int tank) {
    testingQuantitySalesController.putIfAbsent(tab, () => {});
    return testingQuantitySalesController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getTodaySalesController(String tab, int tank) {
    toDaySalesController.putIfAbsent(tab, () => {});
    return toDaySalesController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getCumulativeSalesController(String tab, int tank) {
    coumlativeSalesController.putIfAbsent(tab, () => {});
    return coumlativeSalesController[tab]!
        .putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getNozzleController(
      String serialNo, int nozzleIndex, int nozzleNumber) {
    final key = '$serialNo-$nozzleIndex-$nozzleNumber';
    return nozzleControllers.putIfAbsent(key, () => TextEditingController());
  }

  Map<String, List<Map<String, dynamic>>> fuelData = {};
  List<Map<String, dynamic>> formattedData = [];

  String _formatApiDate() {
    Utils.printLog("Selected Date $createdDate");

    try {
      final DateTime parsedDate = DateFormat("dd/MM/yyyy").parse(createdDate);
      final DateTime yesterday = parsedDate.subtract(const Duration(days: 1));

      return DateFormat("dd-MM-yyyy").format(yesterday);
    } catch (e) {
      Utils.printLog("Date parsing failed: $e");
      return createdDate;
    }
  }

  String createdDate = "";
  String selectedTabName = "MS";
  int selectedTabIndex = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit && widget.report != null) {
      final reports = widget.report!;
      for (final report in reports) {
        prefillControllersFromSalesData(report);
      }

      setState(() {
        createdDate = reports.first.saleDate ?? "";
      });

      for (final report in reports) {
        final base64Data = report.dailySalesReport;
        final fuelTypes = report.fuelTypes;

        if (base64Data != null && base64Data.isNotEmpty && fuelTypes != null) {
          for (final fuel in fuelTypes) {
            final fuelTypeName = fuel.group;
            if (fuelTypeName != null) {
              _storeImageFromBase64(base64Data, fuelTypeName);
            }
          }
        }
      }
    } else {
      createdDate = widget.salesDate ?? "";
    }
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

  Future<void> _storeImageFromBase64(String base64Data, String fuelType) async {
    try {
      final bytes = base64Decode(base64Data);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fuelType.jpg');

      await file.writeAsBytes(bytes);

      ref.read(fuelTypeImageProvider.notifier).setImage(fuelType, file);
    } catch (e) {
      print('Error decoding base64 image: $e');
    }
  }

  void prefillControllersFromSalesData(ViewDailySalesRegisterModel data) {
    for (var entry in data.fuelTypes ?? []) {
      final fuelType = entry.group ?? '';
      final dipDetails = entry.dipLists ?? [];
      final stockDetails = entry.stockList ?? [];
      final salesDetails = entry.salesList ?? [];

      for (var dip in dipDetails) {
        final tankNumber = dip.tankNumber ?? 0;
        getDippingController(fuelType, tankNumber).text =
            dip.dip?.toString() ?? '';
        getWaterDippingController(fuelType, tankNumber).text =
            dip.waterDip?.toString() ?? '';
      }

      for (var stock in stockDetails) {
        final tankNumber = stock.tankNumber ?? 0;

        getOpeningStockController(fuelType, tankNumber).text =
            stock.openingStock?.toString() ?? '';
        getReceiptController(fuelType, tankNumber).text =
            stock.receipt?.toString() ?? '';
        getTotalStockController(fuelType, tankNumber).text =
            stock.closingStock?.toString() ?? '';
      }

      for (var sales in salesDetails) {
        final tankNumber = sales.tankNumber ?? 0;
        getYesterdaySalesController(fuelType, tankNumber).text = '';
        getTodaySalesController(fuelType, tankNumber).text =
            sales.todaysSales?.toString() ?? '';
        getTestingQuantitySalesController(fuelType, tankNumber).text =
            sales.testingQuantity?.toString() ?? '';
        getCumulativeSalesController(fuelType, tankNumber).text =
            sales.cumulativeSales?.toString() ?? '';
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getAllSalesCalculationDetailsUrl,
      "yesterDayDate": _formatApiDate(),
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
            ? "Edit Daily Sales Register"
            : "Create Daily Sales Register",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            getSalesRegisterData.when(
              data: (salesData) {
                if (salesData.fuels!.isNotEmpty) {
                  fuelTypes =
                      salesData.fuels!.map((e) => e.fuelType ?? "").toList();
                }

                final selectedFuel = salesData.fuels!.firstWhere(
                  (fuel) => fuel.fuelType == selectedTabName,
                  orElse: () => Fuels(),
                );
                Utils.printLog(
                    "selectedTabName $selectedTabName, selectedFuel ${selectedFuel.meterReading}");
                final tankAndStock = selectedFuel.tankAndStock ?? [];
                final meterReading = selectedFuel.meterReading ?? [];
                final yesterdaySale = selectedFuel.yesterdaySale ?? [];
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTabButtons(),
                      const SizedBox(height: 16),
                      _buildDipDetails(tankAndStock),
                      const SizedBox(height: 16),
                      _buildMeterReading(meterReading),
                      const SizedBox(height: 16),
                      _buildSalesCalculationFields(yesterdaySale),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppStyles.cardContainerDecoration(context),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Image",
                              style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  FontWeight.w600,
                                  Constant.CONTAINER_SIZE_20),
                            ),
                            const SizedBox(height: 16),
                            DottedBoxCaptureButton(
                              onPressed: () => takePicture(selectedTabName),
                              title:
                                  'Capture and upload physical daily sales report',
                              buttonText: 'Capture Receipt',
                            ),
                            const SizedBox(height: 10),
                            if (selectedImage != null)
                              GestureDetector(
                                onTap: () {
                                  NavUtil.navigateToPushScreen(
                                    context,
                                    ImagePreviewPage(
                                        imageUrls: [selectedImage]),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.only(
                                      left: Constant.CONTAINER_SIZE_12),
                                  decoration: BoxDecoration(
                                    color: Constant.WHITE_SECONDARY,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(ImageAndSvgUtils
                                          .IMAGE_PLACEHOLDER_SVG),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          selectedImage.path.split('/').last,
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                        ),
                                      ),
                                      Utils.buildPopupMenu(
                                        context: context,
                                        onRemove: () {
                                          ref.invalidate(selectedImageProvider);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 36),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: () async {
              final dips = ref.watch(fuelDipProvider);
              final images = ref.read(fuelTypeImageProvider);
              final List<SalesEntry> salesEntries = [];

              for (final fuel in dips) {
                final dipEmpty =
                    (fuel.dipDetails == null || fuel.dipDetails.isEmpty);
                final stockEmpty =
                    (fuel.stockDetails == null || fuel.stockDetails.isEmpty);
                final salesEmpty = (fuel.sales == null || fuel.sales.isEmpty);
                final imageFile = images[fuel.fuelType];

                final bool anyFieldFilled = !dipEmpty ||
                    !stockEmpty ||
                    !salesEmpty ||
                    imageFile != null;
                final bool allFieldsFilled = !dipEmpty &&
                    !stockEmpty &&
                    !salesEmpty &&
                    imageFile != null;

                // ✅ If any field is filled but not all — show error
                if (anyFieldFilled && !allFieldsFilled) {
                  Utils.showToasts(
                    "Please complete all fields for fuel type: ${fuel.fuelType}",
                    context,
                    ToastGravity.CENTER,
                  );
                  return;
                }

                // ✅ Only include fully filled entries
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
                    dailySalesReportImage: base64Image,
                  );

                  salesEntries.add(entry);
                }
              }

              
              Utils.printLog("Sales Entry $salesEntries");

              if (salesEntries.isEmpty) {
                Utils.showToasts(
                  "Please fill at least one complete fuel type entry.",
                  context,
                  ToastGravity.CENTER,
                );
                return;
              }

              NavUtil.navigateToPushScreen(
                context,
                PreviewDailySalesScreen(
                  salesDataList: salesEntries,
                  isEdit: widget.isEdit,
                  createdDate: _formatApiDate(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.SIZE_10,
              ),
            ),
            child: Text(
              'Continue',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context,
      {required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTankRow(
    BuildContext context,
    String label,
    TextEditingController leftController,
    TextEditingController rightController,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: buildTextField(
                context,
                "Dip *",
                "Enter Value",
                leftController,
                null,
                onChanged: (value) {
                  updateSalesForSelectedTab();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: buildTextField(
                context,
                "Water Dip *",
                "Enter Value",
                rightController,
                null,
                onChanged: (value) {
                  updateSalesForSelectedTab();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStockRow(
    BuildContext context,
    String label,
    TextEditingController leftController,
    TextEditingController rightController,
    validationState,
    bool isEdit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: buildTextField(
                context,
                "Opening Stock",
                "Enter Value",
                leftController,
                null,
                onChanged: (value) {},
                enabled: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: buildTextField(
                context,
                "Receipt",
                "Enter Value",
                rightController,
                null,
                onChanged: (value) {
                  updateSalesForSelectedTab();
                },
                enabled: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingleField(
      BuildContext context, String label, TextEditingController controller,
      {bool enabled = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: buildTextField(
        context,
        label,
        "Enter Value",
        controller,
        null,
        onChanged: (value) {
          ref.read(addPurchaseProvider.notifier).setInvoiceNumber(value);
        },
        enabled: enabled,
      ),
    );
  }

  void updateSalesForSelectedTab() {
    final dipMap = dippingControllers[selectedTabName] ?? {};
    final waterMap = waterdippingControllers[selectedTabName] ?? {};
    final openingMap = openingController[selectedTabName] ?? {};
    final receiptMap = receiptController[selectedTabName] ?? {};
    final totalMap = totalController[selectedTabName] ?? {};

    final yesterdaySalesMap = yesterDaySalesController[selectedTabName] ?? {};
    final todaySalesMap = toDaySalesController[selectedTabName] ?? {};

    final tesintgSalesMap =
        testingQuantitySalesController[selectedTabName] ?? {};

    final cumulativeSalesMap = coumlativeSalesController[selectedTabName] ?? {};

    final dipDetails = dipMap.entries.map((entry) {
      final tank = entry.key;
      final dip = double.tryParse(entry.value.text) ?? 0.0;
      final waterDip = double.tryParse(waterMap[tank]?.text ?? '') ?? 0.0;

      return DipDetails(tankNumber: tank, dip: dip, waterDip: waterDip);
    }).toList();

    final stockDetails = openingMap.entries.map((entry) {
      final tank = entry.key;
      final opening = double.tryParse(entry.value.text) ?? 0.0;
      final receipt = double.tryParse(receiptMap[tank]?.text ?? '') ?? 0.0;
      final total = double.tryParse(totalMap[tank]?.text ?? '') ?? 0.0;

      return StockDetails(
        tankNumber: tank,
        openingStock: opening,
        receipt: receipt,
        currentStock: total,
        id: 2,
        petrolPumpId: 2,
      );
    }).toList();

    final salesDetails = yesterdaySalesMap.entries.map((entry) {
      final tank = entry.key;
      final yesterday = double.tryParse(entry.value.text) ?? 0.0;
      final today = double.tryParse(todaySalesMap[tank]?.text ?? '') ?? 0.0;
      final testingQuandity =
          double.tryParse(tesintgSalesMap[tank]?.text ?? '') ?? 0.0;

      final cumulative =
          double.tryParse(cumulativeSalesMap[tank]?.text ?? '') ?? 0.0;

      return SalesDetails(
        tankNumber: tank,
        testingQuantity: testingQuandity,
        yesterdaySales: yesterday,
        todaysSales: today,
        cumulativeSales: cumulative,
      );
    }).toList();

    // Replace both dip and stock in one go
    ref.read(fuelDipProvider.notifier).replaceSalesEntry(
          fuelType: selectedTabName,
          newDipList: dipDetails,
          newStockList: stockDetails,
          newSalesList: salesDetails,
          // dailySalesReportImage
        );
  }

  // // Group
  // Widget _buildDipDetails(List<TankAndStock> data) {

  //   // var params = jsonEncode({
  //   //   'petrolPumpId': petrolPumpId,
  //   //   'partUrl': NetworkUrl.getTankUrl,
  //   //   "yesterDayDate": _formatApiDate(),
  //   //   'fuelType': selectedTabName
  //   // });

  //   // return ref.watch(getTankAndStockProvider(params)).when(
  //   //       data: (data) {
  //           if (data == null ||
  //               data == null ||
  //               data.isEmpty) {
  //             return Center(
  //               child: Container(
  //                 width: double.infinity,
  //                 padding:
  //                     const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
  //                 decoration: AppStyles.cardContainerDecoration(context),
  //                 child: const Center(
  //                   child: Text("No stock and tank details available"),
  //                 ),
  //               ),
  //             );
  //           }

  //           List<Widget> dipRows = [];
  //           List<Widget> stockDetailRows = [];

  //           for (var log in data) {
  //             int tankNumber = log.tankNumber!;
  //             double closingStock = log.currentStock ?? 0.0;
  //             // Controllers
  //             final dippingController =
  //                 getDippingController(selectedTabName, tankNumber);
  //             final waterdippingController =
  //                 getWaterDippingController(selectedTabName, tankNumber);

  //             final openingController =
  //                 getOpeningStockController(selectedTabName, tankNumber);
  //             final receiptController =
  //                 getReceiptController(selectedTabName, tankNumber);
  //             final totalController =
  //                 getTotalStockController(selectedTabName, tankNumber);

  //             // Pre-fill opening stock
  //             openingController.text = closingStock.toString();

  //             // Listener: Calculate total stock only if receipt is not empty
  //             receiptController.addListener(() {
  //               final receipt = double.tryParse(receiptController.text);
  //               final opening = double.tryParse(openingController.text) ?? 0.0;

  //               if (receipt != null) {
  //                 totalController.text = (opening + receipt).toStringAsFixed(2);
  //               } else {
  //                 totalController.text = "";
  //               }
  //             });

  //             dipRows.add(
  //               _buildTankRow(
  //                 context,
  //                 'Tank $tankNumber',
  //                 dippingController,
  //                 waterdippingController,
  //               ),
  //             );

  //             // Add Stock Detail Rows
  //             stockDetailRows.addAll([
  //               _buildStockRow(
  //                 context,
  //                 'Tank $tankNumber',
  //                 openingController,
  //                 receiptController,
  //                 '',
  //                 false,
  //               ),
  //               _buildSingleField(
  //                 context,
  //                 "Total Stock",
  //                 totalController,
  //                 enabled: false,
  //               ),
  //               const SizedBox(height: 8),
  //             ]);
  //           }

  //           return Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               _buildSection(
  //                 context,
  //                 title: 'Dip Details',
  //                 children: dipRows,
  //               ),
  //               const SizedBox(height: 16),
  //               _buildSection(
  //                 context,
  //                 title: 'Stock Details',
  //                 children: stockDetailRows,
  //               ),
  //             ],
  //           );
  //         }
  //         // loading: () => Center(child: ColorLoader3()),
  //         // error: (err, stack) => Center(
  //         //   child: Text(
  //         //     "$err",
  //         //     style: AppStyles.customTextStyle(
  //         //       context,
  //         //       Constant.BLACK_PRIMARY,
  //         //       FontWeight.w500,
  //         //       Constant.CONTAINER_SIZE_16,
  //         //     ),
  //         //   ),
  //         // ),
  //      // );
  //   }

  Widget _buildDipDetails(List<TankAndStock> data) {
    if (data == null || data.isEmpty) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: const Center(
            child: Text("No stock and tank details available"),
          ),
        ),
      );
    }

    List<Widget> dipRows = [];
    List<Widget> stockDetailRows = [];

    for (var log in data) {
      int tankNumber = log.tankNumber!;
      double closingStock = log.currentStock ?? 0.0;

      // Controllers
      final dippingController =
          getDippingController(selectedTabName, tankNumber);
      final waterdippingController =
          getWaterDippingController(selectedTabName, tankNumber);

      final openingController =
          getOpeningStockController(selectedTabName, tankNumber);
      final receiptController =
          getReceiptController(selectedTabName, tankNumber);
      final totalController =
          getTotalStockController(selectedTabName, tankNumber);

      // Pre-fill opening stock
      openingController.text = closingStock.toString();

      // Listener: Calculate total stock only if receipt is not empty
      receiptController.addListener(() {
        final receipt = double.tryParse(receiptController.text);
        final opening = double.tryParse(openingController.text) ?? 0.0;

        if (receipt != null) {
          totalController.text = (opening + receipt).toStringAsFixed(2);
        } else {
          totalController.text = "";
        }
      });

      dipRows.add(
        _buildTankRow(
          context,
          'Tank $tankNumber',
          dippingController,
          waterdippingController,
        ),
      );

      // Add Stock Detail Rows
      stockDetailRows.addAll([
        _buildStockRow(
          context,
          'Tank $tankNumber',
          openingController,
          receiptController,
          '',
          false,
        ),
        _buildSingleField(
          context,
          "Total Stock",
          totalController,
          enabled: false,
        ),
        const SizedBox(height: 8),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
          context,
          title: 'Dip Details',
          children: dipRows,
        ),
        const SizedBox(height: 16),
        _buildSection(
          context,
          title: 'Stock Details',
          children: stockDetailRows,
        ),
      ],
    );
  }

  Widget _buildDualFieldRow(
      BuildContext context,
      String label1,
      TextEditingController controller1,
      String label2,
      TextEditingController controller2,
      dynamic validationState,
      {bool enabled = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: buildTextField(
              context,
              label1,
              "Enter Value",
              controller1,
              null,
              onChanged: (value) {},
              enabled: enabled,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: label2.isEmpty
                ? Container()
                : buildTextField(
                    context,
                    label2,
                    "Enter Value",
                    controller2,
                    null,
                    onChanged: (value) {},
                    enabled: enabled,
                  ),
          ),
        ],
      ),
    );
  }

  // Widget _buildMeterReading() {
  //   // var params = jsonEncode({
  //   //   'petrolPumpId': petrolPumpId,
  //   //   'partUrl': NetworkUrl.getMeterReadingUrl,
  //   //   "yesterDayDate": _formatApiDate(),
  //   //   'fuelType': selectedTabName
  //   // });

  //   // return ref.watch(getMeterReadingProvider(params)).when(
  //        // data: (data) {
  //           if (data == null || data.meterReading == null) {
  //             return Center(
  //                 child: Container(
  //                     width: double.infinity,
  //                     padding: const EdgeInsets.symmetric(
  //                         vertical: 15, horizontal: 10),
  //                     decoration: AppStyles.cardContainerDecoration(context),
  //                     child: const Center(
  //                         child: Text("No Meter Reading Available"))));
  //           }

  //           List<Widget> sections = [];

  //           for (var unit in data.meterReading!) {
  //             final serialNo = unit.unitSerialNo;
  //             final dispenserController = getDispenserController(serialNo!);
  //             dispenserController.text = serialNo;

  //             // Serial number field
  //             sections.add(_buildSingleField(
  //               context,
  //               "Dispensing Unit SNo*",
  //               dispenserController,
  //               enabled: false,
  //             ));

  //             // Iterate all nozzles directly (even if duplicates)
  //             final nozzles = unit.nozzles!;
  //             for (int i = 0; i < nozzles.length; i += 2) {
  //               final nozzle1 = nozzles[i];
  //               final nozzle2 =
  //                   (i + 1 < nozzles.length) ? nozzles[i + 1] : null;

  //               final nozzle1Controller =
  //                   getNozzleController(serialNo, i, nozzle1.nozzleNumber!);
  //               final nozzle2Controller = nozzle2 != null
  //                   ? getNozzleController(
  //                       serialNo, i + 1, nozzle2.nozzleNumber!)
  //                   : TextEditingController();

  //               // Set text to the controller if needed
  //               nozzle1Controller.text =
  //                   nozzle1.closingNozzle?.toString() ?? '';
  //               if (nozzle2 != null) {
  //                 nozzle2Controller.text =
  //                     nozzle2.closingNozzle?.toString() ?? '';
  //               }

  //               sections.add(
  //                 _buildDualFieldRow(
  //                     context,
  //                     "Nozzle ${nozzle1.nozzleNumber}",
  //                     nozzle1Controller,
  //                     nozzle2 != null ? "Nozzle ${nozzle2.nozzleNumber}" : "",
  //                     nozzle2Controller,
  //                     "",
  //                     enabled: false),
  //               );
  //             }
  //             sections.add(const Divider());
  //           }
  //           return _buildSection(
  //             context,
  //             title: 'Meter Readings',
  //             children: sections,
  //           );
  //         },
  //         // loading: () => Center(child: ColorLoader3()),
  //         // error: (err, stack) => Center(
  //         //   child: Text(
  //         //     "$err",
  //         //     style: AppStyles.customTextStyle(
  //         //       context,
  //         //       Constant.BLACK_PRIMARY,
  //         //       FontWeight.w500,
  //         //       Constant.CONTAINER_SIZE_16,
  //         //     ),
  //         //   ),
  //         // ),
  //       );
  // }

  Widget _buildMeterReading(List<MeterReading>? data) {
    if (data == null || data == null) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: const Center(
            child: Text("No Meter Reading Available"),
          ),
        ),
      );
    }

    List<Widget> sections = [];

    for (var unit in data) {
      final serialNo = unit.unitSerialNo;
      final dispenserController = getDispenserController(serialNo!);
      dispenserController.text = serialNo;

      // Serial number field
      sections.add(
        _buildSingleField(
          context,
          "Dispensing Unit SNo*",
          dispenserController,
          enabled: false,
        ),
      );

      // Iterate nozzles, pairing them into rows of 2
      final nozzles = unit.nozzles!;
      for (int i = 0; i < nozzles.length; i += 2) {
        final nozzle1 = nozzles[i];
        final nozzle2 = (i + 1 < nozzles.length) ? nozzles[i + 1] : null;

        final nozzle1Controller =
            getNozzleController(serialNo, i, nozzle1.nozzleNumber!);
        final nozzle2Controller = nozzle2 != null
            ? getNozzleController(serialNo, i + 1, nozzle2.nozzleNumber!)
            : TextEditingController();

        // Set text to controllers
        nozzle1Controller.text = nozzle1.closingNozzle?.toString() ?? '';
        if (nozzle2 != null) {
          nozzle2Controller.text = nozzle2.closingNozzle?.toString() ?? '';
        }

        sections.add(
          _buildDualFieldRow(
            context,
            "Nozzle ${nozzle1.nozzleNumber}",
            nozzle1Controller,
            nozzle2 != null ? "Nozzle ${nozzle2.nozzleNumber}" : "",
            nozzle2Controller,
            "",
            enabled: false,
          ),
        );
      }
      sections.add(const Divider());
    }

    return _buildSection(
      context,
      title: 'Meter Readings',
      children: sections,
    );
  }

  Widget _buildSalesRow(
    BuildContext context,
    String label,
    TextEditingController leftController,
    TextEditingController rightController,
    validationState,
    bool isEdit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: buildTextField(
                context,
                "Testing Quantity",
                "Enter Value",
                leftController,
                null,
                onChanged: (value) {
                  final input = double.tryParse(value) ?? 0.0;
                  final todaySale =
                      double.tryParse(rightController.text) ?? 0.0;

                  if (input > todaySale) {
                    Utils.showToasts(
                        "Testing Quantity cannot exceed Today's Sale",
                        context,
                        ToastGravity.CENTER);

                    leftController.clear();
                  } else {
                    updateSalesForSelectedTab();
                  }
                },
                enabled: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: buildTextField(
                context,
                "Yesterday Sale",
                "Enter Value",
                rightController,
                null,
                onChanged: (value) {
                  updateSalesForSelectedTab();
                },
                enabled: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSalesRow1(
    BuildContext context,
    TextEditingController leftController,
    TextEditingController rightController,
    validationState,
    bool isEdit,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: buildTextField(
                context,
                "Today Sale",
                "Enter Value",
                leftController,
                null,
                onChanged: (value) {},
                enabled: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: buildTextField(
                context,
                "Cumulative Sales",
                "Enter Value",
                rightController,
                null,
                onChanged: (value) {
                  updateSalesForSelectedTab();
                },
                enabled: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Widget _buildSalesCalculationFields() {
  //   // var params = jsonEncode({
  //   //   'petrolPumpId': petrolPumpId,
  //   //   'partUrl': NetworkUrl.getSalesCalculationUrl,
  //   //   "yesterDayDate": _formatApiDate(),
  //   //   'fuelType': selectedTabName
  //   // });

  //   // return ref.watch(getDailySalesProvider(params)).when(
  //         data: (data) {
  //           if (data == null || data.sale == null) {
  //             return Center(
  //               child: Container(
  //                 width: double.infinity,
  //                 padding:
  //                     const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
  //                 decoration: AppStyles.cardContainerDecoration(context),
  //                 child: const Center(
  //                   child: Text("Sales not found"),
  //                 ),
  //               ),
  //             );
  //           }
  //           final sale = data.sale!;

  //           List<Widget> salesDetailRows = [];

  //           for (var log in sale) {
  //             int tankNumber = log.tankNumber!;

  //             final testingQuandityController =
  //                 getTestingQuantitySalesController(
  //                     selectedTabName, tankNumber);

  //             final yesterdaySalesController =
  //                 getYesterdaySalesController(selectedTabName, tankNumber);
  //             final todaySalesController =
  //                 getTodaySalesController(selectedTabName, tankNumber);
  //             final cumulativeSalesController =
  //                 getCumulativeSalesController(selectedTabName, tankNumber);

  //             // 👇 Prefill from API (skip Testing Quantity)
  //             yesterdaySalesController.text = log.todaysSales?.toString() ?? '';
  //             todaySalesController.text = log.todaysSales?.toString() ?? '';
  //             cumulativeSalesController.text =
  //                 log.cumulativeSales?.toString() ?? '';

  //             salesDetailRows.addAll([
  //               _buildSalesRow(
  //                 context,
  //                 'Tank $tankNumber',
  //                 testingQuandityController,
  //                 todaySalesController,
  //                 'Cumulative Sales',
  //                 true,
  //               ),
  //               _buildSalesRow1(
  //                 context,
  //                 yesterdaySalesController,
  //                 cumulativeSalesController,
  //                 'Cumulative Sales',
  //                 true,
  //               ),
  //               const SizedBox(height: 8),
  //             ]);
  //           }

  //           return Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               _buildSection(
  //                 context,
  //                 title: 'Sales Details',
  //                 children: salesDetailRows,
  //               ),
  //             ],
  //           );
  //         },
  //         // loading: () => Center(child: ColorLoader3()),
  //         // error: (err, stack) => Center(
  //         //   child: Text(
  //         //     "$err",
  //         //     style: AppStyles.customTextStyle(
  //         //       context,
  //         //       Constant.BLACK_PRIMARY,
  //         //       FontWeight.w500,
  //         //       Constant.CONTAINER_SIZE_16,
  //         //     ),
  //         //   ),
  //         // ),
  //       );
  // }

  Widget _buildSalesCalculationFields(List<YesterdaySale?> data) {
    if (data == null || data == null) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: const Center(
            child: Text("Sales not found"),
          ),
        ),
      );
    }

    final sale = data!;
    List<Widget> salesDetailRows = [];

    for (var log in sale) {
      int tankNumber = log?.tankNumber ?? 0;

      final testingQuandityController =
          getTestingQuantitySalesController(selectedTabName, tankNumber);

      final yesterdaySalesController =
          getYesterdaySalesController(selectedTabName, tankNumber);
      final todaySalesController =
          getTodaySalesController(selectedTabName, tankNumber);
      final cumulativeSalesController =
          getCumulativeSalesController(selectedTabName, tankNumber);

      // Prefill from API (skip Testing Quantity)
      yesterdaySalesController.text = log?.todaysSales?.toString() ?? '';
      todaySalesController.text = log?.todaysSales?.toString() ?? '';
      cumulativeSalesController.text = log?.cumulativeSales?.toString() ?? '';

      salesDetailRows.addAll([
        _buildSalesRow(
          context,
          'Tank $tankNumber',
          testingQuandityController,
          todaySalesController,
          'Cumulative Sales',
          true,
        ),
        _buildSalesRow1(
          context,
          yesterdaySalesController,
          cumulativeSalesController,
          'Cumulative Sales',
          true,
        ),
        const SizedBox(height: 8),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection(
          context,
          title: 'Sales Details',
          children: salesDetailRows,
        ),
      ],
    );
  }

  Widget _buildTabButtons() {
    if (widget.isEdit) {
      for (var reportItem in widget.report!) {
        fuelTypes.addAll(
            reportItem.fuelTypes?.map((entry) => entry.group ?? '').toList() ??
                []);
      }
      fuelTypes = fuelTypes.toSet().toList(); // 🛠️ Remove duplicates
    }

    // Debug log for checking available fuel types
    Utils.printLog("Available Fuel Types: $fuelTypes");

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(fuelTypes.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _buildTabButton(fuelTypes[index], index),
          );
        }),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
          selectedTabName = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
          border: Border.all(
            color: Constant.GREYISH_BLUE,
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14),
        ),
      ),
    );
  }

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool isNumberEnable = true,
    bool enabled = true,
    bool autoCaptialTrue = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            textCapitalization: TextCapitalization.characters,
            enabled: enabled,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              hintText: hintText,
              hintStyle: AppStyles.customTextStyle(
                context,
                Constant.GREYISH_BLUE,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),

              filled: true,
              fillColor: Colors.white,
              // Default Border
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF666666),
                  width: 0.3, // Reduce border width here
                ),
              ),
              errorText: errorText,
              errorStyle: const TextStyle(
                color: Colors.transparent,
                fontSize: 0,
              ),
              // Focused Border (When clicked)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Constant.GREEN_PRIMARY, // Green Border when focused
                  width: 1.5,
                ),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF666666),
                  width: 0.2, // Reduced width
                ),
              ),

              // Error Border
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Colors.red, // Error color
                  width: 1.5,
                ),
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Future<void> takePicture(
    String fuelType,
  ) async {
    final imagePicker = ImagePicker();

    await Utils.takePicture(context, imagePicker, (croppedImage) {
      ref
          .read(fuelTypeImageProvider.notifier)
          .setImage(fuelType, File(croppedImage.path));
    });
  }
}
