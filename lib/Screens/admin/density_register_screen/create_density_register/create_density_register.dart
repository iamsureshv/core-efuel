import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register/density_register_remark.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/density_register_detail_model.dart';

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
    extends ConsumerState<CreateDensityRegisterPage>
    with DensityImageCaptureMixin, CardBuilderMixin {
  String selectedTabName = "";
  int selectedTabIndex = 0;
  bool _isInitialized = false;

  int loginUserId = 0;
  int petrolPumpId = 0;
  String registerDate = "";

  final Map<String, List<TextEditingController>> tankNumberMap = {};
  final Map<String, List<TextEditingController>> observedDensityMap = {};
  final Map<String, List<TextEditingController>> observedTempMap = {};
  final Map<String, List<TextEditingController>> correctedDensityMap = {};
  final Map<String, TextEditingController> receiptQuantityControllerMap = {};
  final Map<String, List<TextEditingController>> chamberControllerMap = {};
  final Map<String, TextEditingController> challanDensityControllerMap = {};

  final Map<String, TextEditingController> preObsDensityMap = {};
  final Map<String, TextEditingController> preObsTempMap = {};
  final Map<String, TextEditingController> preDensity15Map = {};

  final Map<String, TextEditingController> postObsDensityMap = {};
  final Map<String, TextEditingController> postObsTempMap = {};
  final Map<String, TextEditingController> postDensity15Map = {};

  final Map<String, TextEditingController> remark = {};
  final Map<String, List<File>> fuelTypeImages = {};

  Map<String, dynamic> _originalDataSnapshot = {};

  List<String> fuelTypes = [];

  @override
  void initState() {
    super.initState();
    registerDate = widget.selectedDate ?? "";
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

    if (widget.isEdit) {
      Utils.printLog("Im in Editable State");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _restoreEditData();
      });
    }
  }

  void _restoreEditData() {
    final densityList = widget.densityDetails?.data ?? [];

    if (densityList.isEmpty) return;

    for (final fuel in densityList) {
      final fuelType = fuel.fuelTypeTab;
      final fuelData = fuel.fuelData;
      if (fuelType == null || fuelData == null) continue;

      Utils.printLog(
          "Densty List Data ${fuelData.postDecantation?.densityAt15DegCel}");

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

      // Update provider first
      ref.read(densityRegisterProvider.notifier).addOrUpdateFullModel(
            fuelType,
            model,
          );

      // Ensure controllers exist
      initializeTankControllers(
          fuelType, model.tankerDetailsRequests?.length ?? 0);

      // Delay population of controllers to avoid focus traversal crash
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        populateControllersFromModel(fuelType);
      });

      // Restore images
      if ((fuelData.image ?? "").isNotEmpty) {
        final files = Utils.parseImagesFromString(
          fuelData.image,
          StringsUtil.STORE_PATH_FILE,
        );
        fuelTypeImages[fuelType] = files;
      }
    }

    // Also defer snapshot storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _storeOriginalDataSnapshot();
    });
  }

  void initializeTankControllers(String fuelType, int count) {
    // Ensure each map has enough controllers, but don’t replace existing lists
    void ensureList(
      Map<String, List<TextEditingController>> map,
      int needed,
    ) {
      map.putIfAbsent(fuelType, () => []);
      while (map[fuelType]!.length < needed) {
        map[fuelType]!.add(TextEditingController());
      }
    }

    ensureList(tankNumberMap, count);
    ensureList(observedDensityMap, count);
    ensureList(observedTempMap, count);
    ensureList(correctedDensityMap, count);

    receiptQuantityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    challanDensityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    chamberControllerMap.putIfAbsent(
        fuelType, () => List.generate(4, (_) => TextEditingController()));

    preObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    preObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    preDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    postObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    postObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    postDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    remark.putIfAbsent(fuelType, () => TextEditingController());
    fuelTypeImages.putIfAbsent(fuelType, () => []);
  }

  void populateControllersFromModel(String fuelType) {
    final model = ref
        .read(densityRegisterProvider)
        .firstWhereOrNull((e) => e.fuelType == fuelType)
        ?.model;

    if (model == null) return;

    final entries = model.tankerDetailsRequests ?? [];

    // Ensure the lists exist & are long enough before assigning
    tankNumberMap.putIfAbsent(fuelType,
        () => List.generate(entries.length, (_) => TextEditingController()));
    observedDensityMap.putIfAbsent(fuelType,
        () => List.generate(entries.length, (_) => TextEditingController()));
    observedTempMap.putIfAbsent(fuelType,
        () => List.generate(entries.length, (_) => TextEditingController()));
    correctedDensityMap.putIfAbsent(fuelType,
        () => List.generate(entries.length, (_) => TextEditingController()));

    for (int i = 0; i < entries.length; i++) {
      // defensive: ensure index exists
      if (tankNumberMap[fuelType]!.length <= i) {
        tankNumberMap[fuelType]!.add(TextEditingController());
      }
      if (observedDensityMap[fuelType]!.length <= i) {
        observedDensityMap[fuelType]!.add(TextEditingController());
      }
      if (observedTempMap[fuelType]!.length <= i) {
        observedTempMap[fuelType]!.add(TextEditingController());
      }
      if (correctedDensityMap[fuelType]!.length <= i) {
        correctedDensityMap[fuelType]!.add(TextEditingController());
      }

      tankNumberMap[fuelType]?[i].text = entries[i].tankName ?? '';
      observedDensityMap[fuelType]?[i].text = entries[i].observedDensity ?? '';
      observedTempMap[fuelType]?[i].text = entries[i].observedTemp ?? '';
      correctedDensityMap[fuelType]?[i].text =
          entries[i].densityAt15degCel ?? '';
    }

    // Receipt
    receiptQuantityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    challanDensityControllerMap.putIfAbsent(
        fuelType, () => TextEditingController());
    chamberControllerMap.putIfAbsent(
        fuelType, () => List.generate(4, (_) => TextEditingController()));

    final receipt = model.reciptDetailsReq;
    if (receipt != null) {
      receiptQuantityControllerMap[fuelType]?.text =
          receipt.receiptQuantity?.toString() ?? '';

      final chambers = chamberControllerMap[fuelType];
      if (chambers != null && chambers.length >= 4) {
        chambers[0].text = receipt.chamber1 ?? '';
        chambers[1].text = receipt.chamber2 ?? '';
        chambers[2].text = receipt.chamber3 ?? '';
        chambers[3].text = receipt.chamber4 ?? '';
      }

      challanDensityControllerMap[fuelType]?.text =
          receipt.density15DegCelPerChalan ?? '';
    }

    // PRE decantation (this is the missing part you need)
    preObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    preObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    preDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    final pre = model.predecantationdensityReq;
    if (pre != null) {
      preObsDensityMap[fuelType]?.text = pre.observedDensity ?? '';
      preObsTempMap[fuelType]?.text = pre.observedTempreture ?? '';
      preDensity15Map[fuelType]?.text = pre.densityAt15DegCel ?? '';

      Utils.printLog(
          "populate pre for $fuelType: obsDensity=${pre.observedDensity}, obsTemp=${pre.observedTempreture}, d15=${pre.densityAt15DegCel}");
    }

    // POST decantation (also missing — fill it)
    postObsDensityMap.putIfAbsent(fuelType, () => TextEditingController());
    postObsTempMap.putIfAbsent(fuelType, () => TextEditingController());
    postDensity15Map.putIfAbsent(fuelType, () => TextEditingController());

    final post = model.postDecantationDensityReq;
    if (post != null) {
      postObsDensityMap[fuelType]?.text = post.observedDensity ?? '';
      postObsTempMap[fuelType]?.text = post.observedTempreture ?? '';
      postDensity15Map[fuelType]?.text = post.densityAt15DegCel ?? '';

      Utils.printLog(
          "populate post for $fuelType: obsDensity=${post.observedDensity}, obsTemp=${post.observedTempreture}, d15=${post.densityAt15DegCel}");
    }

    // remark
    remark.putIfAbsent(fuelType, () => TextEditingController());
    remark[fuelType]?.text = model.densityDetailsRequest?.remark ?? '';
  }

  // void populateControllersFromModel(String fuelType) {
  //   final model = ref
  //       .read(densityRegisterProvider)
  //       .firstWhereOrNull((e) => e.fuelType == fuelType)
  //       ?.model;

  //   if (model == null) return;

  //   final entries = model.tankerDetailsRequests ?? [];

  //   for (int i = 0; i < entries.length; i++) {
  //     tankNumberMap[fuelType]?[i].text = entries[i].tankName ?? '';
  //     observedDensityMap[fuelType]?[i].text = entries[i].observedDensity ?? '';
  //     observedTempMap[fuelType]?[i].text = entries[i].observedTemp ?? '';
  //     correctedDensityMap[fuelType]?[i].text =
  //         entries[i].densityAt15degCel ?? '';
  //   }

  //   final receipt = model.reciptDetailsReq;
  //   if (receipt != null) {
  //     receiptQuantityControllerMap[fuelType]?.text =
  //         receipt.receiptQuantity?.toString() ?? "";

  //     final chambers = chamberControllerMap[fuelType];
  //     if (chambers != null && chambers.length >= 4) {
  //       chambers[0].text = receipt.chamber1 ?? '';
  //       chambers[1].text = receipt.chamber2 ?? '';
  //       chambers[2].text = receipt.chamber3 ?? '';
  //       chambers[3].text = receipt.chamber4 ?? '';
  //     }

  //     challanDensityControllerMap[fuelType]?.text =
  //         receipt.density15DegCelPerChalan ?? '';
  //   }

  //   remark[fuelType]?.text = model.densityDetailsRequest?.remark ?? '';
  // }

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

    const equality = DeepCollectionEquality();
    bool hasChanges = false;

    if (_originalDataSnapshot.isEmpty) {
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
          (receiptQuantityControllerMap[fuelType]?.text.isNotEmpty ?? false)
              ? double.tryParse(receiptQuantityControllerMap[fuelType]!.text) ??
                  oldModel?.reciptDetailsReq?.receiptQuantity
              : oldModel?.reciptDetailsReq?.receiptQuantity,
      chamber1: (chamberControllerMap[fuelType]?[0].text.isNotEmpty ?? false)
          ? chamberControllerMap[fuelType]![0].text
          : (oldModel?.reciptDetailsReq?.chamber1 ?? ''),
      chamber2: (chamberControllerMap[fuelType]?[1].text.isNotEmpty ?? false)
          ? chamberControllerMap[fuelType]![1].text
          : (oldModel?.reciptDetailsReq?.chamber2 ?? ''),
      chamber3: (chamberControllerMap[fuelType]?[2].text.isNotEmpty ?? false)
          ? chamberControllerMap[fuelType]![2].text
          : (oldModel?.reciptDetailsReq?.chamber3 ?? ''),
      chamber4: (chamberControllerMap[fuelType]?[3].text.isNotEmpty ?? false)
          ? chamberControllerMap[fuelType]![3].text
          : (oldModel?.reciptDetailsReq?.chamber4 ?? ''),
      density15DegCelPerChalan:
          (challanDensityControllerMap[fuelType]?.text.isNotEmpty ?? false)
              ? challanDensityControllerMap[fuelType]!.text
              : (oldModel?.reciptDetailsReq?.density15DegCelPerChalan ?? ''),
    );

    final preDecantation = PredecantationdensityReq(
      observedDensity: (preObsDensityMap[fuelType]?.text.isNotEmpty ?? false)
          ? preObsDensityMap[fuelType]!.text
          : (oldModel?.predecantationdensityReq?.observedDensity ?? ''),
      observedTempreture: (preObsTempMap[fuelType]?.text.isNotEmpty ?? false)
          ? preObsTempMap[fuelType]!.text
          : (oldModel?.predecantationdensityReq?.observedTempreture ?? ''),
      densityAt15DegCel: (preDensity15Map[fuelType]?.text.isNotEmpty ?? false)
          ? preDensity15Map[fuelType]!.text
          : (oldModel?.predecantationdensityReq?.densityAt15DegCel ?? ''),
    );

    final postDecantation = PredecantationdensityReq(
      observedDensity: (postObsDensityMap[fuelType]?.text.isNotEmpty ?? false)
          ? postObsDensityMap[fuelType]!.text
          : (oldModel?.postDecantationDensityReq?.observedDensity ?? ''),
      observedTempreture: (postObsTempMap[fuelType]?.text.isNotEmpty ?? false)
          ? postObsTempMap[fuelType]!.text
          : (oldModel?.postDecantationDensityReq?.observedTempreture ?? ''),
      densityAt15DegCel: (postDensity15Map[fuelType]?.text.isNotEmpty ?? false)
          ? postDensity15Map[fuelType]!.text
          : (oldModel?.postDecantationDensityReq?.densityAt15DegCel ?? ''),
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

  void navigateToNextScreen() {
    FocusScope.of(context).unfocus();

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
    if (!(tankNumberMap.containsKey(fuelType) &&
        observedDensityMap.containsKey(fuelType) &&
        observedTempMap.containsKey(fuelType) &&
        correctedDensityMap.containsKey(fuelType))) {}

    final tankNameList = tankNumberMap[fuelType] ?? [];
    final observedList = observedDensityMap[fuelType] ?? [];
    final tempList = observedTempMap[fuelType] ?? [];
    final correctedList = correctedDensityMap[fuelType] ?? [];

    if (tankNameList.isEmpty) {
      return const SizedBox.shrink();
    }

    return buildCard(
      StringsUtil.MRNG_DENSITY_CHECK,
      children: List.generate(tankList.length, (index) {
        final tank = tankList[index];
        final tankNo = tank.tankNumber ?? index + 1;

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
                "${StringsUtil.TANK} ${tankNo.toString()}",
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

    return buildCard(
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

    return buildCard(StringsUtil.PRE_DECANTATION_DENSITY_CHECK, children: [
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

    return buildCard(StringsUtil.POST_DECANTATION_DENSITY_CHECK, children: [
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

                  if (fuelTypes.contains("MS")) {
                    fuelTypes.remove("MS");
                    fuelTypes.insert(0, "MS");
                  }

                  if (selectedTabName.isEmpty) {
                    selectedTabName = fuelTypes.first;
                    selectedTabIndex = 0;
                  }

                  final selectedTankData = tankData.tankFuelList
                      ?.firstWhere((f) => f.fuelType == selectedTabName);

                  final tankList = selectedTankData?.tanks ?? [];

                  initializeTankControllers(selectedTabName, tankList.length);

                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            Constant.CONTAINER_SIZE_10,
                            Constant.CONTAINER_SIZE_10,
                            Constant.CONTAINER_SIZE_10,
                            Constant.SIZE_05),
                        child: FuelTabButtons(
                          fuelTabs: fuelTypes,
                          selectedTabIndex: selectedTabIndex,
                          onTabSelected: (index) {
                            setState(() {
                              selectedTabIndex = index;
                              selectedTabName = fuelTypes[index];
                            });
                          },
                        ),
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
                              RemarksSection(
                                fuelType: selectedTabName,
                                remark: remark,
                              ),
                              ImageUploadSection(
                                fuelType: selectedTabName,
                                fuelTypeImages: fuelTypeImages,
                                captureReceipt: captureReceipt,
                                updateState: setState,
                                parentContext: context,
                              ),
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

  @override
  void dispose() {
    for (var list in tankNumberMap.values) {
      for (var c in list) c.dispose();
    }
    for (var list in observedDensityMap.values) {
      for (var c in list) c.dispose();
    }
    // repeat for all maps containing controllers
    for (var c in receiptQuantityControllerMap.values) c.dispose();
    for (var c in challanDensityControllerMap.values) c.dispose();
    for (var c in preObsDensityMap.values) c.dispose();
    for (var c in preObsTempMap.values) c.dispose();
    for (var c in preDensity15Map.values) c.dispose();
    for (var c in postObsDensityMap.values) c.dispose();
    for (var c in postObsTempMap.values) c.dispose();
    for (var c in postDensity15Map.values) c.dispose();
    for (var c in remark.values) c.dispose();
    super.dispose();
  }
}
