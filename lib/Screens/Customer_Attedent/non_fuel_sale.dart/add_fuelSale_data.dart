import 'package:efuelsoft/Screens/Customer_Attedent/non_fuel_sale.dart/non_fuel_sale_list.dart';
import 'package:efuelsoft/model/non_fuel_sale_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

class NonFuelSaleScreen extends ConsumerStatefulWidget {
  const NonFuelSaleScreen({super.key, required this.isEdit});
  final bool isEdit;
  @override
  _NonFuelSaleScreenState createState() => _NonFuelSaleScreenState();
}

class _NonFuelSaleScreenState extends ConsumerState<NonFuelSaleScreen> {
  final TextEditingController driverController = TextEditingController();
  final TextEditingController vehicleController = TextEditingController();
  List<NonFuleSaleModel> productList = [];
  final Uuid uuid = const Uuid();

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
    productList.add(NonFuleSaleModel(
      id: uuid.v4(),
      productCategory: "",
      userId: 33,
      productName: "",
      productType: "",
      uomQty: null,
      paymentType: "",
      petrolPumpId: petrolPumpId,
      total: 0.0,
    ));
  }

  void addProduct() {
    setState(() {
      productList.add(NonFuleSaleModel(
        id: uuid.v4(),
        userId: 33,
        productCategory: "",
        productName: "",
        productType: "",
        uomQty: null,
        paymentType: "",
        petrolPumpId: petrolPumpId,
        total: 0.0,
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

  double calculateTotalAmount() {
    return productList.fold(0.0, (sum, product) {
      return sum + product.total! ?? 0.0;
    });
  }

  bool _isLoading = false;

  Future<void> submitData() async {
    for (var i = 0; i < productList.length; i++) {
      final product = productList[i];
      if (product.productCategory!.isEmpty ||
          product.productName!.isEmpty ||
          product.productType!.isEmpty ||
          product.paymentType!.isEmpty ||
          product.total == 0.0) {
        // Show error and return early
        Utils.showToasts("Please fill all mandatory fields correctly", context,
            ToastGravity.CENTER);

        return;
      }
    }

    final List<Map<String, dynamic>> jsonData = productList
        .map((product) => product.toCreateNonFuelSaleJson())
        .toList();

    await Utils.showCustomDialogueBox(
      context: context,
      title: 'Confirm Submission?',
      message:
          "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
      onConfirm: () async {
        final networkConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        } else {
          try {
            setState(() {
              _isLoading = true;
            });

            final params = {
              'jsonData': jsonData,
              'url': NetworkUrl.createNonFuelSaleUrl,
            };

            Utils.printLog("Json Params $params");
            final SuccessErrorMessageModel responseData;
            if (widget.isEdit) {
              responseData = await ref
                  .read(updateCreditCustomerRequestProvider(params).future);
            } else {
              responseData = await ref
                  .read(creditNonFuelCustomerRequestProvider(params).future);
            }

            if (responseData != null) {
              String? message = responseData.message?.isNotEmpty == true
                  ? responseData.message
                  : responseData.error;

              Utils.printLog("Final Message: $message");

              if (message != null && message.isNotEmpty) {
                Utils.showToasts(
                    message,
                    // ignore: use_build_context_synchronously
                    context,
                    ToastGravity.CENTER);
                setState(() {
                  _isLoading = false;
                });
                ref.invalidate(getNonFuelSaleListProvider);

                // ignore: use_build_context_synchronously
                // NavUtil.onBackPressed(context);
                NavUtil.navigateToWithReplacement(
                    // ignore: use_build_context_synchronously
                    context,
                    NonFuelSaleList());
              }

              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
            }
          } catch (e) {
            setState(() {
              _isLoading = false;
            });
            Utils.printLog('Error in Deletion button onPressed: $e');
          }
        }
      },
    );
  }

  String calculateAmount = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Sell Non-fuel Sale",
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
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product List
                  Expanded(
                    child: ListView.builder(
                      itemCount: productList.length,
                      padding: const EdgeInsets.only(bottom: 40),
                      itemBuilder: (context, index) {
                        return ProductForm(
                          product: productList[index],
                          // isEdit: isEdit,
                          onRemove:
                              index == 0 ? null : () => removeProduct(index),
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
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: SizedBox(child: Center(child: ColorLoader3())),
                ),
            ],
          ),
        ),
      ),
      // Floating Action Button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.CONTAINER_SIZE_10),
          child: ElevatedButton(
            onPressed: submitData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_15,
              ),
            ),
            child: Text(
              'Continue',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }
}

// Product Form Widget
class ProductForm extends ConsumerStatefulWidget {
  final NonFuleSaleModel product;

  final VoidCallback? onRemove;
  final Function(NonFuleSaleModel) onUpdate;

  const ProductForm({
    Key? key,
    required this.product,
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
  String? paymentType;
  int? petrolPumpId;
  final Uuid uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    uomController =
        TextEditingController(text: widget.product.uomQty?.toString() ?? "");
    productCategory = widget.product.productCategory;
    productName = widget.product.productName;
    productType = widget.product.productType;
    paymentType = widget.product.paymentType;
    petrolPumpId = widget.product.petrolPumpId;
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
              quantity: "1L", productCategory: "", price: 0.0),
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
    widget.onUpdate(
      NonFuleSaleModel(
        id: uuid.v4(),
        userId: 33,
        productCategory: productCategory ?? "",
        productName: productName ?? "",
        productType: productType ?? "",
        paymentType: paymentType,
        petrolPumpId: petrolPumpId,
        uomQty: double.tryParse(uomController.text) ?? 0.0,
        total: double.parse(
          calculateAmount().toStringAsFixed(2),
        ),
      ),
    );
  }

  @override
  void dispose() {
    uomController.dispose();
    super.dispose();
  }

  String screenName = '';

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
                              setState(() {
                                productCategory = val;
                                productName = '';
                                productType = '';
                              });
                              // setState(() => productCategory = val);
                              updateProduct();

                              ref
                                  .read(dropdownProvider.notifier)
                                  .updateDropdowns(val, petrolPumpId ?? 0);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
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
                                productCategory!.isEmpty,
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
                            label: "Product name*",
                            selectedValue: productName ?? "",
                            selecedType: "product_name",
                            onSelected: (val) {
                              setState(() => productName = val);
                              updateProduct();
                            },
                            isDisabled: productCategory == null ||
                                productCategory!.isEmpty,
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
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: buildDropdownField(
                            context,
                            label: "Payment Type*",
                            selectedValue: paymentType ?? "",
                            selecedType: "paymentType",
                            onSelected: (val) {
                              setState(() => paymentType = val);
                              updateProduct();
                            },
                            isDisabled: productCategory == null ||
                                productCategory!.isEmpty,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Amount*",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  FontWeight.w400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 8),
                                alignment: Alignment.topLeft,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.grey),
                                  color: Colors.grey[200],
                                ),
                                child: Text(
                                  calculateAmount().toStringAsFixed(2),
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                      initialSelectedValue: selectedValue,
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
