// import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/preview_cso_reports.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_fuel_types_data_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_purchase_tabs_list.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_fuel_purchase_screen.dart';
import 'package:efuelsoft/model/get_cso_reports_view_model.dart';
import 'package:efuelsoft/model/view_cso_report_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/CSOReportsProvider/cso_reports_notifier.dart';
import 'package:efuelsoft/provider/CSOReportsProvider/dso_reports_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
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
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class CreateCSOReportScreen extends ConsumerStatefulWidget {
  const CreateCSOReportScreen(
      {super.key,
      required this.isEdit,
      required this.selectedMonth,
      this.fuelData});

  final bool isEdit;
  final ViewCsoListModel? fuelData;
  final String selectedMonth;

  @override
  ConsumerState<CreateCSOReportScreen> createState() =>
      _CreateCSOReportScreenState();
}

class _CreateCSOReportScreenState extends ConsumerState<CreateCSOReportScreen> {
  bool _isLoading = false;

  bool isFuelSelected = true;
  final TextEditingController serialNumberController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();

  String? invoiceDate;
  String? deliveryDate;

  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    // fromDateController.addListener(_onDateChanged);
    // toDateController.addListener(_onDateChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_hasInitialized && widget.isEdit) {
      final reportData = widget.fuelData;

      Utils.printLog("Ful Date${reportData!.toJson()}");
      if (reportData != null) {
        fromDateController.text = reportData.fromDate!;
        toDateController.text = reportData.toDate!;
        serialNumberController.text = reportData.serialNumber!.toString();

        if (reportData.csoDetailResponse != null) {
          productList = reportData.csoDetailResponse!
              .map((e) => GetCsoReportsViewModel(
                    fuelType: e.fuelType,
                    openingStock: e.openingStock,
                    receipt: e.receipt,
                    total: e.total,
                    saleStock: e.sale,
                    shortage: e.shortage.toString(),
                    balance: e.balance,
                  ))
              .toList();
        }

        _isProductListInitialized = true;
      }

