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
          Wrap(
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


// class FuelPriceScreen extends ConsumerStatefulWidget {
//   const FuelPriceScreen({super.key});

//   @override
//   ConsumerState<FuelPriceScreen> createState() => _FuelPriceScreenState();
// }

// class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       final fuelSelection = ref.read(fuelSelectionProvider);
//       final availableFuelTypes = {
//         ...fuelSelection.selectedFuelItems,
//         ...fuelSelection.customFuelOthers,
//       }.whereType<String>().where((e) => e.isNotEmpty).toList();

//       final fuelPriceNotifier = ref.read(fuelPriceProvider.notifier);
//       if (ref.read(fuelPriceProvider).isEmpty) {
//         fuelPriceNotifier.initialize(availableFuelTypes);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final fuelPrices = ref.watch(fuelPriceProvider);

//     if (fuelPrices.isEmpty) {
//       return Padding(
//         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
//         child: Text(
//           "No Fuel Types Available",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Wrap(
//             spacing: Constant.CONTAINER_SIZE_12,
//             runSpacing: Constant.CONTAINER_SIZE_12,
//             children: fuelPrices.map((model) {
//               return SizedBox(
//                 width: (MediaQuery.of(context).size.width -
//                         Constant.CONTAINER_SIZE_30 -
//                         Constant.CONTAINER_SIZE_12) /
//                     Constant.SIZE_02,
//                 child: CommonTextFieldWidget(
//                   header: model.fuelType,
//                   placeholder: "Enter Price",
//                   controller: model.price,
//                   onChanged: (value) {
//                     // Already using the same controller; no need to update provider
//                   },
//                   isDecimalEnable: true,
//                 ),
//               );
//             }).toList(),
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_20),
//         ],
//       ),
//     );
//   }
// }



// class FuelPriceScreen extends ConsumerStatefulWidget {
//   const FuelPriceScreen({super.key});

//   @override
//   ConsumerState<FuelPriceScreen> createState() => _FuelPriceScreenState();
// }

// class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
//   final Map<String, TextEditingController> _controllers = {};

//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       final fuelSelection = ref.read(fuelSelectionProvider);
//       final availableFuelTypes = {
//         ...fuelSelection.selectedFuelItems,
//         ...fuelSelection.customFuelOthers,
//       }.whereType<String>().where((e) => e.isNotEmpty).toList();

//       // ✅ Only initialize if provider is empty
//       final fuelPriceNotifier = ref.read(fuelPriceProvider.notifier);
//       if (ref.read(fuelPriceProvider).isEmpty) {
//         fuelPriceNotifier.initialize(availableFuelTypes);
//       }

//       // Initialize controllers
//       final fuelPrices = ref.read(fuelPriceProvider);
//       for (final model in fuelPrices) {
//         final fuelType = model.fuelType;
//         if (!_controllers.containsKey(fuelType)) {
//           _controllers[fuelType] = TextEditingController();
//         }
//         _controllers[fuelType]?.text = model.price.text;
//       }
//     });
//   }

//   @override
//   void dispose() {
//     for (final controller in _controllers.values) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final fuelPrices = ref.watch(fuelPriceProvider);

//     if (fuelPrices.isEmpty) {
//       return Padding(
//         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
//         child: Text(
//           "No Fuel Types Available",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Wrap(
//             spacing: Constant.CONTAINER_SIZE_12,
//             runSpacing: Constant.CONTAINER_SIZE_12,
//             children: fuelPrices.map((model) {
//               final fuelType = model.fuelType;
//               final controller = _controllers[fuelType];

//               return SizedBox(
//                 width: (MediaQuery.of(context).size.width -
//                         Constant.CONTAINER_SIZE_30 -
//                         Constant.CONTAINER_SIZE_12) /
//                     Constant.SIZE_02,
//                 child: CommonTextFieldWidget(
//                   header: fuelType,
//                   placeholder: "Enter Price",
//                   controller: controller ?? TextEditingController(),
//                   onChanged: (value) {
//                     ref
//                         .read(fuelPriceProvider.notifier)
//                         .updatePriceByFuelType(fuelType, value);
//                   },
//                   isDecimalEnable: true,
//                 ),
//               );
//             }).toList(),
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_20),
//         ],
//       ),
//     );
//   }
// }
