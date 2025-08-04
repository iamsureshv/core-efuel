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

          // ✅ Safe provider update
          ref
              .read(densityRegisterProvider.notifier)
              .addOrUpdateFullModel(fuelType, model);

          // ✅ Safe controller initialization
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
      });
    }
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

    Utils.printLog("Login User ID $userId");

    if (!mounted) return;
    setState(() {
      loginUserId = userId ?? 0;
      petrolPumpId = pumpId ?? 0;
      _isInitialized = true;
    });
  }

  // fetchLoginUserDetails() async {
  //   final userId =
  //       await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
  //   final pumpId =
  //       await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

  //   Utils.printLog("Login User ID $userId");
  //   setState(() {
  //     loginUserId = userId;
  //     petrolPumpId = pumpId;
  //     _isInitialized = true;
  //   });
  // }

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

    final entries = List.generate(
      observedDensityMap[fuelType]?.length ?? 0,
      (i) => TankerDetailsRequests(
        tankName: "Tank ${i + 1}",
        observedDensity: observedDensityMap[fuelType]![i].text,
        observedTemp: observedTempMap[fuelType]![i].text,
        densityAt15degCel: correctedDensityMap[fuelType]![i].text,
      ),
    );

    final reciptData = ReciptDetailsReq(
      receiptQuantity:
          double.tryParse(receiptQuantityControllerMap[fuelType]?.text ?? '') ??
              0.0,
      chamber1: chamberControllerMap[fuelType]![0].text,
      chamber2: chamberControllerMap[fuelType]![1].text,
      chamber3: chamberControllerMap[fuelType]![2].text,
      chamber4: chamberControllerMap[fuelType]![3].text,
      density15DegCelPerChalan: challanDensityControllerMap[fuelType]!.text,
    );

    final preDecantation = PredecantationdensityReq(
      observedDensity: preObsDensityMap[fuelType]?.text ?? '',
      observedTempreture: preObsTempMap[fuelType]?.text ?? '',
      densityAt15DegCel: preDensity15Map[fuelType]?.text ?? '',
    );

    final postDecantation = PredecantationdensityReq(
      observedDensity: postObsDensityMap[fuelType]?.text ?? '',
      observedTempreture: postObsTempMap[fuelType]?.text ?? '',
      densityAt15DegCel: postDensity15Map[fuelType]?.text ?? '',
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
    final isValid = ref.read(densityRegisterProvider.notifier).validateAll();

    bool isImageMissing = entries.any(
      (entry) {
        final image = fuelTypeImages[entry.fuelType];
        return image == null || !image.existsSync();
      },
    );

    // Check if morningDensity fields are missing
    bool isMorningDensityMissing = entries.any((entry) {
      return entry.model.tankerDetailsRequests == null ||
          entry.model.tankerDetailsRequests!.isEmpty ||
          entry.model.tankerDetailsRequests!.any((tank) =>
              tank.observedDensity == null ||
              tank.observedDensity!.isEmpty ||
              tank.observedTemp == null ||
              tank.observedTemp!.isEmpty ||
              tank.densityAt15degCel == null ||
              tank.densityAt15degCel!.isEmpty);
    });

    // Check for duplicate morningDensity combinations
    bool hasDuplicateMorningDensity = false;
    final seenDensityCombos = <String>{};

    for (final entry in entries) {
      final tanks = entry.model.tankerDetailsRequests ?? [];

      for (final tank in tanks) {
        final comboKey =
            '${tank.observedDensity}-${tank.observedTemp}-${tank.densityAt15degCel}';

        if (seenDensityCombos.contains(comboKey)) {
          hasDuplicateMorningDensity = true;
          break;
        } else {
          seenDensityCombos.add(comboKey);
        }
      }

      if (hasDuplicateMorningDensity) break;
    }

    // Combined Validation
    if (!isValid ||
        isImageMissing ||
        isMorningDensityMissing ||
        hasDuplicateMorningDensity) {
      Utils.showToasts(
        isMorningDensityMissing
            ? "Please fill all mandatory fields."
            : hasDuplicateMorningDensity
                ? "Duplicate morning density values are not allowed."
                : "Please upload image for all fuel types.",
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    // Prepare data and navigate
    final dataList = entries.map((entry) {
      final model = entry.model;
      return {
        'selectedTab': entry.fuelType,
        'morningDensity': model.tankerDetailsRequests
                ?.map((tank) => {
                      'observedDensity': tank.observedDensity,
                      'observedTemp': tank.observedTemp,
                      'densityAt15degCel': tank.densityAt15degCel,
                    })
                .toList() ??
            [],
        'receipt': {
          'receiptQuantity': model.reciptDetailsReq?.receiptQuantity,
          'chamber1': model.reciptDetailsReq?.chamber1,
          'chamber2': model.reciptDetailsReq?.chamber2,
          'chamber3': model.reciptDetailsReq?.chamber3,
          'chamber4': model.reciptDetailsReq?.chamber4,
          'density15DegCelPerChalan':
              model.reciptDetailsReq?.density15DegCelPerChalan,
        },
        'preDecantation': {
          'observedDensity': model.predecantationdensityReq?.observedDensity,
          'observedTemp': model.predecantationdensityReq?.observedTempreture,
          'densityAt15degCel':
              model.predecantationdensityReq?.densityAt15DegCel,
        },
        'postDecantation': {
          'observedDensity': model.postDecantationDensityReq?.observedDensity,
          'observedTemp': model.postDecantationDensityReq?.observedTempreture,
          'densityAt15degCel':
              model.postDecantationDensityReq?.densityAt15DegCel,
        },
        'remark': model.densityDetailsRequest?.remark,
      };
    }).toList();

    NavUtil.navigateToPushScreen(
      context,
      DensityPreviewPage(
        isEdit: widget.isEdit,
        fuelTypeImages: fuelTypeImages,
        data: dataList,
        apiJson: entries,
        fuelTabs: entries.map((e) => e.fuelType).toList(),
      ),
    );
  }

  // void navigateToNextScreen() {
  //   updateNotifierData(selectedTabName);

  //   final entries = ref.read(densityRegisterProvider);
  //   final isValid = ref.read(densityRegisterProvider.notifier).validateAll();

  //   bool isImageMissing = entries.any(
  //     (entry) {
  //       final image = fuelTypeImages[entry.fuelType];
  //       return image == null || !image.existsSync();
  //     },
  //   );

  //   // Check if morningDensity fields are missing
  //   bool isMorningDensityMissing = entries.any((entry) {
  //     return entry.model.tankerDetailsRequests == null ||
  //         entry.model.tankerDetailsRequests!.isEmpty ||
  //         entry.model.tankerDetailsRequests!.any((tank) =>
  //             tank.observedDensity == null ||
  //             tank.observedDensity!.isEmpty ||
  //             tank.observedTemp == null ||
  //             tank.observedTemp!.isEmpty ||
  //             tank.densityAt15degCel == null ||
  //             tank.densityAt15degCel!.isEmpty);
  //   });

  //   // Combined Validation
  //   if (!isValid || isImageMissing || isMorningDensityMissing) {
  //     Utils.showToasts(
  //       isMorningDensityMissing
  //           ? "Please fill all mandatory fields."
  //           : "Please upload image for all fuel types.",
  //       context,
  //       ToastGravity.CENTER,
  //     );
  //     return;
  //   }

  //   // Prepare data and navigate
  //   final dataList = entries.map((entry) {
  //     final model = entry.model;
  //     return {
  //       'selectedTab': entry.fuelType,
  //       'morningDensity': model.tankerDetailsRequests
  //               ?.map((tank) => {
  //                     'observedDensity': tank.observedDensity,
  //                     'observedTemp': tank.observedTemp,
  //                     'densityAt15degCel': tank.densityAt15degCel,
  //                   })
  //               .toList() ??
  //           [],
  //       'receipt': {
  //         'receiptQuantity': model.reciptDetailsReq?.receiptQuantity,
  //         'chamber1': model.reciptDetailsReq?.chamber1,
  //         'chamber2': model.reciptDetailsReq?.chamber2,
  //         'chamber3': model.reciptDetailsReq?.chamber3,
  //         'chamber4': model.reciptDetailsReq?.chamber4,
  //         'density15DegCelPerChalan':
  //             model.reciptDetailsReq?.density15DegCelPerChalan,
  //       },
  //       'preDecantation': {
  //         'observedDensity': model.predecantationdensityReq?.observedDensity,
  //         'observedTemp': model.predecantationdensityReq?.observedTempreture,
  //         'densityAt15degCel':
  //             model.predecantationdensityReq?.densityAt15DegCel,
  //       },
  //       'postDecantation': {
  //         'observedDensity': model.postDecantationDensityReq?.observedDensity,
  //         'observedTemp': model.postDecantationDensityReq?.observedTempreture,
  //         'densityAt15degCel':
  //             model.postDecantationDensityReq?.densityAt15DegCel,
  //       },
  //       'remark': model.densityDetailsRequest?.remark,
  //     };
  //   }).toList();

  //   NavUtil.navigateToPushScreen(
  //     context,
  //     DensityPreviewPage(
  //       isEdit: widget.isEdit,
  //       fuelTypeImages: fuelTypeImages,
  //       data: dataList,
  //       apiJson: entries,
  //       fuelTabs: entries.map((e) => e.fuelType).toList(),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/getTankAndFuelType?petrolPumpId=$petrolPumpId&fuelType=$selectedTabName",
    });

    final densityResponse = ref.watch(getTankAndFuleDensityDetails(params));

    return Scaffold(
      appBar: CustomAppBar(
        title:
            widget.isEdit ? "Edit Density Register" : "Create Density Register",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: _buildTabButtons(),
          ),
          Expanded(
            child: densityResponse.when(
              loading: () => Center(child: ColorLoader3()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tankData) {
                final tankList = tankData.tankFuelList
                        ?.where((tank) => tank.fuelType == selectedTabName)
                        .toList() ??
                    [];

                if (tankList.isEmpty) {
                  return const Center(child: Text("No tank data available"));
                }

                initializeTankControllers(selectedTabName, tankList.length);
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildMorningDensitySection(selectedTabName, tankList),
                      _buildReceiptSection(selectedTabName),
                      _buildPreDecantationSection(selectedTabName),
                      _buildPostDecantationSection(selectedTabName),
                      _buildRemarksSection(selectedTabName),
                      _buildImageUploadSection(selectedTabName),
                    ],
                  ),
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
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      ),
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
    final receiptQtyCtrl = receiptQuantityControllerMap[fuelType]!;
    final challanCtrl = challanDensityControllerMap[fuelType]!;
    final chambers = chamberControllerMap[fuelType]!;

    return _buildCard(
      "Receipt Details",
      children: [
        _buildStandaloneTextField(receiptQtyCtrl, "Receipt Quantity"),
        const SizedBox(height: 10),
        Text("Tank Truck Receipt Density at 15 °C",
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
                    challanCtrl, "15 °C Density (As Per Challan)")),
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

  Widget _buildMorningDensitySection(
      String fuelType, List<TankFuelList> tankList) {
    final observedList = observedDensityMap[fuelType]!;
    final tempList = observedTempMap[fuelType]!;
    final correctedList = correctedDensityMap[fuelType]!;

    return _buildCard(
      "Morning Density Check",
      children: List.generate(tankList.length, (index) {
        final tank = tankList[index];
        final tankNo = tank.tankNumber ?? index + 1;
        return Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tank $tankNo',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                      child: _buildCustomTextField(observedList[index],
                          "Observed Density*", fuelType, index)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildCustomTextField(
                          tempList[index], "Observed Temp*", fuelType, index)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _buildCustomTextField(correctedList[index],
                          "Density at 15 °C*", fuelType, index)),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPreDecantationSection(String fuelType) {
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
                  _buildStandaloneTextField(preDensity15, "Density at 15 °C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildPostDecantationSection(String fuelType) {
    final postObsDensity = postObsDensityMap[fuelType]!;
    final postObsTemp = postObsTempMap[fuelType]!;
    final postDensity15 = postDensity15Map[fuelType]!;

    return _buildCard("Post-Decantation Density Check", children: [
      Text(
        "Density at 15 °C after decantation and dispensing 50 Ltrs",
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
            child: _buildStandaloneTextField(
              postDensity15,
              "Density at 15 °C",
            ),
          ),
          Expanded(child: Container()),
        ],
      ),
    ]);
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
    } else if (label.contains("Corrected Density")) {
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

  Widget _buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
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

  Widget _buildTabButtons() {
    final dropdownData = ref.watch(dropdownProvider);
    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "CNG" && item != "Others")
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(fuelTypes.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _buildTabButton(fuelTypes[index], index),
          );
        }),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTabIndex == index;

    return GestureDetector(
      onTap: () {
        updateNotifierData(selectedTabName);

        setState(() {
          selectedTabIndex = index;
          selectedTabName = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_13,
          vertical: Constant.SIZE_08,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.SIZE_10),
          border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Dispose list-based maps
    final listMaps = [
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
