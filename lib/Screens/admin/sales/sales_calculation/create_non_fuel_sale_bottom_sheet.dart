import 'package:efuelsoft/model/non_fuel_sale_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

class CreateNonFuelSaleBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const CreateNonFuelSaleBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<CreateNonFuelSaleBottomSheet> createState() =>
      _CreateNonFuelSaleBottomSheetState();
}

class _CreateNonFuelSaleBottomSheetState
    extends ConsumerState<CreateNonFuelSaleBottomSheet> {
  final TextEditingController uomController = TextEditingController();
  final Uuid uuid = const Uuid();

  bool _isLoading = false;
  late String id;

  NonFuleSaleModel? product;
  String? productCategory;
  String? productName;
  String? productType;
  String? paymentType;

  @override
  void initState() {
    super.initState();
    id = uuid.v4(); // Generate unique ID once on screen init
    uomController.addListener(updateProduct);
  }

//   double getFuelPrice() {
//   final priceState = ref.watch(getProductPriceListProvider("Non-Fuel"));

//   return priceState.maybeWhen(
//     data: (prices) {
//       Utils.printLog("🔍 Looking for price with:");
//       Utils.printLog("Product Category: $productCategory");
//       Utils.printLog("Product Name: $productName");
//       Utils.printLog("Product Type: $productType");

//       final matched = prices.firstWhere(
//         (e) =>
//             e.productCategory?.trim().toLowerCase() ==
//                 productCategory?.trim().toLowerCase() &&
//             e.productName?.trim().toLowerCase() ==
//                 productName?.trim().toLowerCase() &&
//             e.productType?.trim().toLowerCase() ==
//                 productType?.trim().toLowerCase(),
//         orElse: () {
//           Utils.printLog("❌ No matching price found. Returning 0.0");
//           return PriceDetailsModel(
//               quantity: "", price: "0.0", productCategory: "");
//         },
//       );

//       Utils.printLog("✅ Matched Price: ${matched.price} for Qty: ${matched.quantity}");

//       return double.tryParse(matched.price ?? "0.0") ?? 0.0;
//     },
//     orElse: () {
//       Utils.printLog("❌ Price state not ready. Returning 0.0");
//       return 0.0;
//     },
//   );
// }

  double getFuelPrice() {
    final priceState = ref.watch(getProductPriceListProvider("Non-Fuel"));

    return priceState.maybeWhen(
      data: (prices) {
        Utils.printLog("🔍 Looking for price with:");
        Utils.printLog("Product Category: '$productCategory'");
        Utils.printLog("Product Name: '$productName'");
        Utils.printLog("Product Type: '$productType'");

        for (var e in prices) {
          Utils.printLog("👉 Checking item:");
          Utils.printLog(
              "   Category: '${e.productCategory}' == '${productCategory}' → ${e.productCategory?.trim().toLowerCase() == productCategory?.trim().toLowerCase()}");
          Utils.printLog(
              "   Name:     '${e.productName}' == '${productName}' → ${e.productName?.trim().toLowerCase() == productName?.trim().toLowerCase()}");
          Utils.printLog(
              "   Type:     '${e.productType}' == '${productType}' → ${e.productType?.trim().toLowerCase() == productType?.trim().toLowerCase()}");
        }

        final matched = prices.firstWhere(
          (e) =>
              e.productCategory?.trim().toLowerCase() ==
                  productCategory?.trim().toLowerCase() &&
              e.productName?.trim().toLowerCase() ==
                  productName?.trim().toLowerCase() &&
              e.productType?.trim().toLowerCase() ==
                  productType?.trim().toLowerCase(),
          orElse: () {
            Utils.printLog("❌ No matching price found. Returning 0.0");
            return PriceDetailsModel(
                quantity: "", price: "0.0", productCategory: "");
          },
        );

        Utils.printLog(
            "✅ Matched Price: ${matched.price} for Qty: ${matched.quantity}");

        return double.tryParse(matched.price ?? "0.0") ?? 0.0;
      },
      orElse: () {
        Utils.printLog("❌ Price state not ready. Returning 0.0");
        return 0.0;
      },
    );
  }

  double calculateAmount() {
    final qtyText = uomController.text;
    final qty = double.tryParse(qtyText) ?? 0.0;

    final price = getFuelPrice();
    final total = qty * price;

    Utils.printLog("🧮 Qty Entered: $qtyText → Parsed: $qty");
    Utils.printLog("🧮 Unit Price: $price");
    Utils.printLog("💰 Total Calculated Amount: $total");

    return total;
  }

  void updateProduct() {
    product = NonFuleSaleModel(
      id: id,
      userId: 33,
      petrolPumpId: 2,
      productCategory: productCategory ?? "",
      productName: productName ?? "",
      productType: productType ?? "",
      paymentType: paymentType ?? "",
      uomQty: double.tryParse(uomController.text),
      total: double.parse(calculateAmount().toStringAsFixed(2)),
    );
  }

  Future<void> submitData() async {
    if (product == null ||
        product!.productCategory!.isEmpty ||
        product!.productName!.isEmpty ||
        product!.productType!.isEmpty ||
        product!.paymentType!.isEmpty ||
        product!.total == 0.0) {
      Utils.showToasts("Please fill all mandatory fields correctly", context,
          ToastGravity.CENTER);
      return;
    }

    final jsonData = [product!.toCreateNonFuelSaleJson()];

    await Utils.showCustomDialogueBox(
      context: context,
      title: 'Confirm Submission?',
      message:
          "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
      onConfirm: () async {
        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {
          setState(() => _isLoading = true);
          final params = {
            'jsonData': jsonData,
            'url': NetworkUrl.createNonFuelSaleUrl,
          };

          final SuccessErrorMessageModel responseData = await ref
              .read(creditNonFuelCustomerRequestProvider(params).future);

          final message = responseData.message?.isNotEmpty == true
              ? responseData.message
              : responseData.error;

          if (message != null && message.isNotEmpty) {
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getcreateNonFueldetails);
            if (mounted) NavUtil.onBackPressed(context);
          }
        } catch (e) {
          Utils.printLog('Error during submission: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTopIndicator(),
              const SizedBox(height: 12),
              Text(
                widget.header,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20),
              ),
              const SizedBox(height: 16),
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
                      label: "Product Type*",
                      selectedValue: productType ?? "",
                      selecedType: "product_type",
                      onSelected: (val) {
                        setState(() => productType = val);
                        updateProduct();
                      },
                      isDisabled:
                          productCategory == null || productCategory!.isEmpty,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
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
                      isDisabled:
                          productCategory == null || productCategory!.isEmpty,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "UOM/Qty*",
                      placeholder: "Enter Number",
                      errorText: null,
                      controller: uomController,
                      onChanged: (_) {},
                      isNumberEnable: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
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
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Amount*",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(6),
                            color: Colors.grey[200],
                          ),
                          child: Text(
                            calculateAmount().toStringAsFixed(2),
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: Constant.CONTAINER_SIZE_48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    foregroundColor: Constant.WHITE_PRIMARY,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    ),
                  ),
                  onPressed: submitData,
                  child: Text('Submit',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
                ),
              ),
            ],
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
      ],
    );
  }

  Widget _buildTopIndicator() {
    return Center(
      child: Container(
        width: Constant.CONTAINER_SIZE_40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget buildDropdownField(
    BuildContext context, {
    required String label,
    required String selectedValue,
    required String selecedType,
    required Function(String) onSelected,
    bool isDisabled = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            )),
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
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (_) => CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            decoration: BoxDecoration(
              color: isDisabled ? Colors.grey[200] : Colors.white,
              border: Border.all(
                color: isDisabled ? Colors.grey : Colors.black54,
                width: 0.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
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
}
