import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/preview_non_fuel_credit_request.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

class NonFuelCreditRequestScreen extends ConsumerStatefulWidget {
  const NonFuelCreditRequestScreen({super.key, required this.isEdit});
  final bool isEdit;
  @override
  _NonFuelCreditRequestScreenState createState() =>
      _NonFuelCreditRequestScreenState();
}

class _NonFuelCreditRequestScreenState
    extends ConsumerState<NonFuelCreditRequestScreen> {
  final TextEditingController driverController = TextEditingController();
  final TextEditingController vehicleController = TextEditingController();
  List<Product> productList = [];
  final Uuid uuid = const Uuid();

  @override
  void initState() {
    super.initState();

    productList.add(Product(
        creditId: uuid.v4(),
        productCategory: "",
        productName: "",
        productType: "",
        uomQuantity: null,
        amount: "0.0"));
  }

  void addProduct() {
    setState(() {
      productList.add(Product(
        creditId: uuid.v4(),
        productCategory: "",
        productName: "",
        productType: "",
        uomQuantity: null,
        amount: "0.0",
      ));
    });
  }

  void removeProduct(int index) {
    if (productList.length > 1) {
      setState(() {
        productList.removeAt(index);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Utils.printLog("DID DEPENDINCY CHANGE SHOWING");
    if (widget.isEdit) {
      getEditableVehicleList();
    }
  }

  // void getEditableVehicleList() {
  //   final editableVehicle = ref.watch(selectedPendingNonFuelCreditProvider);
  //   Utils.printLog("Vehicle List: $editableVehicle");

  //   if (editableVehicle != null) {
  //     setState(() {
  //       productList = editableVehicle.first.productDetails?.map((item) {

  //           // final vehicle = editableVehicle.first;

  //   // Set the text of the controllers to the existing values
  //   driverController.text = item.d ?? "";
  //   vehicleController.text = vehicle.vehicleNumber ?? "";
  //             return Product(
  //               creditId: item.creditId.toString(),
  //               productCategory: item.productCategory ?? "",
  //               productName: item.productName ?? "",
  //               productType: item.productType ?? "",
  //               uomQuantity: null,
  //               amount: item.amount.toString() ?? "0.0",
  //             );
  //           }).toList() ??
  //           [];
  //     });
  //   }
  // }

  void getEditableVehicleList() {
    final editableVehicle = ref.watch(selectedPendingNonFuelCreditProvider);
    Utils.printLog("Vehicle List: $editableVehicle");

    if (editableVehicle != null && editableVehicle.isNotEmpty) {
      final vehicle = editableVehicle.first;

      // Set the text of the controllers to the existing values
      driverController.text = vehicle.driverName ?? "";
      vehicleController.text = vehicle.vehicleNumber ?? "";

      setState(() {
        productList = vehicle.productDetails?.map((item) {
              return Product(
                creditId: item.creditId.toString(),
                productCategory: item.productCategory ?? "",
                productName: item.productName ?? "",
                productType: item.productType ?? "",
                uomQuantity: item.requestedQuantity,
                amount: item.amount.toString(),
              );
            }).toList() ??
            [];
      });
    }
  }

  double calculateTotalAmount() {
    return productList.fold(0.0, (sum, product) {
      return sum + (double.tryParse(product.amount) ?? 0.0);
    });
  }

  void submitData() {
    if (driverController.text.isEmpty || vehicleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Driver and Vehicle details are required",
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      );
      return;
    }

    NonFuelVehicleListModel requestData;

    if (widget.isEdit) {
      final selectedCreditCustomer =
          ref.watch(selectedPendingNonFuelCreditProvider);
      requestData = NonFuelVehicleListModel(
        driverFullName: driverController.text,
        vehicleNumber: vehicleController.text,
        createdBy: selectedCreditCustomer!.first.createdBy ?? "",
        createdByEmailId: selectedCreditCustomer.first.createdBy ?? "",
        customerId: selectedCreditCustomer.first.customerId,
        products: productList,
      );
    } else {
      final selectedCreditCustomer = ref.watch(selectedCreditCustomerProvider);

      requestData = NonFuelVehicleListModel(
        driverFullName: driverController.text,
        vehicleNumber: vehicleController.text,
        createdBy: selectedCreditCustomer!.createdBy ?? "",
        createdByEmailId: selectedCreditCustomer.createdByEmailId ?? "",
        customerId: selectedCreditCustomer.id,
        products: productList,
      );
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewNonFuelCreditScreen(
          isEdit: widget.isEdit,
          vehicleDetails: requestData,
          lubricants: requestData.products,
        ),
      ),
    );

    print("Sending to API: ${requestData.toJson()}");
  }

  String calculateAmount = "";

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEdit;

    final selectedCredit = isEdit
        ? ref.watch(selectedPendingNonFuelCreditProvider)
        : ref.watch(selectedCreditCustomerProvider);
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Non Fuel Credit Request",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () async {
            await Utils.showCustomDialogueBox(
                context: context,
                title: StringsUtil.UNDO_HEADER,
                message: StringsUtil.UNDO_MESSAGE,
                onConfirm: () {
                  Future.delayed(const Duration(milliseconds: 100), () {
                    NavUtil.onBackPressed(context);
                  });
                });
          },
        ),
        actions: [
          if (!widget.isEdit)
            IconButton(
              icon: Icon(Icons.add,
                  color: Constant.GREEN_PRIMARY,
                  size: Constant.CONTAINER_SIZE_30),
              onPressed: addProduct,
            ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getSelectedCustomerName(selectedCredit, isEdit),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_24,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: AppStyles.listCardContainerDecoration(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: buildTextField(
                                controller: driverController,
                                label: "Driver Full Name*",
                                hintText: "Enter Text"),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: buildTextField(
                                controller: vehicleController,
                                label: "Vehicle Number*",
                                hintText: "Enter Number"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Product List
              Expanded(
                child: ListView.builder(
                  itemCount: productList.length,
                  padding: const EdgeInsets.only(bottom: 40),
                  itemBuilder: (context, index) {
                    return ProductForm(
                      product: productList[index],
                      isEdit: isEdit,
                      onRemove: index == 0 ? null : () => removeProduct(index),
                      onUpdate: (updatedProduct) {
                        setState(() {
                          productList[index] = updatedProduct;
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // Floating Action Button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      floatingActionButton: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Total Amount: ${calculateTotalAmount().toStringAsFixed(2)}',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff06883E),
                  foregroundColor: Constant.WHITE_PRIMARY,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                  ),
                ),
                child: Text(
                  StringsUtil.CONTINUE_LABEL,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Retrieves the selected customer name based on the edit mode.
  String _getSelectedCustomerName(Object? selectedCredit, bool isEdit) {
    if (isEdit) {
      return (selectedCredit as List<ViewNonFuelCreditPendingApprovalModel>?)!
              .first
              ?.customerName ??
          "";
    } else {
      return (selectedCredit as CreditApprovalListModel?)?.customerName ?? "";
    }
  }

  Widget buildTextField(
      {required String label,
      required String hintText,
      required TextEditingController controller}) {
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
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              hintText: hintText,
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
                  color: Color(0xFF007A4D), // Green Border when focused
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
      ],
    );
  }
}

// Product Form Widget
class ProductForm extends ConsumerStatefulWidget {
  final Product product;
  final bool isEdit;

  final VoidCallback? onRemove;
  final Function(Product) onUpdate;

  const ProductForm({
    Key? key,
    required this.product,
    required this.isEdit,
    required this.onRemove,
    required this.onUpdate,
  }) : super(key: key);

  @override
  _ProductFormState createState() => _ProductFormState();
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
    uomController.addListener(() {
      updateProduct();
    });
  }

  double getFuelPrice() {
    final productPrices = ref.watch(getProductPriceListProvider("Non-Fuel"));

    if (productCategory == null) return 0.0;

    return productPrices.maybeWhen(
      data: (prices) {
        if (prices.isEmpty) return 0.0;

        final fuelData = prices.firstWhere(
          (element) =>
              element.productCategory == productCategory &&
              element.productName == productName &&
              element.productType == productType,
          orElse: () => PriceDetailsModel(
              quantity: "1L", productCategory: "", price: "0.0"),
        );

        return double.tryParse(fuelData.price.toString()) ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  double calculateAmount() {
    double litres = double.tryParse(uomController.text) ?? 0.0;
    double pricePerLitre = getFuelPrice();
    return litres * pricePerLitre;
  }

  void updateProduct() {
    if (widget.isEdit) {
      final selectedCreditCustomer =
          ref.watch(selectedPendingNonFuelCreditProvider);

      if (selectedCreditCustomer != null && selectedCreditCustomer.isNotEmpty) {
        final firstCredit = selectedCreditCustomer.first;

        if (firstCredit.productDetails != null &&
            firstCredit.productDetails!.isNotEmpty) {
          final creditId = firstCredit.productDetails!.first.creditId;

          widget.onUpdate(Product(
              creditId: creditId.toString(),
              productCategory: productCategory ?? "",
              productName: productName ?? "",
              productType: productType ?? "",
              uomQuantity: double.tryParse(uomController.text) ?? 0.0,
              amount: calculateAmount().toStringAsFixed(2)));
        }
      }
    } else {
      widget.onUpdate(
        Product(
          creditId: uuid.v4(),
          productCategory: productCategory ?? "",
          productName: productName ?? "",
          productType: productType ?? "",
          uomQuantity: double.tryParse(uomController.text) ?? 0.0,
          amount: calculateAmount().toStringAsFixed(2),
        ),
      );
    }
  }

  @override
  void dispose() {
    uomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.onRemove != null) const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Product Category*",
                            selectedValue: productCategory ?? "",
                            selecedType: "product_category",
                            onSelected: (val) {
                              setState(() => productCategory = val);
                              ref
                                  .read(dropdownProvider.notifier)
                                  .updateDropdowns(val);

                              updateProduct();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Product Name*",
                            selectedValue: productName ?? "",
                            selecedType: "product_name",
                            onSelected: (val) {
                              setState(() => productName = val);
                              updateProduct();
                            },
                            isDisabled: productCategory == null ||
                                productCategory!
                                    .isEmpty, // Disable if category not selected
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Product Type*",
                            selectedValue: productType ?? "",
                            selecedType: "product_type",
                            onSelected: (val) {
                              setState(() => productType = val);
                              updateProduct();
                            },
                            isDisabled: productCategory == null ||
                                productCategory!
                                    .isEmpty, // Disable if category not selected
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildTextField(
                              controller: uomController,
                              label: "UOM/Qty*",
                              hintText: "Enter Number"),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            child: widget.onRemove != null
                ? Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: widget.onRemove,
                    ),
                  )
                : Container(),
          )
        ],
      ),
    );
  }

  // Widget buildDropdownField(BuildContext context,
  //     {required String label,
  //     required String selectedValue,
  //     required String selecedType,
  //     required Function(String) onSelected}) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         label,
  //         style: AppStyles.customTextStyle(
  //           context,
  //           Constant.BLACK_PRIMARY,
  //           FontWeight.w400,
  //           Constant.CONTAINER_SIZE_14,
  //         ),
  //       ),
  //       const SizedBox(height: 5),
  //       GestureDetector(
  //         onTap: () {
  //           showCommonDropdownBottomSheet(
  //             ref: ref,
  //             context: context,
  //             title: label,
  //             selectedType: selecedType,
  //             onSelected: onSelected,
  //           );
  //         },
  //         child: Container(
  //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(10),
  //             border: Border.all(
  //               color: const Color(0xFF666666),
  //               width: 0.3,
  //             ),
  //           ),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Expanded(
  //                 child: Text(
  //                   selectedValue.isEmpty ? "Please Select" : selectedValue,
  //                   style: AppStyles.customTextStyle(
  //                     context,
  //                     Constant.BLACK_PRIMARY,
  //                     FontWeight.w500,
  //                     Constant.CONTAINER_SIZE_14,
  //                   ),
  //                   overflow: TextOverflow.ellipsis,
  //                   maxLines: 1,
  //                 ),
  //               ),
  //               const Icon(Icons.arrow_drop_down, color: Colors.grey),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected,
      bool isDisabled = false}) {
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
          onTap: isDisabled
              ? () {
                  Utils.showToasts("Please select Product Category first.",
                      context, ToastGravity.CENTER);
                }
              : () {
                  ref.invalidate(searchQueryProvider);
                  showModalBottomSheet(
                    backgroundColor: Constant.WHITE_PRIMARY,
                    context: context,
                    isScrollControlled: true,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(Constant.CONTAINER_SIZE_16))),
                    builder: (context) => CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : const Color(0xFF666666),
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue.isEmpty ? "Please Select" : selectedValue,
                    style: AppStyles.customTextStyle(
                      context,
                      isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                Icon(Icons.arrow_drop_down,
                    color: isDisabled ? Colors.grey : Colors.black),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTextField(
      {required String label,
      required String hintText,
      required TextEditingController controller}) {
    bool isNumericField = label == "UOM/Qty*";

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
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            textCapitalization: TextCapitalization.characters,

            inputFormatters: isNumericField
                ? [FilteringTextInputFormatter.digitsOnly]
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX)
                  ],
            keyboardType: isNumericField
                ? TextInputType.number // Number keyboard for numeric input
                : TextInputType.text, // Default keyboard for other inputs
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              hintText: hintText,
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
                  width: 0.3,
                ),
              ),

              // Focused Border (When clicked)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF007A4D),
                  width: 1.5,
                ),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF666666),
                  width: 0.2,
                ),
              ),

              // Error Border
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
