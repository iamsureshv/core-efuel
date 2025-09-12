// import 'package:efuelsoft/common/app_imports.dart';

// class FuelTypes extends ConsumerStatefulWidget {
//   final GlobalKey<FormState>? formKey;
//   final int? index;

//   const FuelTypes({this.formKey, this.index, Key? key}) : super(key: key);

//   @override
//   _FuelTypesState createState() => _FuelTypesState();
// }

// class _FuelTypesState extends ConsumerState<FuelTypes> {
//   final ScrollController scrollController = ScrollController();
//   final GlobalKey _othersFieldKey = GlobalKey();
//   final GlobalKey<FormFieldState> fuelTypeFieldKey =
//       GlobalKey<FormFieldState>();

//   Map<String, bool> fuelTypes = {};
//   Map<String, bool> nonFuelProduct = {};

//   final List<TextEditingController> otherFuelControllers = [];
//   final List<TextEditingController> otherNonFuelControllers = [];

//   List<TextEditingController> get currentOtherControllers =>
//       widget.index == 1 ? otherFuelControllers : otherNonFuelControllers;

//   Map<String, bool> get selectedItems =>
//       widget.index == 1 ? fuelTypes : nonFuelProduct;

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     Utils.printLog("Login User ID $userId");
//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     Utils.printLog("widget index ::: ${widget.index}");
//     fetchLoginUserDetails();
//     fetchDropdownList();
//   }

//   fetchDropdownList() {
//     final dropdownNotifier = ref.read(dropdownProvider.notifier);

//     dropdownNotifier.fetchDropdownData(petrolPumpId).then((_) {
//       final dropdownState = ref.read(dropdownProvider);
//       final List<String> fuelTypesList = dropdownState?.fuelType ?? [];
//       final List<String> productCategoryList =
//           dropdownState?.productCategory ?? [];

//       setState(() {
//         fuelTypes = {
//           for (var type in fuelTypesList) type: false,
//           StringsUtil.OTHERS: false,
//         };

//         nonFuelProduct = {
//           for (var type in productCategoryList) type: false,
//           StringsUtil.OTHERS: false,
//         };

//         _initializeSelections();
//       });
//     });
//   }

//   void _initializeSelections() {
//     final fuelProvider = ref.read(fuelSelectionProvider);

//     final selectedList = widget.index == 1
//         ? fuelProvider.selectedFuelItems
//         : fuelProvider.selectedNonFuelItems;
//     final othersList = widget.index == 1
//         ? fuelProvider.customFuelOthers
//         : fuelProvider.customNonFuelOthers;

//     final targetMap = widget.index == 1 ? fuelTypes : nonFuelProduct;

//     targetMap.updateAll((key, value) => false);

//     for (var item in selectedList) {
//       if (targetMap.containsKey(item)) {
//         targetMap[item] = true;
//       }
//     }

//     if (othersList.isNotEmpty) {
//       targetMap['Others'] = true;
//       currentOtherControllers.clear();
//       for (var text in othersList) {
//         currentOtherControllers.add(TextEditingController(text: text));
//       }
//     }
//   }

//   void _addNewOtherFuelField() {
//     setState(() {
//       currentOtherControllers.add(TextEditingController());
//     });
//   }

//   void _removeLastOtherFuelField() {
//     if (currentOtherControllers.isNotEmpty) {
//       setState(() {
//         currentOtherControllers.removeLast();
//         _saveSelectionToProvider();
//       });
//     }
//   }

//   @override
//   void dispose() {
//     for (var controller in otherFuelControllers) {
//       controller.dispose();
//     }
//     for (var controller in otherNonFuelControllers) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   bool _validateSelection(Map<String, bool> items) {
//     if (!items.values.any((selected) => selected)) return false;
//     if (items['Others'] == true) {
//       return currentOtherControllers.any(
//         (controller) => controller.text.trim().isNotEmpty,
//       );
//     }
//     return true;
//   }

//   void _saveSelectionToProvider() {
//     final selected = selectedItems.entries
//         .where((entry) => entry.value && entry.key != 'Others')
//         .map((entry) => entry.key)
//         .toList();

//     final customOthers = currentOtherControllers
//         .map((controller) => controller.text.trim())
//         .where((text) => text.isNotEmpty)
//         .toList();

