import 'dart:async';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/preview_non_fuel_credit_request.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';

class NonFuelCreditRequestScreen extends ConsumerStatefulWidget {
  const NonFuelCreditRequestScreen({
    super.key,
    required this.isEdit,
    required this.customerID,
    required this.customerName,
  });

  final bool isEdit;
  final int customerID;
  final String customerName;

  @override
  ConsumerState<NonFuelCreditRequestScreen> createState() =>
      _NonFuelCreditRequestScreenState();
}

class _NonFuelCreditRequestScreenState
    extends ConsumerState<NonFuelCreditRequestScreen> {
  final TextEditingController driverController = TextEditingController();
  final TextEditingController vehicleController = TextEditingController();
  String? selectedCustomerName;
  String? selectedCustomerId;
  final List<NonFuelProduct> productList = [];
  final Uuid uuid = const Uuid();
  String userTypes = "";
  late List<NonFuelProduct> _originalProductList;
  late String _originalDriver;
  late String _originalVehicle;

  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _initializeUserDetails();
    _initializeProductList();
  }

  Future<void> _initializeUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    userTypes =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    setState(() {});
  }

  void _initializeProductList() {
    if (!widget.isEdit) {
      productList.add(_createEmptyProduct());
    }
  }

  NonFuelProduct _createEmptyProduct() => NonFuelProduct(
        creditId: uuid.v4(),
        productCategory: '',
        productName: '',
        productType: '',
        uomQuantity: null,
        price: 0.0,
      );

  void _addProduct() => setState(() => productList.add(_createEmptyProduct()));

  void _removeProduct(int index) => setState(() => productList.removeAt(index));

  bool _hasUnsavedProductData() {
    for (final product in productList) {
      bool hasUserEnteredData = product.productCategory.trim().isNotEmpty ||
          product.productName.trim().isNotEmpty ||
          (product.productType.trim().isNotEmpty) ||
          (product.uomQuantity != null && product.uomQuantity! > 0) ||
          (product.price > 0) ||
          (product.paymentType?.trim().isNotEmpty ?? false);
      bool checkVehicleAndDriver = driverController.text.trim().isNotEmpty ||
          vehicleController.text.trim().isNotEmpty;

      if (hasUserEnteredData || checkVehicleAndDriver) {
        print(product.toJson());
        return true;
      }
    }
    return false; // No changes
  }

  Future<bool> _onBackPressed() async {
    if (_hasUnsavedProductData()) {
      Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () {
          Future.delayed(const Duration(milliseconds: 50),
              () => NavUtil.onBackPressed(context));
        },
      );
    } else {
      NavUtil.onBackPressed(context);
    }

    return false;
  }

  Future<bool> _editOnBackPressed() async {
    if (_editUnsavedChanges()) {
      Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () {
          Future.delayed(const Duration(milliseconds: 50),
              () => NavUtil.onBackPressed(context));
        },
      );
    } else {
      NavUtil.onBackPressed(context);
    }

    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isEdit) _loadEditableVehicle();
  }

  void _loadEditableVehicle() {
    final editable = ref.watch(selectedPendingNonFuelCreditProvider);
    if (editable?.isEmpty ?? true) return;

    final vehicle = editable!.first;
    driverController.text = vehicle.driverName ?? '';
    vehicleController.text = vehicle.vehicleNumber ?? '';

    setState(() {
      productList
        ..clear()
        ..addAll(vehicle.productDetails?.map((item) => NonFuelProduct(
                  creditId: item.creditId?.toString(),
                  productCategory: item.productCategory ?? '',
                  productName: item.productName ?? '',
                  productType: item.productType ?? '',
                  uomQuantity: item.requestedQuantity,
                  price: item.price ?? 0.0,
                )) ??
            []);
    });

    _originalDriver = driverController.text;
    _originalVehicle = vehicleController.text;
    _originalProductList =
        productList.map((p) => p.copy()).toList(); // ✅ Deep copy
  }

  bool _editUnsavedChanges() {
    final equality = const DeepCollectionEquality();

    bool driverChanged = _originalDriver != driverController.text.trim();
    bool vehicleChanged = _originalVehicle != vehicleController.text.trim();
    bool productsChanged = !equality.equals(_originalProductList, productList);

    return driverChanged || vehicleChanged || productsChanged;
  }

  double _calculateTotalAmount() =>
      productList.fold(0.0, (sum, item) => sum + (item.price ?? 0.0));

  void _submitData() {
    if (driverController.text.isEmpty) {
      Utils.showToasts(
          "Recepient name are required", context, ToastGravity.CENTER);
      return;
    }

    if (productList.isEmpty) {
      Utils.showToasts(
          "At least one product is required", context, ToastGravity.CENTER);
      return;
    }

    final hasInvalidProduct = productList.any((product) =>
        product.productCategory.trim().isEmpty ||
        product.productName.trim().isEmpty ||
        product.productType.trim().isEmpty ||
        (product.uomQuantity ?? 0) <= 0);

    if (hasInvalidProduct) {
      Utils.showToasts(
        "Products must have category, name, type, and quantity > 0",
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    if (userTypes != "CUSTOMER_ATTENDANT" &&
        (selectedCustomerId == null || selectedCustomerId!.isEmpty)) {
      Utils.showToasts(
          "Please select a Customer Attendant", context, ToastGravity.CENTER);
      return;
    }
    final data = NonFuelVehicleListModel(
      driverFullName: driverController.text,
      vehicleNumber: vehicleController.text,
      createdByUserId: loginUserId,
      assignedToUserId: (userTypes == "ADMIN" || userTypes == "MANAGER")
          ? int.tryParse(selectedCustomerId ?? '') ?? 0
          : loginUserId,
      customerId: widget.customerID,
      petrolPumpId: petrolPumpId,
      products: productList,
    );

    NavUtil.navigateToPushScreen(
      context,
      PreviewNonFuelCreditScreen(
        isEdit: widget.isEdit,
        userName: widget.customerName,
        customerId: widget.customerID,
        vehicleDetails: data,
        lubricants: data.products,
        total:
            double.tryParse(_calculateTotalAmount().toStringAsFixed(2)) ?? 0.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        (widget.isEdit) ? _editOnBackPressed() : _onBackPressed();
        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        appBar: _buildAppBar(),
        body: _buildBody(),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
        backgroundColor: Constant.WHITE_SECONDARY,
        surfaceTintColor: Constant.transparent,
        title: Text(
            widget.isEdit
                ? "Edit Non-fuel Credit Request"
                : "Non-fuel Credit Request  kndk",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w600, Constant.CONTAINER_SIZE_20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () =>
              (widget.isEdit) ? _editOnBackPressed() : _onBackPressed(),
        ),
        actions: [
          if (!widget.isEdit)
            IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.ADD_PLUS,
                color: Constant.GREEN_PRIMARY,
              ),
              onPressed: _addProduct,
            )
        ],
      );

  Widget _buildBody() => Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.customerName,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_24)),
            const SizedBox(height: 10),
            if (userTypes != "CUSTOMER_ATTENDANT")
              buildCustomerListDropDown(context),
            const SizedBox(height: 10),
            _buildDriverVehicleSection(),
            const SizedBox(height: 20),
            Expanded(child: _buildProductList()),
          ],
        ),
      );

  Widget _buildDriverVehicleSection() => Container(
        decoration: AppStyles.cardContainerDecoration(context),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: "Recepient Name*",
                placeholder: StringsUtil.ENTER_TEXT,
                errorText: null,
                controller: driverController,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Vehicle Number",
                placeholder: "Enter Number",
                errorText: null,
                controller: vehicleController,
                isLastField: true,
              ),
            ),
          ],
        ),
      );

  Widget buildCustomerListDropDown(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCustomerAttendantListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            final customerMap = <String, String>{};

            for (var e in data) {
              final name = e.customerAttendantName?.trim();
              final id = e.id?.toString();
              if (name != null && name.isNotEmpty && id != null) {
                customerMap[name] = id;
              }
            }

            final customerNames = customerMap.keys.toList();

            return Container(
              height: Constant.CONTAINER_SIZE_45,
              margin: EdgeInsets.only(bottom: Constant.SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "Customer Attendant",
                items: customerNames,
                selectedValue: selectedCustomerName,
                selectedFilter: selectedCustomerName != null,
                onItemSelected: (value) {
                  Utils.printLog("Selected Customer: $value");
                  setState(() {
                    selectedCustomerName = value;
                    selectedCustomerId = customerMap[value];
                    Utils.printLog("Selected Customer ID: $selectedCustomerId");
                  });
                },
              ),
            );
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (_, __) => _buildErrorWidget(context),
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
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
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
                selectedFilter!
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedCustomerName = null;
                            selectedCustomerId = null;
                          });
                        },
                        child: SizedBox(
                          height: 10,
                          width: 10,
                          child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                        ),
                      )
                    : GestureDetector(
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
                          height: 10,
                          width: 10,
                          child:
                              SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                        ),
                      )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "No customer attendants found.",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildProductList() => ListView.builder(
        itemCount: productList.length,
        itemBuilder: (context, index) => ProductForm(
          key: ValueKey(productList[index].creditId),
          product: productList[index],
          isEdit: widget.isEdit,
          onRemove: productList.length > 1 ? () => _removeProduct(index) : null,
          onUpdate: (updated) => setState(() => productList[index] = updated),
        ),
      );

  Widget _buildBottomBar() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: const BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 5, offset: Offset(0, -3))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    'Total \n Amount',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    '  :  ',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  SvgPicture.asset(
                    ImageAndSvgUtils.RUPEE_ICON_SVG,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _calculateTotalAmount().toStringAsFixed(2),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_24,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _submitData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
              ),
              child: Text(StringsUtil.CONTINUE_LABEL,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ],
        ),
      );
}

