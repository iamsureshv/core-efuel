import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/nonfuel_stockDetails_model.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class NonFuelStockForm extends ConsumerStatefulWidget {
  const NonFuelStockForm({super.key});

  @override
  NonFuelStockFormState createState() => NonFuelStockFormState();
}

class NonFuelStockFormState extends ConsumerState<NonFuelStockForm> {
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
          ? DateFormat('dd-MM-yyyy').format(items[i].expirationDate!)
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

  Future<void> _selectDate(String label, int index) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      minTime: now,
      maxTime: DateTime(2100, 12, 31),
      currentTime: now,
      showTitleActions: true,
      theme: const picker.DatePickerTheme(containerHeight: 210),
      onConfirm: (date) {
        Utils.printLog('Selected Date: $date');
        ref.read(nonFuelStockProvider.notifier).updateDate(index, date);
        final formattedDate = DateFormat('dd-MM-yyyy').format(date);
        expirationDateControllers[index].text = formattedDate;
      },
      locale: picker.LocaleType.en,
    );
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
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_05),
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
                isAddShow: true,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
            height: Constant.CONTAINER_SIZE_48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              border: Border.all(
                color: errorText != null
                    ? Constant.RED_PRIMARY
                    : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  height: Constant.SIZE_08,
                  width: Constant.SIZE_08,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionField({
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_05),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedFilter: selectedFilter,
            selectedValue: selectedValue,
            onItemSelected: onItemSelected,
          ),
          child: Container(
            height: Constant.CONTAINER_SIZE_48,
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.CONTAINER_SIZE_10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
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
                    selectedValue ?? 'Please Select',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  height: Constant.SIZE_08,
                  width: Constant.SIZE_08,
                ),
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
                if (index > 0) const DividerWidget(),
                Column(
                  children: [
                    if (index > 0) SizedBox(height: Constant.SIZE_10),
                    const SizedBox(height: 8),
                    if (index < 1)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'What types of non fuel stock do you need to store?',
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_18,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSelectionField(
                            title: "Product Catogory",
                            items: availableFuelTypes,
                            selectedValue: item.selectedCategory,
                            selectedFilter:
                                item.selectedCategory != null ? true : false,
                            onItemSelected: (value) {
                              setState(() {
                                notifier.updateItem(
                                  index,
                                  item.copyWith(selectedCategory: value),
                                );
                              });

                              ref
                                  .read(dropdownProvider.notifier)
                                  .updateDropdowns(value, petrolPumpId);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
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
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: buildDropdownField(context,
                              label: "Product Name*",
                              selectedValue: item.productType ?? "",
                              selecedType: "product_name",
                              errorText: null, onSelected: (val) {
                            setState(() => item.productType = val);
                            notifier.updateItem(
                              index,
                              item.copyWith(productType: val),
                            );
                          }),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CommonTextFieldWidget(
                              header: "Quantity*",
                              placeholder: "Enter Number",
                              controller: stockQuantityControllers[index],
                              onChanged: (val) {
                                notifier.updateItem(
                                  index,
                                  item.copyWith(stockQuantity: val),
                                );
                              },
                              isNumberEnable: true,
                              isTransparent: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CommonDateFieldWidget(
                            header: "Expiry Date*",
                            controller: expirationDateControllers[index],
                            onTaped: (label) {
                              _selectDate(label, index);
                            },
                            isTransparent: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CommonTextFieldWidget(
                              header: "Amount*",
                              placeholder: "Enter Number",
                              controller: priceControllers[index],
                              onChanged: (val) {
                                notifier.updateItem(
                                  index,
                                  item.copyWith(price: val),
                                );
                              },
                              isNumberEnable: true,
                              isTransparent: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
                if (index > 0)
                  Positioned(
                    top: 0,
                    right: -10,
                    child: IconButton(
                      icon:
                          const Icon(Icons.close, color: Constant.RED_PRIMARY),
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
              side: const BorderSide(color: Constant.GREEN_PRIMARY),
              minimumSize: const Size(double.infinity, 40),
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
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