//     if (widget.index == 1) {
//       ref
//           .read(fuelSelectionProvider.notifier)
//           .updateFuelSelection(selected, customOthers);
//     } else {
//       ref
//           .read(fuelSelectionProvider.notifier)
//           .updateNonFuelSelection(selected, customOthers);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Form(
//       key: widget.formKey,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             widget.index == 1
//                 ? StringsUtil.WHAT_TYPE_OF_FUEL_DO_YOU_SELL_AT_STATION
//                 : 'Which additional products or services do you offer?',
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//           const SizedBox(height: 12),
//           FormField<bool>(
//             key: fuelTypeFieldKey,
//             validator: (_) {
//               if (!_validateSelection(selectedItems)) {
//                 return "Please select at least one option. If you choose 'Others', make sure to provide additional details.";
//               }
//               return null;
//             },
//             builder: (field) {
//               return Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ...selectedItems.entries.map((entry) {
//                     final isSelected = entry.value;
//                     return GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           selectedItems[entry.key] = !isSelected;
//                           if (entry.key == 'Others' &&
//                               !isSelected &&
//                               currentOtherControllers.isEmpty) {
//                             _addNewOtherFuelField();
//                           }
//                           if (entry.key == 'Others' && isSelected) {
//                             currentOtherControllers.clear();
//                           }
//                           _saveSelectionToProvider();
//                         });
//                         fuelTypeFieldKey.currentState?.validate();
//                       },
//                       child: Container(
//                         margin: const EdgeInsets.symmetric(vertical: 6),
//                         child: Row(
//                           children: [
//                             Container(
//                               height: 24,
//                               width: 24,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: isSelected
//                                       ? Constant.GREEN_PRIMARY
//                                       : Colors.grey,
//                                   width: 1,
//                                 ),
//                                 borderRadius: BorderRadius.circular(5),
//                                 color: isSelected
//                                     ? Constant.GREEN_PRIMARY
//                                     : Colors.transparent,
//                               ),
//                               child: isSelected
//                                   ? const Icon(Icons.check,
//                                       size: 16, color: Colors.white)
//                                   : null,
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Text(
//                                 entry.key,
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.BLACK_PRIMARY,
//                                   Constant.FONT_WEIGHT_500,
//                                   Constant.CONTAINER_SIZE_16,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                   if (field.hasError)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8),
//                       child: Text(
//                         field.errorText!,
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.RED_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       ),
//                     ),
//                 ],
//               );
//             },
//           ),
//           if (selectedItems['Others'] == true) ...[
//             const SizedBox(height: 8),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ...currentOtherControllers.asMap().entries.map((entry) {
//                   int index = entry.key;
//                   TextEditingController controller = entry.value;

