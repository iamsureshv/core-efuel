import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

import 'package:efuelsoft/model/dispensingUnitDetails.dart' as dispense;
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart'
    as sales;

final totalSaleAmountProvider = StateProvider<double>((ref) => 0.0);

class CreateFuelsaleData extends ConsumerStatefulWidget {
  const CreateFuelsaleData(
      {super.key,
      required this.isEdit,
      required this.openingBalance,
      required this.saleDate});

  final String? saleDate;
  final bool isEdit;
  final String openingBalance;

  @override
  FuelSalescalculationDetailsState createState() =>
      FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState extends ConsumerState<CreateFuelsaleData>
    with TickerProviderStateMixin {
  late TabController _subTabController;

  final List<String> subTabs = [];
  final Map<String, List<NozzleReadings>> readingsByUnit = {};

  final Map<String, TextEditingController> _dateControllers = {};
  final Map<String, TextEditingController> _timeControllers = {};
  final Map<String, List<File>> _receiptImages = {};

  int loginUserId = 0;
  int petrolPumpId = 0;
  bool isDataLoaded = false;

  @override
  void initState() {
    super.initState();

    fetchLoginUserDetails();

    if (widget.isEdit) {
      final cachedData = ref.read(salesCalculationCacheProvider);
      subTabs.addAll(cachedData.unitTabs);

      if (subTabs.isNotEmpty) {
        _subTabController = TabController(length: subTabs.length, vsync: this);
        isDataLoaded = true;
      }
    }
  }

  @override
  void dispose() {
    if (widget.isEdit && subTabs.isNotEmpty) {
      _subTabController.dispose();
    }
    super.dispose();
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

  // bool isDataLoaded = false;
  bool isNozzle = false;
  final Map<String, List<File>> receiptImagesByTab = {};

  void initControllersForTab(String tab) {
    _dateControllers.putIfAbsent(tab, () => TextEditingController());
    _timeControllers.putIfAbsent(tab, () => TextEditingController());
    _receiptImages.putIfAbsent(tab, () => <File>[]);
  }

  bool isPrefilled = false;

  final ImagePicker picker1 = ImagePicker();

  Map<String, dynamic> finalData = {
    'date': '',
    'time': '',
    'nozzles': [],
  };

  int nozzleCount = 1;
  String scannedText = '';
  List<Map<String, String>> parsedResults = [];

  Future<void> captureReceipt(
      String selectedDispenseUnit, List<dynamic> data, bool isEdit) async {
    final XFile? image = await picker1.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _receiptImages[selectedDispenseUnit]!.add(File(image.path));
      });
      await processText(image.path, selectedDispenseUnit, data, isEdit: isEdit);
    } else {
      Utils.showToast("No image captured.");
    }
  }

  Future<void> processText(
    String imagePath,
    String selectedDispenseUnit,
    List<dynamic> apiNozzleData, {
    required bool isEdit,
  }) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      scannedText = recognizedText.text;
      final lines = scannedText.split('\n');
      debugPrint(" OCR Raw Text:\n$scannedText");

      String cumVolume = '';
      int? extractedNozzleNumber;

      for (int i = 0; i < lines.length - 1; i++) {
        final originalLine = lines[i];
        final cleanLine = originalLine.toLowerCase().replaceAll(' ', '');

        if (_looksLikeNozzleId(cleanLine) && extractedNozzleNumber == null) {
          final normalizedLine = originalLine
              .toLowerCase()
              .replaceAll(RegExp(r'nol\b'), 'no1')
              .replaceAll('nozzle nol', 'nozzle no1')
              .replaceAll('nozzle noI', 'nozzle no1')
              .replaceAll('nozzle no|', 'nozzle no1');

          final match = RegExp(r'nozzle\s*no?\.?\s*(\d+)', caseSensitive: false)
              .firstMatch(normalizedLine);

          if (match != null) {
            extractedNozzleNumber = int.tryParse(match.group(1)!);
            debugPrint(" Extracted Nozzle Number: $extractedNozzleNumber");
          } else {
            debugPrint(" Nozzle pattern found but no valid number matched.");
          }
        }

        if (_looksLikeCumVolume(cleanLine)) {
          final nextLine = lines[i + 1]
              .replaceAll(RegExp(r'[^\d.]'), '')
              .replaceAll(' ', '');
          cumVolume = (!nextLine.contains('.') && nextLine.length > 3)
              ? '${nextLine.substring(0, nextLine.length - 3)}.${nextLine.substring(nextLine.length - 3)}'
              : nextLine;
          debugPrint(" Extracted CumVolume: $cumVolume");
        }
      }

      // Extract Date
      final dateMatch = RegExp(r'\b(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})\b')
          .firstMatch(scannedText);
      if (dateMatch != null) {
        final dateFormatted =
            '${dateMatch.group(1)}/${dateMatch.group(2)}/${dateMatch.group(3)}';
        _dateControllers[selectedDispenseUnit]?.text = dateFormatted;
        debugPrint(" Extracted Date: $dateFormatted");
      }

      // Extract Time
      final timeMatch =
          RegExp(r'\b(\d{2}:\d{2}:\d{2})\b').firstMatch(scannedText);
      if (timeMatch != null) {
        final timeFormatted = timeMatch.group(1)!;
        _timeControllers[selectedDispenseUnit]?.text = timeFormatted;
        debugPrint(" Extracted Time: $timeFormatted");
      }

      if (cumVolume.isNotEmpty && extractedNozzleNumber != null) {
        dynamic matched;

        if (isEdit) {
          final editData = (apiNozzleData as sales.Data);

          for (final unit
              in editData.dispensingUnitSalesDetailResponses ?? []) {
            if (unit.dispensingUnit?.trim() == selectedDispenseUnit.trim()) {
              for (final sale in unit.dispensingUnitSales ?? []) {
                if (sale.nozzleId?.toString().trim() ==
                    extractedNozzleNumber.toString()) {
                  matched = sale;
                  break;
                }
              }
            }
            if (matched != null) break;
          }
        } else {
          matched = (apiNozzleData as List<dispense.Data?>).firstWhereOrNull(
            (n) =>
                n?.dispensingUnitId?.trim() == selectedDispenseUnit.trim() &&
                n?.nozzleNumber?.toString().trim() ==
                    extractedNozzleNumber.toString(),
          );
        }

        if (matched != null) {
          final nozzleId = isEdit
              ? (matched as sales.DispensingUnitSales).nozzleId.toString()
              : (matched as dispense.Data).nozzleId.toString();

          finalData['nozzles'].removeWhere((entry) =>
              entry['dispensingUnit'] == selectedDispenseUnit &&
              entry['nozzleId'].toString() == nozzleId);

          finalData['nozzles'].add({
            'dispensingUnit': selectedDispenseUnit,
            'nozzleId': nozzleId,
            'cumVolume': cumVolume,
          });

          debugPrint(
              " Matched Nozzle ➡️ DU=$selectedDispenseUnit | NozzleID=$nozzleId | CumVolume=$cumVolume");
        } else {
          debugPrint(
              " No matching nozzle found in API for nozzleNumber=$extractedNozzleNumber and DU=$selectedDispenseUnit");
        }
      }

      await textRecognizer.close();
      setState(() {});
    } catch (e) {
      debugPrint(" Error processing image: $e");
      Utils.showToast("Error processing receipt image.");
    }
  }

  bool _looksLikeNozzleId(String line) {
    return line.contains('nozzle') &&
        (line.contains('nol') ||
            line.contains('no1') ||
            RegExp(r'no\W*\d').hasMatch(line));
  }


  bool _looksLikeCumVolume(String text) {
  const targets = ['cumvolume', 'vtot'];
  for (final target in targets) {
    int mismatches = 0;
    final compareLength = target.length;
    final subText = text.length >= compareLength ? text.substring(0, compareLength) : text;
    for (int i = 0; i < subText.length; i++) {
      if (subText[i] != target[i]) mismatches++;
    }
    if (mismatches <= 2) return true;
  }
  return false;
}


  // bool _looksLikeCumVolume(String text) {
  //   const target = 'cumvolume'||'vtot';
  //   int mismatches = 0;
  //   if (text.length < 6 || text.length > 12) return false;
  //   for (int i = 0; i < target.length && i < text.length; i++) {
  //     if (text[i] != target[i]) mismatches++;
  //   }
  //   return mismatches <= 3;
  // }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  Widget _buildSalesVolume(data, String selectedDU) {
    initControllersForTab(selectedDU);

    if (data.isNotEmpty) {
      setState(() {
        isNozzle = true;
      });
    }

    // ✅ Only prefill once in edit mode
    if (widget.isEdit && !isPrefilled) {
      // 1. Prefill date and time
      final matchedRequest =
          ref.read(salesCalculationCacheProvider).unitResponses.firstWhere(
                (req) => req.dispensingUnit == selectedDU,
                orElse: () => DispensingUnitSalesDetailResponses(),
              );

      if (matchedRequest != null) {
        _dateControllers[selectedDU]?.text = matchedRequest.date ?? '';
        _timeControllers[selectedDU]?.text = matchedRequest.time ?? '';

        // 2. Prefill receipt image
        if (matchedRequest.receiptCopy != null &&
            matchedRequest.receiptCopy!.isNotEmpty) {
          final bytes = base64Decode(matchedRequest.receiptCopy!);
          final tempFile = File('${Directory.systemTemp.path}/$selectedDU.jpg');
          tempFile.writeAsBytesSync(bytes);
          _receiptImages[selectedDU] = [tempFile];
        }

        if (matchedRequest.dispensingUnitSales != null) {
          for (final r in matchedRequest.dispensingUnitSales!) {
            readingsByUnit.putIfAbsent(selectedDU, () => []);
            final existingIndex = readingsByUnit[selectedDU]!
                .indexWhere((e) => e.nozzleId == r.nozzleId);

            final nozzleReading = NozzleReadings(
              nozzleId: r.nozzleId ?? 0,
              openingReading: r.openingNozzleReading ?? 0,
              closingReading: r.closingNozzleReading ?? 0,
              saleVolume: r.salesVolume ?? 0,
              saleAmount: r.salesAmount ?? 0,
            );

            if (existingIndex == -1) {
              readingsByUnit[selectedDU]!.add(nozzleReading);
            } else {
              readingsByUnit[selectedDU]![existingIndex] = nozzleReading;
            }
          }
        }
      }

      isPrefilled = true;
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                // Image Capture Section (only shown if data is not empty)
                Container(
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
                      DottedBoxCaptureButton(
                        onPressed: () =>
                            captureReceipt(selectedDU, data, widget.isEdit),
                        title: 'Capture/Upload Dispensing Unit Receipt Copy',
                        buttonText: 'Choose',
                      ),
                      const SizedBox(height: 10),
                      if (_receiptImages.isNotEmpty)
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _receiptImages[selectedDU]!.length,
                          itemBuilder: (context, index) {
                            final imageFile =
                                _receiptImages[selectedDU]![index];

                            return GestureDetector(
                              onTap: () async {
                                if (imageFile != null) {
                                  NavUtil.navigateToPushScreen(
                                    context,
                                    ImagePreviewPage(
                                      imageUrls: [imageFile],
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
                                decoration: BoxDecoration(
                                  color: Constant.WHITE_SECONDARY,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(left: 8.0),
                                      child: Icon(Icons.image,
                                          color: Colors.black54),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        imageFile.path.split('/').last,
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
                                        setState(() {
                                          _receiptImages[selectedDU]!
                                              .removeAt(index);
                                        });
                                      },
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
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
                            controller: _dateControllers[selectedDU]!,
                            onTaped: (value) => {
                              _selectDateOrTime("Date", selectedDU),
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CommonDateFieldWidget(
                            header: "Time",
                            errorText: null,
                            controller: _timeControllers[selectedDU]!,
                            onTaped: (value) => {
                              _selectDateOrTime("Time", selectedDU),
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sales Volume Section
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
                        ...List.generate(data.length, (index) {
                          final item = data[index];
                          final filtered = finalData['nozzles']
                              .where((nozzle) =>
                                  nozzle['dispensingUnit'] == selectedDU &&
                                  nozzle['nozzleId'].toString() ==
                                      item.nozzleId.toString())
                              .map((n) => n['cumVolume'].toString())
                              .toList();

                          final cumVolume =
                              filtered.isNotEmpty ? filtered.first : '';
                          debugPrint(
                              "🧾 Matched: DU=$selectedDU | Nozzle=${item.nozzleId} | CumVolume=$cumVolume");
                          return Column(
                            children: [
                              widget.isEdit
                                  ? _buildNozzleSection(
                                      id: index,
                                      nozzle: item.nozzleId?.toString() ?? "",
                                      nozzleNumber:
                                          item.nozzleId?.toString() ?? "",
                                      opening: item.openingNozzleReading
                                              ?.toString() ??
                                          "",
                                      dispensingUnit: selectedDU,
                                      pricePerLiter: item.salesAmount ?? 0.0,
                                      cumulativeVolume: cumVolume,
                                    )
                                  : _buildNozzleSection(
                                      id: index,
                                      nozzle: item.nozzleId?.toString() ?? "",
                                      nozzleNumber:
                                          item.nozzleNumber?.toString() ?? "",
                                      opening:
                                          item.closingReading?.toString() ?? "",
                                      dispensingUnit:
                                          item.dispensingUnitId.toString() ??
                                              "",
                                      pricePerLiter: item.perLiterPrice != null
                                          ? item.perLiterPrice ?? 0.0
                                          : 0.0,
                                      cumulativeVolume: cumVolume,
                                    ),
                              const SizedBox(height: 20),
                              if (index < data.length - 1) const Divider(),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateOrTime(String label, String selectedDU) async {
    DateTime now = DateTime.now();
    Utils.printLog("Clicked $label");

    final lowerLabel = label.toLowerCase();

    if (lowerLabel == "date") {
      // Show Date Picker
      picker.DatePicker.showDatePicker(
        context,
        theme: const picker.DatePickerTheme(
          containerHeight: 210.0,
        ),
        minTime: DateTime(1900, 1, 1),
        maxTime: now,
        showTitleActions: true,
        onConfirm: (date) {
          String formattedDate = DateFormat('dd/MM/yyyy').format(date);
          setState(() {
            _dateControllers[selectedDU]?.text = formattedDate;
          });
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    } else if (lowerLabel == "time") {
      // Show Time Picker
      picker.DatePicker.showTimePicker(
        context,
        theme: const picker.DatePickerTheme(
          containerHeight: 210.0,
        ),
        showTitleActions: true,
        onConfirm: (time) {
          String formattedTime = DateFormat('HH:mm:ss').format(time);
          setState(() {
            _timeControllers[selectedDU]?.text = formattedTime;
          });
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    }
  }

  Widget _buildNozzleSection({
    required int id,
    required String nozzle,
    required String nozzleNumber,
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume,
  }) {
    final existingReading = readingsByUnit[dispensingUnit]?.firstWhere(
        (r) => r.nozzleId.toString() == nozzle,
        orElse: () => NozzleReadings());

    final openingController = TextEditingController(
      text: opening.isNotEmpty
          ? opening
          : (existingReading?.openingReading?.toString() ?? ''),
    );

    final closingController = TextEditingController(
      text: cumulativeVolume.isNotEmpty
          ? cumulativeVolume
          : (existingReading?.closingReading?.toString() ?? ''),
    );

    final volumeController = TextEditingController(
      text: existingReading?.saleVolume?.toStringAsFixed(2) ?? '',
    );

    final amountController = TextEditingController(
      text: existingReading?.saleAmount?.toStringAsFixed(2) ?? '',
    );

    bool isError = false;

    Future<void> calculateVolumeAndAmount() async {
      final open = double.tryParse(openingController.text) ?? 0;
      final close = double.tryParse(closingController.text) ?? 0;

      // Default to manually entered cumulative volume
      double cum = double.tryParse(closingController.text) ?? 0;

      // Check if OCR scanned value is available for this nozzle
      final matchedNozzles = finalData['nozzles'].where((nozzleData) =>
          nozzleData['dispensingUnit'] == dispensingUnit &&
          nozzleData['nozzleId'].toString() == nozzle.toString());

      if (matchedNozzles.isNotEmpty) {
        final scannedCum =
            double.tryParse(matchedNozzles.first['cumVolume'].toString());
        if (scannedCum != null) {
          cum = scannedCum;

          closingController.text = cum.toStringAsFixed(2);
        }
      }
      if (close < open) {
        isError = true;
        volumeController.text = '';
        amountController.text = '';
      } else {
        isError = false;
        final volume = close - open;
        final amount = volume * pricePerLiter;
        volumeController.text = volume.toStringAsFixed(2);
        amountController.text = amount.toStringAsFixed(2);

        final reading = NozzleReadings(
          nozzleId: int.tryParse(nozzle) ?? 0,
          openingReading: open,
          closingReading: close,
          saleVolume: volume,
          saleAmount: amount,
        );

        // Add/update reading per dispensing unit
        readingsByUnit.putIfAbsent(dispensingUnit, () => []);

        final idx = readingsByUnit[dispensingUnit]!
            .indexWhere((r) => r.nozzleId == reading.nozzleId);
        if (idx >= 0) {
          readingsByUnit[dispensingUnit]![idx] = reading;
        } else {
          readingsByUnit[dispensingUnit]!.add(reading);
        }

        // Optional: base64 encode receipt (currently commented out)
        String? base64String;
        if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
          Uint8List imageBytes =
              await _receiptImages[dispensingUnit]!.first.readAsBytes();
          base64String = base64Encode(imageBytes);
        }

        final String? date = _dateControllers[dispensingUnit]?.text;
        final String? time = _timeControllers[dispensingUnit]?.text;

        final fuelRequest = FuelSaleRequests(
          id: id,
          dispensingUnit: dispensingUnit,
          date: date,
          time: time,
          receiptCopy: base64String, // Add if needed
          nozzleReadings: readingsByUnit[dispensingUnit] ?? [],
        );

        // Add/update fuel sale request in provider without duplicating by date
        final currentState = ref.read(salesCalculationProvider);
        final existingList = currentState.fuelSaleRequests ?? [];

        final existingIdx = existingList.indexWhere(
          (req) => req.dispensingUnit == dispensingUnit && req.date == date,
        );

        if (existingIdx >= 0) {
          // Update existing
          final updatedList = [...existingList];
          updatedList[existingIdx] = fuelRequest;

          ref
              .read(salesCalculationProvider.notifier)
              .updateFuelSaleRequests(updatedList);
        } else {
          // Add new
          final updatedList = [...existingList, fuelRequest];

          ref
              .read(salesCalculationProvider.notifier)
              .setOpeningBalance(double.tryParse(widget.openingBalance) ?? 0.0);
          ref
              .read(salesCalculationProvider.notifier)
              .updateFuelSaleRequests(updatedList);
        }

        double totalSaleAmount = 0.0;
        for (final unit in readingsByUnit.values) {
          for (final reading in unit) {
            totalSaleAmount += reading.saleAmount ?? 0.0;
          }
        }
        ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

        debugPrint('🧾 Total Sale Amount: ₹$totalSaleAmount');

        final savedData = ref.read(salesCalculationProvider);
        final fuelSaleRequestsList = savedData.fuelSaleRequests;

        Utils.printLog("Readings by Unit: ${jsonEncode(readingsByUnit)}");
        Utils.printLog(
          "Saved fuelSaleRequests: ${jsonEncode(fuelSaleRequestsList?.map((e) => e.toJson()).toList())}",
        );
      }
    }

    // Now you can use it safely
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cumulativeVolume.isNotEmpty) {
        calculateVolumeAndAmount();
      }
    });

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonTextFieldWidget(
              header: "Dispensing Unit SNo*",
              placeholder: "Enter Number",
              errorText: null,
              controller: TextEditingController(text: dispensingUnit),
              onChanged: (value) => {},
              isNumberEnable: true,
              isReadOnly: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Nozzle*",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: TextEditingController(text: nozzleNumber),
                    onChanged: (value) => {},
                    isNumberEnable: true,
                    isReadOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Opening Nozzle Reading",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: openingController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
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
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: closingController,
                    onChanged: (value) => {
                      setState(() {
                        calculateVolumeAndAmount();
                      }),
                    },
                    isNumberEnable: true,
                    // isDecimalEnable: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Calculated sales Volume",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: volumeController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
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
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: amountController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
                    isReadOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(),
                )
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cachedData = ref.watch(salesCalculationCacheProvider);

    if (widget.isEdit) {
      return _buildUIFromProvider(
        context,
        cachedData.unitTabs,
        cachedData.unitResponses,
      );
    }

    // 🔁 Normal fetch for non-edit mode
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/dispensing-units?petrolPumpId=$petrolPumpId",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: dispensingUnitList.when(
        data: (response) {
          if (!isDataLoaded && response.data != null) {
            subTabs.addAll(response.data!);
            _subTabController =
                TabController(length: subTabs.length, vsync: this);
            isDataLoaded = true;
          }

          return _buildAPIBasedUI(context);
        },
        loading: () => Center(child: ColorLoader3()),
        error: (err, _) => Center(
          child: Text(
            "$err",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAPIBasedUI(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabBar(subTabs),
          SizedBox(height: Constant.SIZE_05),
          Expanded(
            child: TabBarView(
              controller: _subTabController,
              children: List.generate(subTabs.length, (index) {
                final selectedDU = subTabs[index];
                final now = DateTime.now();
                final formattedDate = getFormattedDate(now);
                final params = jsonEncode({
                  'partUrl':
                      "efuel/salesCalculation/listOfNozzles?petrolpumpId=$petrolPumpId&dispensingUnit=$selectedDU&date=$formattedDate",
                });

                final dispensingUnitListDetails =
                    ref.watch(getdispensingUnitDetail(params));

                return dispensingUnitListDetails.when(
                  data: (response) {
                    final data = response.data ?? [];

                    if (data.isEmpty) {
                      setState(() {
                        isNozzle = false;
                      });
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          height: Constant.CONATAINER_SIZE_400,
                          child: Center(
                            child: Text(
                              "No nozzle data available.",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    return _buildSalesVolume(data, selectedDU);
                  },
                  loading: () => SizedBox(
                      height: Constant.CONATAINER_SIZE_400,
                      child: Center(child: ColorLoader3())),
                  error: (err, _) => Text('Error loading nozzle data: $err'),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(List<String> tabs) {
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
              controller: _subTabController,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              indicatorColor: Constant.GREEN_PRIMARY,
              dividerHeight: 0,
              indicatorWeight: 2.5,
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              tabs: List.generate(subTabs.length, (index) {
                final isSelected = _subTabController.index == index;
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
                  _subTabController.index = index;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUIFromProvider(BuildContext context, List<String> tabs,
      List<sales.DispensingUnitSalesDetailResponses> unitResponses) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabBar(tabs),
            SizedBox(height: Constant.SIZE_05),
            Expanded(
              child: TabBarView(
                controller: _subTabController,
                children: tabs.map((selectedDU) {
                  final matchedUnit = unitResponses.firstWhere(
                    (u) => u.dispensingUnit == selectedDU,
                    orElse: () => sales.DispensingUnitSalesDetailResponses(),
                  );

                  final nozzleList = matchedUnit.dispensingUnitSales ?? [];

                  return _buildSalesVolume(nozzleList, selectedDU);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
