
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';

class NonFuelProducts extends ConsumerStatefulWidget {
  const NonFuelProducts({Key? key}) : super(key: key);

  @override
  NonFuelProductsState createState() => NonFuelProductsState();
}

class NonFuelProductsState extends ConsumerState<NonFuelProducts> {
  final ScrollController scrollController = ScrollController();
  final GlobalKey _othersFieldKey = GlobalKey();


  final Map<String, bool> fuelTypes = {
    'Lubricants': false,
    'Tyres': false,
    'Batteries': false,
    'Snacks': false,
    'Others': false,
  };

  final List<TextEditingController> otherFuelControllers = [];

  void _scrollToOthersField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _othersFieldKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _addNewOtherFuelField() {
    setState(() {
      otherFuelControllers.add(TextEditingController());
    });
    // Optionally scroll to the new "Others" field
    // _scrollToOthersField();
  }

  void _removeLastOtherFuelField() {
    if (otherFuelControllers.isNotEmpty) {
      setState(() {
        otherFuelControllers.removeLast();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in otherFuelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What types of fuel do you sell at this station?',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            const SizedBox(height: 12),

            // Fuel type checkboxes
            ...fuelTypes.entries.map((entry) {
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
                    fuelTypes[entry.key] = val!;
                    if (entry.key == 'Others' && val == true && otherFuelControllers.isEmpty) {
                      _addNewOtherFuelField();
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              );
            }).toList(),

            // "Others" section
            if (fuelTypes['Others'] == true) ...[
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...otherFuelControllers.asMap().entries.map((entry) {
                    int index = entry.key;
                    TextEditingController controller = entry.value;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        key: index == otherFuelControllers.length - 1
                            ? _othersFieldKey
                            : null,
                        controller: controller,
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
                              vertical: 10, horizontal: 12),
                        ),
                      ),
                    );
                  }).toList(),

                  Row(
                    children: [
                      if (otherFuelControllers.length > 1)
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
                      if (otherFuelControllers.length > 1)
                        const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _addNewOtherFuelField,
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
      ),
    );
  }
}
