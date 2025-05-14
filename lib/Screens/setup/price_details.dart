










// import 'package:efuelsoft/provider/initialsetup_Provider/fuelPrice_model.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';


// class FuelPriceScreen extends ConsumerStatefulWidget {
//   @override
//   _FuelPriceScreenState createState() => _FuelPriceScreenState();
// }

// class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
//   final List<FuelPriceEntry> entries = [];

//   @override
//   void initState() {
//     super.initState();

//     final fuelEntries = ref.read(fuelPriceProvider);
//     for (int i = 0; i < fuelEntries.length; i++) {
//       final entry = FuelPriceEntry();
//       entry.fuelType = fuelEntries[i].fuelType;
//       entry.priceController.text = fuelEntries[i].price;

//       // Listener for price change
//       entry.priceController.addListener(() {
//         ref.read(fuelPriceProvider.notifier).updatePrice(i, entry.priceController.text);
//       });

//       entries.add(entry);
//     }
//   }

//   void _addEntry() {
//     setState(() {
//       final entry = FuelPriceEntry();
//       entry.priceController.addListener(() {
//         final newIndex = entries.length;
//         ref.read(fuelPriceProvider.notifier).updatePrice(newIndex, entry.priceController.text);
//       });

//       entries.add(entry);
//       ref.read(fuelPriceProvider.notifier).addEntry();
//     });
//   }

//   void _removeEntry(int index) {
//     if (entries.length > 1) {
//       setState(() {
//         entries.removeAt(index);
//         ref.read(fuelPriceProvider.notifier).removeEntry(index);
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ...entries.asMap().entries.map((entry) {
//             int index = entry.key;
//             FuelPriceEntry item = entry.value;

//             return Padding(
//               padding: const EdgeInsets.only(bottom: 16.0),
//               child: Stack(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.only(top: 16.0),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: DropdownButtonFormField<String>(
//                             value: item.fuelType,
//                             decoration: InputDecoration(
//                               labelText: 'Fuel Type*',
//                               border: OutlineInputBorder(),
//                             ),
//                             items: ['Petrol', 'Diesel', 'CNG', 'Electric']
//                                 .map((type) => DropdownMenuItem(
//                                       value: type,
//                                       child: Text(type),
//                                     ))
//                                 .toList(),
//                             onChanged: (value) {
//                               setState(() {
//                                 item.fuelType = value;
//                                 ref.read(fuelPriceProvider.notifier).updateFuelType(index, value);
//                               });
//                             },
//                           ),
//                         ),
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: TextFormField(
//                             controller: item.priceController,
//                             keyboardType: TextInputType.number,
//                             decoration: InputDecoration(
//                               labelText: 'Price*',
//                               border: OutlineInputBorder(),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (index > Constant.MAX_LINE_0)
//                     Positioned(
//                       top: -Constant.CONTAINER_SIZE_18,
//                       right: -Constant.SIZE_10,
//                       child: IconButton(
//                         icon: Icon(Icons.close, color: Constant.RED_PRIMARY),
//                         onPressed: () => _removeEntry(index),
//                       ),
//                     ),
//                 ],
//               ),
//             );
//           }),

//           /// Add Button
//           SizedBox(
//             width: double.infinity,
//             child: OutlinedButton(
//               onPressed: _addEntry,
//               style: OutlinedButton.styleFrom(
//                 foregroundColor: Constant.GREEN_PRIMARY,
//                 side: BorderSide(color: Constant.GREEN_PRIMARY),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//               child: Text(
//                 '+ Add',
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.GREEN_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_18,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class FuelPriceEntry {
//   String? fuelType;
//   final TextEditingController priceController = TextEditingController();
// }



// lib/Screens/fuel_price_screen.dart
import 'package:efuelsoft/provider/initialsetup_Provider/fuelPrice_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:efuelsoft/provider/initialsetup_Provider/fuel_price_provider.dart';

class FuelPriceScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fuelPrices = ref.watch(fuelPriceProvider);

    return  Column(
        children: [
          ...fuelPrices.asMap().entries.map((entry) {
            final index = entry.key;
            final model = entry.value;
      
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Fuel Type Dropdown
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: model.fuelType,
                      decoration: const InputDecoration(
                        labelText: 'Fuel Type*',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Petrol', 'Diesel', 'CNG', 'Electric']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                          .toList(),
                      onChanged: (value) {
                        ref
                            .read(fuelPriceProvider.notifier)
                            .updateFuelType(index, value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
      
                  /// Price Field
                  Expanded(
                    child: TextFormField(
                      initialValue: model.price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price*',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        ref
                            .read(fuelPriceProvider.notifier)
                            .updatePrice(index, value);
                      },
                    ),
                  ),
      
                  /// Remove Button
                  if (index > 0)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        ref
                            .read(fuelPriceProvider.notifier)
                            .removeEntry(index);
                      },
                    ),
                ],
              ),
            );
          }),
      
          /// Add New Entry Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ref.read(fuelPriceProvider.notifier).addEntry();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.green),
              ),
              child: const Text(
                '+ Add',
                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    
  }
}
