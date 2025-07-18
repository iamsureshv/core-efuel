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

  final List<NonFuelProduct> productList = [];
  final Uuid uuid = const Uuid();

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
      productList.clear();
      productList.addAll(vehicle.productDetails?.map((item) => NonFuelProduct(
                creditId: item.creditId.toString(),
                productCategory: item.productCategory ?? '',
                productName: item.productName ?? '',
                productType: item.productType ?? '',
                uomQuantity: item.requestedQuantity,
                price: item.price ?? 0.0,
              )) ??
          []);
    });
  }

  double _calculateTotalAmount() =>
      productList.fold(0.0, (sum, item) => sum + (item.price ?? 0.0));

  void _submitData() {
    if (driverController.text.isEmpty || vehicleController.text.isEmpty) {
      Utils.showToasts("Driver and Vehicle details are required", context,
          ToastGravity.CENTER);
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

    final data = NonFuelVehicleListModel(
      driverFullName: driverController.text,
      vehicleNumber: vehicleController.text,
      createdByUserId: loginUserId,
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
          total: double.tryParse(_calculateTotalAmount().toStringAsFixed(2)) ??
              0.0,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await Utils.showCustomDialogueBox(
          context: context,
          title: StringsUtil.UNDO_HEADER,
          message: StringsUtil.UNDO_MESSAGE,
          onConfirm: () => NavUtil.onBackPressed(context),
        );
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
        title: Text("Non-fuel Credit Request",
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w600, Constant.CONTAINER_SIZE_20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Utils.showCustomDialogueBox(
            context: context,
            title: StringsUtil.UNDO_HEADER,
            message: StringsUtil.UNDO_MESSAGE,
            onConfirm: () => NavUtil.onBackPressed(context),
          ),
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
        padding: const EdgeInsets.all(16),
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
                header: "Driver Full Name*",
                placeholder: "Enter Text",
                errorText: null,
                controller: driverController,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Vehicle Number*",
                placeholder: "Enter Number",
                errorText: null,
                controller: vehicleController,
                isLastField: true,
              ),
            ),
          ],
        ),
      );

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
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
              child: Text(
                  'Total Amount: ${_calculateTotalAmount().toStringAsFixed(2)}',
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16),
                  overflow: TextOverflow.ellipsis),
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
  String? productCategory;
  String? productName;
  String? productType;
  final Uuid uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    uomController = TextEditingController(
        text: widget.product.uomQuantity?.toString() ?? "");
    productCategory = widget.product.productCategory;
    productName = widget.product.productName;
    productType = widget.product.productType;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    uomController.dispose();
    super.dispose();
  }

  Timer? _debounce;

  void _updateProductDebounced() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final newQuantity = double.tryParse(uomController.text) ?? 0.0;
      final newProduct = NonFuelProduct(
        creditId: widget.isEdit ? widget.product.creditId : uuid.v4(),
        productCategory: productCategory ?? '',
        productName: productName ?? '',
        productType: productType ?? '',
        uomQuantity: newQuantity,
        price: _calculateAmount(),
      );

      if (widget.product != newProduct) {
        widget.onUpdate(newProduct);
      }
    });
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
          orElse: () =>
              PriceDetailsModel(quantity: "1", productCategory: "", price: 0.0),
        );
        return item.price ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  double _calculateAmount() {
    final quantity = double.tryParse(uomController.text) ?? 0.0;
    return double.parse((quantity * _getPricePerUnit()).toStringAsFixed(2));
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
                      child: _buildDropdown(context, "Product Category*",
                          productCategory, "product_category", (val) {
                    setState(() {
                      productCategory = val;
                      productName = '';
                      productType = '';
                      ref
                          .read(dropdownProvider.notifier)
                          .updateDropdowns(val, 0);
                    });
                    _updateProductDebounced();
                  })),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildDropdown(
                          context, "Product Name*", productName, "product_name",
                          (val) {
                    setState(() => productName = val);
                    _updateProductDebounced();
                  }, isDisabled: productCategory?.isEmpty ?? true)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _buildDropdown(
                          context, "Product Type*", productType, "product_type",
                          (val) {
                    setState(() => productType = val);
                    _updateProductDebounced();
                  }, isDisabled: productCategory?.isEmpty ?? true)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "UOM/Qty*",
                      placeholder: "Enter Number",
                      errorText: null,
                      controller: uomController,
                      isDecimalEnable: true,
                      onChanged: (val) => _updateProductDebounced(),
                    ),
                  ),
                ],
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

  Widget _buildDropdown(BuildContext context, String label, String? selected,
      String type, Function(String) onSelected,
      {bool isDisabled = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: isDisabled
              ? () => Utils.showToasts("Please select Product Category first.",
                  context, ToastGravity.CENTER)
              : () {
                  ref.invalidate(searchQueryProvider);
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Constant.WHITE_PRIMARY,
                    isScrollControlled: true,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(Constant.CONTAINER_SIZE_16))),
                    builder: (_) => CommonDropdownBottomSheet(
                      selectedType: type,
                      title: label,
                      initialSelectedValue: selected ?? '',
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : const Color(0xFF666666),
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected?.isEmpty ?? true ? "Please Select" : selected!,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                        context,
                        isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  color: isDisabled
                      ? Constant.GREYISH_BLUE
                      : Constant.BLACK_PRIMARY,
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
