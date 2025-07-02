import 'package:efuelsoft/Screens/admin/cso_reports/cso_reports_tabs.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/preview_cso_reports.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/CSOReportsProvider/cso_reports_notifier.dart';
import 'package:efuelsoft/provider/CSOReportsProvider/dso_reports_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class CreateCSOReportScreen extends ConsumerStatefulWidget {
  final bool isEdit;
  final String selectedMonth;
  final ReportPeriod selectedTab;
  final ViewCsoListModel? fuelData;

  const CreateCSOReportScreen({
    super.key,
    required this.isEdit,
    required this.selectedMonth,
    required this.selectedTab,
    this.fuelData,
  });

  @override
  ConsumerState<CreateCSOReportScreen> createState() =>
      _CreateCSOReportScreenState();
}

class _CreateCSOReportScreenState extends ConsumerState<CreateCSOReportScreen> {
  final fromDateController = TextEditingController();
  final toDateController = TextEditingController();
  final serialNumberController = TextEditingController();

  DateTime? fromDateTime, toDateTime;
  int petrolPumpId = 0;
  bool hasInitialized = false;
  List<CsoReportRequiredData> productList = [];

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (widget.isEdit && widget.fuelData != null) _initializeEditData();
    setState(() {});
  }

  void _initializeEditData() {
    final report = widget.fuelData!;
    fromDateController.text = report.fromDate ?? '';
    toDateController.text = report.toDate ?? '';
    serialNumberController.text = report.serialNumber?.toString() ?? '';

    productList = report.csoDetailResponse!
        .map((e) => CsoReportRequiredData(
              fuelType: e.fuelType,
              openingStock: e.openingStock,
              receipt: e.receipt,
              total: e.total,
              saleStock: e.sale,
              shortage: e.shortage,
              balance: e.balance,
            ))
        .toList();
    hasInitialized = true;
  }

  Future<void> _selectDate(String label) async {
    final now = DateTime.now();
    final monthIndex = ListUtil.monthList.indexOf(widget.selectedMonth) + 1;
    final year = now.year;
    final firstDay = DateTime(year, monthIndex, 1);
    final lastDay = DateTime(year, monthIndex + 1, 0);
    final minDate = widget.selectedTab == ReportPeriod.firstHalf
        ? firstDay
        : DateTime(year, monthIndex, 16);
    final maxDate = widget.selectedTab == ReportPeriod.firstHalf
        ? DateTime(year, monthIndex, 15)
        : lastDay;

    picker.DatePicker.showDatePicker(
      context,
      minTime: minDate,
      maxTime: maxDate,
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      onConfirm: (date) => _handleDateConfirmed(label, date),
      locale: picker.LocaleType.en,
    );
  }

  void _handleDateConfirmed(String label, DateTime date) {
    final formatted = DateFormat('dd/MM/yyyy').format(date);
    setState(() {
      if (label == "From*") {
        if (toDateTime != null && date.isAfter(toDateTime!)) {
          Fluttertoast.showToast(msg: "From Date cannot be after To Date");
          fromDateController.clear();
          fromDateTime = null;
        } else {
          fromDateTime = date;
          fromDateController.text = formatted;
          ref.read(invoiceProvider.notifier).setInvoiceDate(formatted);
        }
      } else {
        if (fromDateTime != null && date.isBefore(fromDateTime!)) {
          Fluttertoast.showToast(msg: "To Date cannot be before From Date");
          toDateController.clear();
          toDateTime = null;
        } else {
          toDateTime = date;
          toDateController.text = formatted;
          ref.read(invoiceProvider.notifier).setDeliveryDate(formatted);
        }
      }
    });
  }

  void _submitForm() {
    if (fromDateController.text.isEmpty || toDateController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("All fields are required.")));
      return;
    }

    final data = {
      "petrolPumpId": petrolPumpId,
      "fromDate": fromDateController.text,
      "toDate": toDateController.text,
      "serialNumber": serialNumberController.text,
      "csoReportDetails": productList.map((e) => e.toJson()).toList(),
    };

    Utils.printLog("Submitted Data: $data");
    NavUtil.navigateToPushScreen(
        context, PreviewScreen(data: data, isEdit: widget.isEdit));
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    serialNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final invoice = ref.watch(dsoReportsFormProvider);
    final params = jsonEncode({
      'fromDate': fromDateController.text,
      'toDate': toDateController.text,
      'partUrl': NetworkUrl.getCsoReportsUrl,
      'petrolPumpId': petrolPumpId,
    });

    final fuelTypes =
        (fromDateController.text.isNotEmpty && toDateController.text.isNotEmpty)
            ? ref.watch(getCSOReportsViewProvider(params))
            : null;

    return Scaffold(
      bottomNavigationBar: _buildContinueButton(),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _buildDateSerialCard(invoice),
          const SizedBox(height: 10),
          if (fuelTypes != null) _buildFuelList(fuelTypes),
        ],
      ),
    );
  }

  Widget _buildContinueButton() => Container(
        color: Colors.white,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        child: ElevatedButton(
          onPressed: _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text("Continue",
              style: AppStyles.customTextStyle(
                  context, Colors.white, FontWeight.w500, 16)),
        ),
      );

  Widget _buildDateSerialCard(CsoReportsState invoice) => Container(
        padding: const EdgeInsets.all(14),
        decoration: AppStyles.cardContainerDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Date & S.No"),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CommonDateFieldWidget(
                    header: "From*",
                    controller: fromDateController,
                    errorText: null,
                    onTaped: (_) => _selectDate("From*"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CommonDateFieldWidget(
                    header: "To*",
                    controller: toDateController,
                    errorText: null,
                    onTaped: (_) => _selectDate("To*"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CommonTextFieldWidget(
              header: "Serial No*",
              placeholder: "Enter Serial No*",
              errorText: invoice.serialNumber,
              controller: serialNumberController,
              isNumberEnable: true,
            ),
          ],
        ),
      );

  Widget _buildFuelList(AsyncValue<GetCsoReportsViewModel> fuelTypes) =>
      fuelTypes.when(
        data: (data) {
          final fuelData = data.csoReportRequiredData;
          if (fuelData == null) {
            return _buildEmptyMessage("No fuel data available");
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(dsoReportsFormProvider.notifier)
                .initializeErrorsForFuelItems(fuelData.length);
          });

          if (!hasInitialized) {
            productList = List.from(fuelData);
            hasInitialized = true;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("CSO Report Details"),
              ListView.builder(
                itemCount: fuelData.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (ctx, i) => FuelFormCard(
                  fuelData: fuelData[i],
                  index: i,
                  onUpdate: (updated) =>
                      setState(() => productList[i] = updated),
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: ColorLoader3()),
        error: (e, _) => _buildEmptyMessage("Failed to load data"),
      );

  Widget _buildEmptyMessage(String msg) => Center(
        child: Text(msg,
            style: AppStyles.customTextStyle(
                context, Colors.black, FontWeight.w500, 16)),
      );

  Widget _buildSectionTitle(String title) => Text(
        title,
        style: AppStyles.customTextStyle(
            context, Colors.black, FontWeight.w500, 18),
      );
}

class FuelFormCard extends ConsumerStatefulWidget {
  final CsoReportRequiredData fuelData;
  final int index;
  final Function(CsoReportRequiredData) onUpdate;

  const FuelFormCard(
      {super.key,
      required this.fuelData,
      required this.index,
      required this.onUpdate});

  @override
  ConsumerState<FuelFormCard> createState() => _FuelFormCardState();
}

class _FuelFormCardState extends ConsumerState<FuelFormCard> {
  final openingStockController = TextEditingController();
  final receiptController = TextEditingController();
  final totalController = TextEditingController();
  final salesController = TextEditingController();
  final shortageController = TextEditingController();
  final balanceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    openingStockController.text =
        widget.fuelData.openingStock?.toStringAsFixed(2) ?? "";
    receiptController.text = widget.fuelData.receipt?.toStringAsFixed(2) ?? "";
    totalController.text = widget.fuelData.total?.toStringAsFixed(2) ?? "";
    salesController.text = widget.fuelData.saleStock?.toStringAsFixed(2) ?? "";
    balanceController.text = widget.fuelData.balance?.toStringAsFixed(2) ?? "";
  }

  void updateFuelData() {
    // Parse values safely
    final sales = double.tryParse(salesController.text) ?? 0.0;
    final shortage = double.tryParse(shortageController.text) ?? 0.0;
    final total = double.tryParse(totalController.text) ?? 0.0;

    // Calculate balance
    final balance = total - (sales + shortage);

    // Update balance controller text
    balanceController.text = balance.toStringAsFixed(2);

    // Call the update callback with updated data
    widget.onUpdate(
      CsoReportRequiredData(
        fuelType: widget.fuelData.fuelType,
        openingStock: widget.fuelData.openingStock,
        receipt: widget.fuelData.receipt,
        total: widget.fuelData.total,
        saleStock: widget.fuelData.saleStock,
        shortage: shortage,
        balance: balance,
      ),
    );
  }

  // void updateFuelData() {
  //   final total = salesController.text + shortageController.text;
  //   balanceController.text = total - totalController.text;
  //   widget.onUpdate(
  //     CsoReportRequiredData(
  //       fuelType: widget.fuelData.fuelType,
  //       openingStock: widget.fuelData.openingStock,
  //       receipt: widget.fuelData.receipt,
  //       total: widget.fuelData.total,
  //       saleStock: widget.fuelData.saleStock,
  //       shortage: shortageController.text.isNotEmpty
  //           ? double.tryParse(shortageController.text)
  //           : null,
  //       balance: widget.fuelData.balance,
  //     ),
  //   );
  // }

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
            widget.fuelData.fuelType ?? "",
            style: AppStyles.customTextStyle(
                context, Colors.black, FontWeight.w500, 18),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _readOnlyField(
                      "Opening Stock Position*", openingStockController)),
              const SizedBox(width: 10),
              Expanded(
                  child: _readOnlyField(
                      "Receipt During the Period*", receiptController)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _readOnlyField("Total*", totalController)),
              const SizedBox(width: 10),
              Expanded(
                  child: _readOnlyField(
                      "Sales During the Period*", salesController)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Shortage*",
                  placeholder: "Enter Number*",
                  errorText: formState.shortageErrors.length > widget.index
                      ? formState.shortageErrors[widget.index]
                      : null,
                  controller: shortageController,
                  onChanged: (value) {
                    updateFuelData();
                    ref
                        .read(dsoReportsFormProvider.notifier)
                        .updateShortageAt(widget.index, value);
                  },
                  isNumberEnable: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: _readOnlyField("Balance*", balanceController)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _readOnlyField(String header, TextEditingController controller) {
    return CommonTextFieldWidget(
      header: header,
      placeholder: "Enter Number*",
      errorText: null,
      controller: controller,
      onChanged: (value) {},
      isReadOnly: true,
    );
  }
}




// import 'package:efuelsoft/Screens/admin/cso_reports/preview_cso_reports.dart';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/CSOReportsProvider/cso_reports_notifier.dart';
// import 'package:efuelsoft/provider/CSOReportsProvider/dso_reports_provider.dart';
// import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
// import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
//     as picker;

// class CreateCSOReportScreen extends ConsumerStatefulWidget {
//   final bool isEdit;
//   final String selectedMonth;
//   final ViewCsoListModel? fuelData;

//   const CreateCSOReportScreen({
//     super.key,
//     required this.isEdit,
//     required this.selectedMonth,
//     this.fuelData,
//   });

//   @override
//   ConsumerState<CreateCSOReportScreen> createState() =>
//       _CreateCSOReportScreenState();
// }

// class _CreateCSOReportScreenState extends ConsumerState<CreateCSOReportScreen> {
//   final fromDateController = TextEditingController();
//   final toDateController = TextEditingController();
//   final serialNumberController = TextEditingController();

//   DateTime? fromDateTime, toDateTime;
//   String? invoiceDate, deliveryDate;

//   int petrolPumpId = 0;
//   bool hasInitialized = false;
//   bool isProductListInitialized = false;
//   List<GetCsoReportsViewModel> productList = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadUser();
//   }

//   Future<void> _loadUser() async {
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     if (mounted) setState(() {});
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     if (hasInitialized || !widget.isEdit || widget.fuelData == null) return;

//     final report = widget.fuelData!;
//     fromDateController.text = report.fromDate ?? '';
//     toDateController.text = report.toDate ?? '';
//     serialNumberController.text = report.serialNumber?.toString() ?? '';

//     if (report.csoDetailResponse != null) {
//       productList = report.csoDetailResponse!
//           .map(
//             (e) => GetCsoReportsViewModel(
//               fuelType: e.fuelType,
//               openingStock: e.openingStock,
//               receipt: e.receipt,
//               total: e.total,
//               saleStock: e.sale,
//               shortage: e.shortage.toString(),
//               balance: e.balance,
//             ),
//           )
//           .toList();
//     }

//     isProductListInitialized = true;
//     hasInitialized = true;
//   }

//   @override
//   void dispose() {
//     fromDateController.dispose();
//     toDateController.dispose();
//     serialNumberController.dispose();
//     super.dispose();
//   }

//   Future<void> _selectDate(String label) async {
//     DateTime now = DateTime.now();

//     picker.DatePicker.showDatePicker(
//       context,
//       theme: const picker.DatePickerTheme(containerHeight: 210.0),
//       minTime: now,
//       maxTime: DateTime(2100),
//       showTitleActions: true,
//       onConfirm: (date) {
//         final formattedDate = DateFormat('dd/MM/yyyy').format(date);
//         setState(() {
//           if (label == "From*") {
//             if (toDateTime != null && date.isAfter(toDateTime!)) {
//               Fluttertoast.showToast(msg: "From Date cannot be after To Date");
//               fromDateController.clear();
//               fromDateTime = null;
//             } else {
//               fromDateController.text = formattedDate;
//               fromDateTime = date;
//               invoiceDate = formattedDate;
//               ref.read(invoiceProvider.notifier).setInvoiceDate(formattedDate);
//             }
//           } else {
//             if (fromDateTime != null && date.isBefore(fromDateTime!)) {
//               Fluttertoast.showToast(msg: "To Date cannot be before From Date");
//               toDateController.clear();
//               toDateTime = null;
//             } else {
//               toDateController.text = formattedDate;
//               toDateTime = date;
//               deliveryDate = formattedDate;
//               ref.read(invoiceProvider.notifier).setDeliveryDate(formattedDate);
//             }
//           }
//         });
//       },
//       locale: picker.LocaleType.en,
//     );
//   }

//   void _submitForm() {
//     if (fromDateController.text.isEmpty || toDateController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("All fields are required.",
//               style: AppStyles.customTextStyle(
//                   context, Colors.white, FontWeight.w500, 16)),
//         ),
//       );
//       return;
//     }

//     final data = {
//       "petrolPumpId": petrolPumpId,
//       "fromDate": fromDateController.text,
//       "toDate": toDateController.text,
//       "serialNumber": serialNumberController.text,
//       "csoReportDetails": productList.map((e) => e.toJson()).toList(),
//     };

//     Utils.printLog("Submitted Data: $data");
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => PreviewScreen(data: data, isEdit: widget.isEdit),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final invoice = ref.watch(dsoReportsFormProvider);
//     final params = jsonEncode({
//       'fromDate': fromDateController.text,
//       'toDate': toDateController.text,
//       'partUrl': NetworkUrl.getCsoReportsUrl,
//     });

//     final fuelTypes =
//         (fromDateController.text.isNotEmpty && toDateController.text.isNotEmpty)
//             ? ref.watch(getCSOReportsViewProvider(params))
//             : null;

//     return Scaffold(
//       bottomNavigationBar: _buildContinueButton(context),
//       body: ListView(
//         padding: const EdgeInsets.all(10),
//         children: [
//           _buildDateSerialCard(context, invoice),
//           const SizedBox(height: 10),
//           if (fuelTypes != null) _buildFuelList(fuelTypes),
//           const SizedBox(height: 24),
//         ],
//       ),
//     );
//   }

//   Widget _buildContinueButton(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       height: 50,
//       padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
//       child: ElevatedButton(
//         onPressed: _submitForm,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xff06883E),
//           foregroundColor: Colors.white,
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//         child: Text("Continue",
//             style: AppStyles.customTextStyle(context, Colors.white,
//                 FontWeight.w500, Constant.CONTAINER_SIZE_16)),
//       ),
//     );
//   }

//   Widget _buildDateSerialCard(BuildContext context, CsoReportsState invoice) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionTitle(context, "Date & S.No"),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: CommonDateFieldWidget(
//                   header: "From*",
//                   controller: fromDateController,
//                   errorText: null,
//                   onTaped: (_) => _selectDate("From*"),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: CommonDateFieldWidget(
//                   header: "To*",
//                   controller: toDateController,
//                   errorText: null,
//                   onTaped: (_) => _selectDate("To*"),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           CommonTextFieldWidget(
//             header: "Serial No*",
//             placeholder: "Enter Serial No*",
//             errorText: invoice.serialNumber,
//             controller: serialNumberController,
//             isNumberEnable: true,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFuelList(AsyncValue<List<GetCsoReportsViewModel>> fuelTypes) {
//     return fuelTypes.when(
//       data: (data) {
//         if (data.isEmpty) {
//           return _buildEmptyMessage("No fuel data available");
//         }

//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           ref
//               .read(dsoReportsFormProvider.notifier)
//               .initializeErrorsForFuelItems(data.length);
//         });

//         if (!isProductListInitialized) {
//           productList = List.from(data);
//           isProductListInitialized = true;
//         }

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildSectionTitle(context, "CSO Report Details"),
//             ListView.builder(
//               itemCount: data.length,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemBuilder: (ctx, i) {
//                 return FuelFormCard(
//                   fuelType: data[i],
//                   index: i,
//                   onUpdate: (updated) => setState(() {
//                     productList[i] = updated;
//                   }),
//                 );
//               },
//             ),
//           ],
//         );
//       },
//       loading: () => Center(child: ColorLoader3()),
//       error: (e, _) => _buildEmptyMessage("Failed to load data"),
//     );
//   }

//   Widget _buildEmptyMessage(String msg) => Center(
//         child: Text(
//           msg,
//           style: AppStyles.customTextStyle(
//               context, Constant.BLACK_PRIMARY, FontWeight.w500, 16),
//         ),
//       );

//   Widget _buildSectionTitle(BuildContext context, String title) {
//     return Text(
//       title,
//       style: AppStyles.customTextStyle(
//           context, Constant.BLACK_PRIMARY, FontWeight.w500, 18),
//     );
//   }
// }

// class FuelFormCard extends ConsumerStatefulWidget {
//   final GetCsoReportsViewModel fuelType;
//   final int index;
//   final Function(GetCsoReportsViewModel) onUpdate;

//   const FuelFormCard(
//       {super.key,
//       required this.fuelType,
//       required this.index,
//       required this.onUpdate});

//   @override
//   ConsumerState<FuelFormCard> createState() => _FuelFormCardState();
// }

// class _FuelFormCardState extends ConsumerState<FuelFormCard> {
//   final TextEditingController openingStockController = TextEditingController();
//   final TextEditingController receiptPeriodController = TextEditingController();
//   final TextEditingController totalController = TextEditingController();
//   final TextEditingController salesPeriodController = TextEditingController();
//   final TextEditingController shortageController = TextEditingController();
//   final TextEditingController balanceController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();

//     openingStockController.text =
//         widget.fuelType.openingStock!.toStringAsFixed(2);
//     receiptPeriodController.text = widget.fuelType.receipt!.toStringAsFixed(2);
//     totalController.text = widget.fuelType.total!.toStringAsFixed(2);
//     salesPeriodController.text = widget.fuelType.saleStock!.toStringAsFixed(2);
//     balanceController.text = widget.fuelType.balance!.toStringAsFixed(2);
//   }

//   void updateProduct() {
//     final fuelData = widget.fuelType;
//     widget.onUpdate(
//       GetCsoReportsViewModel(
//         fuelType: fuelData.fuelType,
//         openingStock: fuelData.openingStock,
//         saleStock: fuelData.saleStock,
//         receipt: fuelData.receipt,
//         total: fuelData.total,
//         balance: fuelData.balance,
//         shortage: shortageController.text,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final formState = ref.watch(dsoReportsFormProvider);

//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       padding: const EdgeInsets.all(10),
//       decoration: AppStyles.listCardContainerDecoration(context),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             widget.fuelType.fuelType ?? "",
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 FontWeight.w500, Constant.CONTAINER_SIZE_18),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Opening Stock Position*",
//                   placeholder: "Enter Number*",
//                   errorText: null,
//                   controller: openingStockController,
//                   onChanged: (value) {},
//                   isReadOnly: true,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Receipt During the Period*",
//                   placeholder: "Enter Number*",
//                   errorText: null,
//                   controller: receiptPeriodController,
//                   onChanged: (value) {},
//                   isReadOnly: true,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Total*",
//                   placeholder: "Enter Number*",
//                   errorText: null,
//                   controller: totalController,
//                   onChanged: (value) {},
//                   isReadOnly: true,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Sales During the Period*",
//                   placeholder: "Enter Number*",
//                   errorText: null,
//                   controller: salesPeriodController,
//                   onChanged: (value) {},
//                   isReadOnly: true,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Shortage*",
//                   placeholder: "Enter Number*",
//                   errorText: formState.shortageErrors.length > widget.index
//                       ? formState.shortageErrors[widget.index]
//                       : null,
//                   controller: shortageController,
//                   onChanged: (value) {
//                     updateProduct();
//                     ref
//                         .read(dsoReportsFormProvider.notifier)
//                         .updateShortageAt(widget.index, value);
//                   },
//                   isNumberEnable: true,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: CommonTextFieldWidget(
//                   header: "Balance*",
//                   placeholder: "Enter Number*",
//                   errorText: null,
//                   controller: balanceController,
//                   onChanged: (value) {},
//                   isReadOnly: true,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
