import 'package:efuelsoft/common/app_imports.dart';

class FuelPriceScreen extends ConsumerStatefulWidget {
  const FuelPriceScreen({super.key});

  @override
  ConsumerState<FuelPriceScreen> createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final fuelSelection = ref.read(fuelSelectionProvider);
      final availableFuelTypes = {
        ...fuelSelection.selectedFuelItems,
        ...fuelSelection.customFuelOthers,
      }.whereType<String>().where((e) => e.isNotEmpty).toList();

      /// Initialize provider
      ref.read(fuelPriceProvider.notifier).initialize(availableFuelTypes);

      /// Initialize controllers
      for (final fuel in availableFuelTypes) {
        _controllers[fuel] = TextEditingController();
      }

      // Sync controller text with provider (if needed)
      final fuelPrices = ref.read(fuelPriceProvider);
      for (final model in fuelPrices) {
        final fuelType = model.fuelType;
        final controller = _controllers[fuelType];
        if (controller != null) {
          controller.text = model.price.text;
        }
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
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
          Wrap(
            spacing: Constant.CONTAINER_SIZE_12,
            runSpacing: Constant.CONTAINER_SIZE_12,
            children: fuelPrices.map((model) {
              final fuelType = model.fuelType;
              final controller = _controllers[fuelType];

              return SizedBox(
                width: (MediaQuery.of(context).size.width -
                        Constant.CONTAINER_SIZE_30 -
                        Constant.CONTAINER_SIZE_12) /
                    Constant.SIZE_02,
                child: CommonTextFieldWidget(
                  header: fuelType,
                  placeholder: "Enter Price",
                  controller: controller ?? TextEditingController(),
                  onChanged: (value) {
                    ref
                        .read(fuelPriceProvider.notifier)
                        .updatePriceByFuelType(fuelType, value);
                  },
                  isNumberEnable: true,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }
}
