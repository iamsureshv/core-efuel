import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:efuelsoft/model/dispensingUnitDetails.dart';

import 'package:efuelsoft/common/app_imports.dart';

class CreateFuelsaleData extends ConsumerStatefulWidget {
  const CreateFuelsaleData({super.key, required this.saleDate});

  final String? saleDate;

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
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF('USERID');
    final pumpId = await SharedPreferenceUtils.getIntValuesSF('PETROLPUMPID');

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  bool isDataLoaded = false;
  bool isNozzle = false;
  final Map<String, List<File>> receiptImagesByTab = {};

  void initControllersForTab(String tab) {
    _dateControllers.putIfAbsent(tab, () => TextEditingController());
    _timeControllers.putIfAbsent(tab, () => TextEditingController());
    _receiptImages.putIfAbsent(tab, () => <File>[]);
  }

  final ImagePicker picker1 = ImagePicker();

  Map<String, dynamic> finalData = {
    'date': '',
    'time': '',
    'nozzles': [],
  };

  int nozzleCount = 1;

  String scannedText = '';
  List<Map<String, String>> parsedResults = [];

  Future<void> captureReceipt(selectedDispenseUnit) async {
    final XFile? image = await picker1.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _receiptImages[selectedDispenseUnit]!.add(File(image.path));
      });
      await processText(image.path);
    } else {
      Utils.showToast("No image captured.");
    }
  }

  Future<void> processText(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      scannedText = recognizedText.text;
      debugPrint("Scanned Text: $scannedText");

      setState(() {});

      final lines = scannedText.split('\n');
      String cumVolume = '';

      // === Extract cumVolume manually (non-regex) ===
      for (int i = 0; i < lines.length - 1; i++) {
        final line = lines[i].toLowerCase().replaceAll(' ', '');
        if (_looksLikeCumVolume(line)) {
          String nextLine = lines[i + 1]
              .replaceAll(RegExp(r'[^\d.]'), '') // Only digits and dot
              .replaceAll(' ', '');
          if (!nextLine.contains('.') && nextLine.length > 3) {
            cumVolume =
                '${nextLine.substring(0, nextLine.length - 3)}.${nextLine.substring(nextLine.length - 3)}';
          } else {
            cumVolume = nextLine;
          }
          break;
        }
      }

      // === First image: extract date & time ===
      if (finalData['date'] == '' && finalData['time'] == '') {
        final dateMatch = RegExp(r'\b(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})\b')
            .firstMatch(scannedText);
        final timeMatch =
            RegExp(r'\b(\d{2}:\d{2}:\d{2})\b').firstMatch(scannedText);

        if (dateMatch != null) {
          finalData['date'] =
              '${dateMatch.group(1)}/${dateMatch.group(2)}/${dateMatch.group(3)}';
        }
        if (timeMatch != null) {
          finalData['time'] = timeMatch.group(1)!;
        }
      }

      // Append nozzle entry
      if (cumVolume.isNotEmpty) {
        finalData['nozzles'].add({
          'noz': nozzleCount,
          'cumVolume': double.tryParse(cumVolume) ?? 0.0,
        });
        nozzleCount++;
      }

      parsedResults = [
        {
          'date': finalData['date'],
          'time': finalData['time'],
          'cumVolume': cumVolume,
        }
      ];
      // _dateController.text = finalData['date'];
      // _timeController.text = finalData['time'];

      debugPrint("Final Data: $finalData");

      await textRecognizer.close();
    } catch (e) {
      debugPrint("Error processing image: $e");
      Utils.showToast("Error processing receipt image.");
    }
  }