      _hasInitialized = true;
    }
  }

  // @override
  // void initState() {
  //   super.initState();

  //   fromDateController.addListener(_onDateChanged);
  //   toDateController.addListener(_onDateChanged);

  //   if (widget.isEdit) {
  //     final reportData = widget.fuelData;
  //     if (reportData != null) {
  //       fromDateController.text = Utils.toSlashDateFormat(reportData.fromDate!);
  //       toDateController.text = Utils.toSlashDateFormat(reportData.toDate!);
  //       serialNumberController.text =
  //           reportData.serialNumber!.toStringAsFixed(2);

  //       if (reportData.csoDetailResponse != null) {
  //         productList = reportData.csoDetailResponse!
  //             .map((e) => GetCsoReportsViewModel(
  //                   fuelType: e.fuelType,
  //                   openingStock: e.openingStock,
  //                   receipt: e.receipt,
  //                   total: e.total,
  //                   saleStock: e.sale,
  //                   shortage: e.shortage.toString(),
  //                   balance: e.balance,
  //                 ))
  //             .toList();
  //       }

  //       _isProductListInitialized = true;
  //     }
  //   }
  // }

  // void _onDateChanged() {
  //   if (fromDateController.text.isNotEmpty &&
  //       toDateController.text.isNotEmpty) {
  //     final params = jsonEncode({
  //       'fromDate': fromDateController.text,
  //       'toDate': toDateController.text,
  //       'partUrl': NetworkUrl.getCsoReportsUrl,
  //     });

  //     setState(() {
  //       _isProductListInitialized = false;
  //     });

  //     ref.invalidate(getCSOReportsViewProvider(params));
  //   }
  // }

  @override
  void dispose() {
    // fromDateController.removeListener(_onDateChanged);
    // toDateController.removeListener(_onDateChanged);
    fromDateController.dispose();
    toDateController.dispose();
    serialNumberController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> selectedFuelTypes = [];

  void submitData() {
    if (fromDateController.text.isEmpty || toDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "are required",
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      );
      return;
    }

    Map<String, dynamic> requestData = {
      "petrolPumpId": 2,
      "fromDate": fromDateController.text,
      "toDate": toDateController.text,
      "serialNumber": serialNumberController.text,
      "csoReportDetails": productList.map((e) => e.toJson()).toList(),
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PreviewScreen(data: requestData, isEdit: widget.isEdit),
      ),
    );

    Utils.printLog("Final Data $requestData");
  }

  bool _isProductListInitialized = false;

  @override
  Widget build(BuildContext context) {
    return _buildFuelTab(context, ref);
  }

  List<GetCsoReportsViewModel> productList = [];

  Widget _buildFuelTab(BuildContext context, WidgetRef ref) {
    var params = jsonEncode({
      'fromDate': fromDateController.text,
      'toDate': toDateController.text,
      'partUrl': NetworkUrl.getCsoReportsUrl,
    });
    final fuelTypes =
        (fromDateController.text.isNotEmpty && toDateController.text.isNotEmpty)
            ? ref.watch(getCSOReportsViewProvider(params))
            : null;

    final invoice = ref.watch(dsoReportsFormProvider);

    return Scaffold(
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: submitData,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_12,
              ),
            ),
            child: Text(
              "Continue",
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date & S.No",
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_18),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateField("From*", fromDateController),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildDateField("To*", toDateController),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                            context,
                            "Serial No*",
                            "Enter Number",
                            serialNumberController,
                            invoice.serialNumber,
                            isNumKeyboard: true,
                            onChanged: (value) => {}),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (fromDateController.text.isNotEmpty &&
                toDateController.text.isNotEmpty &&
                fuelTypes != null)
              Text(
                "CSO Report Details",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18),
              ),
            if (fromDateController.text.isNotEmpty &&
                toDateController.text.isNotEmpty &&
                fuelTypes != null)
              fuelTypes.when(
                data: (data) {
                  if (data == null || data.isEmpty) {
                    return Container(
                      width: double.infinity,
                      child: Center(
                        child: Text(
                          "No Data Found",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_18,
                          ),
                        ),
                      ),
                    );
                  }

                  // Initialize error state for each fuel item
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref
                        .read(dsoReportsFormProvider.notifier)
                        .initializeErrorsForFuelItems(data.length);
                  });

                  if (!_isProductListInitialized) {
                    productList =
                        List.generate(data.length, (index) => data[index]);
                    _isProductListInitialized = true;
                  }

                  return ListView.builder(
                    itemCount: data.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return FuelFormCard(
                        fuelType: data[index],
                        index: index,
                        onUpdate: (updatedProduct) {
                          Utils.printLog(
                              "Updated Product ${updatedProduct.toJson()}");
                          setState(() {
                            productList[index] = updatedProduct;
                          });
                        },
                      );
                    },
                  );
                },
                loading: () => Center(child: ColorLoader3()),
                error: (error, stackTrace) => Center(
                  child: Text(
                    "Error loading data",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              )
            else
              Container(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField(
      String label, TextEditingController selectedController) {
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
        TextFormField(
          readOnly: true,
          controller: selectedController,
          onTap: () => _selectDate(label),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: const Color(0xFF666666),
                height: 18.8,
                width: 15,
              ),
              onPressed: () => _selectDate(label),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "DD/MM/YYYY",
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

            // Focused Border (When clicked)
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF007A4D),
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
                color: Colors.red,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  DateTime? toDateTime;
  DateTime? fromDateTime;

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(const Duration(days: 0)),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        String formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          Utils.printLog(label);
          if (label == "From*") {
            if (fromDateTime != null && date.isAfter(toDateTime!)) {
              Fluttertoast.showToast(msg: "From Date cannot be after To Date");
              fromDateController.clear();
              fromDateTime = null;
              invoiceDate = '';
              ref.read(invoiceProvider.notifier).setInvoiceDate('');
            } else {
              fromDateController.text = formattedDate;
              fromDateTime = date;
              invoiceDate = formattedDate;
              ref.read(invoiceProvider.notifier).setInvoiceDate(formattedDate);
            }
          } else {
            if (toDateTime != null && date.isBefore(fromDateTime!)) {
              Fluttertoast.showToast(msg: "To Date cannot be before From Date");
              toDateController.clear();
              toDateTime = null;
              deliveryDate = '';
              ref.read(invoiceProvider.notifier).setDeliveryDate('');
            } else {
              toDateController.text = formattedDate;
              toDateTime = date;
              deliveryDate = formattedDate;
              ref.read(invoiceProvider.notifier).setDeliveryDate(formattedDate);
            }
          }
        });
      },
      // currentTime: minDate,
      locale: picker.LocaleType.en,
    );
  }

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool enabled = true,
    bool isNumKeyboard = true,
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
            inputFormatters: isNumKeyboard
                ? [FilteringTextInputFormatter.digitsOnly]
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX)
                  ],
            keyboardType:
                isNumKeyboard ? TextInputType.number : TextInputType.text,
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

