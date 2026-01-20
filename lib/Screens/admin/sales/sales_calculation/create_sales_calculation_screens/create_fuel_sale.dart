import 'dart:math';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/report_summary_model.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:efuelsoft/model/dispensingUnitDetails.dart' as dispense;
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart'
    as sales;

final totalSaleAmountProvider = StateProvider<double>((ref) => 0.0);
final openingBalanceProvider = StateProvider<double>((ref) => 0.0);
final fuelSaleResponsesProvider =
    StateProvider<List<FuelSaleResponses>>((ref) => []);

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

  final Set<String> _prefilledTabs = {};

  final Map<String, TextEditingController> _dateControllers = {};
  final Map<String, TextEditingController> _timeControllers = {};
  final Map<String, List<File>> _receiptImages = {};

  int loginUserId = 0;
  int petrolPumpId = 0;
  bool isDataLoaded = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(() {
        fetchLoginUserDetails();

        if (widget.isEdit) {
          final cachedData = ref.read(salesCalculationCacheProvider);
          ref.read(editfuelsaleCal.notifier).state = true;
          subTabs.addAll(cachedData.unitTabs);

          if (subTabs.isNotEmpty) {
            _subTabController =
                TabController(length: subTabs.length, vsync: this);
            isDataLoaded = true;

            // ✅ Restore dispensing units
            final cachedUnits = cachedData.unitTabs;
            ref.read(dispensingUnitsProvider.notifier).state = [...cachedUnits];
            Utils.printLog("♻️ Restored Dispensing Units: $cachedUnits");

            // ✅ Restore nozzle IDs from cached unitResponses
            final cachedNozzles = <int>{};
            for (var unit in cachedData.unitResponses) {
              for (var nozzle in unit.dispensingUnitSales ?? []) {
                if (nozzle.nozzleId != null) {
                  cachedNozzles.add(nozzle.nozzleId!);
                }
              }
            }
            ref.read(nozzleIdsProvider.notifier).state = cachedNozzles.toList();
            Utils.printLog("♻️ Restored Nozzle IDs: ${cachedNozzles.toList()}");

            setState(() {});
          }
        } else {
          // New entry case — reset providers
          ref.invalidate(nozzleIdsProvider);
          ref.invalidate(dispensingUnitsProvider);
        }
      });
    });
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
      _isInitialized = true;
    });
  }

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

  bool _isInitialized = false;

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final cachedData = ref.watch(salesCalculationCacheProvider);

    Utils.printLog("🛠️cached data :::::::::::::: $cachedData");
    Utils.printLog(
        "🛠️ isEdit: ${widget.isEdit}, Cached Tabs: ${cachedData.unitTabs}, Cached Responses Count: ${cachedData.unitResponses.length}");

    if (widget.isEdit) {
      return _buildUIFromProvider(
        context,
        cachedData.unitTabs,
        cachedData.unitResponses,
      );
    }
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/dispensing-units?petrolPumpId=$petrolPumpId",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: dispensingUnitList.when(
        data: (response) {
          if (!isDataLoaded && response.data != null && !widget.isEdit) {
            subTabs.addAll(response.data!);
            _subTabController =
                TabController(length: subTabs.length, vsync: this);
            isDataLoaded = true;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              final existingUnits = ref.read(dispensingUnitsProvider);
              final updatedUnits = [...existingUnits];

              for (var unit in response.data!) {
                if (!updatedUnits.contains(unit)) {
                  updatedUnits.add(unit);
                }
              }

              ref.read(dispensingUnitsProvider.notifier).state = updatedUnits;
              Utils.printLog("📦 Stored Dispensing Units: $updatedUnits");
            });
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
                final params = jsonEncode({
                  'partUrl':
                      "efuel/salesCalculation/listOfNozzles?petrolpumpId=$petrolPumpId&dispensingUnit=$selectedDU&date=${widget.saleDate}",
                });

                final dispensingUnitListDetails =
                    ref.watch(getdispensingUnitDetail(params));

                return dispensingUnitListDetails.when(
                  data: (response) {
                    final nozzleIds = <int>[];
                    final data = response.data ?? [];
                    List<int>? nozzleList;

                    final existingNozzleIds = ref.read(nozzleIdsProvider);
                    final updatedNozzleIds = [...existingNozzleIds];

                    for (var item in data) {
                      if (item.nozzleId != null &&
                          !updatedNozzleIds.contains(item.nozzleId)) {
                        Utils.printLog(" item.nozzleId  ::: ${item.nozzleId}");
                        updatedNozzleIds.add(item.nozzleId!);
                      }
                    }

                    if (data.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        final existingNozzleIds = ref.read(nozzleIdsProvider);
                        final mergedNozzleIds = {
                          ...existingNozzleIds,
                          ...updatedNozzleIds
                        }.toList();

                        ref.read(nozzleIdsProvider.notifier).state =
                            mergedNozzleIds;
                        Utils.printLog(
                            "🧩 Merged Nozzle IDs: $mergedNozzleIds");
                      });
                    }

                    if (data.isEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            isNozzle = false;
                          });
                        }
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

  Widget _buildUIFromProvider(
    BuildContext context,
    List<String> tabs,
    List<sales.DispensingUnitSalesDetailResponses> unitResponses,
  ) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabBar(tabs),
          SizedBox(height: Constant.SIZE_05),
          Expanded(
            child: TabBarView(
              controller: _subTabController,
              children: tabs.map((selectedDU) {
                // Match unit data for this tab
                final matchedUnit = unitResponses.firstWhere(
                  (u) => u.dispensingUnit == selectedDU,
                  orElse: () => sales.DispensingUnitSalesDetailResponses(),
                );

                final nozzleList = matchedUnit.dispensingUnitSales ?? [];

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final existingUnits = ref.read(dispensingUnitsProvider);
                  if (!existingUnits.contains(selectedDU)) {
                    ref.read(dispensingUnitsProvider.notifier).state = [
                      ...existingUnits,
                      selectedDU,
                    ];
                  }

                  // ✅ Add nozzle IDs for this unit
                  for (var n in nozzleList) {
                    if (n.nozzleId != null) {
                      final existingNozzles = ref.read(nozzleIdsProvider);
                      if (!existingNozzles.contains(n.nozzleId)) {
                        ref.read(nozzleIdsProvider.notifier).state = [
                          ...existingNozzles,
                          n.nozzleId!,
                        ];
                      }
                    }
                  }
                });

                return _buildSalesVolume(nozzleList, selectedDU);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesVolume(data, String selectedDU) {
    initControllersForTab(selectedDU);

    if (data.isNotEmpty) {
      setState(() {
        isNozzle = true;
      });
    }

    if (widget.isEdit && !_prefilledTabs.contains(selectedDU)) {
      final matchedRequest =
          ref.read(salesCalculationCacheProvider).unitResponses.firstWhere(
                (req) => req.dispensingUnit == selectedDU,
                orElse: () => DispensingUnitSalesDetailResponses(),
              );

      if (matchedRequest != null) {
        // Date & Time
        _dateControllers[selectedDU]?.text = matchedRequest.date ?? '';
        _timeControllers[selectedDU]?.text = matchedRequest.time ?? '';

        // Receipt Image
        if (matchedRequest.receiptCopyFilePath != null &&
            matchedRequest.receiptCopyFilePath!.isNotEmpty) {
          // final bytes = base64Decode(matchedRequest.receiptCopy!);
          // final tempFile = File('${Directory.systemTemp.path}/$selectedDU.jpg');
          // tempFile.writeAsBytesSync(bytes);
          _receiptImages[selectedDU] = [
            File(matchedRequest.receiptCopyFilePath ?? "")
          ];
        }

        // Nozzle Readings
        if (matchedRequest.dispensingUnitSales != null) {
          readingsByUnit.putIfAbsent(selectedDU, () => []);
          readingsByUnit[selectedDU]!.clear();
          for (final r in matchedRequest.dispensingUnitSales!) {
            readingsByUnit[selectedDU]!.add(
              NozzleReadings(
                nozzleId: r.nozzleId ?? 0,
                nozzleNumber: r.nozzleNumber ?? 0,
                openingReading: r.openingNozzleReading ?? 0,
                closingReading: r.closingNozzleReading ?? 0,
                saleVolume: r.salesVolume ?? 0,
                saleAmount: r.salesAmount ?? 0,
              ),
            );
          }
        }

        // ✅ Schedule provider update after current frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final fuelRequest = FuelSaleRequests(
            dispensingUnit: selectedDU,
            date: matchedRequest.date,
            time: matchedRequest.time,
            // receiptCopy: matchedRequest.receiptCopy,
            nozzleReadings: readingsByUnit[selectedDU] ?? [],
          );

          final currentState = ref.read(salesCalculationProvider);
          final existingList = currentState.fuelSaleRequests ?? [];

          final idx =
              existingList.indexWhere((r) => r.dispensingUnit == selectedDU);

          if (idx >= 0) {
            final updatedList = [...existingList];
            updatedList[idx] = fuelRequest;
            ref
                .read(salesCalculationProvider.notifier)
                .updateFuelSaleRequests(updatedList);
          } else {
            ref
                .read(salesCalculationProvider.notifier)
                .updateFuelSaleRequests([...existingList, fuelRequest]);
          }

          debugPrint("✅ Prefilled & stored in provider for DU: $selectedDU");
        });
      }

      // Mark this DU as prefilled
      _prefilledTabs.add(selectedDU);
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                // ----------------- Image Section -----------------
                Container(
                  margin: const EdgeInsets.all(12.0),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: AppStyles.cardContainerDecoration(context),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Image",
                              style: AppStyles.customTextStyle(context,
                                  Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              _openExcelUploadDialog();
                            },
                            icon: SvgPicture.asset(
                                ImageAndSvgUtils.DESCRIPTION_SVG),
                          ),
                        ],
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
                          itemCount: _receiptImages[selectedDU]?.length ?? 0,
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
                                padding: EdgeInsets.only(
                                    left: Constant.CONTAINER_SIZE_12),
                                decoration: BoxDecoration(
                                  color: Constant.WHITE_SECONDARY,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                        ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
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

                // ----------------- Date & Time Section -----------------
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
                            onTaped: (value) =>
                                _selectDateOrTime("Date", selectedDU),
                            isEditable: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CommonDateFieldWidget(
                            header: "Time",
                            errorText: null,
                            controller: _timeControllers[selectedDU]!,
                            onTaped: (value) =>
                                _selectDateOrTime("Time", selectedDU),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ----------------- Sales Volume Section -----------------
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
                          child: Text(
                            "Sales Volume",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20),
                          ),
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
                                      pricePerLiter: item.perLiterPrice ?? 0.0,
                                      cumulativeVolume: cumVolume,
                                      fuelType: item.fuelTypeType ?? '',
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

  Widget _buildNozzleSection({
    required int id,
    required String nozzle,
    required String nozzleNumber,
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume,
    String? fuelType,
  }) {
    final existingReading = readingsByUnit[dispensingUnit]?.firstWhere(
      (r) => r.nozzleId.toString() == nozzle,
      orElse: () => NozzleReadings(),
    );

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
    bool isOcrValueSet = false;
    return StatefulBuilder(
  builder: (context, setState) {
    // Format double without exponential notation and remove trailing zeros
    String formatDouble(double value, {int maxDecimal = 3}) {
      String text = value.toStringAsPrecision(12);
      if (text.contains('e')) {
        text = value.toStringAsFixed(maxDecimal);
      }
      text = text.replaceAll(RegExp(r'\.?0+$'), '');
      return text;
    }

    Future<void> calculateVolumeAndAmount() async {
      final open = double.tryParse(openingController.text) ?? 0;
      final close = double.tryParse(closingController.text) ?? 0;

      if (close < open) {
        setState(() {
          isError = true;
          volumeController.text = '';
          amountController.text = '';
        });
        return;
      }

      final volume = close - open;
      final amount = volume * pricePerLiter;

      setState(() {
        isError = false;
        volumeController.text = formatDouble(volume, maxDecimal: 3);
        amountController.text = formatDouble(amount, maxDecimal: 2);
      });

      /// ---------------- NOZZLE READING ----------------
      final reading = NozzleReadings(
        nozzleId: int.tryParse(nozzle) ?? 0,
        nozzleNumber: int.tryParse(nozzleNumber) ?? 0,
        openingReading: open,
        closingReading: close,
        saleVolume: volume,
        saleAmount: amount,
        fuelType: fuelType ?? '',
      );

      readingsByUnit.putIfAbsent(dispensingUnit, () => []);
      final idx = readingsByUnit[dispensingUnit]!
          .indexWhere((r) => r.nozzleId == reading.nozzleId);

      if (idx >= 0) {
        readingsByUnit[dispensingUnit]![idx] = reading;
      } else {
        readingsByUnit[dispensingUnit]!.add(reading);
      }

      /// ---------------- RECEIPT IMAGE ----------------
      String? base64String;
      if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
        final bytes =
            await _receiptImages[dispensingUnit]!.first.readAsBytes();
        base64String = base64Encode(bytes);
      }

      final String? time = _timeControllers[dispensingUnit]?.text;
      final String? date = _dateControllers[dispensingUnit]?.text;

      Utils.printLog("widget date :;  ${widget.saleDate} , time :: ${time} , :;;; date :::${date} ");

      /// ---------------- FUEL SALE REQUEST ----------------
      final fuelRequest = FuelSaleRequests(
        id: id,
        dispensingUnit: dispensingUnit,
        date: widget.saleDate, 
        time: time,
        receiptCopy: base64String,
        nozzleReadings: readingsByUnit[dispensingUnit] ?? [],
      );

      final currentState = ref.read(salesCalculationProvider);
      final existingList = currentState.fuelSaleRequests ?? [];

      final existingIdx = existingList.indexWhere(
        (req) =>
            req.dispensingUnit == dispensingUnit &&
            req.date == widget.saleDate,
      );

      final List<FuelSaleRequests> updatedList = [...existingList];

      if (existingIdx >= 0) {
        updatedList[existingIdx] = fuelRequest;
      } else {
        updatedList.add(fuelRequest);
      }

      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests(updatedList);

      /// ---------------- TOTAL SALE AMOUNT ----------------
      double totalSaleAmount = 0.0;
      for (final unit in readingsByUnit.values) {
        for (final r in unit) {
          totalSaleAmount += r.saleAmount ?? 0.0;
        }
      }
      ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

      /// ---------------- GROUP BY FUEL TYPE ----------------
      final Map<String, List<NozzleReadings>> groupedByFuelType = {};

      for (final request in updatedList) {
        for (final r in request.nozzleReadings ?? []) {
          final key = r.fuelType?.trim() ?? 'Unknown';
          groupedByFuelType.putIfAbsent(key, () => []);
          groupedByFuelType[key]!.add(r);
        }
      }

      final List<FuelSaleResponses> groupedResponses = [];
      groupedByFuelType.forEach((fuelType, readings) {
        double qty = 0;
        double amt = 0;

        for (final r in readings) {
          qty += r.saleVolume ?? 0;
          amt += r.saleAmount ?? 0;
        }

        groupedResponses.add(
          FuelSaleResponses(
            fuelType: fuelType,
            quantity: qty,
            salesAmount: amt,
          ),
        );
      });

      ref.read(fuelSaleResponsesProvider.notifier).state =
          groupedResponses;
    }

    /// ---------------- OCR SET ON FIRST BUILD ----------------
    if (!isOcrValueSet) {
      final matchedNozzles = finalData['nozzles'].where((nozzleData) =>
          nozzleData['dispensingUnit'] == dispensingUnit &&
          nozzleData['nozzleId'].toString() == nozzle.toString());

      if (matchedNozzles.isNotEmpty) {
        final rawValue = matchedNozzles.first['cumVolume'].toString();
        if (rawValue.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              closingController.text = rawValue;
              isOcrValueSet = true;
            });
            calculateVolumeAndAmount();
          });
        }
      }
    }

    /// ---------------- UI ----------------
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonTextFieldWidget(
          header: "Dispensing Unit SNo*",
          placeholder: "Enter Number",
          controller: TextEditingController(text: dispensingUnit),
          isNumberEnable: true,
          isReadOnly: true,
          onChanged: (_) {},
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Nozzle*",
                placeholder: "Enter Number",
                controller: TextEditingController(text: nozzleNumber),
                isNumberEnable: true,
                isReadOnly: true,
                onChanged: (_) {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Opening Nozzle Reading",
                placeholder: "Enter Number",
                controller: openingController,
                isDecimalEnable: true,
                isReadOnly: true,
                onChanged: (_) {},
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
                controller: closingController,
                isDecimal: true,
                onChanged: (_) {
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
                header: "Calculated sales Volume",
                placeholder: "Enter Number",
                controller: volumeController,
                isNumberEnable: true,
                isReadOnly: true,
                onChanged: (_) {},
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
                controller: amountController,
                isNumberEnable: true,
                isReadOnly: true,
                onChanged: (_) {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Container()),
          ],
        ),
      ],
    );
  },
);


    // return StatefulBuilder(
    //   builder: (context, setState) {
    //     Future<void> calculateVolumeAndAmount() async {
    //       final open = double.tryParse(openingController.text) ?? 0;
    //       final close = double.tryParse(closingController.text) ?? 0;

    //       if (close < open) {
    //         isError = true;
    //         volumeController.text = '';
    //         amountController.text = '';
    //         print("❌ Error: Closing reading $close is less than Opening $open");
    //         return;
    //       }

    //       isError = false;
    //       final volume = close - open;
    //       final amount = volume * pricePerLiter;
    //       volumeController.text = volume.toString();
    //       amountController.text = amount.toString();
    //       print(
    //           "✅ Step 1: Open=$open, Close=$close, Volume=$volume, Amount=$amount");

    //       final reading = NozzleReadings(
    //         nozzleId: int.tryParse(nozzle) ?? 0,
    //         nozzleNumber: int.tryParse(nozzleNumber) ?? 0,
    //         openingReading: open,
    //         closingReading: close,
    //         saleVolume: volume,
    //         saleAmount: amount,
    //         fuelType: fuelType ?? '',
    //       );

    //       readingsByUnit.putIfAbsent(dispensingUnit, () => []);
    //       final idx = readingsByUnit[dispensingUnit]!
    //           .indexWhere((r) => r.nozzleId == reading.nozzleId);
    //       if (idx >= 0) {
    //         readingsByUnit[dispensingUnit]![idx] = reading;
    //       } else {
    //         readingsByUnit[dispensingUnit]!.add(reading);
    //       }
    //       print(
    //           "✅ Step 2: Updated readingsByUnit for nozzleId=${reading.nozzleId}");

    //       String? base64String;
    //       if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
    //         Uint8List imageBytes =
    //             await _receiptImages[dispensingUnit]!.first.readAsBytes();
    //         base64String = base64Encode(imageBytes);
    //       }

    //       final String? date = _dateControllers[dispensingUnit]?.text;
    //       final String? time = _timeControllers[dispensingUnit]?.text;

    //       Utils.printLog("Date: $date, Time: $time");

    //       final fuelRequest = FuelSaleRequests(
    //         id: id,
    //         dispensingUnit: dispensingUnit,
    //         date: widget.saleDate,
    //         time: time,
    //         receiptCopy: base64String,
    //         nozzleReadings: readingsByUnit[dispensingUnit] ?? [],
    //       );

    //       // Step 3: Update fuelSaleRequests list
    //       final currentState = ref.read(salesCalculationProvider);
    //       final existingList = currentState.fuelSaleRequests ?? [];

    //       final existingIdx = existingList.indexWhere(
    //         (req) => req.dispensingUnit == dispensingUnit && req.date == date,
    //       );

    //       List<FuelSaleRequests> updatedList = [...existingList];
    //       if (existingIdx >= 0) {
    //         updatedList[existingIdx] = fuelRequest;
    //       } else {
    //         updatedList.add(fuelRequest);
    //       }

    //       // Update provider
    //       ref
    //           .read(salesCalculationProvider.notifier)
    //           .updateFuelSaleRequests(updatedList);

    //       // Step 4: Total Sale Calculation
    //       double totalSaleAmount = 0.0;
    //       for (final unit in readingsByUnit.values) {
    //         for (final r in unit) {
    //           totalSaleAmount += r.saleAmount ?? 0.0;
    //         }
    //       }
    //       ref.read(totalSaleAmountProvider.notifier).state = totalSaleAmount;

    //       // ✅ Step 5: Group Responses by Fuel Type (use updatedList!)
    //       print("Step 5: Starting grouping by fuelType...");

    //       final groupedByFuelType = <String, List<NozzleReadings>>{};

    //       for (final request in updatedList) {
    //         // <-- use updatedList here!
    //         print("entering request: $request");
    //         for (final r in request.nozzleReadings ?? []) {
    //           print("processing reading: ${r.fuelType}");
    //           final fuelType = r.fuelType?.trim() ?? "Unknown";
    //           groupedByFuelType.putIfAbsent(fuelType, () => []);
    //           groupedByFuelType[fuelType]!.add(r);
    //         }
    //       }

    //       // Convert to FuelSaleResponses list
    //       final List<FuelSaleResponses> updatedGroupedList = [];
    //       groupedByFuelType.forEach((fuelType, readings) {
    //         double qty = 0;
    //         double amount = 0;

    //         for (var r in readings) {
    //           qty += r.saleVolume ?? 0;
    //           amount += r.saleAmount ?? 0;
    //         }

    //         updatedGroupedList.add(FuelSaleResponses(
    //           fuelType: fuelType,
    //           quantity: qty,
    //           salesAmount: amount,
    //         ));
    //       });

    //       Utils.printLog(
    //           "✅ FuelSaleResponses in create screen : $updatedGroupedList");
    //       final updateddata = ref.watch(fuelSaleResponsesProvider);
    //       Utils.printLog(
    //           "✅ FuelSaleResponses in create screen provider : $updateddata");

    //       // Step 6: Update state for UI
    //       ref.read(fuelSaleResponsesProvider.notifier).state =
    //           updatedGroupedList;
    //     }

    //     // SET OCR VALUE AND TRIGGER CALCULATION ON FIRST BUILD
    //     if (!isOcrValueSet) {
    //       final matchedNozzles = finalData['nozzles'].where((nozzleData) =>
    //           nozzleData['dispensingUnit'] == dispensingUnit &&
    //           nozzleData['nozzleId'].toString() == nozzle.toString());

    //       if (matchedNozzles.isNotEmpty) {
    //         final rawValue = matchedNozzles.first['cumVolume'].toString();
    //         if (rawValue.isNotEmpty) {
    //           WidgetsBinding.instance.addPostFrameCallback((_) {
    //             setState(() {
    //               closingController.text = rawValue;
    //               isOcrValueSet = true;
    //             });
    //             calculateVolumeAndAmount();
    //           });
    //         }
    //       }
    //     }

    //     return Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         CommonTextFieldWidget(
    //           header: "Dispensing Unit SNo*",
    //           placeholder: "Enter Number",
    //           errorText: null,
    //           controller: TextEditingController(text: dispensingUnit),
    //           onChanged: (value) => {},
    //           isNumberEnable: true,
    //           isReadOnly: true,
    //         ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Nozzle*",
    //                 placeholder: "Enter Number",
    //                 errorText: null,
    //                 controller: TextEditingController(text: nozzleNumber),
    //                 onChanged: (value) => {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Opening Nozzle Reading",
    //                 placeholder: "Enter Number",
    //                 errorText: null,
    //                 controller: openingController,
    //                 onChanged: (value) => {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //                 maxLength: 200,
    //               ),
    //             ),
    //           ],
    //         ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Closing Nozzle Reading*",
    //                 placeholder: "Enter Number",
    //                 errorText: null,
    //                 controller: closingController,
    //                 onChanged: (value) => {
    //                   setState(() {
    //                     isOcrValueSet = true;
    //                     calculateVolumeAndAmount();
    //                   })
    //                 },
    //                 // isDecimalEnable: true,
    //                 maxLength: 200,
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Calculated sales Volume",
    //                 placeholder: "Enter Number",
    //                 errorText: null,
    //                 controller: volumeController,
    //                 onChanged: (value) => {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //           ],
    //         ),
    //         if (isError)
    //           Padding(
    //             padding: const EdgeInsets.only(top: 6),
    //             child: Text(
    //               "Closing reading must be greater than opening reading",
    //               style: TextStyle(color: Colors.red.shade700, fontSize: 12),
    //             ),
    //           ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Sales Amount",
    //                 placeholder: "Enter Number",
    //                 errorText: null,
    //                 controller: amountController,
    //                 onChanged: (value) => {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(child: Container()),
    //           ],
    //         ),
    //       ],
    //     );
    //   },
    // );

    // return StatefulBuilder(
    //   builder: (context, setState) {
    //     // Format double without exponential notation and remove trailing zeros
    //     String formatDouble(double value, {int maxDecimal = 3}) {
    //       String text = value.toStringAsPrecision(12); // high precision
    //       if (text.contains('e')) {
    //         // If exponential, convert to decimal
    //         text = value.toStringAsFixed(maxDecimal);
    //       }
    //       text =
    //           text.replaceAll(RegExp(r'\.?0+$'), ''); // remove trailing zeros
    //       return text;
    //     }

    //     Future<void> calculateVolumeAndAmount() async {
    //       final open = double.tryParse(openingController.text) ?? 0;
    //       final close = double.tryParse(closingController.text) ?? 0;

    //       if (close < open) {
    //         setState(() {
    //           isError = true;
    //           volumeController.text = '';
    //           amountController.text = '';
    //         });
    //         return;
    //       }

    //       setState(() {
    //         isError = false;
    //         final volume = close - open;
    //         final amount = volume * pricePerLiter;

    //         volumeController.text = formatDouble(volume, maxDecimal: 3);
    //         amountController.text = formatDouble(amount, maxDecimal: 2);
    //       });

    //       final reading = NozzleReadings(
    //         nozzleId: int.tryParse(nozzle) ?? 0,
    //         nozzleNumber: int.tryParse(nozzleNumber) ?? 0,
    //         openingReading: open,
    //         closingReading: close,
    //         saleVolume: double.tryParse(volumeController.text) ?? 0,
    //         saleAmount: double.tryParse(amountController.text) ?? 0,
    //         fuelType: fuelType ?? '',
    //       );

    //       readingsByUnit.putIfAbsent(dispensingUnit, () => []);
    //       final idx = readingsByUnit[dispensingUnit]!
    //           .indexWhere((r) => r.nozzleId == reading.nozzleId);
    //       if (idx >= 0) {
    //         readingsByUnit[dispensingUnit]![idx] = reading;
    //       } else {
    //         readingsByUnit[dispensingUnit]!.add(reading);
    //       }
    //     }

    //     // SET OCR VALUE ON FIRST BUILD
    //     if (!isOcrValueSet) {
    //       final matchedNozzles = finalData['nozzles'].where((nozzleData) =>
    //           nozzleData['dispensingUnit'] == dispensingUnit &&
    //           nozzleData['nozzleId'].toString() == nozzle.toString());

    //       if (matchedNozzles.isNotEmpty) {
    //         final rawValue = matchedNozzles.first['cumVolume'].toString();
    //         if (rawValue.isNotEmpty) {
    //           WidgetsBinding.instance.addPostFrameCallback((_) {
    //             setState(() {
    //               closingController.text = rawValue;
    //               isOcrValueSet = true;
    //             });
    //             calculateVolumeAndAmount();
    //           });
    //         }
    //       }
    //     }

    //     return Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         CommonTextFieldWidget(
    //           header: "Dispensing Unit SNo*",
    //           placeholder: "Enter Number",
    //           controller: TextEditingController(text: dispensingUnit),
    //           onChanged: (_) {},
    //           isNumberEnable: true,
    //           isReadOnly: true,
    //         ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Nozzle*",
    //                 placeholder: "Enter Number",
    //                 controller: TextEditingController(text: nozzleNumber),
    //                 onChanged: (_) {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Opening Nozzle Reading",
    //                 placeholder: "Enter Number",
    //                 controller: openingController,
    //                 onChanged: (_) {},
    //                 isDecimalEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //           ],
    //         ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Closing Nozzle Reading*",
    //                 placeholder: "Enter Number",
    //                 controller: closingController,
    //                 onChanged: (_) {
    //                   setState(() {
    //                     isOcrValueSet = true;
    //                     calculateVolumeAndAmount();
    //                   });
    //                 },
    //                 isDecimal: true,
    //                 // isDecimalEnable: true, // decimal allowed
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Calculated sales Volume",
    //                 placeholder: "Enter Number",
    //                 controller: volumeController,
    //                 onChanged: (_) {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //           ],
    //         ),
    //         if (isError)
    //           Padding(
    //             padding: const EdgeInsets.only(top: 6),
    //             child: Text(
    //               "Closing reading must be greater than opening reading",
    //               style: TextStyle(color: Colors.red.shade700, fontSize: 12),
    //             ),
    //           ),
    //         const SizedBox(height: 10),
    //         Row(
    //           children: [
    //             Expanded(
    //               child: CommonTextFieldWidget(
    //                 header: "Sales Amount",
    //                 placeholder: "Enter Number",
    //                 controller: amountController,
    //                 onChanged: (_) {},
    //                 isNumberEnable: true,
    //                 isReadOnly: true,
    //               ),
    //             ),
    //             const SizedBox(width: 12),
    //             Expanded(child: Container()),
    //           ],
    //         ),
    //       ],
    //     );
    //   },
    // );
  }

  void _updateFuelRequestWithDateTime(String dispensingUnit) {
    final date = _dateControllers[dispensingUnit]?.text;
    final time = _timeControllers[dispensingUnit]?.text;
    final receiptCopy = _receiptImages[dispensingUnit]?.isNotEmpty == true
        ? base64Encode(_receiptImages[dispensingUnit]!.first.readAsBytesSync())
        : null;

    final readings = readingsByUnit[dispensingUnit] ?? [];

    final fuelRequest = FuelSaleRequests(
      dispensingUnit: dispensingUnit,
      date: date,
      time: time,
      receiptCopy: receiptCopy,
      nozzleReadings: readings,
    );

    final currentState = ref.read(salesCalculationProvider);
    final existingList = currentState.fuelSaleRequests ?? [];

    final idx =
        existingList.indexWhere((r) => r.dispensingUnit == dispensingUnit);
    if (idx >= 0) {
      final updatedList = [...existingList];
      updatedList[idx] = fuelRequest;
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests(updatedList);
      Utils.printLog(
          "📝 Updated request with Date=$date Time=$time for DU=$dispensingUnit");
    } else {
      ref
          .read(salesCalculationProvider.notifier)
          .updateFuelSaleRequests([...existingList, fuelRequest]);
      Utils.printLog(
          "📝 Created new request with Date=$date Time=$time for DU=$dispensingUnit");
    }
  }

  Future<void> captureReceipt(
    String selectedDispenseUnit,
    List<dynamic> data,
    bool isEdit,
  ) async {
    final provider = ref.read(salesCalculationProvider);
    final fuelSaleRequests = provider.fuelSaleRequests ?? [];
    final picker = ImagePicker();

    // Call your Utils.takePicture method
    Utils.takePicture(
      context,
      picker,
      showDocument: false,
      (croppedImage) async {
        if (croppedImage != null) {
          setState(() {
            _receiptImages[selectedDispenseUnit] ??= [];
            _receiptImages[selectedDispenseUnit]!.add(File(croppedImage.path));
          });

          await processText(croppedImage.path, selectedDispenseUnit, data,
              isEdit: isEdit);

          final matchingRequest = fuelSaleRequests.firstWhere(
            (req) => req.dispensingUnit == selectedDispenseUnit,
            orElse: () => FuelSaleRequests(id: 0),
          );

          final int id = matchingRequest.id ?? 0;

          await _updateFuelSaleRequest(
            id: id,
            dispensingUnit: selectedDispenseUnit,
          );
        } else {
          Utils.showToasts(
            "No image captured.",
            context,
            ToastGravity.CENTER,
          );
        }
      },
    );
  }

  Future<void> _updateFuelSaleRequest({
    required int id,
    required String dispensingUnit,
  }) async {
    final currentState = ref.read(salesCalculationProvider);
    final existingList = currentState.fuelSaleRequests ?? [];

    final nozzleReadings = readingsByUnit[dispensingUnit] ?? [];

    String? base64String;
    if (_receiptImages[dispensingUnit]?.isNotEmpty ?? false) {
      Uint8List imageBytes =
          await _receiptImages[dispensingUnit]!.first.readAsBytes();
      base64String = base64Encode(imageBytes);
    }

    final String? date = _dateControllers[dispensingUnit]?.text;
    final String? time = _timeControllers[dispensingUnit]?.text;

    final updatedRequest = FuelSaleRequests(
      id: id,
      dispensingUnit: dispensingUnit,
      date: date,
      time: time,
      receiptCopy: base64String,
      nozzleReadings: nozzleReadings,
    );

    final updatedList = [...existingList];
    final existingIdx = updatedList.indexWhere(
      (req) => req.dispensingUnit == dispensingUnit && req.date == date,
    );

    if (existingIdx >= 0) {
      updatedList[existingIdx] = updatedRequest;
    } else {
      updatedList.add(updatedRequest);
    }

    ref
        .read(salesCalculationProvider.notifier)
        .updateFuelSaleRequests(updatedList);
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
      final recognizedText = await textRecognizer.processImage(inputImage);

      scannedText = recognizedText.text;
      final lines = scannedText.split('\n');
      debugPrint("📄 OCR Raw Text:\n$scannedText");

      String? date;
      String? time;
      String? smallDU;
      String cumVolume = '';
      int? extractedNozzleNumber;

      final List<String> detectedNozzles = [];
      final List<String> detectedVolumes = [];

      for (int i = 0; i < lines.length - 1; i++) {
        final originalLine = lines[i];
        final cleanLine = originalLine.toLowerCase().replaceAll(' ', '');

        // 📅 Date & Time (Small Format)
        final dateTimeMatch = RegExp(
          r'Date[:\s]*(\d{2}/\d{2}/\d{2})\s*Time[:\s]*(\d{2}:\d{2})',
          caseSensitive: false,
        ).firstMatch(originalLine);

        if (dateTimeMatch != null) {
          date = dateTimeMatch.group(1);
          time = dateTimeMatch.group(2);
          debugPrint("📅 Date: $date 🕒 Time: $time");

          _dateControllers[selectedDispenseUnit]?.text = date!;
          _timeControllers[selectedDispenseUnit]?.text = time!;
        }

        // 🔢 DU SERIAL NO
        final duMatch = RegExp(
          r'DU\s+SERIAL\s+NO[:\s]*([A-Z0-9]+)',
          caseSensitive: false,
        ).firstMatch(originalLine);

        if (duMatch != null) {
          smallDU = duMatch.group(1);
          debugPrint("🔢 DU SERIAL NO: $smallDU");

          if (smallDU != selectedDispenseUnit) {
            Utils.showToasts(
              "Scanned DU SERIAL NO ($smallDU) does not match selected DU ($selectedDispenseUnit)",
              // ignore: use_build_context_synchronously
              context,
              ToastGravity.CENTER,
            );
            await textRecognizer.close();
            return;
          }
        }

        // ✅ Small Receipt Nozzle + Volume
        final nozzleMatch = RegExp(
          r'Nozzle\s+No\.?\s*[:\s]*(\d+)',
          caseSensitive: false,
        ).firstMatch(originalLine);

        if (nozzleMatch != null) {
          final nozzle = nozzleMatch.group(1);
          detectedNozzles.add(nozzle!);
          debugPrint("🔢 Nozzle No: $nozzle");
        }

        final vtotMatch = RegExp(
          r'Vto[lt]?:?\s*([0-9]+\.[0-9]+)',
          caseSensitive: false,
        ).firstMatch(originalLine);

        if (vtotMatch != null) {
          final volume = vtotMatch.group(1);
          detectedVolumes.add(volume!);
          debugPrint("⛽ CumVolume (Vtot): $volume");
        }

        // ✅ Big Receipt Format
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
            debugPrint(
                "🔢 Extracted Nozzle Number (big): $extractedNozzleNumber");
          }
        }

        if (_looksLikeCumVolume(cleanLine)) {
          final nextLine = lines[i + 1]
              .replaceAll(RegExp(r'[^\d.]'), '')
              .replaceAll(' ', '');

          cumVolume = (!nextLine.contains('.') && nextLine.length > 3)
              ? '${nextLine.substring(0, nextLine.length - 3)}.${nextLine.substring(nextLine.length - 3)}'
              : nextLine;

          debugPrint("⛽ Extracted CumVolume (big): $cumVolume");
        }
      }

      // Fallback Date & Time (Big Receipt)
      final dateMatch = RegExp(r'\b(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})\b')
          .firstMatch(scannedText);
      if (dateMatch != null) {
        final formatted =
            '${dateMatch.group(1)}/${dateMatch.group(2)}/${dateMatch.group(3)}';
        _dateControllers[selectedDispenseUnit]?.text = formatted;
        debugPrint("📅 Date (fallback): $formatted");
      }

      final timeMatch =
          RegExp(r'\b(\d{2}:\d{2}:\d{2})\b').firstMatch(scannedText);
      if (timeMatch != null) {
        final timeFormatted = timeMatch.group(1)!;
        _timeControllers[selectedDispenseUnit]?.text = timeFormatted;
        debugPrint("🕒 Time (fallback): $timeFormatted");
      }

      // ✅ Fix: cast nozzle IDs as String
      final Set<String> addedNozzleIds = finalData['nozzles']
          .map<String>((e) => e['nozzleId'].toString())
          .toSet();

      // Store Small Format Entries (multi-nozzle)
      final count = min(detectedNozzles.length, detectedVolumes.length);
      for (int i = 0; i < count; i++) {
        await _addNozzleToFinalData(
          detectedNozzles[i],
          detectedVolumes[i],
          selectedDispenseUnit,
          apiNozzleData,
          isEdit,
          addedNozzleIds,
        );
      }

      // Store Big Format Entry (one nozzle)
      if (cumVolume.isNotEmpty && extractedNozzleNumber != null) {
        await _addNozzleToFinalData(
          extractedNozzleNumber.toString(),
          cumVolume,
          selectedDispenseUnit,
          apiNozzleData,
          isEdit,
          addedNozzleIds,
        );
      }

      await textRecognizer.close();
      setState(() {});
    } catch (e) {
      debugPrint("❌ Error processing image: $e");
      Utils.showToasts(
        "Error processing receipt image.",
        // ignore: use_build_context_synchronously
        context,
        ToastGravity.CENTER,
      );
    }
  }

  Future<void> _addNozzleToFinalData(
    String rawNozzle,
    String volume,
    String selectedDispenseUnit,
    List<dynamic> apiNozzleData,
    bool isEdit,
    Set<String> addedNozzleIds,
  ) async {
    final normalizedNozzle = int.tryParse(rawNozzle);
    if (normalizedNozzle == null) {
      debugPrint("❌ Invalid nozzle number: $rawNozzle");
      return;
    }

    dynamic matched;
    if (isEdit) {
      final editData = (apiNozzleData as sales.Data);
      for (final unit in editData.dispensingUnitSalesDetailResponses ?? []) {
        if (unit.dispensingUnit?.trim() == selectedDispenseUnit.trim()) {
          for (final sale in unit.dispensingUnitSales ?? []) {
            final apiNozzleNum =
                int.tryParse(sale.nozzleNumber?.toString() ?? '');
            if (apiNozzleNum == normalizedNozzle) {
              matched = sale;
              break;
            }
          }
        }
        if (matched != null) break;
      }
    } else {
      matched = (apiNozzleData as List<dispense.Data?>).firstWhereOrNull((n) {
        final apiNozzleNum = int.tryParse(n?.nozzleNumber?.toString() ?? '');
        return n?.dispensingUnitId?.trim() == selectedDispenseUnit.trim() &&
            apiNozzleNum == normalizedNozzle;
      });
    }

    if (matched != null) {
      final nozzleId = isEdit
          ? (matched as sales.DispensingUnitSales).nozzleId.toString()
          : (matched as dispense.Data).nozzleId.toString();

      if (addedNozzleIds.contains(nozzleId)) {
        debugPrint("⚠️ Duplicate nozzleId=$nozzleId found. Skipping...");
        return;
      }

      finalData['nozzles'].removeWhere((entry) =>
          entry['dispensingUnit'] == selectedDispenseUnit &&
          entry['nozzleId'].toString() == nozzleId);

      finalData['nozzles'].add({
        'dispensingUnit': selectedDispenseUnit,
        'nozzleId': nozzleId,
        'cumVolume': volume,
      });

      addedNozzleIds.add(nozzleId);
      debugPrint(
          "✅ Added: DU=$selectedDispenseUnit | Nozzle=$normalizedNozzle | Volume=$volume");
    } else {
      debugPrint(
          "❌ No match for nozzle=$normalizedNozzle in DU=$selectedDispenseUnit");
    }
  }

  bool _looksLikeNozzleId(String line) {
    return line.contains('nozzle') &&
        (line.contains('nol') ||
            line.contains('no1') ||
            line.contains('noz') ||
            RegExp(r'no\\W*\\d').hasMatch(line));
  }

  bool _looksLikeCumVolume(String text) {
    const targets = ['cumvolume', 'vtot'];
    for (final target in targets) {
      int mismatches = 0;
      final compareLength = target.length;
      final subText = text.length >= compareLength
          ? text.substring(0, compareLength)
          : text;
      for (int i = 0; i < subText.length; i++) {
        if (subText[i] != target[i]) mismatches++;
      }
      if (mismatches <= 2) return true;
    }
    return false;
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  void _openExcelUploadDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (_) => FuelInputDialog(
        fuelType: '',
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Text(
                    // 'Instructions',
                    StringsUtil.INSTRACTION,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInstruction(
                context,
                'Make sure the receipt is placed flat and well-lit.',
              ),
              _buildInstruction(
                context,
                'Ensure the reading values are clearly visible.',
              ),
              _buildInstruction(
                context,
                'Capture the entire receipt including headers.',
              ),
              _buildInstruction(
                context,
                'Avoid blurry or cropped images.',
              ),
              _buildInstruction(
                context,
                'Use "Choose" to upload if you already have a photo.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        "* ${text}",
        style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
            FontWeight.w400, Constant.CONTAINER_SIZE_16),
      ),
    );
  }

  Future<void> _selectDateOrTime(String label, String selectedDU) async {
    DateTime now = DateTime.now();
    Utils.printLog("Clicked $label for DU=$selectedDU");

    final lowerLabel = label.toLowerCase();

    if (lowerLabel == "date") {
      picker.DatePicker.showDatePicker(
        context,
        theme: const picker.DatePickerTheme(containerHeight: 210.0),
        minTime: DateTime(1900, 1, 1),
        maxTime: now,
        showTitleActions: true,
        onConfirm: (date) {
          String formattedDate = DateFormat('dd/MM/yyyy').format(date);

          // 🔍 Compare with widget.selected (your sales date)
          final String? selectedSaleDate = widget.saleDate;
          if (selectedSaleDate != null && selectedSaleDate.isNotEmpty) {
            // normalize both dates to dd/MM/yyyy for comparison
            final saleDate = selectedSaleDate.trim();
            if (formattedDate != saleDate) {
              Utils.showToasts(
                "Sales date and receipt date are not matched, please select correct sale date",
                context,
                ToastGravity.CENTER,
              );
              return; // 🚫 stop further processing
            }
          }

          // ✅ If matched, proceed
          setState(() {
            _dateControllers[selectedDU]?.text = formattedDate;
          });

          // 🔥 Update FuelSaleRequest immediately
          _updateFuelRequestWithDateTime(selectedDU);
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    } else if (lowerLabel == "time") {
      picker.DatePicker.showTimePicker(
        context,
        theme: const picker.DatePickerTheme(containerHeight: 210.0),
        showTitleActions: true,
        onConfirm: (time) {
          String formattedTime = DateFormat('HH:mm:ss').format(time);
          setState(() {
            _timeControllers[selectedDU]?.text = formattedTime;
          });

          // 🔥 Update FuelSaleRequest immediately
          _updateFuelRequestWithDateTime(selectedDU);
        },
        currentTime: now,
        locale: picker.LocaleType.en,
      );
    }
  }

  bool validateAllNozzleReadings({
    required String dispensingUnit,
    required List<dynamic> apiNozzleData,
    required bool isEdit,
  }) {
    final currentReadings = readingsByUnit[dispensingUnit] ?? [];

    // Extract expected nozzleIds for this DU from API
    final expectedNozzleIds = isEdit
        ? (apiNozzleData as sales.Data)
            .dispensingUnitSalesDetailResponses
            ?.where((unit) => unit.dispensingUnit == dispensingUnit)
            .expand((unit) => unit.dispensingUnitSales ?? [])
            .map((e) => e.nozzleId.toString())
            .toSet()
        : (apiNozzleData as List<dispense.Data?>)
            .where((n) =>
                n?.dispensingUnitId == dispensingUnit && n?.nozzleId != null)
            .map((n) => n!.nozzleId.toString())
            .toSet();

    final recordedNozzleIds = currentReadings
        .map((r) => r.nozzleId?.toString())
        .where((id) => id != null)
        .toSet();

    // Validate each nozzle has proper readings
    for (var r in currentReadings) {
      if ((r.openingReading ?? 0) <= 0 ||
          (r.closingReading ?? 0) <= (r.openingReading ?? 0) ||
          (r.saleVolume ?? 0) <= 0 ||
          (r.saleAmount ?? 0) <= 0) {
        return false;
      }
    }

    // Final validation: Are all expected nozzles added?
    return recordedNozzleIds.containsAll(expectedNozzleIds ?? {});
  }
}