// class ProductForm extends ConsumerStatefulWidget {
//   final NonFuelProduct product;
//   final bool isEdit;
//   final VoidCallback? onRemove;
//   final Function(NonFuelProduct) onUpdate;

//   const ProductForm({
//     Key? key,
//     required this.product,
//     required this.isEdit,
//     required this.onRemove,
//     required this.onUpdate,
//   }) : super(key: key);

//   @override
//   ConsumerState<ProductForm> createState() => _ProductFormState();
// }

// class _ProductFormState extends ConsumerState<ProductForm> {
//   late TextEditingController uomController;
//   late TextEditingController amountController;
//   String? productCategory;
//   String? productName;
//   String? productType;
//   String? productCreditId;

//   Timer? _debounce;

//   @override
//   void initState() {
//     super.initState();
//     uomController = TextEditingController(text: widget.product.uomQuantity?.toString() ?? "");
//     amountController = TextEditingController(text: widget.product.price?.toString() ?? "");
//     productCategory = widget.product.productCategory;
//     productName = widget.product.productName;
//     productType = widget.product.productType;
//   }

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     uomController.dispose();
//     amountController.dispose();
//     super.dispose();
//   }

//   void _onQuantityChanged(String value) {
//     if (_debounce?.isActive ?? false) _debounce?.cancel();
//     _debounce = Timer(const Duration(milliseconds: 400), () {
//       _updateProductDebounced();
//     });
//   }

