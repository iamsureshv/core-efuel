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
  // --- UI state ---
  String selectedTabName = "";
  int selectedTabIndex = 0;
  bool _isInitialized = false;

  // --- user/pump ids + date ---
  int loginUserId = 0;
  int petrolPumpId = 0;
  String registerDate = "";

  // --- controller maps (centralized, single source) ---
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
  final Map<String, List<File>> fuelTypeImages = {};

  // Snapshot of original data (for edit -> detect unsaved changes)
  Map<String, dynamic> _originalDataSnapshot = {};

  // fuel tabs (filled from API response)
  List<String> fuelTypes = [];

  @override
  void initState() {
    super.initState();
    registerDate = widget.selectedDate ?? "";
    // Fetch from shared prefs & then mark initialized
    _initUserAndMaybeRestore();
  }

  Future<void> _initUserAndMaybeRestore() async {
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

    // If edit, restore model data into providers/controllers after first frame.
    if (widget.isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _restoreEditData();
      });
    }
  }

  /// Restore edit data into provider and controllers
  void _restoreEditData() {
    final densityList = widget.densityDetails?.data ?? [];

    for (final fuel in densityList) {
      final fuelType = fuel.fuelTypeTab;
      final fuelData = fuel.fuelData;
      if (fuelType == null || fuelData == null) continue;

      final model = CreateDensityRegisterModel(
        densityDetailsRequest: DensityDetailsRequest(
          id: fuelData.id,
          date: fuelData.storeDate,
          fuelType: fuelData.fuelType,
          remark: fuelData.remark,
          petrolpumpId: fuelData.petrolPumpId,
          userId: fuelData.userId,
        ),
        tankerDetailsRequests: (fuelData.tankerDetails ?? [])
            .map((tank) => TankerDetailsRequests(
                  tankName: tank.tankName,
                  observedDensity: tank.observedDensity,
                  observedTemp: tank.observedTemp,
                  densityAt15degCel: tank.densityAt15degCel,
                ))
            .toList(),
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
                observedTempreture: fuelData.preDecantation?.observedTempreture,
                densityAt15DegCel: fuelData.preDecantation?.densityAt15DegCel,
              )
            : null,
        postDecantationDensityReq: fuelData.postDecantation != null
            ? PredecantationdensityReq(
                observedDensity: fuelData.postDecantation?.observedDensity,
                observedTempreture:
                    fuelData.postDecantation?.observedTempreture,
                densityAt15DegCel: fuelData.postDecantation?.densityAt15DegCel,
              )
            : null,
      );

      // put into provider
      ref.read(densityRegisterProvider.notifier).addOrUpdateFullModel(
            fuelType,
            model,
          );

      // initialize controllers
      initializeTankControllers(
          fuelType, model.tankerDetailsRequests?.length ?? 0);

      // ✅ force populate from model
      populateControllersFromModel(fuelType);

      // images
      if ((fuelData.image ?? "").isNotEmpty) {
        final files =
            parseImagesFromString(fuelData.image, StringsUtil.STORE_PATH_FILE);
        fuelTypeImages[fuelType] = files;
      }
    }

    // snapshot original
    Future.microtask(_storeOriginalDataSnapshot);
  }

  // ---------- Helpers: parse images ----------
  List<File> parseImagesFromString(String? imagesString, String basePath) {
    if (imagesString == null || imagesString.isEmpty) return [];
    return imagesString.split(",").map((fileName) => File(fileName)).toList();
  }

  // ---------- Controller initialization ----------
  /// Always calls populateControllersFromModel to ensure pre-fill when editing.
  void initializeTankControllers(String fuelType, int count) {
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
      fuelType,
      () => TextEditingController(),
    );

    challanDensityControllerMap.putIfAbsent(
      fuelType,
      () => TextEditingController(),
    );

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
    fuelTypeImages.putIfAbsent(fuelType, () => []);

    populateControllersFromModel(fuelType);
  }

  /// Populate controllers (if model exists in provider)
  void populateControllersFromModel(String fuelType) {
    final model = ref
        .read(densityRegisterProvider)
        .firstWhereOrNull((e) => e.fuelType == fuelType)
        ?.model;

    if (model == null) return;

    final entries = model.tankerDetailsRequests ?? [];

    // Ensure lists exist with appropriate length
    if ((tankNumberMap[fuelType]?.length ?? 0) < entries.length) {
      tankNumberMap[fuelType] = List.generate(entries.length,
          (i) => TextEditingController(text: entries[i].tankName ?? ''));
      observedDensityMap[fuelType] = List.generate(entries.length,
          (i) => TextEditingController(text: entries[i].observedDensity ?? ''));
      observedTempMap[fuelType] = List.generate(entries.length,
          (i) => TextEditingController(text: entries[i].observedTemp ?? ''));
      correctedDensityMap[fuelType] = List.generate(
          entries.length,
          (i) =>
              TextEditingController(text: entries[i].densityAt15degCel ?? ''));
    } else {
      // Fill what exists
      for (int i = 0; i < entries.length; i++) {
        tankNumberMap[fuelType]?[i].text = entries[i].tankName ?? '';
        observedDensityMap[fuelType]?[i].text =
            entries[i].observedDensity ?? '';
        observedTempMap[fuelType]?[i].text = entries[i].observedTemp ?? '';
        correctedDensityMap[fuelType]?[i].text =
            entries[i].densityAt15degCel ?? '';
      }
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

    remark.putIfAbsent(fuelType, () => TextEditingController());
    remark[fuelType]?.text = model.densityDetailsRequest?.remark ?? '';
  }

  // ---------- Update provider from controllers ----------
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
        observedTemp: tempList.length > i ? tempList[i].text : '',
        densityAt15degCel:
            correctedList.length > i ? correctedList[i].text : '',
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
                ? DateFormat(StringsUtil.UI_DATE_FORMAT).format(DateTime.now())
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

  // ---------- Navigation & validation ----------
  void navigateToNextScreen() {
    updateNotifierData(selectedTabName);

    final entries = ref.read(densityRegisterProvider);

    if (fuelTypes.isEmpty) return;
    if (selectedTabIndex < 0 || selectedTabIndex >= fuelTypes.length) return;

    final currentFuelType = fuelTypes[selectedTabIndex];
    final isLastTab = selectedTabIndex == fuelTypes.length - 1;

    final currentEntry =
        entries.firstWhereOrNull((e) => e.fuelType == currentFuelType);

    final tanks = currentEntry?.model.tankerDetailsRequests;
    final isTankDataEmpty = tanks == null || tanks.isEmpty;

    if (!isTankDataEmpty) {
      final isValid =
          ref.read(densityRegisterProvider.notifier).validate(currentFuelType);
      final currentImages = fuelTypeImages[currentFuelType] ?? [];
      final isImageMissing = currentImages.isEmpty;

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

    if (!isLastTab) {
      setState(() {
        selectedTabIndex++;
        selectedTabName = fuelTypes[selectedTabIndex];
      });
    } else {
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
          fuelTabs: fuelTypes,
        ),
      );
    }
  }

  // ---------- Unsaved detection ----------
  bool _hasAnyDataEntered() {
    bool hasTextInMapList(
        Map<String, List<TextEditingController>> map, String fieldName) {
      for (var entry in map.entries) {
        for (var controller in entry.value) {
          if (controller.text.trim().isNotEmpty) {
            Utils.printLog(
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
          Utils.printLog(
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
          final images = entry.value;
          if (images.any((img) => img != null)) {
            Utils.printLog(
                "Image(s) selected for fuelTypeImages[${entry.key}]");
            return true;
          }
          return false;
        });
  }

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

    snapshot["fuelTypeImages"] = fuelTypeImages
        .map((k, v) => MapEntry(k, v.map((file) => file.path).toList()));

    _originalDataSnapshot = snapshot;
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
    currentSnapshot["fuelTypeImages"] = fuelTypeImages
        .map((k, v) => MapEntry(k, v.map((img) => img.path).toList()));

    final equality = const DeepCollectionEquality();
    bool hasChanges = false;

    // If original snapshot is empty (e.g., create flow), any entry counts as change
    if (_originalDataSnapshot.isEmpty) {
      // If any field has data -> unsaved
      return _hasAnyDataEntered();
    }

    _originalDataSnapshot.forEach((key, originalValue) {
      final currentValue = currentSnapshot[key];
      if (!equality.equals(originalValue, currentValue)) {
        hasChanges = true;
        Utils.printLog("CHANGE DETECTED in '$key':");
        Utils.printLog("   Original: $originalValue");
        Utils.printLog("   Current : $currentValue");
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

  // ---------- UI helpers ----------
  Widget _buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: Constant.SIZE_08,
          left: Constant.SIZE_08,
          right: Constant.SIZE_08),
      child: Container(
        margin: EdgeInsets.all(Constant.SIZE_05),
        decoration: AppStyles.cardContainerDecoration(context),
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: EdgeInsets.only(bottom: Constant.SIZE_08),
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

  Widget _buildCustomTextField(
    TextEditingController controller,
    String label,
    String fuelType,
    int index,
  ) {
    // Keep provider watch to show errors
    final tankDataList = ref.watch(densityRegisterProvider);
    final error = tankDataList
        .firstWhereOrNull((e) => e.fuelType == fuelType)
        ?.errors[index];

    String? errorText;
    String fieldName = "";

    if (label.contains(StringsUtil.OBSERVED_DENSITY)) {
      errorText = error?.observedDensity;
      fieldName = "observedDensity";
    } else if (label.contains(StringsUtil.OBSERVED_TEMP)) {
      errorText = error?.observedTemp;
      fieldName = "observedTemp";
    } else if (label.contains("${StringsUtil.DENSITY_15_DEG}*")) {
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
        // Update provider instantly to keep validation/current model up to date
        ref.read(densityRegisterProvider.notifier).updateFieldAndClearError(
              fuelType: fuelType,
              index: index,
              fieldName: fieldName,
              newValue: value,
            );
      },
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

  Widget _buildMorningDensitySection(String fuelType, List<TankFuel> tankList) {
    // Ensure controllers exist (but this method will not recreate if already present)
    if (!(tankNumberMap.containsKey(fuelType) &&
        observedDensityMap.containsKey(fuelType) &&
        observedTempMap.containsKey(fuelType) &&
        correctedDensityMap.containsKey(fuelType))) {
      initializeTankControllers(fuelType, tankList.length);
    }

    final tankNameList = tankNumberMap[fuelType] ?? [];
    final observedList = observedDensityMap[fuelType] ?? [];
    final tempList = observedTempMap[fuelType] ?? [];
    final correctedList = correctedDensityMap[fuelType] ?? [];

    if (tankNameList.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildCard(
      StringsUtil.MRNG_DENSITY_CHECK,
      children: List.generate(tankList.length, (index) {
        final tank = tankList[index];
        final tankNo = tank.tankNumber ?? index + 1;

        // Update provider with tank number but do it without blocking UI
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
          padding: EdgeInsets.only(
              left: Constant.SIZE_08,
              right: Constant.SIZE_08,
              bottom: Constant.CONTAINER_SIZE_12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${StringsUtil.TANK} ${tankNameList[index].text}",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
              SizedBox(height: Constant.SIZE_06),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      observedList[index],
                      "${StringsUtil.OBSERVED_DENSITY}*",
                      fuelType,
                      index,
                    ),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_10),
                  Expanded(
                    child: _buildCustomTextField(
                      tempList[index],
                      "${StringsUtil.OBSERVED_TEMP}*",
                      fuelType,
                      index,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_10),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                      correctedList[index],
                      " ${StringsUtil.DENSITY_15_DEG}*",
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

  Widget _buildReceiptSection(String fuelType) {
    receiptQuantityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    challanDensityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    chamberControllerMap.putIfAbsent(
        fuelType, () => List.generate(4, (_) => TextEditingController()));

    final receiptQtyCtrl = receiptQuantityControllerMap[fuelType]!;
    final challanCtrl = challanDensityControllerMap[fuelType]!;
    final chambers = chamberControllerMap[fuelType]!;

    return _buildCard(
      StringsUtil.RECEIPT_DETAILS,
      children: [
        _buildStandaloneTextField(receiptQtyCtrl, StringsUtil.RECEIPT_QUANTITY),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Text(
          StringsUtil.TANK_TRUCK_RECIEPT,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(
                    chambers[0], "${StringsUtil.CHAMBER} 1")),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
                child: _buildStandaloneTextField(
                    chambers[1], "${StringsUtil.CHAMBER} 2")),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(
                    chambers[2], "${StringsUtil.CHAMBER} 3")),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
                child: _buildStandaloneTextField(
                    chambers[3], "${StringsUtil.CHAMBER} 4")),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_10),
        Row(
          children: [
            Expanded(
                child: _buildStandaloneTextField(
                    challanCtrl, StringsUtil.DENSITY_15_DEGREE)),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(child: Container()),
          ],
        )
      ],
    );
  }

  Widget _buildPreDecantationSection(String fuelType) {
    preObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    preObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    preDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    final preObsDensity = preObsDensityMap[fuelType]!;
    final preObsTemp = preObsTempMap[fuelType]!;
    final preDensity15 = preDensity15Map[fuelType]!;

    return _buildCard(StringsUtil.PRE_DECANTATION_DENSITY_CHECK, children: [
      Row(
        children: [
          Expanded(
              child: _buildStandaloneTextField(
                  preObsDensity, StringsUtil.OBSERVED_DENSITY)),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
              child: _buildStandaloneTextField(
                  preObsTemp, StringsUtil.OBSERVED_TEMPERATURE)),
        ],
      ),
      SizedBox(height: Constant.CONTAINER_SIZE_10),
      Row(
        children: [
          Expanded(
              child: _buildStandaloneTextField(
                  preDensity15, StringsUtil.DENSITY_15_DEG)),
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

    return _buildCard(StringsUtil.POST_DECANTATION_DENSITY_CHECK, children: [
      Text(
        StringsUtil.DENSITY_15_AFTER_DECANTATION,
        style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
      ),
      SizedBox(height: Constant.CONTAINER_SIZE_10),
      Row(
        children: [
          Expanded(
              child: _buildStandaloneTextField(
                  postObsDensity, StringsUtil.OBSERVED_DENSITY)),
          SizedBox(width: Constant.SIZE_10),
          Expanded(
              child: _buildStandaloneTextField(
                  postObsTemp, StringsUtil.OBSERVED_TEMPERATURE)),
        ],
      ),
      SizedBox(height: Constant.CONTAINER_SIZE_10),
      Row(
        children: [
          Expanded(
              child: _buildStandaloneTextField(
                  postDensity15, StringsUtil.DENSITY_15_DEG)),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildRemarksSection(String fuelType) {
    remark.putIfAbsent(fuelType, () => TextEditingController());
    return _buildCard(StringsUtil.REMARKS_TEXT, children: [
      CommonTextFieldWidget(
        placeholder: StringsUtil.ENTER_TEXT,
        controller: remark[fuelType]!,
        isLastField: true,
        maxLength: Constant.CONTAINER_SIZE_500,
        maxLines: Constant.MAX_LINE_5,
      ),
    ]);
  }

  Widget _buildImageUploadSection(String fuelType) {
    final images = fuelTypeImages.putIfAbsent(fuelType, () => []);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_10),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            StringsUtil.IMAGE,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          DottedBoxCaptureButton(
            onPressed: captureReceipt,
            title: StringsUtil.CAPTURE_UPLOAD_IMAGE,
            buttonText: StringsUtil.CAPTURE,
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          ...images.map((file) {
            return GestureDetector(
              onTap: () {
                NavUtil.navigateToPushScreen(
                  context,
                  ImagePreviewPage(imageUrls: [file]),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_12),
                margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
                decoration: BoxDecoration(
                  color: Constant.WHITE_SECONDARY,
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      child: SvgPicture.asset(
                          ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: Text(
                        file.path.split('/').last,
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
                          fuelTypeImages[fuelType]?.remove(file);
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
          SizedBox(height: Constant.CONTAINER_SIZE_14),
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
      (croppedImage) {
        if (croppedImage != null) {
          setState(() {
            final fileName =
                "${selectedTabName}_${DateTime.now().millisecondsSinceEpoch}.jpg";
            final renamedFile = croppedImage
                .renameSync("${croppedImage.parent.path}/$fileName");
            fuelTypeImages.putIfAbsent(selectedTabName, () => []);
            fuelTypeImages[selectedTabName]!.add(renamedFile);
          });
        }
      },
      onDocumentPicked: (docFile) async {
        final fileName =
            "${selectedTabName}_${DateTime.now().millisecondsSinceEpoch}_${docFile.path.split('/').last}";
        final newPath = "${docFile.parent.path}/$fileName";
        final renamedFile = await File(docFile.path).copy(newPath);

        setState(() {
          fuelTypeImages.putIfAbsent(selectedTabName, () => []);
          fuelTypeImages[selectedTabName]!.add(renamedFile);
        });
      },
    );
  }

  Widget _buildTabButtons(List<String> fuelTabs) {
    return Row(
      children: List.generate(fuelTabs.length, (index) {
        final fuelType = fuelTabs[index];
        final isSelected = selectedTabIndex == index;

        return GestureDetector(
          onTap: () {
            if (index <= selectedTabIndex) {
              setState(() {
                selectedTabIndex = index;
                selectedTabName = fuelTabs[index];
              });
            } else {
              Utils.showToasts(
                StringsUtil.PLEASE_COMPLETE_CURRENT_TAB_BEFORE_MOVING,
                context,
                ToastGravity.CENTER,
              );
            }
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_16,
                vertical: Constant.SIZE_08),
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

  // ---------- build ----------
  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'partUrl': "${NetworkUrl.getTankAndFuelType}$petrolPumpId",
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
              ? StringsUtil.EDIT_DENSITY_REGISTER
              : StringsUtil.CREATE_DENSITY_REGISTER,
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
              padding: EdgeInsets.only(
                  left: Constant.CONTAINER_SIZE_16,
                  top: Constant.CONTAINER_SIZE_16),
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
                error: (e, _) =>
                    Center(child: Text("${StringsUtil.ERROR}: $e")),
                data: (tankData) {
                  fuelTypes = tankData.tankFuelList
                          ?.map((e) => e.fuelType ?? "")
                          .where((f) => f.isNotEmpty)
                          .toList() ??
                      [];

                  if (fuelTypes.isEmpty) {
                    return const Center(
                        child: Text(StringsUtil.NO_FUEL_TYPES_AVAI));
                  }

                  // ensure MS at first position if present
                  if (fuelTypes.contains("MS")) {
                    fuelTypes.remove("MS");
                    fuelTypes.insert(0, "MS");
                  }

                  // set default tab if not set
                  if (selectedTabName.isEmpty) {
                    selectedTabName = fuelTypes.first;
                    selectedTabIndex = 0;
                  }

                  final selectedTankData = tankData.tankFuelList
                      ?.firstWhere((f) => f.fuelType == selectedTabName);

                  final tankList = selectedTankData?.tanks ?? [];

                  // Ensure controllers for current tab are created to avoid repeated creation in build
                  initializeTankControllers(selectedTabName, tankList.length);

                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            Constant.CONTAINER_SIZE_10,
                            Constant.CONTAINER_SIZE_10,
                            Constant.CONTAINER_SIZE_10,
                            Constant.SIZE_05),
                        child: _buildTabButtons(fuelTypes),
                      ),
                      SizedBox(height: Constant.SIZE_05),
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
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
            ),
            onPressed: navigateToNextScreen,
            child: Text(
              widget.isEdit
                  ? StringsUtil.SAVECHANGES
                  : StringsUtil.CONTINUE_LABEL,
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

  // ---------- populateTankNumberControllers is retained but simplified ----------
  void populateTankNumberControllers(String fuelType, List<TankFuel> tanks) {
    tankNumberMap[fuelType] = tanks.map((tank) {
      final tankNo = tank.tankNumber ?? Constant.SIZE_00;
      return TextEditingController(text: tankNo.toString());
    }).toList();

    observedDensityMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());
    observedTempMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());
    correctedDensityMap[fuelType] =
        List.generate(tanks.length, (_) => TextEditingController());
  }

  // ---------- cleanup ----------
  @override
  void dispose() {
    // Dispose lists of controllers
    final listMaps = [
      tankNumberMap,
      observedDensityMap,
      observedTempMap,
      correctedDensityMap,
      chamberControllerMap,
    ];

    for (final map in listMaps) {
      for (final controllers in map.values) {
        for (final controller in controllers) {
          try {
            controller.dispose();
          } catch (_) {}
        }
      }
    }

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

    for (final map in singleControllerMaps) {
      for (final controller in map.values) {
        try {
          controller.dispose();
        } catch (_) {}
      }
    }

    super.dispose();
  }
}
