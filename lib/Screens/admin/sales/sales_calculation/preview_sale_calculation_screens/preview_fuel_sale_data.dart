import 'package:efuelsoft/common/app_imports.dart';

class PreviewFuelsaleData extends ConsumerStatefulWidget {
  const PreviewFuelsaleData({super.key});

  @override
  PreviewFuelsaleDataState createState() => PreviewFuelsaleDataState();
}

class PreviewFuelsaleDataState extends ConsumerState<PreviewFuelsaleData>
    with TickerProviderStateMixin {
  TabController? _subTabController;
  final List<String> subTabs = [];
  final Map<String, TextEditingController> _dateControllers = {};
  final Map<String, TextEditingController> _timeControllers = {};
  final Map<String, List<File>> _receiptImages = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final savedData = ref.read(salesCalculationProvider);
      final fuelSaleRequestsList = savedData.fuelSaleRequests;

      if (fuelSaleRequestsList == null || fuelSaleRequestsList.isEmpty) return;

      subTabs.addAll(fuelSaleRequestsList.map((e) => e.dispensingUnit ?? ""));
      subTabs.add("Closing Volume");
      _subTabController = TabController(length: subTabs.length, vsync: this);

      for (final req in fuelSaleRequestsList) {
        final du = req.dispensingUnit ?? "";
        _dateControllers[du] = TextEditingController(text: req.date ?? "");
        _timeControllers[du] = TextEditingController(text: req.time ?? "");

        if (req.receiptCopy != null && req.receiptCopy!.isNotEmpty) {
          try {
            final bytes = base64Decode(req.receiptCopy!);
            final tempDir = Directory.systemTemp;
            final file = File('${tempDir.path}/$du-receipt.png');
            file.writeAsBytesSync(bytes);
            _receiptImages[du] = [file];
          } catch (e) {
            Utils.printLog("Error decoding receiptCopy for $du: $e");
          }
        }
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    _subTabController?.dispose();
    super.dispose();
  }

  void initControllersForTab(String tab) {
    _dateControllers.putIfAbsent(tab, () => TextEditingController());
    _timeControllers.putIfAbsent(tab, () => TextEditingController());
    _receiptImages.putIfAbsent(tab, () => []);
  }

  Widget _buildSalesVolume(
      String selectedDU, List<FuelSaleRequests> fuelSaleRequestsList) {
    initControllersForTab(selectedDU);

    final unitData = fuelSaleRequestsList.firstWhere(
      (e) => e.dispensingUnit == selectedDU,
      orElse: () => FuelSaleRequests(),
    );

    final nozzles = unitData.nozzleReadings ?? [];

    return SingleChildScrollView(
      child: Column(
        children: [
          if (_receiptImages[selectedDU]?.isNotEmpty == true)
            Container(
              margin: const EdgeInsets.all(12.0),
              padding: const EdgeInsets.all(10.0),
              width: double.infinity,
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Image",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      )),
                  const SizedBox(height: 10),
                  ..._receiptImages[selectedDU]!.map(
                    (imageFile) => GestureDetector(
                      onTap: () {
                        NavUtil.navigateToPushScreen(
                          context,
                          ImagePreviewPage(imageUrls: [imageFile]),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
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
                          ],
                        ),
                      ),
                    ),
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
                    child: CommonTextFieldWidget(
                      header: "Date*",
                      placeholder: "OCR",
                      controller: _dateControllers[selectedDU] ??
                          TextEditingController(),
                      onChanged: (_) {},
                      isNumberEnable: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Time",
                      placeholder: "OCR",
                      controller: _timeControllers[selectedDU] ??
                          TextEditingController(),
                      onChanged: (_) {},
                      isNumberEnable: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (nozzles != null && nozzles.isNotEmpty)
            Container(
              decoration: AppStyles.cardContainerDecoration(context),
              margin: const EdgeInsets.all(12.0),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Sales Volume",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_20,
                        )),
                    const SizedBox(height: 10),
                    ...List.generate(nozzles.length, (index) {
                      final item = nozzles[index];
                      return Column(
                        children: [
                          _buildNozzleSection(
                            id: index,
                            nozzle: item.nozzleId?.toString() ?? "-",
                            opening: item.openingReading?.toString() ?? "-",
                            closing: item.closingReading?.toString() ?? "-",
                            saleVolume: item.saleVolume?.toString() ?? "-",
                            saleAmount: item.saleAmount?.toString() ?? "-",
                            dispensingUnit: selectedDU,
                            pricePerLiter: 0.0,
                            cumulativeVolume:
                                item.cumulativeVolume?.toString() ?? "-",
                          ),
                          if (index < nozzles.length - 1) const Divider(),
                          const SizedBox(height: 20),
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
  }

  Widget _buildNozzleSection({
    required int id,
    required String nozzle,
    required String opening,
    required String closing,
    required String saleVolume,
    required String saleAmount,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonTextFieldWidget(
          header: "Dispensing Unit SNo*",
          placeholder: "Enter Number",
          controller: TextEditingController(text: dispensingUnit),
          onChanged: (_) {},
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
                controller: TextEditingController(text: nozzle),
                onChanged: (_) {},
                isReadOnly: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Opening Nozzle Reading",
                placeholder: "Enter Number",
                controller: TextEditingController(text: opening),
                onChanged: (_) {},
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
                controller: TextEditingController(text: closing),
                onChanged: (_) {},
                isReadOnly: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Calculated sales Volume",
                placeholder: "Enter Number",
                controller: TextEditingController(text: saleVolume),
                onChanged: (_) {},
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
                header: "Sales Amount",
                placeholder: "Enter Number",
                controller: TextEditingController(text: saleAmount),
                onChanged: (_) {},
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
  }

  @override
  Widget build(BuildContext context) {
    final savedData = ref.watch(salesCalculationProvider);
    final fuelSaleRequestsList = savedData.fuelSaleRequests;

    if (fuelSaleRequestsList == null ||
        fuelSaleRequestsList.isEmpty ||
        _subTabController == null) {
      return Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        body: Center(
          child: Text(
            "No dispensing units found.",
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_20),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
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
                      labelPadding: const EdgeInsets.symmetric(horizontal: 10),
                      tabs: List.generate(subTabs.length, (index) {
                        final isSelected = _subTabController!.index == index;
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
                    )
                  ],
                ),
              ),
            ),
            SizedBox(height: Constant.SIZE_05),

            Expanded(
              child: TabBarView(
                controller: _subTabController,
                children: subTabs.map((du) {
                  if (du == "Closing Volume") {
                    // final savedData = ref.read(salesCalculationProvider);
                    final closingVolumeInputs = savedData.closingVolumeInputs;
                    Utils.printLog(
                        "Closing Volume Inptur $closingVolumeInputs");
                    return _buildClosingVolumeList(closingVolumeInputs??[]);
                  }
                  return _buildSalesVolume(du, fuelSaleRequestsList);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClosingVolumeList(List<ClosingVolumeInputs> closingVolumeData) {
    // Check if no data exists (empty or all closingVolume lists are empty)
    final bool hasNoData = closingVolumeData.isEmpty ||
        closingVolumeData.every((item) =>
            item.closingVolume == null || item.closingVolume!.isEmpty);

    if (hasNoData) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: AppStyles.cardContainerDecoration(context),
          alignment: Alignment.center,
          child: Text(
            "No data found",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_22,
            ),
          ),
        ),
      );
    }

    // Otherwise build rows
    final List<Widget> rows = [];
    for (var fuelItem in closingVolumeData) {
      final fuelKey = fuelItem.fuelType ?? '';
      final tankNumbers = fuelItem.tankNumbers ?? [];
      final volumes = fuelItem.closingVolume ?? [];

      for (int i = 0; i < tankNumbers.length; i++) {
        final tankNo = tankNumbers[i];
        final volume = (i < volumes.length) ? volumes[i] : null;

        rows.add(
          Column(
            children: [
              _buildRow(
                context,
                "$fuelKey - Tank $tankNo",
                volume?.toString() ?? '',
              ),
              if (!(fuelItem == closingVolumeData.last &&
                  i == tankNumbers.length - 1))
                const DividerWidget(),
            ],
          ),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Column(
            children: rows,
          ),
        ),
      ),
    );
  }

  // Widget _buildClosingVolumeList(List<ClosingVolumeInputs> closingVolumeData) {
  //   final List<Widget> rows = [];

  //   for (var fuelItem in closingVolumeData) {
  //     final fuelKey = fuelItem.fuelType ?? '';
  //     final tankNumbers = fuelItem.tankNumbers ?? [];
  //     final volumes = fuelItem.closingVolume ?? [];

  //     for (int i = 0; i < tankNumbers.length; i++) {
  //       final tankNo = tankNumbers[i];
  //       final volume = (i < volumes.length) ? volumes[i] : null;

  //       rows.add(
  //         Column(
  //           children: [
  //             _buildRow(
  //               context,
  //               "$fuelKey - Tank $tankNo",
  //               volume?.toString() ?? '',
  //             ),
  //             // Add divider only if it's not the last item
  //             if (!(fuelItem == closingVolumeData.last &&
  //                 i == tankNumbers.length - 1))
  //               const DividerWidget(),
  //           ],
  //         ),
  //       );
  //     }
  //   }

  //   return Padding(
  //     padding: const EdgeInsets.all(12),
  //     child: SingleChildScrollView(
  //       child: Container(
  //         padding: const EdgeInsets.all(12),
  //         decoration: AppStyles.cardContainerDecoration(context),
  //         child: Column(
  //           children: rows,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildRow(BuildContext context, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value.toString(),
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
    );
  }
}
