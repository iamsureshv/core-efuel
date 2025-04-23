// import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'dart:convert';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/admin/sales/sales_tabs_list.dart';
import 'package:efuelsoft/model/create_dsr_api_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_daily_sales_register_model.dart';
import 'package:efuelsoft/provider/DailySalesRegisterProvider/daily_sales_register_notifier.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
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
  final Map<int, TextEditingController> dippingControllers = {};
  final Map<int, TextEditingController> waterdippingControllers = {};
  final Map<int, TextEditingController> openingStockControllers = {};
  final Map<int, TextEditingController> receiptControllers = {};
  final Map<int, TextEditingController> totalStockControllers = {};
  final Map<String, TextEditingController> nozzleControllers = {};

  final Map<String, TextEditingController> dispenserControllers = {};

  final TextEditingController testingQuantityController =
      TextEditingController();
  final TextEditingController yesterDaySalesController =
      TextEditingController();
  final TextEditingController toDaySalesController = TextEditingController();
  final TextEditingController coumlativeSalesController =
      TextEditingController();

  TextEditingController getDippingController(int tank) {
    return dippingControllers.putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getWaterDippingController(int tank) {
    return waterdippingControllers.putIfAbsent(
        tank, () => TextEditingController());
  }

  TextEditingController getOpeningStockController(int tank) {
    return openingStockControllers.putIfAbsent(
        tank, () => TextEditingController());
  }

  TextEditingController getReceiptController(int tank) {
    return receiptControllers.putIfAbsent(tank, () => TextEditingController());
  }

  TextEditingController getTotalStockController(int tank) {
    return totalStockControllers.putIfAbsent(
        tank, () => TextEditingController());
  }

  TextEditingController getDispenserController(String serialNo) {
    return dispenserControllers.putIfAbsent(
        serialNo, () => TextEditingController());
  }

  TextEditingController getNozzleController(
      String serialNo, int nozzleIndex, int nozzleNumber) {
    final key = '$serialNo-$nozzleIndex-$nozzleNumber';
    return nozzleControllers.putIfAbsent(key, () => TextEditingController());
  }

  String selectedTabName = "MS";

  String _formatApiDate() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return "${yesterday.day.toString().padLeft(2, '0')}-"
        "${yesterday.month.toString().padLeft(2, '0')}-"
        "${yesterday.year}";
  }

  String createdDate = "";

  @override
  void initState() {
    super.initState();

    if (widget.isEdit) {
      final fuelTypeList = widget.report!.fuelTypes;
      if (fuelTypeList != null && fuelTypeList.isNotEmpty) {
        final fuelType = fuelTypeList[0];
        createdDate = widget.report!.saleDate ?? "";

        // Fill Sales Data Controllers
        final salesList = fuelType.salesList;
        if (salesList != null && salesList.isNotEmpty) {
          final sale = salesList.first;
          testingQuantityController.text =
              (sale.testingQuantity ?? 0.0).toString();
          toDaySalesController.text = (sale.todaysSales ?? 0.0).toString();
          coumlativeSalesController.text =
              (sale.cumulativeSales ?? 0.0).toString();
        }

        // Fill Dip Controllers
        final dipList = fuelType.dipLists;
        if (dipList != null && dipList.isNotEmpty) {
          for (int i = 0; i < dipList.length; i++) {
            final dip = dipList[i];
            getDippingController(i).text = (dip.dip ?? 0.0).toString();
            getWaterDippingController(i).text =
                (dip.waterDip ?? 0.0).toString();
          }
        }

        // Fill Stock Controllers
        final stockList = fuelType.stockList;
        if (stockList != null && stockList.isNotEmpty) {
          for (int i = 0; i < stockList.length; i++) {
            final stock = stockList[i];
            getOpeningStockController(i).text =
                (stock.openingStock ?? 0.0).toString();
            getReceiptController(i).text = (stock.receipt ?? 0.0).toString();
            getTotalStockController(i).text =
                ((stock.openingStock ?? 0.0) + (stock.receipt ?? 0.0))
                    .toString();
          }
        }
        // Set to Notifier
        final dipDetails = dipList
            ?.map((e) =>
                DipDetails(dip: e.dip ?? 0.0, waterDip: e.waterDip ?? 0.0))
            .toList();
        final stockDetails = stockList
            ?.map((e) => StockDetails(
                openingStock: e.openingStock ?? 0.0, receipt: e.receipt ?? 0.0))
            .toList();
        final salesData = Sales(
          testingQuantity: salesList?.first.testingQuantity?.toDouble() ?? 0.0,
          todaysSales: salesList?.first.todaysSales?.toDouble() ?? 0.0,
          cumulativeSales: salesList?.first.cumulativeSales?.toDouble() ?? 0.0,
        );

        Future.microtask(() {
          final notifier = ref.read(salesRegisterProvider.notifier);
          notifier.setSalesData(salesData);
          if (dipDetails != null) notifier.setDipDetails(dipDetails);
          if (stockDetails != null) notifier.setStockDetails(stockDetails);
        });
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _isLoading = false;

  int selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(salesRegisterValidationProvider);

    final selectedImage = ref.watch(selectedImageProvider);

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
                  _buildDipDetails(validationState),
                  const SizedBox(height: 16),
                  // const SizedBox(height: 16),
                  _buildMeterReading(validationState),
                  const SizedBox(height: 16),

                  _buildSalesCalculationFields(validationState),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppStyles.listCardContainerDecoration(context),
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
                        const DottedBoxCaptureButton(),
                        const SizedBox(height: 10),
                        if (selectedImage != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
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
                                    selectedImage.path.split('/').last,
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  surfaceTintColor: Constant.WHITE_PRIMARY,
                                  offset: const Offset(-27, 25),
                                  onSelected: (value) {
                                    if (value == 'remove') {
                                      ref.invalidate(selectedImageProvider);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem<String>(
                                      value: 'remove',
                                      child: Text(
                                        'Remove',
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                      ),
                                    ),
                                  ],
                                  icon: const Icon(Icons.more_vert),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 36),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading) Center(child: ColorLoader3()),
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
              if (!_areAllFieldsFilled()) {
                Utils.showToasts("Please fill all mandatory fields", context,
                    ToastGravity.CENTER);
                return;
              }

              final selectedImage = ref.watch(selectedImageProvider);
              Utils.printLog("Submitting fuel Purchase");
              if (selectedImage != null) {
                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });
                }

                try {
                  final params = {
                    'petrolPumpID': 2,
                    'userId': 45,
                    'fuelDataKey': "dailySalesData",
                    'jsonInvoiceData': widget.isEdit
                        ? addNonFuelTypeJsonData()
                        : addNonFuelTypeJsonData(),
                    'filekeyname': "dailySalesReportImage",
                    "invoicePdf": selectedImage,
                    'url': widget.isEdit
                        ? "${NetworkUrl.updateDsrUrl}date=$createdDate"
                        : NetworkUrl.addDsrUrl,
                  };
                  Utils.printLog("Json Params $params");
                  final SuccessErrorMessageModel responseData;
                  if (widget.isEdit) {
                    responseData =
                        await ref.read(updateDsrProvider(params).future);
                  } else {
                    responseData =
                        await ref.read(addDsrProvider(params).future);
                  }

                  if (responseData != null) {
                    String? message = responseData.message?.isNotEmpty == true
                        ? responseData.message
                        : responseData.error;

                    Utils.printLog("Final Message: $message");

                    if (message != null && message.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Utils.showToasts(message, context, ToastGravity.CENTER);
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                        NavUtil.navigateToPushScreen(
                            context, const SalesListTabScreen());
                        ref.invalidate(getDailySalesRegisterProvider);
                      });
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                }
              } else {
                Utils.showToasts(
                    "please upload invoice PDF", context, ToastGravity.CENTER);
              }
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
              widget.isEdit ? 'Update' : 'Submit',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  bool _areAllFieldsFilled() {
    bool isFilled = true;

    // Check all tank-based controllers
    for (var controller in [
      ...dippingControllers.values,
      ...waterdippingControllers.values,
      ...openingStockControllers.values,
      ...receiptControllers.values,
      ...totalStockControllers.values,
    ]) {
      if (controller.text.trim().isEmpty) {
        isFilled = false;
        break;
      }
    }

    // Check all nozzle and dispenser controllers
    if (isFilled) {
      for (var controller in [
        ...dispenserControllers.values,
        ...nozzleControllers.values,
      ]) {
        if (controller.text.trim().isEmpty) {
          isFilled = false;
          break;
        }
      }
    }

    // Check additional specific controllers
    if (isFilled) {
      for (var controller in [
        testingQuantityController,
        yesterDaySalesController,
        toDaySalesController,
        coumlativeSalesController,
      ]) {
        if (controller.text.trim().isEmpty) {
          isFilled = false;
          break;
        }
      }
    }

    return isFilled;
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
      SalesRegisterValidationState validationState) {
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
                validationState.dipError,
                onChanged: (value) {
                  ref.read(salesRegisterProvider.notifier).clearError('dip');
                  updateDip();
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
                  ref
                      .read(salesRegisterProvider.notifier)
                      .clearError('waterDip');

                  updateDip();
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
    SalesRegisterValidationState validationState,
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
                validationState.openingStockError,
                onChanged: (value) {
                  ref
                      .read(salesRegisterProvider.notifier)
                      .clearError('openingStock');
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
                validationState.receiptError,
                onChanged: (value) {
                  updateStock();
                  ref
                      .read(salesRegisterProvider.notifier)
                      .clearError('receipt');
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
              validationState,
              onChanged: (value) {
                // ref.read(salesRegisterProvider.notifier).clearError('dip');
              },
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
                    validationState.dip,
                    onChanged: (value) {
                      // updateDipAndStock();
                      ref
                          .read(addPurchaseProvider.notifier)
                          .setInvoiceNumber(value);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void updateStock() {
    List<StockDetails> stockDetails =
        openingStockControllers.entries.map((entry) {
      final tankNumber = entry.key;
      final opening = double.tryParse(entry.value.text) ?? 0.0;
      final receipt =
          double.tryParse(receiptControllers[tankNumber]?.text ?? '') ?? 0.0;
      final total =
          double.tryParse(totalStockControllers[tankNumber]?.text ?? '') ?? 0.0;
      return StockDetails(
        id: 2,
        tankNumber: tankNumber,
        openingStock: opening,
        currentStock: total,
        petrolPumpId: 2,
        receipt: receipt,
      );
    }).toList();

    ref.read(salesRegisterProvider.notifier).setStockDetails(stockDetails);

    final jsonPayload = ref.read(salesRegisterProvider.notifier).toJsonForApi();
    Utils.printLog("Sales List $jsonPayload");
  }

  void updateDip() {
    List<DipDetails> dipDetails = dippingControllers.entries.map((entry) {
      final tankNumber = entry.key;
      final dip = double.tryParse(entry.value.text) ?? 0.0;
      final waterDip =
          double.tryParse(waterdippingControllers[tankNumber]?.text ?? '') ??
              0.0;
      return DipDetails(tankNumber: tankNumber, dip: dip, waterDip: waterDip);
    }).toList();

    ref.read(salesRegisterProvider.notifier).setDipDetails(dipDetails);

    final jsonPayload = ref.read(salesRegisterProvider.notifier).toJsonForApi();
    Utils.printLog("Dip Details List $jsonPayload");
  }

  Widget _buildDipDetails(SalesRegisterValidationState validationState) {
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
              return const Center(
                  child: Text("No stock and tank details available"));
            }

            List<Widget> dipRows = [];
            List<Widget> stockDetailRows = [];

            for (var log in data.fuelStockLog!) {
              int tankNumber = log.tankNumber!;
              double closingStock = log.closingStock ?? 0.0;

              // Controllers
              final dippingController = getDippingController(tankNumber);
              final waterdippingController =
                  getWaterDippingController(tankNumber);

              final openingController = getOpeningStockController(tankNumber);
              final receiptController = getReceiptController(tankNumber);
              final totalController = getTotalStockController(tankNumber);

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
                  validationState,
                ),
              );

              // Add Stock Detail Rows
              stockDetailRows.addAll([
                _buildStockRow(
                  context,
                  'Tank $tankNumber',
                  openingController,
                  receiptController,
                  validationState,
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

  Widget _buildMeterReading(validationState) {
    var params = jsonEncode({
      'petrolPumpId': 2,
      'partUrl': NetworkUrl.getMeterReadingUrl,
      "yesterDayDate": widget.isEdit ? createdDate : _formatApiDate(),
      'fuelType': selectedTabName
    });

    return ref.watch(getMeterReadingProvider(params)).when(
          data: (data) {
            if (data == null || data.meterReading == null) {
              return const Center(child: Text("No Meter Reading Available"));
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

  void updateSales() {
    final salesData = Sales(
      fuelType: selectedTabName,
      testingQuantity: double.tryParse(testingQuantityController.text) ?? 0.0,
      yesterdaySales: double.tryParse(yesterDaySalesController.text) ?? 0.0,
      todaysSales: double.tryParse(toDaySalesController.text) ?? 0.0,
      cumulativeSales: double.tryParse(coumlativeSalesController.text) ?? 0.0,
    );

    ref.read(salesRegisterProvider.notifier).setSalesData(salesData);

    // Now get the updated payload
    final jsonPayload = ref.read(salesRegisterProvider.notifier).toJsonForApi();
    Utils.printLog("Updated Sales Data: $jsonPayload");
  }

  Widget _buildSalesCalculationFields(validationState) {
    final validationState = ref.watch(addPurchaseProvider);
    var params = jsonEncode({
      'petrolPumpId': 2,
      'partUrl': NetworkUrl.getSalesCalculationUrl,
      "yesterDayDate": widget.isEdit ? createdDate : _formatApiDate(),
      'fuelType': selectedTabName
    });

    return ref.watch(getDailySalesProvider(params)).when(
          data: (data) {
            if (data == null || data.sale == null) {
              return const Center(
                  child: Text("No Sales Calculation Available"));
            }
            final sale = data.sale!;
            yesterDaySalesController.text = sale.yesterdaySales.toString();
            toDaySalesController.text = sale.todaysSales.toString();
            coumlativeSalesController.text = sale.cumulativeSales.toString();

            return _buildSection(
              context,
              title: 'Sales Calculations',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: buildTextField(
                          context,
                          "Testing Quantity*",
                          "Enter Name",
                          testingQuantityController,
                          validationState.advanceAmountError,
                          onChanged: (value) => {
                                ref
                                    .read(addPurchaseProvider.notifier)
                                    .setInvoiceNumber(
                                      value,
                                    ),
                                updateSales(),
                              }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildTextField(
                          context,
                          "Yesterday Sales*",
                          "Enter Name",
                          yesterDaySalesController,
                          validationState.advanceAmountError,
                          enabled: false,
                          onChanged: (value) => {
                                ref
                                    .read(addPurchaseProvider.notifier)
                                    .setInvoiceNumber(
                                      value,
                                    ),
                                updateSales(),
                              }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: buildTextField(
                          context,
                          "Today Sales*",
                          "Enter Name",
                          toDaySalesController,
                          validationState.advanceAmountError,
                          enabled: false,
                          onChanged: (value) => {
                                ref
                                    .read(addPurchaseProvider.notifier)
                                    .setInvoiceNumber(
                                      value,
                                    ),
                                updateSales(),
                              }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildTextField(
                          context,
                          "Cumulative Sales*",
                          "Enter Name",
                          coumlativeSalesController,
                          validationState.advanceAmountError,
                          enabled: false,
                          onChanged: (value) => {
                                ref
                                    .read(addPurchaseProvider.notifier)
                                    .setInvoiceNumber(
                                      value,
                                    ),
                                updateSales(),
                              }),
                    ),
                  ],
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

  Widget _buildTabButtons() {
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

  List<Map<String, dynamic>> addNonFuelTypeJsonData() {
    final jsonString = ref.read(salesRegisterProvider.notifier).toJsonForApi();
    Utils.printLog("Before Adding non fuel cdtype unit $jsonString");

    final Map<String, dynamic> singleItem = json.decode(jsonString);
    final List<Map<String, dynamic>> jsonPayload = [singleItem];

    Utils.printLog("Final non fuel type unit payload $jsonPayload");
    return jsonPayload;
  }
}

class DottedBoxCaptureButton extends ConsumerStatefulWidget {
  const DottedBoxCaptureButton({super.key});

  @override
  ConsumerState<DottedBoxCaptureButton> createState() =>
      _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState
    extends ConsumerState<DottedBoxCaptureButton> {
  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "Capture and upload physical daily sales report",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  takePicture(
                    context,
                  );
                },
                icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                label: Text(
                  "Capture",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
            )
          ],
        ),
      ),
    );
  }

  void takePicture(
    BuildContext context,
  ) {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
    });
  }
}