//   void _updateProductDebounced() {
//     final newQuantity = double.tryParse(uomController.text);
//     final newProduct = NonFuelProduct(
//       creditId: productCreditId,
//       productCategory: productCategory ?? '',
//       productName: productName ?? '',
//       productType: productType ?? '',
//       uomQuantity: newQuantity,
//       price: _calculateAmount(double.tryParse(amountController.text) ?? 0.0),
//     );

//     if (widget.product != newProduct) {
//       widget.onUpdate(newProduct);
//     }
//   }

//   double _getPricePerUnit() {
//     final prices = ref.watch(getProductPriceListProvider("Non-Fuel"));

//     return prices.maybeWhen(
//       data: (list) {
//         final item = list.firstWhere(
//           (p) =>
//               p.productCategory == productCategory &&
//               p.productName == productName &&
//               p.productType == productType,
//           orElse: () =>
//               PriceDetailsModel(quantity: "1", productCategory: "", price: 0.0),
//         );
//         return item.price ?? 0.0;
//       },
//       orElse: () => 0.0,
//     );
//   }

//   double _calculateAmount(double quantity) {
//     final unitPrice = _getPricePerUnit();
//     return double.parse((quantity * unitPrice).toStringAsFixed(2));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         Container(
//           margin: const EdgeInsets.symmetric(vertical: 5),
//           padding: const EdgeInsets.all(16),
//           decoration: AppStyles.cardContainerDecoration(context),
//           child: Column(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                       child: _buildDropdown(context, "Product Category*",
//                           productCategory, "product_category", (val) {
//                     setState(() {
//                       productCategory = val;
//                       productName = '';
//                       productType = '';
//                       ref
//                           .read(dropdownProvider.notifier)
//                           .updateDropdowns(val, 0);
//                     });
//                     _updateProductDebounced();
//                   })),
//                   const SizedBox(width: 10),
//                   Expanded(
//                       child: _buildDropdown(
//                           context, "Product Type*", productType, "product_type",
//                           (val) {
//                     setState(() => productType = val);
//                     _updateProductDebounced();
//                   }, isDisabled: productCategory?.isEmpty ?? true)),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                       child: _buildDropdown(
//                           context, "Product Name*", productName, "product_name",
//                           (val) {
//                     setState(() => productName = val);
//                     _updateProductDebounced();
//                   }, isDisabled: productCategory?.isEmpty ?? true)),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: CommonTextFieldWidget(
//                       header: "UOM/Qty*",
//                       placeholder: "Enter Number",
//                       errorText: null,
//                       controller: uomController,
//                       isDecimalEnable: true,
//                       onChanged: _onQuantityChanged,
//                       isReadOnly: !(productCategory?.isNotEmpty == true &&
//                           productType?.isNotEmpty == true &&
//                           productName?.isNotEmpty == true),
//                     ),
//                   ),
//                 ],
//               ),
//                CommonTextFieldWidget(
//                  header: "Amount*",
//                  placeholder: "Enter Number",
//                  errorText: null,
//                  controller: amountController,
//                  isDecimalEnable: true,
//                  onChanged:(_) {},
//                  isReadOnly: !(productCategory?.isNotEmpty == true &&
//                      productType?.isNotEmpty == true &&
//                      productName?.isNotEmpty == true),
//                ),
//             ],
//           ),
//         ),
//         if (widget.onRemove != null && !widget.isEdit)
//           Positioned(
//             top: 0,
//             right: 0,
//             child: IconButton(
//               padding: EdgeInsets.zero,
//               icon: SvgPicture.asset(
//                 ImageAndSvgUtils.CLOSE_SVG,
//                 color: Constant.grey,
//               ),
//               onPressed: widget.onRemove,
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildDropdown(BuildContext context, String label,
//       String? selectedValue, String selecedType, Function(String) onSelected,
//       {bool isDisabled = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 FontWeight.w400, Constant.CONTAINER_SIZE_14)),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: isDisabled
//               ? () => Utils.showToasts("Please select Product Category first.",
//                   context, ToastGravity.CENTER)
//               : () {
//                   ref.invalidate(searchQueryProvider);

//                   Utils.showAnimatedBottomDialog(
//                     context: context,
//                     header: "",
//                     child: CommonDropdownBottomSheet(
//                       selectedType: selecedType,
//                       title: label,
//                       initialSelectedValue: selectedValue,
//                       onSelected: onSelected,
//                     ),
//                   );
//                 },
//           child: Container(
//             padding: EdgeInsets.symmetric(
//                 horizontal: Constant.CONTAINER_SIZE_12,
//                 vertical: Constant.CONTAINER_SIZE_14),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: isDisabled ? Colors.grey : Constant.BLACK_SECONDARY,
//                 width: 0.3,
//               ),
//               color: isDisabled ? Colors.grey[200] : Colors.white,
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedValue?.isEmpty ?? true
//                         ? "Please Select"
//                         : selectedValue!,
//                     overflow: TextOverflow.ellipsis,
//                     style: AppStyles.customTextStyle(
//                         context,
//                         isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_14),
//                   ),
//                 ),
//                 SvgPicture.asset(
//                   ImageAndSvgUtils.ARROW_DOWN_SVG,
//                   color: isDisabled
//                       ? Constant.GREYISH_BLUE
//                       : Constant.BLACK_PRIMARY,
//                   height: Constant.SIZE_08,
//                   width: Constant.SIZE_08,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
class ProductForm extends ConsumerStatefulWidget {
  final NonFuelProduct product;
  final bool isEdit;
  final VoidCallback? onRemove;
  final Function(NonFuelProduct) onUpdate;

  const ProductForm({
    Key? key,
    required this.product,
    required this.isEdit,
    required this.onRemove,
    required this.onUpdate,
  }) : super(key: key);

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late TextEditingController uomController;
  late TextEditingController amountController;
  String? productCategory;
  String? productName;
  String? productType;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    uomController = TextEditingController(text: widget.product.uomQuantity?.toString() ?? "");
    amountController = TextEditingController(text: widget.product.price?.toString() ?? "");
    productCategory = widget.product.productCategory;
    productName = widget.product.productName;
    productType = widget.product.productType;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    uomController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void _onQuantityChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final quantity = double.tryParse(uomController.text) ?? 0.0;
      final calculatedAmount = _calculateAmount(quantity);

      // Update Amount field
      amountController.text = calculatedAmount.toStringAsFixed(2);

      _updateProduct(quantity, calculatedAmount);
    });
  }

  void _onAmountChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final amount = double.tryParse(amountController.text) ?? 0.0;
      final quantity = double.tryParse(uomController.text) ?? 0.0;
      _updateProduct(quantity, amount);
    });
  }

  void _updateProduct(double quantity, double amount) {
    final updatedProduct = NonFuelProduct(
      creditId: widget.product.creditId,
      productCategory: productCategory ?? '',
      productName: productName ?? '',
      productType: productType ?? '',
      uomQuantity: quantity,
      price: amount,
    );

    widget.onUpdate(updatedProduct);
  }

  double _getPricePerUnit() {
    final prices = ref.watch(getProductPriceListProvider("Non-Fuel"));
    return prices.maybeWhen(
      data: (list) {
        final item = list.firstWhere(
          (p) =>
              p.productCategory == productCategory &&
              p.productName == productName &&
              p.productType == productType,
          orElse: () => PriceDetailsModel(quantity: "1", productCategory: "", price: 0.0),
        );
        return item.price ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  double _calculateAmount(double quantity) {
    final unitPrice = _getPricePerUnit();
    return double.parse((quantity * unitPrice).toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(16),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                        context, "Product Category*", productCategory, "product_category", (val) {
                      setState(() {
                        productCategory = val;
                        productName = '';
                        productType = '';
                        ref.read(dropdownProvider.notifier).updateDropdowns(val, 0);
                      });
                      _onQuantityChanged(uomController.text); // Recalculate
                    }),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildDropdown(context, "Product Type*", productType, "product_type",
                        (val) {
                      setState(() => productType = val);
                      _onQuantityChanged(uomController.text); // Recalculate
                    }, isDisabled: productCategory?.isEmpty ?? true),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(context, "Product Name*", productName, "product_name",
                        (val) {
                      setState(() => productName = val);
                      _onQuantityChanged(uomController.text); // Recalculate
                    }, isDisabled: productCategory?.isEmpty ?? true),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "UOM/Qty*",
                      placeholder: "Enter Number",
                      errorText: null,
                      controller: uomController,
                      isDecimalEnable: true,
                      onChanged: _onQuantityChanged,
                      isReadOnly: !(productCategory?.isNotEmpty == true &&
                          productType?.isNotEmpty == true &&
                          productName?.isNotEmpty == true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CommonTextFieldWidget(
                header: "Amount*",
                placeholder: "Enter Number",
                errorText: null,
                controller: amountController,
                isDecimalEnable: true,
                onChanged: _onAmountChanged,
                isReadOnly: !(productCategory?.isNotEmpty == true &&
                    productType?.isNotEmpty == true &&
                    productName?.isNotEmpty == true),
              ),
            ],
          ),
        ),
        if (widget.onRemove != null && !widget.isEdit)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CLOSE_SVG,
                color: Constant.grey,
              ),
              onPressed: widget.onRemove,
            ),
          ),
      ],
    );
  }

  Widget _buildDropdown(BuildContext context, String label, String? selectedValue,
      String selecedType, Function(String) onSelected,
      {bool isDisabled = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_PRIMARY, FontWeight.w400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: isDisabled
              ? () => Utils.showToasts(
                  "Please select Product Category first.", context, ToastGravity.CENTER)
              : () {
                  ref.invalidate(searchQueryProvider);

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "",
                    child: CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      initialSelectedValue: selectedValue,
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.CONTAINER_SIZE_14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedValue?.isEmpty ?? true ? "Please Select" : selectedValue!,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                        context, isDisabled ? Colors.grey : Constant.BLACK_PRIMARY, FontWeight.w500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  color: isDisabled ? Constant.GREYISH_BLUE : Constant.BLACK_PRIMARY,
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
}