class FuelFormCard extends ConsumerStatefulWidget {
  final GetCsoReportsViewModel fuelType;
  final int index;
  final Function(GetCsoReportsViewModel) onUpdate;

  const FuelFormCard(
      {super.key,
      required this.fuelType,
      required this.index,
      required this.onUpdate});

  @override
  ConsumerState<FuelFormCard> createState() => _FuelFormCardState();
}

class _FuelFormCardState extends ConsumerState<FuelFormCard> {
  final TextEditingController openingStockController = TextEditingController();
  final TextEditingController receiptPeriodController = TextEditingController();
  final TextEditingController totalController = TextEditingController();
  final TextEditingController salesPeriodController = TextEditingController();
  final TextEditingController shortageController = TextEditingController();
  final TextEditingController balanceController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    openingStockController.text =
        widget.fuelType.openingStock!.toStringAsFixed(2);
    receiptPeriodController.text = widget.fuelType.receipt!.toStringAsFixed(2);
    totalController.text = widget.fuelType.total!.toStringAsFixed(2);
    salesPeriodController.text = widget.fuelType.saleStock!.toStringAsFixed(2);
    balanceController.text = widget.fuelType.balance!.toStringAsFixed(2);
  }

  void updateProduct() {
    final fuelData = widget.fuelType;
    widget.onUpdate(
      GetCsoReportsViewModel(
        fuelType: fuelData.fuelType,
        openingStock: fuelData.openingStock,
        saleStock: fuelData.saleStock,
        receipt: fuelData.receipt,
        total: fuelData.total,
        balance: fuelData.balance,
        shortage: shortageController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(dsoReportsFormProvider);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.fuelType.fuelType ?? "",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_18),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: buildTextField(context, "Opening Stock Position*",
                    "Enter Number", openingStockController, null,
                    isNumKeyboard: true,
                    enabled: false,
                    onChanged: (value) => {}),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: buildTextField(context, "Receipt During the Period*",
                    "Enter Number", receiptPeriodController, null,
                    isNumKeyboard: true,
                    enabled: false,
                    onChanged: (value) => {}),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: buildTextField(
                    context, "Total*", "Enter Number", totalController, null,
                    isNumKeyboard: true,
                    enabled: false,
                    onChanged: (value) => {}),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildTextField(context, "Sales During the Period*",
                    "Enter Number", salesPeriodController, null,
                    isNumKeyboard: true,
                    enabled: false,
                    onChanged: (value) => {}),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: buildTextField(
                  context,
                  "Shortage*",
                  "Enter Number",
                  shortageController,
                  formState.shortageErrors.length > widget.index
                      ? formState.shortageErrors[widget.index]
                      : null,
                  isNumKeyboard: true,
                  onChanged: (value) {
                    updateProduct();
                    ref
                        .read(dsoReportsFormProvider.notifier)
                        .updateShortageAt(widget.index, value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildTextField(context, "Balance*", "Enter Number",
                    balanceController, null,
                    isNumKeyboard: true,
                    enabled: false,
                    onChanged: (value) => {}),
              ),
            ],
          ),
        ],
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
    bool enabled = true,
    bool isNumKeyboard = true,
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
            inputFormatters: isNumKeyboard
                ? [FilteringTextInputFormatter.digitsOnly]
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX)
                  ],
            keyboardType:
                isNumKeyboard ? TextInputType.number : TextInputType.text,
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
