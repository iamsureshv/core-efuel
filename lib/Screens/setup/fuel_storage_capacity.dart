
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_storage_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';


class FuelStorageCapacitySection extends ConsumerStatefulWidget {
  @override
  _FuelStorageCapacitySectionState createState() =>
      _FuelStorageCapacitySectionState();
}

class _FuelStorageCapacitySectionState
    extends ConsumerState<FuelStorageCapacitySection> {
  final List<String> fuelTypes = ['MS', 'XP 95', 'HSD', 'XG', 'CNG', 'LPG', 'Others'];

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

  @override
  Widget build(BuildContext context) {
    final tanks = ref.watch(fuelTankProvider);
    final tankNotifier = ref.read(fuelTankProvider.notifier);
    _syncControllers(tanks);
     final fuelSelection = ref.watch(fuelSelectionProvider);
// final availableFuelTypes = fuelSelection.selectedFuelItems + fuelSelection.customFuelOthers;
final availableFuelTypes = [
  ...{...fuelSelection.selectedFuelItems, ...fuelSelection.customFuelOthers}
];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What is the capacity of each fuel tank at your station?",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < tanks.length; i++) ...[
            if (i > 0) Divider(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (i > 0)
                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => tankNotifier.removeTank(i),
                        tooltip: 'Remove this tank',
                      ),
                    ],
                  ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Fuel Type*"),
                        ),
                      ),
                      // DropdownButtonFormField<String>(
                      //   value: selectedFuelTypes[i],
                      //   isExpanded: true,
                      //   hint: const Text("Please Select"),
                      //   items: fuelTypes
                      //       .map((type) => DropdownMenuItem(
                      //             value: type,
                      //             child: Text(type),
                      //           ))
                      //       .toList(),
                      //   onChanged: (val) {
                      //     selectedFuelTypes[i] = val;
                      //     tankNotifier.updateTank(
                      //       i,
                      //       FuelTank(
                      //         fuelType: val,
                      //         tankNo: tankNoControllers[i].text,
                      //         tankCapacity: tankCapacityControllers[i].text,
                      //         availableFuel: availableFuelControllers[i].text,
                      //       ),
                      //     );
                      //   },
                      //   decoration: InputDecoration(
                      //     border: OutlineInputBorder(
                      //       borderRadius: BorderRadius.circular(12),
                      //     ),
                      //     contentPadding: const EdgeInsets.symmetric(
                      //         horizontal: 12, vertical: 10),
                      //   ),
                      // ),
                 
// Then later, inside your DropdownButtonFormField:
SizedBox(
  height: Constant.CONTAINER_SIZE_49,
  child: DropdownButtonFormField<String>(
    dropdownColor: Colors.white,
    value: selectedFuelTypes[i],
    isExpanded: true,
    hint: const Text("Please Select"),
    items: availableFuelTypes.map((type) => DropdownMenuItem(
    value: type,
    child: Text(type),
  )).toList(),
    onChanged: (val) {
      selectedFuelTypes[i] = val;
      tankNotifier.updateTank(
        i,
        FuelTank(
          fuelType: val,
          tankNo: tankNoControllers[i].text,
          tankCapacity: tankCapacityControllers[i].text,
          availableFuel: availableFuelControllers[i].text,
        ),
      );
    },
   decoration: InputDecoration(
                    filled: true,
                    fillColor: Constant.WHITE_SECONDARY,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Constant.BLACK_SECONDARY)
                      
                    ),
                 focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Constant.BLACK_SECONDARY, width: 1),
                    )
                  ),
  ),
),

                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tank No*"),
                        ),
                      ),
                      TextField(
                        controller: tankNoControllers[i],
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
                        onChanged: (val) {
                          tankNotifier.updateTank(
                            i,
                            FuelTank(
                              fuelType: selectedFuelTypes[i],
                              tankNo: val,
                              tankCapacity: tankCapacityControllers[i].text,
                              availableFuel: availableFuelControllers[i].text,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tank Capacity"),
                        ),
                      ),
                      TextField(
                        controller: tankCapacityControllers[i],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter  Number",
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
                        onChanged: (val) {
                          tankNotifier.updateTank(
                            i,
                            FuelTank(
                              fuelType: selectedFuelTypes[i],
                              tankNo: tankNoControllers[i].text,
                              tankCapacity: val,
                              availableFuel: availableFuelControllers[i].text,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Available Fuel in Tank*"),
                        ),
                      ),
                      TextField(
                        controller: availableFuelControllers[i],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "Enter Number",
                           contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            // hintText: "Enter Mobile Number",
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
                        onChanged: (val) {
                          tankNotifier.updateTank(
                            i,
                            FuelTank(
                              fuelType: selectedFuelTypes[i],
                              tankNo: tankNoControllers[i].text,
                              tankCapacity: tankCapacityControllers[i].text,
                              availableFuel: val,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          Center(
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => tankNotifier.addTank(),
                icon: Icon(Icons.add, color: Constant.GREEN_PRIMARY),
                label: Text(
                  "Add",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Constant.GREEN_PRIMARY),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