// === Helper to detect CumVolume-like lines ===
  bool _looksLikeCumVolume(String text) {
    const target = 'cumvolume';
    int mismatches = 0;

    // If too short or too long, ignore
    if (text.length < 6 || text.length > 12) return false;

    for (int i = 0; i < target.length && i < text.length; i++) {
      if (text[i] != target[i]) mismatches++;
    }

    // Allow up to 3 character mismatches
    return mismatches <= 3;
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  Widget _buildSalesVolume(
      AsyncValue<DispensingUnitDetails> dispensingUnitListDetails,
      String selectedDU) {
    initControllersForTab(selectedDU);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Sales Volume Section
          dispensingUnitListDetails.when(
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

              if (data.isNotEmpty) {
                setState(() {
                  isNozzle = true;
                });
              }

              return Container(
                color: Constant.WHITE_SECONDARY,
                child: Column(
                  children: [
                    // Image Capture Section (only shown if data is not empty)
                    Container(
                      margin: const EdgeInsets.all(12.0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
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
                            onPressed: () => captureReceipt(selectedDU),
                            title:
                                'Capture/Upload Dispensing Unit Receipt Copy',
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
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('Image not available')),
                                      );
                                    }
                                  },
                                  child: Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 6),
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
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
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
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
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
                                      nozzle['nozzleId'] == item.nozzleId)
                                  .map((n) => n['cumVolume'].toString())
                                  .toList();

                              final cumVolume =
                                  filtered.isNotEmpty ? filtered.first : '';

                              return Column(
                                children: [
                                  _buildNozzleSection(
                                    id: index,
                                    nozzle: item.nozzleId?.toString() ?? "",
                                    opening:
                                        item.closingReading?.toString() ?? "",
                                    dispensingUnit:
                                        item.dispensingUnitId.toString() ?? "",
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
              );
            },
            loading: () => SizedBox(
                height: Constant.CONATAINER_SIZE_400,
                child: Center(child: ColorLoader3())),
            error: (err, _) => Text('Error loading nozzle data: $err'),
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
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume,
  }) {
    final openingController = TextEditingController(text: opening);
    final closingController = TextEditingController();
    final volumeController = TextEditingController();
    final cumulativeController = TextEditingController(text: cumulativeVolume);

    final amountController = TextEditingController();

    bool isError = false;

    Future<void> calculateVolumeAndAmount() async {
      final open = double.tryParse(openingController.text) ?? 0;
      final close = double.tryParse(closingController.text) ?? 0;
      final cum = double.tryParse(cumulativeController.text) ?? 0;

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
          cumulativeVolume: cum,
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

          ref.read(salesCalculationProvider.notifier).setOpeningBalance(2000);
          ref
              .read(salesCalculationProvider.notifier)
              .updateFuelSaleRequests(updatedList);
        }

        final savedData = ref.read(salesCalculationProvider);
        final fuelSaleRequestsList = savedData.fuelSaleRequests;

        Utils.printLog("Readings by Unit: ${jsonEncode(readingsByUnit)}");
        Utils.printLog(
          "Saved fuelSaleRequests: ${jsonEncode(fuelSaleRequestsList?.map((e) => e.toJson()).toList())}",
        );
      }
    }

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
                    controller: TextEditingController(text: nozzle),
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
                  child: CommonTextFieldWidget(
                    header: "Cumulative Volume",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: cumulativeController,
                    onChanged: (value) => {calculateVolumeAndAmount()},
                    isNumberEnable: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/dispensing-units?petrolPumpId=$petrolPumpId",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return dispensingUnitList.when(
      data: (response) {
        if (!isDataLoaded && response.data != null) {
          subTabs.addAll(response.data!);
          _subTabController =
              TabController(length: subTabs.length, vsync: this);
          isDataLoaded = true;
        }

        return Scaffold(
          body: subTabs.isEmpty
              ? Center(
                  child: Text(
                  "No dispensing units found.",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ))
              : Container(
                  color: Constant.WHITE_SECONDARY,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tab Bar
                      Padding(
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
                                labelPadding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                tabs: List.generate(subTabs.length, (index) {
                                  final isSelected =
                                      _subTabController.index == index;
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
                      ),
                      SizedBox(height: Constant.SIZE_05),

                      // Tab View
                      Expanded(
                        child: TabBarView(
                          controller: _subTabController,
                          children: List.generate(subTabs.length, (index) {
                            final selectedDispenseUnit = subTabs[index];
                            final now = DateTime.now();
                            final formattedDate = getFormattedDate(now);
                            Utils.printLog(formattedDate);
                            final params = jsonEncode({
                              'partUrl':
                                  "efuel/salesCalculation/listOfNozzles?petrolpumpId=$petrolPumpId&dispensingUnit=$selectedDispenseUnit&date=$formattedDate",
                            });

                            final dispensingUnitListDetails =
                                ref.watch(getdispensingUnitDetail(params));
                            return _buildSalesVolume(dispensingUnitListDetails,
                                selectedDispenseUnit);
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(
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
    );
  }
}