//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 12),
//                     child: CommonTextFieldWidget(
//                       key: index == currentOtherControllers.length - 1
//                           ? _othersFieldKey
//                           : null,
//                       header: "",
//                       placeholder: "Enter Text...",
//                       errorText: null,
//                       controller: controller,
//                       onChanged: (_) {
//                         fuelTypeFieldKey.currentState?.validate();
//                         _saveSelectionToProvider();
//                       },
//                     ),
//                   );
//                 }).toList(),
//                 Row(
//                   children: [
//                     if (currentOtherControllers.length > 1)
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: _removeLastOtherFuelField,
//                           icon: const Icon(Icons.remove_circle,
//                               color: Constant.RED_PRIMARY),
//                           label: Text(
//                             "Remove",
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.RED_PRIMARY,
//                               Constant.FONT_WEIGHT_500,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                           ),
//                           style: OutlinedButton.styleFrom(
//                             side: const BorderSide(color: Constant.RED_PRIMARY),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                       ),
//                     if (currentOtherControllers.length > 1)
//                       const SizedBox(width: 12),
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: () {
//                           _addNewOtherFuelField();
//                           _saveSelectionToProvider();
//                         },
//                         icon: const Icon(Icons.add,
//                             color: Constant.GREEN_PRIMARY),
//                         label: Text(
//                           "Add",
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.GREEN_PRIMARY,
//                             Constant.FONT_WEIGHT_500,
//                             Constant.CONTAINER_SIZE_14,
//                           ),
//                         ),
//                         style: OutlinedButton.styleFrom(
//                           side: const BorderSide(color: Constant.GREEN_PRIMARY),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
import 'package:efuelsoft/common/app_imports.dart';

class FuelTypes extends ConsumerStatefulWidget {
  final GlobalKey<FormState>? formKey;
  final int? index;

  const FuelTypes({this.formKey, this.index, Key? key}) : super(key: key);

  @override
  _FuelTypesState createState() => _FuelTypesState();
}

class _FuelTypesState extends ConsumerState<FuelTypes> {
  final ScrollController scrollController = ScrollController();
  final GlobalKey _othersFieldKey = GlobalKey();
  final GlobalKey<FormFieldState> fuelTypeFieldKey = GlobalKey<FormFieldState>();

  Map<String, bool> fuelTypes = {};
  Map<String, bool> nonFuelProduct = {};

  final List<TextEditingController> otherFuelControllers = [];
  final List<TextEditingController> otherNonFuelControllers = [];

  List<TextEditingController> get currentOtherControllers =>
      widget.index == 1 ? otherFuelControllers : otherNonFuelControllers;

  Map<String, bool> get selectedItems =>
      widget.index == 1 ? fuelTypes : nonFuelProduct;

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void initState() {
    super.initState();
    Utils.printLog("widget index ::: ${widget.index}");
    fetchLoginUserDetails();
    fetchDropdownList();
  }

  fetchDropdownList() {
    final dropdownNotifier = ref.read(dropdownProvider.notifier);

    dropdownNotifier.fetchDropdownData(petrolPumpId).then((_) {
      final dropdownState = ref.read(dropdownProvider);
      final List<String> fuelTypesList = dropdownState?.fuelType ?? [];
      final List<String> productCategoryList = dropdownState?.productCategory ?? [];

      setState(() {
        fuelTypes = {
          for (var type in fuelTypesList) type: false,
          StringsUtil.OTHERS: false,
        };

        nonFuelProduct = {
          for (var type in productCategoryList) type: false,
          StringsUtil.OTHERS: false,
        };

        _initializeSelections();
      });
    });
  }

  void _initializeSelections() {
    final fuelProvider = ref.read(fuelSelectionProvider);

    final selectedList = widget.index == 1
        ? fuelProvider.selectedFuelItems
        : fuelProvider.selectedNonFuelItems;
    final othersList = widget.index == 1
        ? fuelProvider.customFuelOthers
        : fuelProvider.customNonFuelOthers;

    final targetMap = widget.index == 1 ? fuelTypes : nonFuelProduct;

    targetMap.updateAll((key, value) => false);

    for (var item in selectedList) {
      if (targetMap.containsKey(item)) {
        targetMap[item] = true;
      }
    }

    if (othersList.isNotEmpty) {
      targetMap['Others'] = true;
      currentOtherControllers.clear();
      for (var text in othersList) {
        currentOtherControllers.add(TextEditingController(text: text));
      }
    }
  }

  void _addNewOtherFuelField() {
    setState(() {
      currentOtherControllers.add(TextEditingController());
    });
  }

  @override
  void dispose() {
    for (var controller in otherFuelControllers) {
      controller.dispose();
    }
    for (var controller in otherNonFuelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _validateSelection(Map<String, bool> items) {
    if (!items.values.any((selected) => selected)) return false;
    if (items['Others'] == true) {
      return currentOtherControllers.any(
        (controller) => controller.text.trim().isNotEmpty,
      );
    }
    return true;
  }

  void _saveSelectionToProvider() {
    final selected = selectedItems.entries
        .where((entry) => entry.value && entry.key != 'Others')
        .map((entry) => entry.key)
        .toList();

    final customOthers = currentOtherControllers
        .map((controller) => controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (widget.index == 1) {
      ref.read(fuelSelectionProvider.notifier).updateFuelSelection(selected, customOthers);
    } else {
      ref.read(fuelSelectionProvider.notifier).updateNonFuelSelection(selected, customOthers);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.index == 1
                ? StringsUtil.WHAT_TYPE_OF_FUEL_DO_YOU_SELL_AT_STATION
                : 'Which additional products or services do you offer?',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          const SizedBox(height: 12),
          FormField<bool>(
            key: fuelTypeFieldKey,
            validator: (_) {
              if (!_validateSelection(selectedItems)) {
                return "Please select at least one option. If you choose 'Others', make sure to provide additional details.";
              }
              return null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...selectedItems.entries.map((entry) {
                    final isSelected = entry.value;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedItems[entry.key] = !isSelected;
                          if (entry.key == 'Others' && !isSelected && currentOtherControllers.isEmpty) {
                            _addNewOtherFuelField();
                          }
                          if (entry.key == 'Others' && isSelected) {
                            currentOtherControllers.clear();
                          }
                          _saveSelectionToProvider();
                        });
                        fuelTypeFieldKey.currentState?.validate();
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              height: 24,
                              width: 24,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? Constant.GREEN_PRIMARY : Colors.grey,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                color: isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        field.errorText!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.RED_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          if (selectedItems['Others'] == true) ...[
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               ...currentOtherControllers.asMap().entries.map((entry) {
  int index = entry.key;
  TextEditingController controller = entry.value;

  return Column(
    children: [
     if(index>0)  Padding(
       padding: const EdgeInsets.only(bottom:  8.0 ,right: 5),
       child: Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  currentOtherControllers.removeAt(index);
                  _saveSelectionToProvider();
                });
              },
              child:SvgPicture.asset(ImageAndSvgUtils.CANCEL_ICON , color: Constant.RED_PRIMARY,),
            ),
          ),
     ),
        
      Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: CommonTextFieldWidget(
          key: index == currentOtherControllers.length - 1 ? _othersFieldKey : null,
          header: "",
          placeholder: "Enter Text...",
          errorText: null,
          controller: controller,
          onChanged: (_) {
            fuelTypeFieldKey.currentState?.validate();
            _saveSelectionToProvider();
          },
        ),
      ),
      // Positioned(
      //   top: 0,
      //   right: 0,
      //   child: GestureDetector(
      //     onTap: () {
      //       setState(() {
      //         currentOtherControllers.removeAt(index);
      //         _saveSelectionToProvider();
      //       });
      //     },
      //     child: Container(
      //       decoration: BoxDecoration(
      //         shape: BoxShape.circle,
      //         color: Colors.grey.shade200,
      //       ),
      //       padding: const EdgeInsets.all(4),
      //       child: const Icon(
      //         Icons.clear,
      //         size: 18,
      //         color: Colors.grey,
      //       ),
      //     ),
      //   ),
      // ),
    ],
  );
}).toList(),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _addNewOtherFuelField();
                          _saveSelectionToProvider();
                        },
                        icon: const Icon(Icons.add, color: Constant.GREEN_PRIMARY),
                        label: Text(
                          "Add",
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.GREEN_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Constant.GREEN_PRIMARY),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
