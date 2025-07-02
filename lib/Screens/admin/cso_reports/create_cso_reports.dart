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
  final ViewCsoListModel? fuelData;

  const CreateCSOReportScreen({
    super.key,
    required this.isEdit,
    required this.selectedMonth,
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
  String? invoiceDate, deliveryDate;

  int petrolPumpId = 0;
  bool hasInitialized = false;
  bool isProductListInitialized = false;
  List<GetCsoReportsViewModel> productList = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (hasInitialized || !widget.isEdit || widget.fuelData == null) return;

    final report = widget.fuelData!;
    fromDateController.text = report.fromDate ?? '';
    toDateController.text = report.toDate ?? '';
    serialNumberController.text = report.serialNumber?.toString() ?? '';

    if (report.csoDetailResponse != null) {
      productList = report.csoDetailResponse!
          .map(
            (e) => GetCsoReportsViewModel(
              fuelType: e.fuelType,
              openingStock: e.openingStock,
              receipt: e.receipt,
              total: e.total,
              saleStock: e.sale,
              shortage: e.shortage.toString(),
              balance: e.balance,
            ),
          )
          .toList();
    }

    isProductListInitialized = true;
    hasInitialized = true;
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    serialNumberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(containerHeight: 210.0),
      minTime: now,
      maxTime: DateTime(2100),
      showTitleActions: true,
      onConfirm: (date) {
        final formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          if (label == "From*") {
            if (toDateTime != null && date.isAfter(toDateTime!)) {
              Fluttertoast.showToast(msg: "From Date cannot be after To Date");
              fromDateController.clear();
              fromDateTime = null;
            } else {
              fromDateController.text = formattedDate;
              fromDateTime = date;
              invoiceDate = formattedDate;
              ref.read(invoiceProvider.notifier).setInvoiceDate(formattedDate);
            }
          } else {
            if (fromDateTime != null && date.isBefore(fromDateTime!)) {
              Fluttertoast.showToast(msg: "To Date cannot be before From Date");
              toDateController.clear();
              toDateTime = null;
            } else {
              toDateController.text = formattedDate;
              toDateTime = date;
              deliveryDate = formattedDate;
              ref.read(invoiceProvider.notifier).setDeliveryDate(formattedDate);
            }
          }
        });
      },
      locale: picker.LocaleType.en,
    );
  }

  void _submitForm() {
    if (fromDateController.text.isEmpty || toDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("All fields are required.",
              style: AppStyles.customTextStyle(
                  context, Colors.white, FontWeight.w500, 16)),
        ),
      );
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(data: data, isEdit: widget.isEdit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final invoice = ref.watch(dsoReportsFormProvider);
    final params = jsonEncode({
      'fromDate': fromDateController.text,
      'toDate': toDateController.text,
      'partUrl': NetworkUrl.getCsoReportsUrl,
    });

    final fuelTypes =
        (fromDateController.text.isNotEmpty && toDateController.text.isNotEmpty)
            ? ref.watch(getCSOReportsViewProvider(params))
            : null;

    return Scaffold(
      bottomNavigationBar: _buildContinueButton(context),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _buildDateSerialCard(context, invoice),
          const SizedBox(height: 10),
          if (fuelTypes != null) _buildFuelList(fuelTypes),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ElevatedButton(
        onPressed: _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff06883E),
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text("Continue",
            style: AppStyles.customTextStyle(context, Colors.white,
                FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      ),
    );
  }

  Widget _buildDateSerialCard(BuildContext context, CsoReportsState invoice) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(context, "Date & S.No"),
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
  }

  Widget _buildFuelList(AsyncValue<List<GetCsoReportsViewModel>> fuelTypes) {
    return fuelTypes.when(
      data: (data) {
        if (data.isEmpty) {
          return _buildEmptyMessage("No fuel data available");
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref
              .read(dsoReportsFormProvider.notifier)
              .initializeErrorsForFuelItems(data.length);
        });

        if (!isProductListInitialized) {
          productList = List.from(data);
          isProductListInitialized = true;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, "CSO Report Details"),
            ListView.builder(
              itemCount: data.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (ctx, i) {
                return FuelFormCard(
                  fuelType: data[i],
                  index: i,
                  onUpdate: (updated) => setState(() {
                    productList[i] = updated;
                  }),
                );
              },
            ),
          ],
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (e, _) => _buildEmptyMessage("Failed to load data"),
    );
  }

  Widget _buildEmptyMessage(String msg) => Center(
        child: Text(
          msg,
          style: AppStyles.customTextStyle(
              context, Constant.BLACK_PRIMARY, FontWeight.w500, 16),
        ),
      );

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: AppStyles.customTextStyle(
          context, Constant.BLACK_PRIMARY, FontWeight.w500, 18),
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
                child: CommonTextFieldWidget(
                  header: "Opening Stock Position*",
                  placeholder: "Enter Number*",
                  errorText: null,
                  controller: openingStockController,
                  onChanged: (value) {},
                  isReadOnly: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Receipt During the Period*",
                  placeholder: "Enter Number*",
                  errorText: null,
                  controller: receiptPeriodController,
                  onChanged: (value) {},
                  isReadOnly: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Total*",
                  placeholder: "Enter Number*",
                  errorText: null,
                  controller: totalController,
                  onChanged: (value) {},
                  isReadOnly: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Sales During the Period*",
                  placeholder: "Enter Number*",
                  errorText: null,
                  controller: salesPeriodController,
                  onChanged: (value) {},
                  isReadOnly: true,
                ),
              ),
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
                    updateProduct();
                    ref
                        .read(dsoReportsFormProvider.notifier)
                        .updateShortageAt(widget.index, value);
                  },
                  isNumberEnable: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Balance*",
                  placeholder: "Enter Number*",
                  errorText: null,
                  controller: balanceController,
                  onChanged: (value) {},
                  isReadOnly: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
