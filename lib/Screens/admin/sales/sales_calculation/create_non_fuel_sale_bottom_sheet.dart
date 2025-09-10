import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_sale_model.dart';

class CreateNonFuelSaleBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? saleDate;

  const CreateNonFuelSaleBottomSheet(
      {super.key,
      required this.header,
      required this.isEdit,
      required this.saleDate});

  @override
  ConsumerState<CreateNonFuelSaleBottomSheet> createState() =>
      _CreateNonFuelSaleBottomSheetState();
}

class _CreateNonFuelSaleBottomSheetState
    extends ConsumerState<CreateNonFuelSaleBottomSheet> {
  final TextEditingController uomController = TextEditingController();
  // late TextEditingController amountController;
  final TextEditingController amountController = TextEditingController();

  final Uuid uuid = const Uuid();
  bool _isLoading = false;
  late String id;
  NonFuleSaleModel? product;
  String? productCategory;
  String? productName;
  String? productType;
  String? paymentType;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    id = uuid.v4();
    uomController.addListener(_updateProduct);
    _fetchUserInfo();
  }

  Future<void> _fetchUserInfo() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  double _getMatchedFuelPrice() {
    final priceState = ref.watch(getProductPriceListProvider("Non-Fuel"));
    return priceState.maybeWhen(
      data: (prices) {
        final matched = prices.firstWhere(
          (e) =>
              e.productCategory?.trim().toLowerCase() ==
                  productCategory?.trim().toLowerCase() &&
              e.productName?.trim().toLowerCase() ==
                  productName?.trim().toLowerCase() &&
              e.productType?.trim().toLowerCase() ==
                  productType?.trim().toLowerCase(),
          orElse: () => PriceDetailsModel(price: 0.0),
        );
        return matched.price ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  void _updateProduct() {
    final qty = double.tryParse(uomController.text) ?? 0.0;
    final amount = double.tryParse(amountController.text) ?? 0.0;
    String formattedDate = "";
    try {
      // Parse the input string (dd/MM/yyyy)
      DateTime parsedDate =
          DateFormat("dd/MM/yyyy").parse(widget.saleDate ?? "");

      // Set default time to midnight (00:00), or keep it as-is
      DateTime withTime = DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
        0, // hour
        0, // minute
      );

      // Format it to dd-MM-yyyy HH:mm
      formattedDate = DateFormat("dd-MM-yyyy HH:mm").format(withTime);
      Utils.printLog(" formattedDate  ::::: $formattedDate");
    } catch (e) {
      Utils.printLog("❌ Failed to parse date: ${widget.saleDate}, error: $e");
      formattedDate = ""; // fallback
    }
    setState(() {
      product = NonFuleSaleModel(
          id: id,
          userId: loginUserId,
          petrolPumpId: petrolPumpId,
          productCategory: productCategory ?? "",
          productName: productName ?? "",
          productType: productType ?? "",
          paymentType: paymentType ?? "",
          uomQty: qty,
          total: amount,
          soldDate: formattedDate ?? "");
    });
  }

  bool _validateFields() {
    return productCategory?.isNotEmpty == true &&
        productName?.isNotEmpty == true &&
        productType?.isNotEmpty == true &&
        paymentType?.isNotEmpty == true &&
        uomController.text.isNotEmpty == true &&
        amountController.text.isNotEmpty == true;
  }

  Future<void> _submitData() async {
    FocusScope.of(context).requestFocus(FocusNode());

    if (!_validateFields()) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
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
          final response = await ref.read(
            creditNonFuelCustomerRequestProvider({
              'jsonData': jsonData,
              'url': NetworkUrl.createNonFuelSaleUrl,
            }).future,
          );

          setState(() => _isLoading = false);

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          Utils.showToasts(
              message ?? "Something went wrong",
              // ignore: use_build_context_synchronously
              context,
              ToastGravity.CENTER);

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getcreateNonFueldetails);
            NavUtil.onBackPressed(context);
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
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DragIndicatorWidget(),
              SizedBox(height: Constant.CONTAINER_SIZE_12),
              Text(
                widget.header,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildDropdownRows(context),
              SizedBox(height: Constant.SIZE_10),
              _buildQtyAndAmountSection(context),
              SizedBox(height: Constant.CONTAINER_SIZE_20),
              _buildSubmitButton(context),
            ],
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: Constant.CONTAINER_SIZE_320,
            child: Center(child: ColorLoader3()),
          ),
      ],
    );
  }

  Widget _buildDropdownRows(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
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
                      .updateDropdowns(val, petrolPumpId);
                  _updateProduct();
                },
              ),
            ),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
              child: _buildDropdownField(
                context,
                label: "Product Type*",
                selectedValue: productType ?? "",
                selecedType: "product_type",
                onSelected: (val) {
                  setState(() => productType = val);
                  _updateProduct();
                },
                isDisabled: productCategory?.isEmpty ?? true,
              ),
            ),
          ],
        ),
        SizedBox(height: Constant.SIZE_10),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                context,
                label: "Product Name*",
                selectedValue: productName ?? "",
                selecedType: "product_name",
                onSelected: (val) {
                  setState(() => productName = val);
                  _updateProduct();
                },
                isDisabled: productCategory?.isEmpty ?? true,
              ),
            ),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "UOM/Qty*",
                placeholder: "Enter Number",
                errorText: null,
                controller: uomController,
                onChanged: (_) => _updateProduct(),
                isNumberEnable: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQtyAndAmountSection(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildDropdownField(
            context,
            label: "Payment Type*",
            selectedValue: paymentType ?? "",
            selecedType: "paymentType",
            onSelected: (val) {
              setState(() => paymentType = val);
              _updateProduct();
            },
          ),
        ),
        SizedBox(width: Constant.SIZE_10),
        Expanded(
          child: CommonTextFieldWidget(
            header: "Amount*",
            placeholder: "Enter Number",
            errorText: null,
            controller: amountController,
            onChanged: (_) {
              _updateProduct();
              setState(() {});
            },
            isLastField: true,
            isDecimalEnable: true,
          ),
          // ),
        ),
        // Expanded(
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Text("Amount*",
        //           style: AppStyles.customTextStyle(
        //             context,
        //             Constant.BLACK_PRIMARY,
        //             FontWeight.w400,
        //             Constant.CONTAINER_SIZE_14,
        //           )),
        //       SizedBox(height: Constant.SIZE_06),
        //       Container(
        //         padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
        //         width: double.infinity,
        //         decoration: BoxDecoration(
        //           border: Border.all(color: Colors.grey),
        //           borderRadius: BorderRadius.circular(Constant.SIZE_06),
        //           color: Colors.grey[200],
        //         ),
        //         child: Text(
        //           product?.total?.toStringAsFixed(2) ?? "0.00",
        //           style: AppStyles.customTextStyle(
        //             context,
        //             Constant.BLACK_PRIMARY,
        //             FontWeight.w400,
        //             Constant.CONTAINER_SIZE_14,
        //           ),
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
        ),
        onPressed: _submitData,
        child: Text(
          'Submit',
          style: AppStyles.customTextStyle(
            context,
            Constant.WHITE_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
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
        SizedBox(height: Constant.SIZE_05),
        GestureDetector(
          onTap: isDisabled
              ? () => Utils.showToasts("Please select Product Category first.",
                  context, ToastGravity.CENTER)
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
                vertical: Constant.CONTAINER_SIZE_14,
                horizontal: Constant.CONTAINER_SIZE_12),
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
