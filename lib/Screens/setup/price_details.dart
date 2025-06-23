import 'package:efuelsoft/common/app_imports.dart';

class FuelPriceScreen extends ConsumerStatefulWidget {
  const FuelPriceScreen({super.key});

  @override
  ConsumerState<FuelPriceScreen> createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
  void _onFuelTypeTap({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    showSelectionBottomSheet(
      context: context,
      title: title,
      items: items,
      selectedFilter: selectedFilter,
      selectedValue: selectedValue,
      onItemSelected: onItemSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fuelSelection = ref.watch(fuelSelectionProvider);
    final fuelPrices = ref.watch(fuelPriceProvider);

    final availableFuelTypes = [
      ...{...fuelSelection.selectedFuelItems, ...fuelSelection.customFuelOthers}
    ];

    return Column(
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
                  child: Container(
                    margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
                    child: _SelectionField(
                      context: context,
                      title: "Select Report",
                      items: availableFuelTypes,
                      selectedValue: model.fuelType,
                      selectedFilter: model.fuelType != null,
                      onItemSelected: (value) {
                        if (!mounted) return;
                        ref.read(fuelPriceProvider.notifier).updateFuelType(index, value);
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                /// Price TextField
                Expanded(
                  child: CommonTextFieldWidget(
                    placeholder: "Enter Number",
                    controller: model.price, 
                    onChanged: (value) {
                      ref.read(fuelPriceProvider.notifier).updatePrice(index, value);
                    },
                  ),
                ),

                /// Remove Button
                if (index > 0)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      ref.read(fuelPriceProvider.notifier).removeEntry(index);
                    },
                  ),
              ],
            ),
          );
        }),

        /// + Add Button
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

/// Reusable Selection Dropdown Widget
class _SelectionField extends StatelessWidget {
  final BuildContext context;
  final String title;
  final List<String> items;
  final String? selectedValue;
  final bool? selectedFilter;
  final Function(String) onItemSelected;

  const _SelectionField({
    required this.context,
    required this.title,
    required this.items,
    required this.selectedValue,
    required this.selectedFilter,
    required this.onItemSelected,
  });

  void _showBottomSheet() {
    showSelectionBottomSheet(
      context: context,
      title: title,
      items: items,
      selectedFilter: selectedFilter,
      selectedValue: selectedValue,
      onItemSelected: onItemSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _showBottomSheet,
          child: Container(
            height: Constant.CONTAINER_SIZE_43,
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.CONTAINER_SIZE_10,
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
                    selectedValue ?? title,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    textAlign: TextAlign.left,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  height: Constant.CONTAINER_SIZE_10,
                  width: Constant.CONTAINER_SIZE_10,
                  child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}



// import 'package:efuelsoft/common/app_imports.dart';

// class FuelPriceScreen extends ConsumerStatefulWidget {
//   const FuelPriceScreen({super.key});

//   @override
//   FuelPriceScreenState createState() => FuelPriceScreenState();
// }

// class FuelPriceScreenState extends ConsumerState<FuelPriceScreen> {
//   Widget _buildSelectionField({
//     required BuildContext context,
//     required String title,
//     required List<String> items,
//     required String? selectedValue,
//     required bool? selectedFilter,
//     required Function(String) onItemSelected,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         GestureDetector(
//           onTap: () {
//             showSelectionBottomSheet(
//               context: context,
//               title: title,
//               items: items,
//               selectedFilter: selectedFilter,
//               selectedValue: selectedValue,
//               onItemSelected: onItemSelected,
//             );
//           },
//           child: Container(
//             height: Constant.CONTAINER_SIZE_43,
//             padding: EdgeInsets.symmetric(
//                 horizontal: Constant.CONTAINER_SIZE_12,
//                 vertical: Constant.CONTAINER_SIZE_10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(Constant.SIZE_08),
//               border: Border.all(
//                 color: Constant.BLACK_SECONDARY,
//                 width: 0.3,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(selectedValue ?? title,
//                       style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14),
//                       textAlign: TextAlign.left,
//                       overflow: TextOverflow.ellipsis),
//                 ),
//                 GestureDetector(
//                   onTap: () {
//                     showSelectionBottomSheet(
//                       context: context,
//                       title: title,
//                       items: items,
//                       selectedFilter: selectedFilter,
//                       selectedValue: selectedValue,
//                       onItemSelected: onItemSelected,
//                     );
//                   },
//                   child: SizedBox(
//                     height: Constant.CONTAINER_SIZE_10,
//                     width: Constant.CONTAINER_SIZE_10,
//                     child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
//                   ),
//                 )
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final fuelSelection = ref.watch(fuelSelectionProvider);
//     final availableFuelTypes = [
//       ...{...fuelSelection.selectedFuelItems, ...fuelSelection.customFuelOthers}
//     ];
//     final fuelPrices = ref.watch(fuelPriceProvider);

//     return Column(
//       children: [
//         ...fuelPrices.asMap().entries.map((entry) {
//           final index = entry.key;
//           final model = entry.value;

//           return Padding(
//             padding: const EdgeInsets.only(bottom: 16.0),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Container(
//                     margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_10),
//                     child: _buildSelectionField(
//                       context: context,
//                       title: "Select Report",
//                       items: availableFuelTypes,
//                       selectedValue: model.fuelType,
//                       selectedFilter: model.fuelType != null ? true : false,
//                       onItemSelected: (value) {
//                         Utils.printLog("Selected Month $value");
//                         setState(() {
//                           ref
//                               .read(fuelPriceProvider.notifier)
//                               .updateFuelType(index, value);
//                         });
//                       },
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),

//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     placeholder: "Enter Number",
//                     controller: model.price,
//                     onChanged: (value) {
//                       ref
//                           .read(fuelPriceProvider.notifier)
//                           .updatePrice(index, value);
//                     },
//                   ),
//                 ),

//                 // Remove Button
//                 if (index > 0)
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.red),
//                     onPressed: () {
//                       ref.read(fuelPriceProvider.notifier).removeEntry(index);
//                     },
//                   ),
//               ],
//             ),
//           );
//         }),

//         /// Add New Entry Button
//         SizedBox(
//           width: double.infinity,
//           child: OutlinedButton(
//             onPressed: () {
//               ref.read(fuelPriceProvider.notifier).addEntry();
//             },
//             style: OutlinedButton.styleFrom(
//               side: const BorderSide(color: Colors.green),
//             ),
//             child: const Text(
//               '+ Add',
//               style:
//                   TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
// //381
