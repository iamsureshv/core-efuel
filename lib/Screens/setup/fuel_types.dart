
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  final Map<String, bool> fuelTypes = {
    'MS': false,
    'XP 95': false,
    'HSD': false,
    'XG': false,
    'CNG': false,
    'LPG': false,
    'Others': false,
  };

  final Map<String, bool> nonFuelProduct = {
    'Lubricants': false,
    'Tyres': false,
    'Batteries': false,
    'Snacks': false,
    'Others': false,
  };

  final List<TextEditingController> otherFuelControllers = [];
  final List<TextEditingController> otherNonFuelControllers = [];

  List<TextEditingController> get currentOtherControllers =>
     widget.index == 1 ? otherFuelControllers : otherNonFuelControllers;

  Map<String, bool> get selectedItems =>
       widget.index == 1 ? fuelTypes : nonFuelProduct;

  @override
  void initState() {
    super.initState();
Utils.printLog("widget index ::: ${widget.index}");
    _initializeSelections();
  }

  void _initializeSelections() {

    final fuelProvider = ref.read(fuelSelectionProvider);

    final selectedList =
      widget.  index == 1 ? fuelProvider.selectedFuelItems : fuelProvider.selectedNonFuelItems;
    final othersList =
     widget.   index == 1 ? fuelProvider.customFuelOthers : fuelProvider.customFuelOthers;

    final targetMap =widget. index == 1 ? fuelTypes : nonFuelProduct;

    // Reset all selections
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

  void _removeLastOtherFuelField() {
    if (currentOtherControllers.isNotEmpty) {
      setState(() {
        currentOtherControllers.removeLast();
        _saveSelectionToProvider();
      });
    }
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

   

    if (widget.  index == 1) {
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
                ? 'What types of fuel do you sell at this station?'
                : 'What non-fuel products do you sell at this station?',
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
                return 'Please select at least one option and fill "Others" if selected.';
              }
              return null;
            },
            builder: (field) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...selectedItems.entries.map((entry) {
                    return CheckboxListTile(
                      title: Text(
                        entry.key,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (val) {
                        setState(() {
                          selectedItems[entry.key] = val!;
                          if (entry.key == 'Others' && val == true && currentOtherControllers.isEmpty) {
                            _addNewOtherFuelField();
                          }
                          if (entry.key == 'Others' && val == false) {
                            currentOtherControllers.clear();
                          }
                          _saveSelectionToProvider(); // Auto-save
                        });
                        fuelTypeFieldKey.currentState?.validate();
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    );
                  }).toList(),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0, bottom: 8),
                      child: Text(
                        field.errorText!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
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

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      key: index == currentOtherControllers.length - 1 ? _othersFieldKey : null,
                      controller: controller,
                      onChanged: (_) {
                        fuelTypeFieldKey.currentState?.validate();
                        _saveSelectionToProvider(); // Live update
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter Text...',
                        hintStyle: AppStyles.customTextStyle(
                          context,
                          Constant.GREYISH_BLUE,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                        filled: true,
                        fillColor: Constant.WHITE_SECONDARY,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
                Row(
                  children: [
                    if (currentOtherControllers.length > 1)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _removeLastOtherFuelField,
                          icon: Icon(Icons.remove_circle, color: Constant.RED_PRIMARY),
                          label: Text(
                            "Remove",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.RED_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Constant.RED_PRIMARY),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    if (currentOtherControllers.length > 1) const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _addNewOtherFuelField();
                          _saveSelectionToProvider();
                        },
                        icon: Icon(Icons.add, color: Constant.GREEN_PRIMARY),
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
                          side: BorderSide(color: Constant.GREEN_PRIMARY),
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
