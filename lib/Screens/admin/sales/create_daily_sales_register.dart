import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/admin/sales/create_dsr_notifier.dart';
import 'package:efuelsoft/Screens/admin/sales/create_dsr_provider.dart';
import 'package:efuelsoft/Screens/admin/sales/preview_daily_sales_register.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
import 'package:efuelsoft/model/create_dsr_api_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';
import 'package:efuelsoft/provider/DailySalesRegisterProvider/daily_sales_register_notifier.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CreateDailySalesRegister extends ConsumerStatefulWidget {
  const CreateDailySalesRegister(
      {super.key, required this.isEdit, this.report});

  final bool isEdit;
  final ViewDailySalesRegisterModel? report;

  @override
  ConsumerState<CreateDailySalesRegister> createState() =>
      _CreateDailySalesRegisterState();
}

class _CreateDailySalesRegisterState
    extends ConsumerState<CreateDailySalesRegister> {
  Map<String, Map<int, TextEditingController>> dippingControllers = {};
  Map<String, Map<int, TextEditingController>> waterdippingControllers = {};

  Map<String, Map<int, TextEditingController>> openingController = {};
  Map<String, Map<int, TextEditingController>> receiptController = {};
  Map<String, Map<int, TextEditingController>> totalController = {};

  Map<String, Map<int, TextEditingController>> yesterDaySalesController = {};
  Map<String, Map<int, TextEditingController>> toDaySalesController = {};
  Map<String, Map<int, TextEditingController>> coumlativeSalesController = {};

  final Map<String, TextEditingController> dispenserControllers = {};
  final Map<String, TextEditingController> nozzleControllers = {};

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
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return "${yesterday.day.toString().padLeft(2, '0')}-"
        "${yesterday.month.toString().padLeft(2, '0')}-"
        "${yesterday.year}";
  }

  String createdDate = "";

  String selectedTabName = "MS";
  bool _isLoading = false;
  int selectedTabIndex = 0;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Create Daily Sales Register",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTabButtons(),
                  const SizedBox(height: 16),
                  _buildDipDetails(),
                  const SizedBox(height: 16),
                  _buildMeterReading(),
                  const SizedBox(height: 16),
                  _buildSalesCalculationFields(),
                  const SizedBox(height: 16),
                ],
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
              // final dips = ref.watch(fuelDipProvider);
              // final List<Map<String, dynamic>> formattedData = [];

              // for (final fuel in dips) {
              //   Map<String, dynamic> fuelData = {
              //     'fuelType': fuel.fuelType,
              //     'dipDetails': fuel.dipDetails
              //             ?.map((dip) => {
              //                   'tankNumber': dip.tankNumber,
              //                   'dip': dip.dip,
              //                   'waterDip': dip.waterDip,
              //                 })
              //             .toList() ??
              //         [],
              //     'stockDetails': fuel.stockDetails
              //             ?.map((stock) => {
              //                   'tankNumber': stock.tankNumber,
              //                   'openingStock': stock.openingStock,
              //                   'receipt': stock.receipt,
              //                   'totalStock': stock.currentStock,
              //                 })
              //             .toList() ??
              //         [],
              //   };

              //   // Check if fuelType already exists in formattedData
              //   final existingIndex = formattedData
              //       .indexWhere((data) => data['fuelType'] == fuel.fuelType);

              //   if (existingIndex != -1) {
              //     // If exists, update the existing entry
              //     formattedData[existingIndex]['dipDetails'] =
              //         fuelData['dipDetails'];
              //     formattedData[existingIndex]['stockDetails'] =
              //         fuelData['stockDetails'];
              //   } else {
              //     // If not exists, add a new entry
              //     formattedData.add(fuelData);
              //   }
              // }

              // // Print the formatted data after handling duplicates
              // print(formattedData);

              List<SalesEntry> salesDataList = [
                {
                  "fuelType": "MS",
                  "dipDetails": [
                    {"tankNumber": 1, "dip": 34.0, "waterDip": 77.0}
                  ],
                  "stockDetails": [
                    {
                      "currentStock": 1.0,
                      "receipt": 34.0,
                      "cumulativeSale": 77.0
                    }
                  ]
                },
                {
                  "fuelType": "XP 95",
                  "dipDetails": [
                    {"tankNumber": 2, "dip": 32.0, "waterDip": 97.0}
                  ],
                  "stockDetails": [
                    {
                      "currentStock": 2.0,
                      "receipt": 65.0,
                      "cumulativeSale": 32.0
                    }
                  ]
                }
              ].map((e) => SalesEntry.fromJson(e)).toList();

              NavUtil.navigateToPushScreen(
                  context,
                  PreviewDailySalesScreen(
                    salesDataList: salesDataList,
                    isEdit: widget.isEdit,
                    createdDate: createdDate,
                  ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_10,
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
      decoration: AppStyles.listCardContainerDecoration(context),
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
                "Opening Stock*",
                "Enter Value",
                leftController,
                null,
                // validationState.openingStockError,
                onChanged: (value) {
                  // ref
                  //     .read(salesRegisterProvider.notifier)
                  //     .clearError('openingStock');
                  // ref
                  //     .read(addPurchaseProvider.notifier)
                  //     .setInvoiceNumber(value);
                },
                enabled: false, // Always disabled
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: buildTextField(
                context,
                "Receipt*",
                "Enter Value",
                rightController,
                null,
                // validationState.receiptError,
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
        id: 0,
        petrolPumpId: 0,
      );
    }).toList();

    final salesDetails = yesterdaySalesMap.entries.map((entry) {
      final tank = entry.key;
      final yesterday = double.tryParse(entry.value.text) ?? 0.0;
      final today = double.tryParse(todaySalesMap[tank]?.text ?? '') ?? 0.0;
      final cumulative =
          double.tryParse(cumulativeSalesMap[tank]?.text ?? '') ?? 0.0;

      return SalesDetails(
        tankNumber: tank,
        yesterdaySales: yesterday,
        todaySales: today,
        cumulativeSales: cumulative,
      );
    }).toList();

    // Replace both dip and stock in one go
    ref.read(fuelDipProvider.notifier).replaceSalesEntry(
          fuelType: selectedTabName,
          newDipList: dipDetails,
          newStockList: stockDetails,
          newSalesList: salesDetails, // <-- new addition
        );
  }

  // Group
  Widget _buildDipDetails() {
    var params = jsonEncode({
      'petrolPumpId': 2,
      'partUrl': NetworkUrl.getTankUrl,
      "yesterDayDate": widget.isEdit ? createdDate : _formatApiDate(),
      'fuelType': selectedTabName
    });

    return ref.watch(getTankAndStockProvider(params)).when(
          data: (data) {
            if (data == null ||
                data.fuelStockLog == null ||
                data.fuelStockLog!.isEmpty) {
              return Center(
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: const Center(
                    child: Text("No stock and tank details available"),
                  ),
                ),
              );
            }

            List<Widget> dipRows = [];
            List<Widget> stockDetailRows = [];

            for (var log in data.fuelStockLog!) {
              int tankNumber = log.tankNumber!;
              double closingStock = log.closingStock ?? 0.0;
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
                  "Total Stock*",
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
        );
  }

  Widget _buildDualFieldRow(
      BuildContext context,
      String label1,
      TextEditingController controller1,
      String label2,
      TextEditingController controller2,
      dynamic validationState) {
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
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeterReading() {
    var params = jsonEncode({
      'petrolPumpId': 2,
      'partUrl': NetworkUrl.getMeterReadingUrl,
      "yesterDayDate": widget.isEdit ? createdDate : _formatApiDate(),
      'fuelType': selectedTabName
    });

    return ref.watch(getMeterReadingProvider(params)).when(
          data: (data) {
            if (data == null || data.meterReading == null) {
              return Center(
                  child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 10),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      child: const Center(
                          child: Text("No Meter Reading Available"))));
            }

            List<Widget> sections = [];

            for (var unit in data.meterReading!) {
              final serialNo = unit.unitSerialNo;
              final dispenserController = getDispenserController(serialNo!);
              dispenserController.text = serialNo;

              // Serial number field
              sections.add(_buildSingleField(
                context,
                "Dispensing Unit SNo*",
                dispenserController,
                // validationState.advanceAmountError,
                enabled: false,
              ));

              // Iterate all nozzles directly (even if duplicates)
              final nozzles = unit.nozzles!;
              for (int i = 0; i < nozzles.length; i += 2) {
                final nozzle1 = nozzles[i];
                final nozzle2 =
                    (i + 1 < nozzles.length) ? nozzles[i + 1] : null;

                final nozzle1Controller =
                    getNozzleController(serialNo, i, nozzle1.nozzleNumber!);
                final nozzle2Controller = nozzle2 != null
                    ? getNozzleController(
                        serialNo, i + 1, nozzle2.nozzleNumber!)
                    : TextEditingController();

                // Set text to the controller if needed
                nozzle1Controller.text =
                    nozzle1.closingNozzle?.toString() ?? '';
                if (nozzle2 != null) {
                  nozzle2Controller.text =
                      nozzle2.closingNozzle?.toString() ?? '';
                }

                sections.add(
                  _buildDualFieldRow(
                    context,
                    "Nozzle ${nozzle1.nozzleNumber}*",
                    nozzle1Controller,
                    nozzle2 != null ? "Nozzle ${nozzle2.nozzleNumber}*" : "",
                    nozzle2Controller,
                    "",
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
        );
  }

  Widget _buildSalesCalculationFields() {
    var params = jsonEncode({
      'petrolPumpId': 2,
      'partUrl': NetworkUrl.getSalesCalculationUrl,
      "yesterDayDate": widget.isEdit ? createdDate : _formatApiDate(),
      'fuelType': selectedTabName
    });

    return ref.watch(getDailySalesProvider(params)).when(
          data: (data) {
            if (data == null || data.sale == null) {
              return Center(
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: const Center(
                    child: Text("No stock and tank details available"),
                  ),
                ),
              );
            }
            final sale = data.sale!;

            List<Widget> salesDetailRows = [];

            for (var log in sale) {
              int tankNumber = log.tankNumber!;

              final yesterdaySalesController =
                  getYesterdaySalesController(selectedTabName, tankNumber);
              final todaySalesController =
                  getTodaySalesController(selectedTabName, tankNumber);
              final cumulativeSalesController =
                  getCumulativeSalesController(selectedTabName, tankNumber);

              salesDetailRows.addAll([
                _buildStockRow(
                  context,
                  'Tank $tankNumber',
                  yesterdaySalesController,
                  todaySalesController,
                  'Cumulative Sales',
                  true,
                ),
                _buildSingleField(
                  context,
                  "Cumulative Sales*",
                  cumulativeSalesController,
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
        );
    //
  }

  Widget _buildTabButtons() {
    final dropdownData = ref.watch(dropdownProvider);
    Utils.printLog("$dropdownData");
    List<String> dropdownItems =
        Utils.getDropdownItems("fuelType", dropdownData);
    Utils.printLog("DROP DOWN LISTS $dropdownItems");
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildTabButton('MS', 0),
          SizedBox(width: Constant.SIZE_08),
          _buildTabButton('XP 95', 1),
          SizedBox(width: Constant.SIZE_08),
          _buildTabButton('HSD', 2),
          SizedBox(width: Constant.SIZE_08),
          _buildTabButton('XG', 3),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
          selectedTabName = getselectedTabName(index);
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: const Color(0xFFC6C6C6),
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

  String getselectedTabName(int index) {
    switch (index) {
      case 0:
        return 'MS';
      case 1:
        return 'XP 95';
      case 2:
        return 'HSD';
      case 3:
        return 'XG';
      default:
        return '';
    }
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
                const Color(0xFFC6C6C6),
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
                  color: Color(0xFF007A4D), // Green Border when focused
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
}
