import 'package:efuelsoft/model/nonfuel_stockDetails_model.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/nonFuel_StockDetails_Provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';

class NonFuelStockForm extends ConsumerStatefulWidget {
  @override
  _NonFuelStockFormState createState() => _NonFuelStockFormState();
}

class _NonFuelStockFormState extends ConsumerState<NonFuelStockForm> {
  List<TextEditingController> productTypeControllers = [];
  List<TextEditingController> stockQuantityControllers = [];
  List<TextEditingController> priceControllers = [];
  List<TextEditingController> expirationDateControllers = [];

  void _syncControllers(List<NonFuelStockItemModel> items) {
    while (productTypeControllers.length < items.length) {
      productTypeControllers.add(TextEditingController());
      stockQuantityControllers.add(TextEditingController());
      priceControllers.add(TextEditingController());
      expirationDateControllers.add(TextEditingController());
    }

    for (int i = 0; i < items.length; i++) {
      productTypeControllers[i].text = items[i].productType;
      stockQuantityControllers[i].text = items[i].stockQuantity;
      priceControllers[i].text = items[i].price;
      expirationDateControllers[i].text = items[i].expirationDate != null
          ? '${items[i].expirationDate!.toLocal()}'.split(' ')[0]
          : '';
    }
  }

  Future<void> _selectDate(BuildContext context, int index) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      ref.read(nonFuelStockProvider.notifier).updateDate(index, picked);
      setState(() {
        expirationDateControllers[index].text = '${picked.toLocal()}'.split(' ')[0];
      });
    }
  }

  @override
  void dispose() {
    for (var controller in [
      ...productTypeControllers,
      ...stockQuantityControllers,
      ...priceControllers,
      ...expirationDateControllers
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(nonFuelStockProvider);
    final notifier = ref.read(nonFuelStockProvider.notifier);

    _syncControllers(items);

    return SingleChildScrollView(
      child: Column(
        children: [
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            NonFuelStockItemModel item = entry.value;

            return Stack(
              children: [
                if (index > 0) SizedBox(height: Constant.CONTAINER_SIZE_10),
                if (index > 0) Divider(),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    children: [
                      if (index > 0) SizedBox(height: Constant.SIZE_10),
                      SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'What types of non fuel stock do you need to store?',
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: Constant.CONTAINER_SIZE_49,
                              child: DropdownButtonFormField<String>(
                                value: item.selectedCategory,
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
                                items: ['Lubricants', 'Tyres']
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) {
                                  notifier.updateItem(
                                    index,
                                    item.copyWith(selectedCategory: val),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: Constant.CONTAINER_SIZE_49,
                              child: DropdownButtonFormField<String>(
                                value: item.selectedBrand,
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
                                items: ['Brand X', 'Brand Y']
                                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) {
                                  notifier.updateItem(
                                    index,
                                    item.copyWith(selectedBrand: val),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: productTypeControllers[index],
                        maxLength: 32,
                       decoration: InputDecoration(
                         contentPadding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            hintText: "Enter text",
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
                          notifier.updateItem(
                            index,
                            item.copyWith(productType: val),
                          );
                        },
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: stockQuantityControllers[index],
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
                                notifier.updateItem(
                                  index,
                                  item.copyWith(stockQuantity: val),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectDate(context, index),
                              child: AbsorbPointer(
                                child: TextFormField(
                                  controller: expirationDateControllers[index],
                                  // decoration: InputDecoration(
                                  //   labelText: 'Expiration Date',
                                  //   hintText: 'Enter Date',
                                  //   border: OutlineInputBorder(),
                                  //   suffixIcon: Icon(Icons.calendar_today),
                                  // ),
                                   decoration: InputDecoration(
                                     suffixIcon: Icon(Icons.calendar_today),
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
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: priceControllers[index],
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
                          notifier.updateItem(
                            index,
                            item.copyWith(price: val),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (index > 0)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.red),
                      onPressed: () => notifier.removeItem(index),
                    ),
                  ),
              ],
            );
          }).toList(),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          ElevatedButton(
            onPressed: () => notifier.addItem(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.WHITE_SECONDARY,
              side: BorderSide(color: Constant.GREEN_PRIMARY),
              minimumSize: Size(double.infinity, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "Add",
              style: AppStyles.customTextStyle(
                  context, Constant.GREEN_PRIMARY, FontWeight.w500, Constant.CONTAINER_SIZE_14),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
