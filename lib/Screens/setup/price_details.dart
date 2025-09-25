import 'package:efuelsoft/common/app_imports.dart';

class FuelPriceScreen extends ConsumerStatefulWidget {
  const FuelPriceScreen({super.key});

  @override
  ConsumerState<FuelPriceScreen> createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final fuelSelection = ref.read(fuelSelectionProvider);
      final availableFuelTypes = {
        ...fuelSelection.selectedFuelItems,
        ...fuelSelection.customFuelOthers,
      }.whereType<String>().where((e) => e.isNotEmpty).toList();

      final fuelPriceNotifier = ref.read(fuelPriceProvider.notifier);
      if (ref.read(fuelPriceProvider).isEmpty) {
        fuelPriceNotifier.initialize(availableFuelTypes);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final fuelPrices = ref.watch(fuelPriceProvider);

    if (fuelPrices.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
        child: Text(
          "No Fuel Types Available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Wrap(
              spacing: Constant.CONTAINER_SIZE_12,
              runSpacing: Constant.CONTAINER_SIZE_12,
              children: fuelPrices.map((model) {
                return SizedBox(
                  width: (MediaQuery.of(context).size.width -
                          Constant.CONTAINER_SIZE_30 -
                          Constant.CONTAINER_SIZE_12) /
                      Constant.SIZE_02,
                  child: CommonTextFieldWidget(
                    header: model.fuelType,
                    placeholder: "Enter Price",
                    controller: model.price,
                    errorText: model.errorText,
                    onChanged: (value) {
                      ref
                          .read(fuelPriceProvider.notifier)
                          .updatePriceByFuelType(model.fuelType, value);
                    },
                    isDecimalEnable: true,
                    isTransparent: true,
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
        ],
      ),
    );
  }
}
