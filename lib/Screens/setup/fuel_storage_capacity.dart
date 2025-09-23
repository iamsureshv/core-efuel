import 'package:efuelsoft/common/app_imports.dart';

class FuelStorageCapacitySection extends ConsumerStatefulWidget {
  const FuelStorageCapacitySection({super.key});

  @override
  ConsumerState<FuelStorageCapacitySection> createState() =>
      _FuelStorageCapacitySectionState();
}

class _FuelStorageCapacitySectionState
    extends ConsumerState<FuelStorageCapacitySection> {
  final List<TextEditingController> tankNoControllers = [];
  final List<TextEditingController> tankCapacityControllers = [];
  final List<TextEditingController> availableFuelControllers = [];
  final List<String?> selectedFuelTypes = [];

  @override
  void dispose() {
    for (final controller in [
      ...tankNoControllers,
      ...tankCapacityControllers,
      ...availableFuelControllers
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncControllers(List<FuelTank> tanks) {
    while (tankNoControllers.length < tanks.length) {
      tankNoControllers.add(TextEditingController());
      tankCapacityControllers.add(TextEditingController());
      availableFuelControllers.add(TextEditingController());
      selectedFuelTypes.add(null);
    }

    for (int i = 0; i < tanks.length; i++) {
      tankNoControllers[i].text = tanks[i].tankNo;
      tankCapacityControllers[i].text = tanks[i].tankCapacity;
      availableFuelControllers[i].text = tanks[i].availableFuel;
      selectedFuelTypes[i] = tanks[i].fuelType;
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      "What is the capacity of each fuel tank at your station?",
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        Constant.FONT_WEIGHT_500,
        Constant.CONTAINER_SIZE_18,
      ),
    );
  }

  Widget _buildAddButton(FuelTankNotifier notifier) {
    return Center(
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: notifier.addTank,
          icon: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
          label: Text(
            "Add",
            style: AppStyles.customTextStyle(
              context,
              Constant.GREEN_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Constant.GREEN_PRIMARY),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionField({
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_05),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedFilter: selectedFilter,
            selectedValue: selectedValue,
            onItemSelected: onItemSelected,
          ),
          child: Container(
            height: Constant.CONTAINER_SIZE_43,
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.SIZE_10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue ?? "Please Select",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  height: Constant.SIZE_08,
                  width: Constant.SIZE_08,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTankFieldRow({
    required int index,
    required FuelTankNotifier notifier,
    required List<String> availableFuelTypes,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index > 0) Divider(height: Constant.SIZE_02),
        if (index > 0)
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG   , color: Constant.RED_PRIMARY,),
              onPressed: () => notifier.removeTank(index),
              tooltip: 'Remove this tank',
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildSelectionField(
                title: "Fuel Types",
                items: availableFuelTypes,
                selectedValue: selectedFuelTypes[index],
                selectedFilter: selectedFuelTypes[index] != null,
                onItemSelected: (value) {
                  Utils.printLog("Selected Fuel: $value");
                  setState(() {
                    selectedFuelTypes[index] = value;
                    notifier.updateTank(
                      index,
                      FuelTank(
                        fuelType: value,
                        tankNo: tankNoControllers[index].text,
                        tankCapacity: tankCapacityControllers[index].text,
                        availableFuel: availableFuelControllers[index].text,
                      ),
                    );
                  });
                },
              ),
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Tank No*",
                placeholder: "Enter Number",
                controller: tankNoControllers[index],
                onChanged: (val) {
                  notifier.updateTank(
                    index,
                    FuelTank(
                      fuelType: selectedFuelTypes[index],
                      tankNo: val,
                      tankCapacity: tankCapacityControllers[index].text,
                      availableFuel: availableFuelControllers[index].text,
                    ),
                  );
                },
                isNumberEnable: true,
                isTransparent: true,
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_12),
        Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Tank Capacity(Litre)*",
                placeholder: "Enter Number",
                controller: tankCapacityControllers[index],
                onChanged: (val) {
                  notifier.updateTank(
                    index,
                    FuelTank(
                      fuelType: selectedFuelTypes[index],
                      tankNo: tankNoControllers[index].text,
                      tankCapacity: val,
                      availableFuel: availableFuelControllers[index].text,
                    ),
                  );
                },
                isNumberEnable: true,
                isTransparent: true,
              ),
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_12),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Available Fuel(Litre)*",
                placeholder: "Enter Number",
                controller: availableFuelControllers[index],
                onChanged: (val) {
                  final availableFuel = double.tryParse(val) ?? 0;
                  final tankCapacity =
                      double.tryParse(tankCapacityControllers[index].text) ?? 0;

                  if (availableFuel > tankCapacity) {
                    availableFuelControllers[index].clear();
                    Utils.showToasts(
                      "Available fuel must be less than tank capacity",
                      context,
                      ToastGravity.CENTER,
                    );
                    return;
                  }

                  notifier.updateTank(
                    index,
                    FuelTank(
                      fuelType: selectedFuelTypes[index],
                      tankNo: tankNoControllers[index].text,
                      tankCapacity: tankCapacityControllers[index].text,
                      availableFuel: val,
                    ),
                  );
                },
                isNumberEnable: true,
                isLastField: true,
                isTransparent: true,
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.CONTAINER_SIZE_16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanks = ref.watch(fuelTankProvider);
    final tankNotifier = ref.read(fuelTankProvider.notifier);
    final fuelSelection = ref.watch(fuelSelectionProvider);
    final availableFuelTypes = [
      ...{...fuelSelection.selectedFuelItems, ...fuelSelection.customFuelOthers}
    ];

    _syncControllers(tanks);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          SizedBox(height: Constant.SIZE_08),
          for (int i = 0; i < tanks.length; i++)
            _buildTankFieldRow(
              index: i,
              notifier: tankNotifier,
              availableFuelTypes: availableFuelTypes,
            ),
          _buildAddButton(tankNotifier),
        ],
      ),
    );
  }
}
