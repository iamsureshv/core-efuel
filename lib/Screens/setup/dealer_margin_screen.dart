
import 'package:efuelsoft/common/app_imports.dart';

class DealerMarginScreen extends ConsumerStatefulWidget {
  const DealerMarginScreen({super.key});

  @override
  ConsumerState<DealerMarginScreen> createState() =>
      _DealerMarginScreenState();
}

class _DealerMarginScreenState extends ConsumerState<DealerMarginScreen> {
  final Map<String, TextEditingController> _controllers = {};
  List<String> _availableFuelTypes = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final fuelSelection = ref.read(fuelSelectionProvider);
      _availableFuelTypes = {
        ...fuelSelection.selectedFuelItems,
        ...fuelSelection.customFuelOthers,
      }.whereType<String>().where((e) => e.isNotEmpty).toList();

      ref.read(dealerMarginProvider.notifier).initialize(_availableFuelTypes);

      final dealerMargins = ref.read(dealerMarginProvider);

      for (final fuel in _availableFuelTypes) {
        final controller =
            TextEditingController(text: dealerMargins.getMargin(fuel));
        controller.addListener(() {
          ref.read(dealerMarginProvider.notifier).update(fuel, controller.text);
        });
        _controllers[fuel] = controller;
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dealerMargins = ref.watch(dealerMarginProvider);

    if (_availableFuelTypes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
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
          if (_availableFuelTypes.length == 1)
            // ✅ One fuel: half-width, left aligned
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding:  EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_15),
                child: SizedBox(
                  width: fieldWidth,
                  child: CommonTextFieldWidget(
                    header: _availableFuelTypes[0],
                    placeholder: "Enter Number",
                    controller: _controllers[_availableFuelTypes[0]] ??
                        TextEditingController(),
                    errorText:
                        dealerMargins.getError(_availableFuelTypes[0]),
                    onChanged: (value) {
                      ref
                          .read(dealerMarginProvider.notifier)
                          .update(_availableFuelTypes[0], value);
                    },
                    isDecimalEnable: true,
                    isTransparent: true,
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
                children: _availableFuelTypes.map((fuelType) {
                  final controller = _controllers[fuelType];
                  final errorText = dealerMargins.getError(fuelType);

                  return SizedBox(
                    width: fieldWidth,
                    child: CommonTextFieldWidget(
                      header: fuelType,
                      placeholder: "Enter Number",
                      controller: controller ?? TextEditingController(),
                      errorText: errorText,
                      onChanged: (value) {
                        ref
                            .read(dealerMarginProvider.notifier)
                            .update(fuelType, value);
                      },
                      isDecimalEnable: true,
                      isTransparent: true,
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
