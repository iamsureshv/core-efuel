import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/nonfuel_stockDetails_model.dart';

class NonFuelStockForm extends ConsumerStatefulWidget {
  const NonFuelStockForm({super.key});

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

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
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

      // Format: dd-MM-yyyy
      final formattedDate = DateFormat('dd-MM-yyyy').format(picked);

      expirationDateControllers[index].text = formattedDate;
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

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required String? errorText,
      required Function(String) onSelected}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: false,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                initialSelectedValue: selectedValue,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              border: Border.all(
                color: errorText != null
                    ? Constant.RED_PRIMARY
                    : const Color(0xFF666666),
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            showSelectionBottomSheet(
              context: context,
              title: title,
              items: items,
              selectedFilter: selectedFilter,
              selectedValue: selectedValue,
              onItemSelected: onItemSelected,
            );
          },
          child: Container(
            height: Constant.CONTAINER_SIZE_43,
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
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
                  child: Text(selectedValue ?? title,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14),
                      textAlign: TextAlign.left,
                      overflow: TextOverflow.ellipsis),
                ),
                GestureDetector(
                  onTap: () {
                    showSelectionBottomSheet(
                      context: context,
                      title: title,
                      items: items,
                      selectedFilter: selectedFilter,
                      selectedValue: selectedValue,
                      onItemSelected: onItemSelected,
                    );
                  },
                  child: SizedBox(
                    height: Constant.CONTAINER_SIZE_10,
                    width: Constant.CONTAINER_SIZE_10,
                    child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(nonFuelStockProvider);
    final notifier = ref.read(nonFuelStockProvider.notifier);
    final fuelSelection = ref.watch(fuelSelectionProvider);
    final availableFuelTypes = [
      ...{
        ...fuelSelection.selectedNonFuelItems,
        ...fuelSelection.customNonFuelOthers
      }
    ];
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
                      const SizedBox(height: 8),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'What types of non fuel stock do you need to store?',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text("Product Category")),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                SizedBox(
                                  height: Constant.CONTAINER_SIZE_49,
                                  child: _buildSelectionField(
                                    context: context,
                                    title: "Select Report",
                                    items: availableFuelTypes,
                                    selectedValue: item.selectedCategory,
                                    selectedFilter:
                                        item.selectedCategory != null
                                            ? true
                                            : false,
                                    onItemSelected: (value) {
                                      // Utils.printLog("Selected Month $value");
                                      setState(() {
                                        notifier.updateItem(
                                          index,
                                          item.copyWith(
                                              selectedCategory: value),
                                        );
                                      });

                                      ref
                                          .read(dropdownProvider.notifier)
                                          .updateDropdowns(value, petrolPumpId);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              children: [
                                const Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("Product Type*")),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                SizedBox(
                                    height: Constant.CONTAINER_SIZE_49,
                                    child: buildDropdownField(context,
                                        label: "Product Type",
                                        selectedValue: item.selectedBrand ?? "",
                                        selecedType: "product_type",
                                        errorText: null, onSelected: (val) {
                                      setState(() => item.selectedBrand = val);
                                      notifier.updateItem(
                                        index,
                                        item.copyWith(selectedBrand: val),
                                      );
                                    })),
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
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("Product name")),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                buildDropdownField(context,
                                    label: "Product name",
                                    selectedValue: item.productType ?? "",
                                    selecedType: "product_name",
                                    errorText: null, onSelected: (val) {
                                  setState(() => item.productType = val);
                                  notifier.updateItem(
                                    index,
                                    item.copyWith(productType: val),
                                  );
                                })
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              children: [
                                const Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("Quandity")),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                TextFormField(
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
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              children: [
                                const Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("Expiry Date")),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                GestureDetector(
                                  onTap: () => _selectDate(context, index),
                                  child: AbsorbPointer(
                                    child: TextFormField(
                                      controller:
                                          expirationDateControllers[index],
                                      // decoration: InputDecoration(
                                      //   labelText: 'Expiration Date',
                                      //   hintText: 'Enter Date',
                                      //   border: OutlineInputBorder(),
                                      //   suffixIcon: Icon(Icons.calendar_today),
                                      // ),
                                      decoration: InputDecoration(
                                        suffixIcon: Icon(Icons.calendar_today),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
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
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width:
                                                0.3, // Reduce border width here
                                          ),
                                        ),

                                        // Focused Border (When clicked)
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(
                                                0xFF007A4D), // Green Border when focused
                                            width: 1.5,
                                          ),
                                        ),

                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width: 0.2, // Reduced width
                                          ),
                                        ),

                                        // Error Border
                                        errorBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Colors.red, // Error color
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text("Amount")),
                                ),
                                SizedBox(
                                  height: Constant.SIZE_05,
                                ),
                                TextFormField(
                                  controller: priceControllers[index],
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 10),
                                    hintText: "Enter Amount",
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
                        ],
                      ),
                      SizedBox(height: 12),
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
              style: AppStyles.customTextStyle(context, Constant.GREEN_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
