import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/nonfuel_stockDetails_model.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/nonFuel_StockDetails_Provider.dart';

class NonFuelStockForm extends ConsumerStatefulWidget {
  const NonFuelStockForm({super.key});

  @override
  NonFuelStockFormState createState() => NonFuelStockFormState();
}

class NonFuelStockFormState extends ConsumerState<NonFuelStockForm> {
  final _productTypeControllers = <TextEditingController>[];
  final _stockQuantityControllers = <TextEditingController>[];
  final _priceControllers = <TextEditingController>[];
  final _expirationDateControllers = <TextEditingController>[];

  @override
  void dispose() {
    for (final controller in [
      ..._productTypeControllers,
      ..._stockQuantityControllers,
      ..._priceControllers,
      ..._expirationDateControllers,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncControllers(List<NonFuelStockItemModel> items) {
    while (_productTypeControllers.length < items.length) {
      _productTypeControllers.add(TextEditingController());
      _stockQuantityControllers.add(TextEditingController());
      _priceControllers.add(TextEditingController());
      _expirationDateControllers.add(TextEditingController());
    }

    for (int i = 0; i < items.length; i++) {
      _productTypeControllers[i].text = items[i].productType;
      _stockQuantityControllers[i].text = items[i].stockQuantity;
      _priceControllers[i].text = items[i].price;
      _expirationDateControllers[i].text = items[i].expirationDate != null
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
      _expirationDateControllers[index].text =
          '${picked.toLocal()}'.split(' ')[0];
    }
  }

  Widget _buildDropdownField(
    BuildContext context, {
    required String label,
    required String selectedValue,
    required String selectedType,
    required Function(String) onSelected,
    String? errorText,
  }) {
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
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_16),
                ),
              ),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selectedType,
                title: label,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.CONTAINER_SIZE_10,
            ),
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

  Widget _buildFormItem(
    BuildContext context,
    int index,
    NonFuelStockItemModel item,
    NonFuelStockNotifier notifier,
  ) {
    return Stack(
      children: [
        if (index > 0) const DividerWidget(),
        Padding(
          padding: EdgeInsets.only(top: Constant.CONTAINER_SIZE_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (index > 0) SizedBox(height: Constant.SIZE_10),
              if (index == 0)
                Text(
                  'What types of non fuel stock do you need to store?',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      context,
                      label: "Product Category",
                      selectedValue: item.selectedCategory ?? "",
                      selectedType: "product_category",
                      onSelected: (val) => setState(() {
                        item = item.copyWith(selectedCategory: val);
                        notifier.updateItem(index, item);
                        // ref
                        //     .read(dropdownProvider.notifier)
                        //     .updateNewDropdowns("productName");
                      }),
                    ),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_10),
                  Expanded(
                    child: _buildDropdownField(
                      context,
                      label: "Product Type",
                      selectedValue: item.selectedBrand ?? "",
                      selectedType: "product_type",
                      onSelected: (val) => setState(() {
                        item = item.copyWith(selectedBrand: val);
                        notifier.updateItem(index, item);
                      }),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      context,
                      label: "Product Name",
                      selectedValue: item.productType,
                      selectedType: "product_name",
                      onSelected: (val) => setState(() {
                        item = item.copyWith(productType: val);
                        notifier.updateItem(index, item);
                      }),
                    ),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "UOM/Quantity*",
                      placeholder: "Enter Number",
                      controller: _stockQuantityControllers[index],
                      onChanged: (val) => notifier.updateItem(
                        index,
                        item.copyWith(stockQuantity: val),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              Row(
                children: [
                  Expanded(
                    child: CommonDateFieldWidget(
                      header: "Expiry Date*",
                      controller: _expirationDateControllers[index],
                      onTaped: (_) => _selectDate(context, index),
                    ),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Price*",
                      placeholder: "Enter Number",
                      controller: _priceControllers[index],
                      onChanged: (val) => notifier.updateItem(
                        index,
                        item.copyWith(price: val),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
            ],
          ),
        ),
        if (index > 0)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: const Icon(Icons.close, color: Constant.RED_PRIMARY),
              onPressed: () => notifier.removeItem(index),
            ),
          ),
      ],
    );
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
            return _buildFormItem(context, entry.key, entry.value, notifier);
          }).toList(),
          SizedBox(height: Constant.CONTAINER_SIZE_10),
          ElevatedButton(
            onPressed: notifier.addItem,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.WHITE_SECONDARY,
              side: const BorderSide(color: Constant.GREEN_PRIMARY),
              minimumSize: Size(double.infinity, Constant.CONTAINER_SIZE_40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_08),
              ),
            ),
            child: Text(
              "Add",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }
}
