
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

    double fieldWidth = (MediaQuery.of(context).size.width -
            Constant.CONTAINER_SIZE_30 -
            Constant.CONTAINER_SIZE_12) /
        Constant.SIZE_02;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fuelPrices.length == 1)
            // ✅ One fuel: half-width, aligned left
            Align(
              alignment:Alignment.centerLeft,
              child: Padding(
                padding:  EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_15),
                child: SizedBox(
                  width: fieldWidth,
                  child: CommonTextFieldWidget(
                    header: fuelPrices[0].fuelType,
                    placeholder: "Enter Price",
                    controller: fuelPrices[0].price,
                    errorText: fuelPrices[0].errorText,
                    onChanged: (value) {
                      ref
                          .read(fuelPriceProvider.notifier)
                          .updatePriceByFuelType(fuelPrices[0].fuelType, value);
                    },
                    isDecimalEnable: true,
                  ),
                ),
              ),
            )
          else
            // ✅ Multiple fuels: grid layout
            Padding(
              padding:  EdgeInsets.symmetric(
                  horizontal: Constant.CONTAINER_SIZE_15),
              child: Wrap(
                spacing: Constant.CONTAINER_SIZE_12,
                runSpacing: Constant.CONTAINER_SIZE_12,
                children: fuelPrices.map((model) {
                  return SizedBox(
                    width: fieldWidth,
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
                    ),
                  );
                }).toList(),
              ),
            ),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }
}
