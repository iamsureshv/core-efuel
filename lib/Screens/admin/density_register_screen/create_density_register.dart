import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register_provider.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/density_register_detail_model.dart';
import 'package:efuelsoft/model/get_all_tank_and_fuel_type_model.dart';

class CreateDensityRegisterPage extends ConsumerStatefulWidget {
  const CreateDensityRegisterPage({
    super.key,
    required this.isEdit,
    this.densityDetails,
    required this.selectedDate,
  });
  final bool isEdit;
  final DensityRegisterDetail? densityDetails;
  final String? selectedDate;

  @override
  CreateDensityRegisterState createState() => CreateDensityRegisterState();
}

class CreateDensityRegisterState
    extends ConsumerState<CreateDensityRegisterPage> {
  String selectedTabName = "MS";
  int selectedTabIndex = 0;

  int loginUserId = 0;
  int petrolPumpId = 0;
  int densityId = 0;
  String registerDate = "";
  bool _isInitialized = false;
  final Map<String, List<TankFuelList>> _tankListMap = {};
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    registerDate = widget.selectedDate ?? "";

    if (widget.isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final densityList = widget.densityDetails?.data ?? [];

        for (final fuel in densityList) {
          final fuelType = fuel.fuelTypeTab;
          final fuelData = fuel.fuelData;
          final int? densityId = fuelData?.id;

          if (fuelType == null || fuelData == null) continue;

          final model = CreateDensityRegisterModel(
            densityDetailsRequest: DensityDetailsRequest(
              id: densityId,
              date: fuelData.storeDate,
              fuelType: fuelData.fuelType,
              remark: fuelData.remark,
              petrolpumpId: fuelData.petrolPumpId,
              userId: fuelData.userId,
            ),
            tankerDetailsRequests: (fuelData.tankerDetails ?? []).map((tank) {
              return TankerDetailsRequests(
                tankName: tank.tankName,
                observedDensity: tank.observedDensity,
                observedTemp: tank.observedTemp,
                densityAt15degCel: tank.densityAt15degCel,
              );
            }).toList(),
            reciptDetailsReq: fuelData.receiptDetails != null
                ? ReciptDetailsReq(
                    receiptQuantity: fuelData.receiptDetails?.receiptQuanitity,
                    chamber1: fuelData.receiptDetails?.chamber1,
                    chamber2: fuelData.receiptDetails?.chamber2,
                    chamber3: fuelData.receiptDetails?.chamber3,
                    chamber4: fuelData.receiptDetails?.chamber4,
                    density15DegCelPerChalan:
                        fuelData.receiptDetails?.density15DegCelPerChalan,
                  )
                : null,
            predecantationdensityReq: fuelData.preDecantation != null
                ? PredecantationdensityReq(
                    observedDensity: fuelData.preDecantation?.observedDensity,
                    observedTempreture:
                        fuelData.preDecantation?.observedTempreture,
                    densityAt15DegCel:
                        fuelData.preDecantation?.densityAt15DegCel,
                  )
                : null,
            postDecantationDensityReq: fuelData.postDecantation != null
                ? PredecantationdensityReq(
                    observedDensity: fuelData.postDecantation?.observedDensity,
                    observedTempreture:
                        fuelData.postDecantation?.observedTempreture,
                    densityAt15DegCel:
                        fuelData.postDecantation?.densityAt15DegCel,
                  )
                : null,
          );

          ref
              .read(densityRegisterProvider.notifier)
              .addOrUpdateFullModel(fuelType, model);

          initializeTankControllers(
              fuelType, model.tankerDetailsRequests?.length ?? 0);

          // ✅ Safe async image conversion
          if ((fuelData.base64Image ?? "").isNotEmpty) {
            final file = await convertBase64ToFile(
                fuelData.base64Image!, fuelData.image!);
            setState(() {
              fuelTypeImages[fuelType] = file;
            });
          }
        }
        _storeOriginalDataSnapshot();
      });
    }
  }

  Map<String, dynamic> _originalDataSnapshot = {};

  void _storeOriginalDataSnapshot() {
    Map<String, dynamic> snapshot = {};

    void storeMapList(
        Map<String, List<TextEditingController>> map, String key) {
      snapshot[key] =
          map.map((k, v) => MapEntry(k, v.map((c) => c.text).toList()));
    }

    void storeMap(Map<String, TextEditingController> map, String key) {
      snapshot[key] = map.map((k, v) => MapEntry(k, v.text));
    }

    storeMapList(observedDensityMap, "observedDensityMap");
    storeMapList(observedTempMap, "observedTempMap");
    storeMapList(correctedDensityMap, "correctedDensityMap");
    storeMap(receiptQuantityControllerMap, "receiptQuantityControllerMap");
    storeMapList(chamberControllerMap, "chamberControllerMap");
    storeMap(challanDensityControllerMap, "challanDensityControllerMap");
    storeMap(preObsDensityMap, "preObsDensityMap");
    storeMap(preObsTempMap, "preObsTempMap");
    storeMap(preDensity15Map, "preDensity15Map");
    storeMap(postObsDensityMap, "postObsDensityMap");
    storeMap(postObsTempMap, "postObsTempMap");
    storeMap(postDensity15Map, "postDensity15Map");
    storeMap(remark, "remark");

    snapshot["fuelTypeImages"] =
        fuelTypeImages.map((k, v) => MapEntry(k, v?.path ?? ""));

    _originalDataSnapshot = snapshot;
  }

  Future<File> convertBase64ToFile(String base64Str, String fileName) async {
    final bytes = base64Decode(base64Str);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    return await file.writeAsBytes(bytes);
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    if (!mounted) return;
    setState(() {
      loginUserId = userId ?? 0;
      petrolPumpId = pumpId ?? 0;
      _isInitialized = true;
    });
  }

  final Map<String, List<TextEditingController>> tankNumberMap = {};
  final Map<String, List<TextEditingController>> observedDensityMap = {};
  final Map<String, List<TextEditingController>> observedTempMap = {};
  final Map<String, List<TextEditingController>> correctedDensityMap = {};
  final Map<String, TextEditingController> receiptQuantityControllerMap = {};
  final Map<String, List<TextEditingController>> chamberControllerMap = {};
  final Map<String, TextEditingController> challanDensityControllerMap = {};

