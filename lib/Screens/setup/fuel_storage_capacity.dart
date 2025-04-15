import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

class FuelStorageCapacitySection extends StatefulWidget {
  @override
  _FuelStorageCapacitySectionState createState() =>
      _FuelStorageCapacitySectionState();
}

class _FuelStorageCapacitySectionState
    extends State<FuelStorageCapacitySection> {
  final List<String> fuelTypes = [
    'MS',
    'XP 95',
    'HSD',
    'XG',
    'CNG',
    'LPG',
    'Others'
  ];

  // Lists to hold controllers for each row
  final List<TextEditingController> tankNoControllers = [
    TextEditingController(),
  ];
  final List<TextEditingController> tankCapacityControllers = [
    TextEditingController(),
  ];
  final List<TextEditingController> availableFuelControllers = [
    TextEditingController(),
  ];
  final List<String?> selectedFuelTypes = [null];

  @override
  void dispose() {
    // Dispose all controllers to prevent memory leaks
    for (var controller in tankNoControllers) {
      controller.dispose();
    }
    for (var controller in tankCapacityControllers) {
      controller.dispose();
    }
    for (var controller in availableFuelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addFuelTank() {
    setState(() {
      tankNoControllers.add(TextEditingController());
      tankCapacityControllers.add(TextEditingController());
      availableFuelControllers.add(TextEditingController());
      selectedFuelTypes.add(null);
    });
  }

  void _removeFuelTank(int index) {
    setState(() {
      tankNoControllers[index].dispose();
      tankCapacityControllers[index].dispose();
      availableFuelControllers[index].dispose();

      tankNoControllers.removeAt(index);
      tankCapacityControllers.removeAt(index);
      availableFuelControllers.removeAt(index);
      selectedFuelTypes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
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
          for (int i = 0; i < tankNoControllers.length; i++) ...[
          if(i>0 )     Divider(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                  if (i > 0)
                  Column(
                    children: [
                      // const SizedBox(height: 32),
                      
                      IconButton(
                        icon: const Icon(Icons.remove_circle,
                            color: Colors.red),
                        onPressed: () => _removeFuelTank(i),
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
                      DropdownButtonFormField<String>(
                        value: selectedFuelTypes[i],
                        isExpanded: true,
                        hint: const Text("Please Select"),
                        items: fuelTypes
                            .map((type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedFuelTypes[i] = val;
                          });
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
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
                          hintText: "Enter Number",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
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
                          hintText: "Enter Number",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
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
                          child: Text("Available Fuel in Tank*"),
                        ),
                      ),
                      TextField(
                        controller: availableFuelControllers[i],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "Enter Number",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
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
                onPressed: _addFuelTank,
                icon:  Icon(Icons.add, color: Constant.GREEN_PRIMARY),
                label:  Text(
                  "Add",
                  style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_14),
                ),
                style: OutlinedButton.styleFrom(
                  side:  const BorderSide(color:Constant.GREEN_PRIMARY),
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
