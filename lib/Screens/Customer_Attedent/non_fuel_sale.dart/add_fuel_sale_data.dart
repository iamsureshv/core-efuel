import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_sale_model.dart';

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

  Future<void> fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;

      // ✅ Add product only after IDs are set
      productList.add(NonFuleSaleModel(
          id: uuid.v4(),
          productCategory: "",
          userId: loginUserId,
          productName: "",
          productType: "",
          uomQty: null,
          paymentType: "",
          petrolPumpId: petrolPumpId,
          total: null,
          soldDate: ""));
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  void addProduct() {
    setState(() {
      productList.add(NonFuleSaleModel(
          id: uuid.v4(),
          userId: loginUserId,
          productCategory: "",
          productName: "",
          productType: "",
          uomQty: null,
          paymentType: "",
          petrolPumpId: petrolPumpId,
          total: null,
          soldDate: ""));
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
      return sum + product.total!;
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
        Utils.showToasts(
            StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);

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
                ref.invalidate(dashboardNonFuelSaleProvider);

                NavUtil.navigateToWithReplacement(
                    // ignore: use_build_context_synchronously
                    context,
                    const NonFuelSaleList());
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

  bool _hasUnsavedData() {
    Utils.printLog("have save changes called");

    bool hasProductData = productList.any((item) {
      return (item.productCategory?.trim().isNotEmpty ?? false) ||
          (item.productName?.trim().isNotEmpty ?? false) ||
          (item.productType?.trim().isNotEmpty ?? false) ||
          (item.uomQty != null && item.uomQty != 0) ||
          (item.paymentType?.trim().isNotEmpty ?? false) ||
          (item.total != null && item.total != 0);
    });

    return driverController.text.trim().isNotEmpty ||
        vehicleController.text.trim().isNotEmpty ||
        hasProductData;
  }

  String calculateAmount = "";

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_hasUnsavedData()) {
          Utils.showCustomDialogueBox(
            context: context,
            title: StringsUtil.UNDO_HEADER,
            message: StringsUtil.UNDO_MESSAGE,
            onConfirm: () {
              Future.delayed(const Duration(milliseconds: 50), () {
                NavUtil.onBackPressed(context);
              });
            },
          );
        } else {
          NavUtil.onBackPressed(context);
        }
        return false; // Prevent back navigation until user confirms
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Non-fuel Sale",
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
              if (_hasUnsavedData()) {
                Utils.showCustomDialogueBox(
                  context: context,
                  title: StringsUtil.UNDO_HEADER,
                  message: StringsUtil.UNDO_MESSAGE,
                  onConfirm: () {
                    Future.delayed(const Duration(milliseconds: 50), () {
                      NavUtil.onBackPressed(context);
                    });
                  },
                );
              } else {
                NavUtil.onBackPressed(context);
              }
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
                vertical: Constant.SIZE_10),
            child: ElevatedButton(
              onPressed: submitData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Constant.CONTAINER_SIZE_15,
                ),
              ),
              child: Text(
                'Continue',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16),
              ),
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
  // final String saleDate;
  final VoidCallback? onRemove;
  final Function(NonFuleSaleModel) onUpdate;

  const ProductForm({
    Key? key,
    required this.product,
    required this.onRemove,
    required this.onUpdate,
    // required this.saleDate,
  }) : super(key: key);

  @override
  _ProductFormState createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late TextEditingController uomController;
  late TextEditingController amountController;

  String? productCategory;
  String? productName;
  String? productType;
  String? paymentType;
  int? petrolPumpId;
  final Uuid uuid = const Uuid();
  int? loginUserId;

  @override
  void initState() {
    super.initState();
    uomController =
        TextEditingController(text: widget.product.uomQty?.toString() ?? "");
    amountController =
        TextEditingController(text: widget.product.total?.toString() ?? "");

    productCategory = widget.product.productCategory;
    productName = widget.product.productName;
    productType = widget.product.productType;
    paymentType = widget.product.paymentType;
    petrolPumpId = widget.product.petrolPumpId;
    loginUserId = widget.product.userId;

    uomController.addListener(() {
      updateProduct();
    });
    amountController.addListener(() {
      updateProduct();
    });
  }

  // void updateProduct() {
  //   String formattedDate = "";
  //   try {
  //     // Parse the input string (dd/MM/yyyy)
  //     DateTime parsedDate =
  //         DateFormat("dd/MM/yyyy").parse(widget.saleDate ?? "");

  //     // Set default time to midnight (00:00), or keep it as-is
  //     DateTime withTime = DateTime(
  //       parsedDate.year,
  //       parsedDate.month,
  //       parsedDate.day,
  //       0, // hour
  //       0, // minute
  //     );

  //     // Format it to dd-MM-yyyy HH:mm
  //     formattedDate = DateFormat("dd-MM-yyyy HH:mm").format(withTime);
  //     Utils.printLog(" formattedDate  ::::: $formattedDate");
  //   } catch (e) {
  //     Utils.printLog("❌ Failed to parse date: ${widget.saleDate}, error: $e");
  //     formattedDate = ""; // fallback
  //   }
  //   widget.onUpdate(
  //     NonFuleSaleModel(
  //         id: uuid.v4(),
  //         userId: loginUserId,
  //         productCategory: productCategory ?? "",
  //         productName: productName ?? "",
  //         productType: productType ?? "",
  //         paymentType: paymentType,
  //         petrolPumpId: petrolPumpId,
  //         uomQty: double.tryParse(uomController.text) ?? 0.0,
  //         total: double.tryParse(amountController.text),
  //         soldDate: formattedDate),
  //   );
  // }

  void updateProduct() {
    String formattedDate = "";
    try {
      // ✅ Always take current date & time
      DateTime now = DateTime.now();

      // Format it to dd-MM-yyyy HH:mm
      formattedDate = DateFormat("dd-MM-yyyy HH:mm").format(now);
      Utils.printLog(" formattedDate  ::::: $formattedDate");
    } catch (e) {
      Utils.printLog("❌ Failed to format current date, error: $e");
      formattedDate = ""; // fallback
    }

    widget.onUpdate(
      NonFuleSaleModel(
        id: uuid.v4(),
        userId: loginUserId,
        productCategory: productCategory ?? "",
        productName: productName ?? "",
        productType: productType ?? "",
        paymentType: paymentType,
        petrolPumpId: petrolPumpId,
        uomQty: double.tryParse(uomController.text) ?? 0.0,
        total: double.tryParse(amountController.text),
        soldDate: formattedDate, // ✅ current date
      ),
    );
  }

  @override
  void dispose() {
    uomController.dispose();
    amountController.dispose(); // 🔧 Add this line
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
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
                            label: "Product Name*",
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
                          child: CommonTextFieldWidget(
                            header: "UOM/QTY*",
                            placeholder: "Enter Number",
                            errorText: null,
                            controller: uomController,
                            onChanged: (_) {},
                            isLastField: true,
                            isNumberEnable: true,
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
                          child: CommonTextFieldWidget(
                            header: "Amount*",
                            placeholder: "Enter Number",
                            errorText: null,
                            controller: amountController,
                            onChanged: (_) {},
                            isLastField: true,
                            isDecimalEnable: true,
                          ),
                          // ),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : Constant.BLACK_SECONDARY,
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
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    color: isDisabled ? Colors.grey : Colors.black,
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