// Pre-Decantation
  final Map<String, TextEditingController> preObsDensityMap = {};
  final Map<String, TextEditingController> preObsTempMap = {};
  final Map<String, TextEditingController> preDensity15Map = {};

// Post-Decantation
  final Map<String, TextEditingController> postObsDensityMap = {};
  final Map<String, TextEditingController> postObsTempMap = {};
  final Map<String, TextEditingController> postDensity15Map = {};

// Remark
  final Map<String, TextEditingController> remark = {};

  final Map<String, File?> fuelTypeImages = {};

  void initializeTankControllers(String fuelType, int count) {
    final alreadyInitialized = observedDensityMap.containsKey(fuelType);

    tankNumberMap.putIfAbsent(
      fuelType,
      () => List.generate(count, (_) => TextEditingController()),
    );
    observedDensityMap.putIfAbsent(
      fuelType,
      () => List.generate(count, (_) => TextEditingController()),
    );
    observedTempMap.putIfAbsent(
      fuelType,
      () => List.generate(count, (_) => TextEditingController()),
    );
    correctedDensityMap.putIfAbsent(
      fuelType,
      () => List.generate(count, (_) => TextEditingController()),
    );

    receiptQuantityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    challanDensityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    chamberControllerMap.putIfAbsent(
      fuelType,
      () => List.generate(4, (_) => TextEditingController()),
    );

    preObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    preObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    preDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    postObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    postObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    postDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    remark.putIfAbsent(fuelType, () => TextEditingController());
    fuelTypeImages.putIfAbsent(fuelType, () => null);

    if (!alreadyInitialized) {
      populateControllersFromModel(fuelType);
    }
  }

  void populateControllersFromModel(String fuelType) {
    final model = ref
        .read(densityRegisterProvider)
        .firstWhereOrNull((e) => e.fuelType == fuelType)
        ?.model;

    if (model == null) return;

    final entries = model.tankerDetailsRequests ?? [];
    for (int i = 0; i < entries.length; i++) {
      tankNumberMap[fuelType]?[i].text = entries[i].tankName ?? '';
      observedDensityMap[fuelType]?[i].text = entries[i].observedDensity ?? '';
      observedTempMap[fuelType]?[i].text = entries[i].observedTemp ?? '';
      correctedDensityMap[fuelType]?[i].text =
          entries[i].densityAt15degCel ?? '';
    }

    final receipt = model.reciptDetailsReq;
    if (receipt != null) {
      receiptQuantityControllerMap[fuelType]?.text =
          receipt.receiptQuantity?.toString() ?? "0.0";

      final chamberControllers = chamberControllerMap[fuelType];
      if (chamberControllers != null && chamberControllers.length >= 4) {
        chamberControllers[0].text = receipt.chamber1 ?? '';
        chamberControllers[1].text = receipt.chamber2 ?? '';
        chamberControllers[2].text = receipt.chamber3 ?? '';
        chamberControllers[3].text = receipt.chamber4 ?? '';
      }

      challanDensityControllerMap[fuelType]?.text =
          receipt.density15DegCelPerChalan ?? '';
    }

    // At the end of populateControllersFromModel:
    remark.putIfAbsent(fuelType, () => TextEditingController());
    remark[fuelType]?.text = model.densityDetailsRequest?.remark ?? '';
  }

  void updateNotifierData(String fuelType) {
    final notifier = ref.read(densityRegisterProvider.notifier);
    final existing = ref
        .read(densityRegisterProvider)
        .firstWhereOrNull((e) => e.fuelType == fuelType);

    final oldModel = existing?.model;

    final observedList = observedDensityMap[fuelType] ?? [];
    final tempList = observedTempMap[fuelType] ?? [];
    final correctedList = correctedDensityMap[fuelType] ?? [];
    final tankNames = tankNumberMap[fuelType] ?? [];

    final entries = List.generate(
      observedList.length,
      (i) => TankerDetailsRequests(
        tankName: tankNames.length > i ? tankNames[i].text : '',
        observedDensity: observedList[i].text,
        // (double.tryParse(observedList[i].text) ?? 0.0).toString(),
        observedTemp: tempList[i].text,
        // (double.tryParse(tempList[i].text) ?? 0.0).toString(),
        densityAt15degCel: correctedList[i].text,
        // (double.tryParse(correctedList[i].text) ?? 0.0).toString(),
      ),
    );

    final reciptData = ReciptDetailsReq(
      receiptQuantity:
          double.tryParse(receiptQuantityControllerMap[fuelType]?.text ?? '') ??
              0.0,
      chamber1: chamberControllerMap[fuelType]?[0].text.isNotEmpty == true
          ? chamberControllerMap[fuelType]![0].text
          : '0.0',
      chamber2: chamberControllerMap[fuelType]?[1].text.isNotEmpty == true
          ? chamberControllerMap[fuelType]![1].text
          : '0.0',
      chamber3: chamberControllerMap[fuelType]?[2].text.isNotEmpty == true
          ? chamberControllerMap[fuelType]![2].text
          : '0.0',
      chamber4: chamberControllerMap[fuelType]?[3].text.isNotEmpty == true
          ? chamberControllerMap[fuelType]![3].text
          : '0.0',
      density15DegCelPerChalan:
          (double.tryParse(challanDensityControllerMap[fuelType]?.text ?? '') ??
                  0.0)
              .toString(),
    );

    final preDecantation = PredecantationdensityReq(
      observedDensity:
          (double.tryParse(preObsDensityMap[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
      observedTempreture:
          (double.tryParse(preObsTempMap[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
      densityAt15DegCel:
          (double.tryParse(preDensity15Map[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
    );

    final postDecantation = PredecantationdensityReq(
      observedDensity:
          (double.tryParse(postObsDensityMap[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
      observedTempreture:
          (double.tryParse(postObsTempMap[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
      densityAt15DegCel:
          (double.tryParse(postDensity15Map[fuelType]?.text ?? '') ?? 0.0)
              .toString(),
    );
    final newModel = oldModel?.copyWith(
          tankerDetailsRequests: entries,
          reciptDetailsReq: reciptData,
          predecantationdensityReq: preDecantation,
          postDecantationDensityReq: postDecantation,
        ) ??
        CreateDensityRegisterModel(
          densityDetailsRequest: DensityDetailsRequest(
            fuelType: fuelType,
            date: widget.isEdit
                ? DateFormat('dd/MM/yyyy').format(DateTime.now())
                : registerDate,
            remark: remark[fuelType]?.text ?? '',
            petrolpumpId: petrolPumpId,
            userId: loginUserId,
          ),
          tankerDetailsRequests: entries,
          reciptDetailsReq: reciptData,
          predecantationdensityReq: preDecantation,
          postDecantationDensityReq: postDecantation,
        );

    notifier.addOrUpdateFullModel(fuelType, newModel);
  }

  void navigateToNextScreen() {
    updateNotifierData(selectedTabName);

    final entries = ref.read(densityRegisterProvider);

    if (fuelTypes.isEmpty) return;

    // Clamp index
    if (selectedTabIndex < 0 || selectedTabIndex >= fuelTypes.length) return;

    final currentFuelType = fuelTypes[selectedTabIndex];
    final isLastTab = selectedTabIndex == fuelTypes.length - 1;

    final currentEntry = entries.firstWhereOrNull(
      (e) => e.fuelType == currentFuelType,
    );

    final tanks = currentEntry?.model.tankerDetailsRequests;
    final isTankDataEmpty = tanks == null || tanks.isEmpty;

    // ✅ Validation block
    if (!isTankDataEmpty) {
      final isValid =
          ref.read(densityRegisterProvider.notifier).validate(currentFuelType);

      final currentImage = fuelTypeImages[currentFuelType];
      final isImageMissing = currentImage == null || !currentImage.existsSync();

      final hasMissingTankData = tanks.any((tank) {
        final density = tank.observedDensity?.trim() ?? '';
        final temp = tank.observedTemp?.trim() ?? '';
        final density15 = tank.densityAt15degCel?.trim() ?? '';
        return density.isEmpty || temp.isEmpty || density15.isEmpty;
      });

      if (!isValid || isImageMissing || hasMissingTankData) {
        String message = '';
        if (hasMissingTankData) {
          message +=
              '${StringsUtil.MANDATORY_FIELDS_TEXT} for: $currentFuelType.\n';
        }
        if (isImageMissing) {
          message += 'Please upload image for: $currentFuelType.';
        }
        Utils.showToasts(message.trim(), context, ToastGravity.CENTER);
        return;
      }
    }

    // ✅ Navigation logic
    if (!isLastTab) {
      // Move to next tab
      setState(() {
        selectedTabIndex++;
        selectedTabName = fuelTypes[selectedTabIndex];
      });
    } else {
      // Go to preview screen if last tab
      final filteredEntries = entries
          .where((entry) =>
              (entry.model.tankerDetailsRequests?.isNotEmpty ?? false))
          .toList();

      NavUtil.navigateToPushScreen(
        context,
        DensityPreviewPage(
          isEdit: widget.isEdit,
          fuelTypeImages: fuelTypeImages,
          apiJson: filteredEntries,
          fuelTabs: fuelTypes, // pass global full list
        ),
      );
    }
  } 

  bool _hasAnyDataEntered() {
    bool hasTextInList(List<TextEditingController> list, String fieldName) {
      for (var controller in list) {
        if (controller.text.trim().isNotEmpty) {
          print("Data entered in $fieldName: ${controller.text}");
          return true;
        }
      }
      return false;
    }

    bool hasTextInMapList(
        Map<String, List<TextEditingController>> map, String fieldName) {
      for (var entry in map.entries) {
        for (var controller in entry.value) {
          if (controller.text.trim().isNotEmpty) {
            print(
                "Data entered in $fieldName[${entry.key}]: ${controller.text}");
            return true;
          }
        }
      }
      return false;
    }

    bool hasTextInMap(
        Map<String, TextEditingController> map, String fieldName) {
      for (var entry in map.entries) {
        if (entry.value.text.trim().isNotEmpty) {
          print(
              "Data entered in $fieldName[${entry.key}]: ${entry.value.text}");
          return true;
        }
      }
      return false;
    }

    return hasTextInMapList(observedDensityMap, "observedDensityMap") ||
        hasTextInMapList(observedTempMap, "observedTempMap") ||
        hasTextInMapList(correctedDensityMap, "correctedDensityMap") ||
        hasTextInMap(
            receiptQuantityControllerMap, "receiptQuantityControllerMap") ||
        hasTextInMapList(chamberControllerMap, "chamberControllerMap") ||
        hasTextInMap(
            challanDensityControllerMap, "challanDensityControllerMap") ||
        hasTextInMap(preObsDensityMap, "preObsDensityMap") ||
        hasTextInMap(preObsTempMap, "preObsTempMap") ||
        hasTextInMap(preDensity15Map, "preDensity15Map") ||
        hasTextInMap(postObsDensityMap, "postObsDensityMap") ||
        hasTextInMap(postObsTempMap, "postObsTempMap") ||
        hasTextInMap(postDensity15Map, "postDensity15Map") ||
        hasTextInMap(remark, "remark") ||
        fuelTypeImages.entries.any((entry) {
          if (entry.value != null) {
            print(
                "Image selected for fuelTypeImages[${entry.key}]: ${entry.value!.path}");
            return true;
          }
          return false;
        });
  }

  bool _hasUnsavedChanges() {
    Map<String, dynamic> currentSnapshot = {};

    void storeMapList(
        Map<String, List<TextEditingController>> map, String key) {
      currentSnapshot[key] =
          map.map((k, v) => MapEntry(k, v.map((c) => c.text).toList()));
    }

    void storeMap(Map<String, TextEditingController> map, String key) {
      currentSnapshot[key] = map.map((k, v) => MapEntry(k, v.text));
    }

    storeMapList(observedDensityMap, "observedDensityMap");
    storeMapList(observedTempMap, "observedTempMap");
    storeMapList(correctedDensityMap, "correctedDensityMap");
    storeMap(receiptQuantityControllerMap, "receiptQuantityControllerMap");
    storeMapList(chamberControllerMap, "chamberControllerMap");
    storeMap(challanDensityControllerMap, "challanDensityControllerMap");
    storeMap(preObsDensityMap, "preObsDensityMap");
    storeMap(preObsTempMap, "preObsTempMap");
    storeMap(preDensity15Map, "preDensity15Map");
    storeMap(postObsDensityMap, "postObsDensityMap");
    storeMap(postObsTempMap, "postObsTempMap");
    storeMap(postDensity15Map, "postDensity15Map");
    storeMap(remark, "remark");

    currentSnapshot["fuelTypeImages"] =
        fuelTypeImages.map((k, v) => MapEntry(k, v?.path ?? ""));

    // ✅ Deep equality check
    final equality = const DeepCollectionEquality();
    bool hasChanges = false;

    _originalDataSnapshot.forEach((key, originalValue) {
      final currentValue = currentSnapshot[key];
      if (!equality.equals(originalValue, currentValue)) {
        hasChanges = true;
        print("CHANGE DETECTED in '$key':");
        print("   Original: $originalValue");
        print("   Current : $currentValue");
      }
    });

    return hasChanges;
  }

  Future<void> _onBackPressed(BuildContext context) async {
    if (_hasAnyDataEntered()) {
      await Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () => NavUtil.onBackPressed(context),
      );
    } else {
      NavUtil.onBackPressed(context);
    }
  }

  Future<void> _onEditBackPressed(BuildContext context) async {
    if (_hasUnsavedChanges()) {
      await Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () => NavUtil.onBackPressed(context),
      );
    } else {
      NavUtil.onBackPressed(context);
    }
  }

  List<String> fuelTypes = []; // declare at class level

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/getTankAndFuelType?petrolPumpId=$petrolPumpId",
    });

    final densityResponse = ref.watch(getTankAndFuleDensityDetails(params));

    return WillPopScope(
      onWillPop: () async {
        (widget.isEdit) ? _onEditBackPressed(context) : _onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: widget.isEdit
              ? "Edit Density Register"
              : "Create Density Register",
          backgroundColor: Constant.WHITE_SECONDARY,
          leading: IconButton(
            onPressed: () async {
              (widget.isEdit)
                  ? _onEditBackPressed(context)
                  : _onBackPressed(context);
            },
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 16),
              child: Text(
                widget.selectedDate ?? "",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_700,
                    Constant.CONTAINER_SIZE_20),
              ),
            ),
            Expanded(
              child: densityResponse.when(
                loading: () => Center(child: ColorLoader3()),
                error: (e, _) => Center(child: Text("Error: $e")),
                data: (tankData) {
                  fuelTypes = tankData.tankFuelList
                          ?.map((e) => e.fuelType ?? "")
                          .where((f) => f.isNotEmpty)
                          .toList() ??
                      [];

                  if (fuelTypes.isEmpty) {
                    return const Center(child: Text("No fuel types available"));
                  }

                  // set default tab if not set
                  if (selectedTabName.isEmpty) {
                    selectedTabName = fuelTypes.first;
                    selectedTabIndex = 0;
                  }

                  final selectedTankData = tankData.tankFuelList
                      ?.firstWhere((f) => f.fuelType == selectedTabName);

                  final tankList = selectedTankData?.tanks ?? [];

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10.0, 10, 10, 5),
                        child: _buildTabButtons(fuelTypes),
                      ),
                      const SizedBox(height: 5),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              _buildMorningDensitySection(
                                  selectedTabName, tankList),
                              _buildReceiptSection(selectedTabName),
                              _buildPreDecantationSection(selectedTabName),
                              _buildPostDecantationSection(selectedTabName),
                              _buildRemarksSection(selectedTabName),
                              _buildImageUploadSection(selectedTabName),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
            ),
            onPressed: navigateToNextScreen,
            child: Text(
              widget.isEdit ? "Save Changes" : StringsUtil.CONTINUE_LABEL,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

//   @override
// Widget build(BuildContext context) {
//   if (!_isInitialized) {
//     return Center(child: ColorLoader3());
//   }

//   final params = jsonEncode({
//     'partUrl':
//         "efuel/salesCalculation/getTankAndFuelType?petrolPumpId=$petrolPumpId",
//   });

//   final densityResponse = ref.watch(getTankAndFuleDensityDetails(params));

//   return WillPopScope(
//     onWillPop: () async {
//       (widget.isEdit) ? _onEditBackPressed(context) : _onBackPressed(context);
//       return false;
//     },
//     child: Scaffold(
//       appBar: CustomAppBar(
//         title: widget.isEdit
//             ? "Edit Density Register"
//             : "Create Density Register",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () async {
//             (widget.isEdit)
//                 ? _onEditBackPressed(context)
//                 : _onBackPressed(context);
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(left: 16.0, top: 16),
//             child: Text(
//               widget.selectedDate ?? "",
//               style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_700,
//                   Constant.CONTAINER_SIZE_20),
//             ),
//           ),
//           Expanded(
//             child: densityResponse.when(
//               loading: () => Center(child: ColorLoader3()),
//               error: (e, _) => Center(child: Text("Error: $e")),
//               data: (tankData) {
//                 final fuelTabs = tankData.tankFuelList
//                         ?.map((e) => e.fuelType ?? "")
//                         .where((f) => f.isNotEmpty)
//                         .toList() ??
//                     [];

//                 if (fuelTabs.isEmpty) {
//                   return const Center(child: Text("No fuel types available"));
//                 }

//                 // ✅ set default tab name & index if not set
//                 if (selectedTabName.isEmpty) {
//                   selectedTabName = fuelTabs.first;
//                   selectedTabIndex = 0;
//                 }

//                 final selectedTankData = tankData.tankFuelList
//                     ?.firstWhere((f) => f.fuelType == selectedTabName);

//                 final tankList = selectedTankData?.tanks ?? [];

//                 return Column(
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.fromLTRB(10.0, 10, 10, 5),
//                       child: _buildTabButtons(fuelTabs),
//                     ),
//                     const SizedBox(height: 5),
//                     Expanded(
//                       child: SingleChildScrollView(
//                         child: Column(
//                           children: [
//                             _buildMorningDensitySection(
//                                 selectedTabName, tankList),
//                             _buildReceiptSection(selectedTabName),
//                             _buildPreDecantationSection(selectedTabName),
//                             _buildPostDecantationSection(selectedTabName),
//                             _buildRemarksSection(selectedTabName),
//                             _buildImageUploadSection(selectedTabName),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(16),
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Constant.GREEN_PRIMARY,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(Constant.SIZE_10),
//             ),
//           ),
//           onPressed: navigateToNextScreen,
//           child: Text(
//             widget.isEdit ? "Save Changes" : StringsUtil.CONTINUE_LABEL,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.WHITE_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }

  // @override
  // Widget build(BuildContext context) {
  //   if (!_isInitialized) {
  //     return Center(child: ColorLoader3());
  //   }

  //   final params = jsonEncode({
  //     'partUrl':
  //         "efuel/salesCalculation/getTankAndFuelType?petrolPumpId=$petrolPumpId",
  //   });

  //   final densityResponse = ref.watch(getTankAndFuleDensityDetails(params));

  //   return WillPopScope(
  //     onWillPop: () async {
  //       (widget.isEdit) ? _onEditBackPressed(context) : _onBackPressed(context);
  //       return false;
  //     },
  //     child: Scaffold(
  //       appBar: CustomAppBar(
  //         title: widget.isEdit
  //             ? "Edit Density Register"
  //             : "Create Density Register",
  //         backgroundColor: Constant.WHITE_SECONDARY,
  //         leading: IconButton(
  //           onPressed: () async {
  //             (widget.isEdit)
  //                 ? _onEditBackPressed(context)
  //                 : _onBackPressed(context);
  //           },
  //           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
  //         ),
  //       ),
  //       backgroundColor: Constant.WHITE_SECONDARY,
  //       body: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Padding(
  //             padding: const EdgeInsets.only(left: 16.0, top: 16),
  //             child: Text(
  //               widget.selectedDate ?? "",
  //               style: AppStyles.customTextStyle(
  //                   context,
  //                   Constant.BLACK_PRIMARY,
  //                   Constant.FONT_WEIGHT_700,
  //                   Constant.CONTAINER_SIZE_20),
  //             ),
  //           ),
  //           Expanded(
  //             child: densityResponse.when(
  //               loading: () => Center(child: ColorLoader3()),
  //               error: (e, _) => Center(child: Text("Error: $e")),
  //               data: (tankData) {
  //                 final fuelTabs = tankData.tankFuelList
  //                         ?.map((e) => e.fuelType ?? "")
  //                         .where((f) => f.isNotEmpty)
  //                         .toList() ??
  //                     [];

  //                 if (fuelTabs.isEmpty) {
  //                   return const Center(child: Text("No fuel types available"));
  //                 }

  //                 // set default tab if not set
  //                 selectedTabName = selectedTabName.isEmpty
  //                     ? (fuelTabs.first ?? "")
  //                     : selectedTabName;

  //                 final selectedTankData = tankData.tankFuelList
  //                     ?.firstWhere((f) => f.fuelType == selectedTabName);

  //                 final tankList = selectedTankData?.tanks ?? [];

  //                 return Column(
  //                   children: [
  //                     Padding(
  //                       padding: const EdgeInsets.fromLTRB(10.0, 10, 10, 5),
  //                       child: _buildTabButtons(fuelTabs),
  //                     ),
  //                     SizedBox(height: 5),
  //                     Expanded(
  //                       child: SingleChildScrollView(
  //                         child: Column(
  //                           children: [
  //                             _buildMorningDensitySection(
  //                                 selectedTabName, tankList),
  //                             _buildReceiptSection(selectedTabName),
  //                             _buildPreDecantationSection(selectedTabName),
  //                             _buildPostDecantationSection(selectedTabName),
  //                             _buildRemarksSection(selectedTabName),
  //                             _buildImageUploadSection(selectedTabName),
  //                           ],
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 );
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //       bottomNavigationBar: Padding(
  //         padding: const EdgeInsets.all(16),
  //         child: ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Constant.GREEN_PRIMARY,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(Constant.SIZE_10),
  //             ),
  //           ),
  //           onPressed: navigateToNextScreen,
  //           child: Text(
  //             widget.isEdit ? "Save Changes" : StringsUtil.CONTINUE_LABEL,
  //             style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
  //                 Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void populateTankNumberControllers(String fuelType, List<TankFuel> tanks) {
    tankNumberMap[fuelType] = tanks.map((tank) {
      final tankNo = tank.tankNumber ?? 0;
      return TextEditingController(text: tankNo.toString());
    }).toList();

    observedDensityMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());

    observedTempMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());

    correctedDensityMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());
  }

  Widget _buildMorningDensitySection(String fuelType, List<TankFuel> tankList) {
    // Ensure controllers are initialized if not already
    if (!(tankNumberMap.containsKey(fuelType) &&
        observedDensityMap.containsKey(fuelType) &&
        observedTempMap.containsKey(fuelType) &&
        correctedDensityMap.containsKey(fuelType))) {
      populateTankNumberControllers(fuelType, tankList);
    }

    final tankNameList = tankNumberMap[fuelType] ?? [];
    final observedList = observedDensityMap[fuelType] ?? [];
    final tempList = observedTempMap[fuelType] ?? [];
    final correctedList = correctedDensityMap[fuelType] ?? [];

    if (tankNameList.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildCard(
      "Morning Density Check",
      children: List.generate(tankList.length, (index) {
        final tank = tankList[index];
        final tankNo = tank.tankNumber ?? index + 1;

        // Update provider once tank number is set
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(densityRegisterProvider.notifier).updateFieldAndClearError(
                  fuelType: fuelType,
                  index: index,
                  fieldName: "tankNumber",
                  newValue: tankNo.toString(),
                );
          }
        });

        return Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tank ${tankNameList[index].text}",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      observedList[index],
                      "Observed Density*",
                      fuelType,
                      index,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildCustomTextField(
                      tempList[index],
                      "Observed Temp*",
                      fuelType,
                      index,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      correctedList[index],
                      "Density at 15°C*",
                      fuelType,
                      index,
                    ),
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCustomTextField(
    TextEditingController controller,
    String label,
    String fuelType,
    int index,
  ) {
    final tankDataList = ref.watch(densityRegisterProvider);
    final error = tankDataList
        .firstWhereOrNull((e) => e.fuelType == fuelType)
        ?.errors[index];

    String? errorText;
    String fieldName = "";

    if (label.contains("Observed Density")) {
      errorText = error?.observedDensity;
      fieldName = "observedDensity";
    } else if (label.contains("Observed Temp")) {
      errorText = error?.observedTemp;
      fieldName = "observedTemp";
    } else if (label.contains("Density at 15°C*")) {
      errorText = error?.correctedDensity;
      fieldName = "correctedDensity";
    }

    return CommonTextFieldWidget(
      controller: controller,
      header: label,
      placeholder: "Enter number",
      isDecimalEnable: true,
      errorText: errorText,
      onChanged: (value) {
        ref.read(densityRegisterProvider.notifier).updateFieldAndClearError(
              fuelType: fuelType,
              index: index,
              fieldName: fieldName,
              newValue: value,
            );
      },
    );
  }

  Widget _buildImageUploadSection(String fuelType) {
    final selectedImage = fuelTypeImages[fuelType];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Image",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w600, Constant.CONTAINER_SIZE_20),
          ),
          const SizedBox(height: 16),
          DottedBoxCaptureButton(
            onPressed: captureReceipt,
            title: 'Capture and upload physical density register report',
            buttonText: 'Capture',
          ),
          const SizedBox(height: 10),
          if (selectedImage != null)
            GestureDetector(
              onTap: () {
                NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(
                      imageUrls: [selectedImage],
                    ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Constant.WHITE_SECONDARY,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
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
                    Utils.buildPopupMenu(
                      context: context,
                      onRemove: () {
                        setState(() {
                          fuelTypeImages[fuelType] = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Future<void> captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(
      context,
      imagePicker,
      showDocument: true,
      // customFileName:"${selectedTabName}_Density_Register.",
      (croppedImage) {
        if (croppedImage != null) {
          setState(() {
            fuelTypeImages[selectedTabName] = croppedImage;
          });
        }
      },
      onDocumentPicked: (docFile) async {
        setState(() {
          fuelTypeImages[selectedTabName] = File(docFile.path);
        });
      },
    );
  }

  Widget _buildRemarksSection(String fuelType) {
    return _buildCard("Remarks", children: [
      CommonTextFieldWidget(
        placeholder: StringsUtil.ENTER_TEXT,
        controller: remark[fuelType] ?? TextEditingController(),
        isLastField: true,
        maxLength: Constant.CONTAINER_SIZE_500,
        maxLines: Constant.MAX_LINE_5,
      ),
    ]);
  }

  Widget _buildReceiptSection(String fuelType) {
    receiptQuantityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    challanDensityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    chamberControllerMap.putIfAbsent(
      fuelType,
      () => List.generate(4, (_) => TextEditingController()),
    );

    final receiptQtyCtrl = receiptQuantityControllerMap[fuelType]!;
    final challanCtrl = challanDensityControllerMap[fuelType]!;
    final chambers = chamberControllerMap[fuelType]!;

    return _buildCard(
      "Receipt Details",
      children: [
        _buildStandaloneTextField(receiptQtyCtrl, "Receipt Quantity"),
        const SizedBox(height: 10),
        Text("Tank Truck Receipt Density at 15°C",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(chambers[0], "Chamber 1")),
            SizedBox(width: Constant.SIZE_05),
            Expanded(
                child: _buildStandaloneTextField(chambers[1], "Chamber 2")),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(chambers[2], "Chamber 3")),
            SizedBox(width: Constant.SIZE_05),
            Expanded(
                child: _buildStandaloneTextField(chambers[3], "Chamber 4")),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(
                    challanCtrl, "15°C Density (As Per Challan)")),
            Expanded(child: Container()),
          ],
        )
      ],
    );
  }

  Widget _buildStandaloneTextField(
      TextEditingController controller, String label) {
    return CommonTextFieldWidget(
      controller: controller,
      header: label,
      placeholder: "Enter Number",
      isDecimalEnable: true,
    );
  }

  Widget _buildPreDecantationSection(String fuelType) {
    preObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    preObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    preDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    final preObsDensity = preObsDensityMap[fuelType]!;
    final preObsTemp = preObsTempMap[fuelType]!;
    final preDensity15 = preDensity15Map[fuelType]!;

    return _buildCard("Pre-Decantation Density Check", children: [
      Row(
        children: [
          Expanded(
              child:
                  _buildStandaloneTextField(preObsDensity, "Observed Density")),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
              child: _buildStandaloneTextField(
                  preObsTemp, "Observed Temperature")),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
              child:
                  _buildStandaloneTextField(preDensity15, "Density at 15°C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildPostDecantationSection(String fuelType) {
    postObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    postObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    postDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    final postObsDensity = postObsDensityMap[fuelType]!;
    final postObsTemp = postObsTempMap[fuelType]!;
    final postDensity15 = postDensity15Map[fuelType]!;

    return _buildCard("Post-Decantation Density Check", children: [
      Text(
        "Density at 15°C after decantation and dispensing 50 Ltrs",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
              child: _buildStandaloneTextField(
                  postObsDensity, "Observed Density")),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
              child: _buildStandaloneTextField(
                  postObsTemp, "Observed Temperature")),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
              child:
                  _buildStandaloneTextField(postDensity15, "Density at 15°C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
      child: Container(
        margin: EdgeInsets.all(Constant.SIZE_05),
        decoration: AppStyles.cardContainerDecoration(context),
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                title,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20),
              ),
            ),
            ...children,
          ]),
        ),
      ),
    );
  }

  Widget _buildTabButtons(List<String> fuelTabs) {
    return Row(
      children: List.generate(fuelTabs.length, (index) {
        final fuelType = fuelTabs[index];
        final isSelected = selectedTabIndex == index;

        return GestureDetector(
          onTap: () {
            Utils.printLog("Tapped on tab: $fuelType at index $index");
            if (index <= selectedTabIndex) {
              setState(() {
                selectedTabIndex = index;
                selectedTabName = fuelTabs[index];
              });
            } else {
              Utils.showToasts(
                "Please complete current tab before moving ahead",
                context,
                ToastGravity.CENTER,
              );
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
            ),
            child: Text(
              fuelType,
              style: AppStyles.customTextStyle(
                context,
                isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    // Dispose list-based maps
    final listMaps = [
      tankNumberMap,
      observedDensityMap,
      observedTempMap,
      correctedDensityMap,
      chamberControllerMap,
    ];

    for (var map in listMaps) {
      for (var controllers in map.values) {
        for (var controller in controllers) {
          controller.dispose();
        }
      }
    }

    // Dispose single controller maps
    final singleControllerMaps = [
      receiptQuantityControllerMap,
      challanDensityControllerMap,
      preObsDensityMap,
      preObsTempMap,
      preDensity15Map,
      postObsDensityMap,
      postObsTempMap,
      postDensity15Map,
      remark,
    ];

    for (var map in singleControllerMaps) {
      for (var controller in map.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }
}
