import 'package:efuelsoft/Screens/admin/sales/sales_calculation/create_sales_calculation_screens/create_fuel_sale.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';

class NozzleSectionWidget extends ConsumerStatefulWidget {
  final int id;
  final String nozzle;
  final String nozzleNumber;
  final String opening;
  final String dispensingUnit;
  final double pricePerLiter;
  final String cumulativeVolume;
  final String? fuelType;

  final Map<String, List<NozzleReadings>> readingsByUnit;
  final Map<String, List<dynamic>> receiptImages;
  final Map<String, TextEditingController> dateControllers;
  final Map<String, TextEditingController> timeControllers;
  final Map<String, dynamic> finalData;

  final String saleDate;

  const NozzleSectionWidget({
    super.key,
    required this.id,
    required this.nozzle,
    required this.nozzleNumber,
    required this.opening,
    required this.dispensingUnit,
    required this.pricePerLiter,
    required this.cumulativeVolume,
    required this.readingsByUnit,
    required this.receiptImages,
    required this.dateControllers,
    required this.timeControllers,
    required this.finalData,
    required this.saleDate,
    this.fuelType,
  });

  @override
  ConsumerState<NozzleSectionWidget> createState() =>
      _NozzleSectionWidgetState();
}

class _NozzleSectionWidgetState extends ConsumerState<NozzleSectionWidget> {
  late TextEditingController openingController;
  late TextEditingController closingController;
  late TextEditingController volumeController;
  late TextEditingController amountController;

  bool isError = false;
  bool isOcrValueSet = false;

  @override
  void initState() {
    super.initState();

    final existingReading =
        widget.readingsByUnit[widget.dispensingUnit]?.firstWhere(
      (r) => r.nozzleId.toString() == widget.nozzle,
      orElse: () => NozzleReadings(),
    );

    openingController = TextEditingController(
      text: widget.opening.isNotEmpty
          ? widget.opening
          : (existingReading?.openingReading?.toString() ?? ''),
    );

    closingController = TextEditingController(
      text: widget.cumulativeVolume.isNotEmpty
          ? widget.cumulativeVolume
          : (existingReading?.closingReading?.toString() ?? ''),
    );

    volumeController = TextEditingController(
      text: existingReading?.saleVolume?.toStringAsFixed(2) ?? '',
    );

    amountController = TextEditingController(
      text: existingReading?.saleAmount?.toStringAsFixed(2) ?? '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => setOcrValue());
  }

  /// Set OCR value only once
  void setOcrValue() {
    if (isOcrValueSet) return;

    final matchedNozzles = widget.finalData['nozzles'].where((nozzleData) =>
        nozzleData['dispensingUnit'] == widget.dispensingUnit &&
        nozzleData['nozzleId'].toString() == widget.nozzle.toString());

    if (matchedNozzles.isNotEmpty) {
      final rawValue = matchedNozzles.first['cumVolume'].toString();
      if (rawValue.isNotEmpty) {
        setState(() {
          closingController.text = rawValue;
          isOcrValueSet = true;
        });
        calculateVolumeAndAmount();
      }
    }
  }

  /// Main calculation method moved from original code
  Future<void> calculateVolumeAndAmount() async {
    final open = double.tryParse(openingController.text) ?? 0;
    final close = double.tryParse(closingController.text) ?? 0;

    if (close < open) {
      setState(() {
        isError = true;
      });
      volumeController.text = '';
      amountController.text = '';
      return;
    }

    isError = false;

    final volume = close - open;
    final amount = volume * widget.pricePerLiter;

    volumeController.text = volume.toStringAsFixed(2);
    amountController.text = amount.toStringAsFixed(2);

    final reading = NozzleReadings(
      nozzleId: int.tryParse(widget.nozzle) ?? 0,
      nozzleNumber: int.tryParse(widget.nozzleNumber) ?? 0,
      openingReading: open,
      closingReading: close,
      saleVolume: volume,
      saleAmount: amount,
      fuelType: widget.fuelType ?? '',
    );

    widget.readingsByUnit.putIfAbsent(widget.dispensingUnit, () => []);
    final idx = widget.readingsByUnit[widget.dispensingUnit]!
        .indexWhere((r) => r.nozzleId == reading.nozzleId);

    if (idx >= 0) {
      widget.readingsByUnit[widget.dispensingUnit]![idx] = reading;
    } else {
      widget.readingsByUnit[widget.dispensingUnit]!.add(reading);
    }

    // Handle receipt image
    String? base64String;
    if (widget.receiptImages[widget.dispensingUnit]?.isNotEmpty ?? false) {
      Uint8List img = await widget.receiptImages[widget.dispensingUnit]!.first
          .readAsBytes();
      base64String = base64Encode(img);
    }

    final date = widget.dateControllers[widget.dispensingUnit]?.text;
    final time = widget.timeControllers[widget.dispensingUnit]?.text;

    final fuelRequest = FuelSaleRequests(
      id: widget.id,
      dispensingUnit: widget.dispensingUnit,
      date: widget.saleDate,
      time: time,
      receiptCopy: base64String,
      nozzleReadings: widget.readingsByUnit[widget.dispensingUnit] ?? [],
    );

    final currentState = ref.read(salesCalculationProvider);
    final existingList = currentState.fuelSaleRequests ?? [];

    final existingIdx = existingList.indexWhere(
      (req) => req.dispensingUnit == widget.dispensingUnit && req.date == date,
    );

    if (existingIdx >= 0) {
      final updatedList = [...existingList];
      updatedList[existingIdx] = fuelRequest;
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests(updatedList);
    } else {
      final updatedList = [...existingList, fuelRequest];
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests(updatedList);
    }

    // Total Sale Calculation
    double totalSaleAmount = 0.0;
    for (final unit in widget.readingsByUnit.values) {
      for (final r in unit) {
        totalSaleAmount += r.saleAmount ?? 0.0;
      }
    }
    ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

    // Group by fuel type
    final groupedByFuelType = <String, List<NozzleReadings>>{};
    for (final request in existingList) {
      for (final r in request.nozzleReadings ?? []) {
        final ft = r.fuelType ?? "";
        groupedByFuelType.putIfAbsent(ft, () => []);
        groupedByFuelType[ft]!.add(r);
      }
    }

    final List<FuelSaleResponses> updatedGroupedList = [];
    groupedByFuelType.forEach((fuelType, readings) {
      double qty = 0;
      double amount = 0;

      for (var r in readings) {
        qty += r.saleVolume ?? 0;
        amount += r.saleAmount ?? 0;
      }

      updatedGroupedList.add(FuelSaleResponses(
        fuelType: fuelType,
        quantity: qty,
        salesAmount: amount,
      ));
    });

    ref.read(fuelSaleResponsesProvider.notifier).state = updatedGroupedList;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonTextFieldWidget(
          header: "Dispensing Unit SNo*",
          placeholder: "Enter Number",
          controller: TextEditingController(text: widget.dispensingUnit),
          isReadOnly: true,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Nozzle*",
                controller: TextEditingController(text: widget.nozzleNumber),
                isReadOnly: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Opening Nozzle Reading",
                controller: openingController,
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
                header: "Closing Nozzle Reading*",
                controller: closingController,
                isDecimalEnable: true,
                onChanged: (value) {
                  setState(() {
                    isOcrValueSet = true;
                  });
                  calculateVolumeAndAmount();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Calculated Sales Volume",
                controller: volumeController,
                isReadOnly: true,
              ),
            ),
          ],
        ),
        if (isError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              "Closing reading must be greater than opening reading",
              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Sales Amount",
                controller: amountController,
                isReadOnly: true,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }
}
