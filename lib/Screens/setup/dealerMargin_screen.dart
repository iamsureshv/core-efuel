// import 'package:efuelsoft/provider/initialsetup_Provider/dealerMargin_provider.dart';
// import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class DealerMarginScreen extends ConsumerStatefulWidget {
//   @override
//   _DealerMarginScreenState createState() => _DealerMarginScreenState();
// }

// class _DealerMarginScreenState extends ConsumerState<DealerMarginScreen> {
//   final Map<String, TextEditingController> controllers = {};

//   @override
//   void dispose() {
//     controllers.values.forEach((controller) => controller.dispose());
//     controllers.clear();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final fuelSelection = ref.watch(fuelSelectionProvider);
//     final dealerMargins = ref.watch(dealerMarginProvider);

//     final availableFuelTypes = [
//       ...fuelSelection.selectedFuelItems,
//       ...fuelSelection.customFuelOthers,
//     ];

//     // Initialize or update controllers for each fuel type
//     for (final fuel in availableFuelTypes) {
//       if (!controllers.containsKey(fuel)) {
//         final controller = TextEditingController(text: dealerMargins.getMargin(fuel));
//         controller.addListener(() {
//           ref.read(dealerMarginProvider.notifier).update(fuel, controller.text);
//         });
//         controllers[fuel] = controller;
//       } else {
//         final controller = controllers[fuel]!;
//         final marginValue = dealerMargins.getMargin(fuel);
//         if (controller.text != marginValue) {
//           controller.text = marginValue;
//         }
//       }
//     }

//     // Remove controllers that are no longer needed
//     final fuelsToRemove = controllers.keys.where((fuel) => !availableFuelTypes.contains(fuel)).toList();
//     for (final fuel in fuelsToRemove) {
//       controllers[fuel]?.dispose();
//       controllers.remove(fuel);
//     }

//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: GridView.builder(
//         shrinkWrap: true,
//         itemCount: availableFuelTypes.length,
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 2,          // 2 columns
//           crossAxisSpacing: 12,       // horizontal space between items
//           mainAxisSpacing: 12,        // vertical space between items
//           childAspectRatio: 3,        // width to height ratio of each grid item; adjust as needed
//         ),
//         itemBuilder: (context, index) {
//           final fuel = availableFuelTypes[index];
//           final controller = controllers[fuel]!;

//           return TextFormField(
//             controller: controller,
//             keyboardType: TextInputType.number,
//             decoration: InputDecoration(
//               labelText: fuel,
//               border: OutlineInputBorder(),
//               hintText: 'Enter margin',
//             ),
//           );
//         },
//       ),
//     );
//   }
// }


import 'package:efuelsoft/provider/initialsetup_Provider/dealerMargin_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DealerMarginScreen extends ConsumerStatefulWidget {
  @override
  _DealerMarginScreenState createState() => _DealerMarginScreenState();
}

class _DealerMarginScreenState extends ConsumerState<DealerMarginScreen> {
  final Map<String, TextEditingController> controllers = {};

  @override
  void dispose() {
    controllers.values.forEach((controller) => controller.dispose());
    controllers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fuelSelection = ref.watch(fuelSelectionProvider);
    final dealerMargins = ref.watch(dealerMarginProvider);

    final availableFuelTypes = [
      ...fuelSelection.selectedFuelItems,
      ...fuelSelection.customFuelOthers,
    ];

    // Initialize or update controllers for each fuel type
    for (final fuel in availableFuelTypes) {
      if (!controllers.containsKey(fuel)) {
        final controller = TextEditingController(text: dealerMargins.getMargin(fuel));
        controller.addListener(() {
          ref.read(dealerMarginProvider.notifier).update(fuel, controller.text);
        });
        controllers[fuel] = controller;
      } else {
        final controller = controllers[fuel]!;
        final marginValue = dealerMargins.getMargin(fuel);
        if (controller.text != marginValue) {
          controller.text = marginValue;
        }
      }
    }

    // Remove controllers that are no longer needed
    final fuelsToRemove = controllers.keys.where((fuel) => !availableFuelTypes.contains(fuel)).toList();
    for (final fuel in fuelsToRemove) {
      controllers[fuel]?.dispose();
      controllers.remove(fuel);
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        shrinkWrap: true,
        itemCount: availableFuelTypes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,          // 2 columns
          crossAxisSpacing: 12,       // horizontal spacing
          mainAxisSpacing: 12,        // vertical spacing
          childAspectRatio: 2.2,      // width to height ratio, taller items to prevent overflow
        ),
        itemBuilder: (context, index) {
          final fuel = availableFuelTypes[index];
          final controller = controllers[fuel]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fuel,
                style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 40,  // fixed height to prevent overflow
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                         contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter Number",
                            hintStyle: AppStyles.customTextStyle(
                              context,
                              const Color(0xFFC6C6C6),
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            // Default Border
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.3, // Reduce border width here
                              ),
                            ),

                            // Focused Border (When clicked)
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(
                                    0xFF007A4D), // Green Border when focused
                                width: 1.5,
                              ),
                            ),

                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF666666),
                                width: 0.2, // Reduced width
                              ),
                            ),

                            // Error Border
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Colors.red, // Error color
                                width: 1.5,
                              ),
                            ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
