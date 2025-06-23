import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';

class CreateDensityRegisterPage extends ConsumerStatefulWidget {
  const CreateDensityRegisterPage({super.key});

  @override
  CreateDensityRegisterState createState() => CreateDensityRegisterState();
}

class CreateDensityRegisterState
    extends ConsumerState<CreateDensityRegisterPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int tankCount = 2;
  String selectedTabName = "MS";
  int selectedTabIndex = 0;
  late List<TextEditingController> observedDensityControllers;
  late List<TextEditingController> observedTempControllers;
  late List<TextEditingController> correctedDensityControllers;
  final TextEditingController receiptQuantityController =
      TextEditingController();
  final List<TextEditingController> chamberControllers =
      List.generate(4, (_) => TextEditingController());
  final TextEditingController challanDensityController =
      TextEditingController();
  final TextEditingController preObservedDensityController =
      TextEditingController();
  final TextEditingController preObservedTempController =
      TextEditingController();
  final TextEditingController preDensityAt15Controller =
      TextEditingController();
  final TextEditingController postObservedDensityController =
      TextEditingController();
  final TextEditingController postObservedTempController =
      TextEditingController();
  final TextEditingController postDensityAt15Controller =
      TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    observedDensityControllers =
        List.generate(tankCount, (_) => TextEditingController());
    observedTempControllers =
        List.generate(tankCount, (_) => TextEditingController());
    correctedDensityControllers =
        List.generate(tankCount, (_) => TextEditingController());
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var c in [
      ...observedDensityControllers,
      ...observedTempControllers,
      ...correctedDensityControllers,
      receiptQuantityController,
      ...chamberControllers,
      challanDensityController,
      preObservedDensityController,
      preObservedTempController,
      preDensityAt15Controller,
      postObservedDensityController,
      postObservedTempController,
      postDensityAt15Controller,
      remarksController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  List<Map<String, dynamic>> collectFormDataList() {
    final selectedImage = ref.watch(selectedImageProvider);

    return List.generate(
        tankCount,
        (i) => {
              "file": selectedImage,
              "selectedTabIndex": selectedTabIndex,
              "selectedTab": selectedTabName,
              "tankIndex": i + 1,
              "morningDensity": {
                "tankName": "Tank ${i + 1}",
                "observedDensity": observedDensityControllers[i].text,
                "observedTemp": observedTempControllers[i].text,
                "densityAt15degCel": correctedDensityControllers[i].text,
              },
              "chambers": {
                "receiptQuanitity": receiptQuantityController.text,
                "chamber1": chamberControllers[0].text,
                "chamber2": chamberControllers[1].text,
                "chamber3": chamberControllers[2].text,
                "chamber4": chamberControllers[3].text,
                "density15DegCelPerChalan": challanDensityController.text,
              },
              "preDecantation": {
                "observedDensity": preObservedDensityController.text,
                "observedTempreture": preObservedTempController.text,
                "densityAt15DegCel": preDensityAt15Controller.text,
              },
              "postDecantation": {
                "observedDensity": postObservedDensityController.text,
                "observedTempreture": postObservedTempController.text,
                "densityAt15DegCel": postDensityAt15Controller.text,
              },
              "remarks": remarksController.text,
            });
  }

// Update the navigateToNextScreen method to use the new list:
  void navigateToNextScreen() {
    // if (validateForm()) {
    //   final dataList = collectFormDataList();
    //   Utils.printLog("dataList ::: $dataList");
    //   NavUtil.navigateToPushScreen(context, DensityPreviewPage(data: dataList));
    // }
  }

  bool validateForm() {
    bool isValid = true;

    for (int i = 0; i < tankCount; i++) {
      if (observedDensityControllers[i].text.isEmpty ||
          observedTempControllers[i].text.isEmpty ||
          correctedDensityControllers[i].text.isEmpty) {
        Utils.showToast(
            "Please fill all Morning Density fields for Tank ${i + 1}");
        return false;
      }
    }

    if (receiptQuantityController.text.isEmpty ||
        challanDensityController.text.isEmpty ||
        chamberControllers.any((controller) => controller.text.isEmpty)) {
      Utils.showToast("Please complete all Receipt Details");
      return false;
    }

    if (preObservedDensityController.text.isEmpty ||
        preObservedTempController.text.isEmpty ||
        preDensityAt15Controller.text.isEmpty) {
      Utils.showToast("Please fill all Pre-Decantation fields");
      return false;
    }

    if (postObservedDensityController.text.isEmpty ||
        postObservedTempController.text.isEmpty ||
        postDensityAt15Controller.text.isEmpty) {
      Utils.showToast("Please fill all Post-Decantation fields");
      return false;
    }

    final selectedImage = ref.read(selectedImageProvider);
    if (selectedImage == null) {
      Utils.showToast("Please upload the density register image");
      return false;
    }

    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);
    return Scaffold(
      appBar: CustomAppBar(
        title: "Create Density Register",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: _buildTabButtons(),
            ),
            _buildFormForSelectedFuelType(),
            _buildImageUploadSection(selectedImage),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
            ),
          ),
          onPressed: navigateToNextScreen,
          child: Text(
            "Continue",
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButtons() {
    List<String> fuelTypes = [];
    final dropdownData = ref.watch(dropdownProvider);
    fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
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
    bool isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        ref.invalidate(getTankAndStockProvider);
        ref.invalidate(getMeterReadingProvider);
        ref.invalidate(getDailySalesProvider);
        setState(() {
          selectedTabIndex = index;
          selectedTabName = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_13, vertical: Constant.SIZE_08),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(
            color: const Color(0xFFC6C6C6),
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
              context,
              isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14),
        ),
      ),
    );
  }

  Widget _buildFormForSelectedFuelType() {
    switch (selectedTabName) {
      case 'MS':
      case 'XP 95':
      case 'HSD':
      case 'XG':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMorningDensitySection(),
            _buildReceiptSection(),
            _buildPreDecantationSection(),
            _buildPostDecantationSection(),
            _buildRemarksSection(),
          ],
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildImageUploadSection(File? selectedImage) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: const EdgeInsets.symmetric(horizontal: 10),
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
            title: 'Please capture and upload the DG fuel receipt',
            buttonText: 'Capture Receipt',
          ),
          const SizedBox(height: 10),
          if (selectedImage != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Constant.WHITE_SECONDARY,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image, color: Colors.black54),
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
                      ref.invalidate(selectedImageProvider);
                    },
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Future<void> captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
    });
  }

  Widget _buildMorningDensitySection() {
    return _buildCard(
      "Morning Density Check",
      children: List.generate(tankCount, (index) {
        return Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tank ${index + 1}',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(context,
                        observedDensityControllers[index], "Observed Density"),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildCustomTextField(context,
                        observedTempControllers[index], "Observed Temp"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(
                        context,
                        correctedDensityControllers[index],
                        "Corrected Density"),
                  ),
                  Expanded(child: Container()),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildReceiptSection() {
    return _buildCard(
      "Receipt Details",
      children: [
        _buildCustomTextField(
            context, receiptQuantityController, "Receipt Quantity"),
        const SizedBox(height: 10),
        Text("Tank truck receipt density at 15 °C",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        Row(
          children: [
            Expanded(
                child: _buildCustomTextField(
                    context, chamberControllers[0], "Chamber 1")),
            SizedBox(
              width: Constant.SIZE_05,
            ),
            Expanded(
                child: _buildCustomTextField(
                    context, chamberControllers[1], "Chamber 2")),
          ],
        ),
        Row(
          children: [
            Expanded(
                child: _buildCustomTextField(
                    context, chamberControllers[2], "Chamber 3")),
            SizedBox(
              width: Constant.SIZE_05,
            ),
            Expanded(
                child: _buildCustomTextField(
                    context, chamberControllers[3], "Chamber 4")),
          ],
        ),
        Row(
          children: [
            Expanded(
                child: _buildCustomTextField(context, challanDensityController,
                    "15 °C Density (Per Challan)")),
            Expanded(child: Container()),
          ],
        )
      ],
    );
  }

  Widget _buildPreDecantationSection() {
    return _buildCard("Pre-Decantation Density Check", children: [
      Row(
        children: [
          Expanded(
              child: _buildCustomTextField(
                  context, preObservedDensityController, "Observed Density")),
          SizedBox(
            width: Constant.SIZE_10,
          ),
          Expanded(
              child: _buildCustomTextField(
                  context, preObservedTempController, "Observed Temperature")),
        ],
      ),
      Row(
        children: [
          Expanded(
              child: _buildCustomTextField(
                  context, preDensityAt15Controller, "Density at 15 °C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildPostDecantationSection() {
    return _buildCard("Post-Decantation Density Check", children: [
      Text(
        "Density at 150C after decantation and dispensing 50 Ltrs",
        style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
      ),
      SizedBox(
        height: Constant.SIZE_08,
      ),
      Row(
        children: [
          Expanded(
              child: _buildCustomTextField(
                  context, postObservedDensityController, "Observed Density")),
          SizedBox(
            width: Constant.SIZE_10,
          ),
          Expanded(
              child: _buildCustomTextField(
                  context, postObservedTempController, "Observed Temperature")),
        ],
      ),
      Row(
        children: [
          Expanded(
              child: _buildCustomTextField(
                  context, postDensityAt15Controller, "Density at 15 °C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildRemarksSection() {
    return _buildCard("Remarks", children: [
      CommonTextFieldWidget(
        placeholder: StringsUtil.ENTER_TEXT,
        controller: remarksController,
        isLastField: true,
        maxLength: Constant.CONTAINER_SIZE_500,
        maxLines: Constant.MAX_LINE_5,
      ),
    ]);
  }

  Widget _buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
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
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
            ),
            ...children,
          ]),
        ),
      ),
    );
  }

  Widget _buildCustomTextField(
      BuildContext context, TextEditingController controller, String hintText) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_02),
      child: CommonTextFieldWidget(
        header: hintText,
        placeholder: "Enter Number",
        controller: controller,
        isNumberEnable: true,
      ),
    );
  }
}
