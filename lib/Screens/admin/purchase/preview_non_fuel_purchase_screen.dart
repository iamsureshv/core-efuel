import 'package:efuelsoft/Screens/admin/purchase/add_non_fuel_purchase.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';

class PreviewNonFuelPurchaseScreen extends ConsumerStatefulWidget {
  final bool isEdit;
  final List<Map<String, dynamic>> fuelTypeData;
  final Map<String, dynamic> jsonInvoiceData;

  const PreviewNonFuelPurchaseScreen({
    super.key,
    required this.isEdit,
    required this.fuelTypeData,
    required this.jsonInvoiceData,
  });

  @override
  ConsumerState<PreviewNonFuelPurchaseScreen> createState() =>
      _PreviewNonFuelPurchaseScreenState();
}

class _PreviewNonFuelPurchaseScreenState
    extends ConsumerState<PreviewNonFuelPurchaseScreen> {
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
  }

  Future<void> _fetchUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    if (mounted) {
      setState(() {
        loginUserId = userId;
        petrolPumpId = pumpId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: _buildHeader(),
      body: Stack(
        children: [
          _buildBody(selectedImage),
          if (_isLoading) const Center(child: ColorLoader3()),
        ],
      ),
      bottomNavigationBar: _buildSubmitButton(),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () => NavUtil.onBackPressed(context),
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: widget.isEdit ? "Preview" : "Preview",
      backgroundColor: Constant.WHITE_SECONDARY,
    );
  }

  Widget _buildBody(File? selectedImage) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCard(
            title: "Invoice PDF",
            child: selectedImage != null
                ? _buildPdfPreview(selectedImage)
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          _buildInvoiceCard(),
          const SizedBox(height: 16),
          ..._buildProductCards(),
        ],
      ),
    );
  }

  Widget _buildPdfPreview(File selectedImage) {
    return GestureDetector(
      onTap: () {
        NavUtil.navigateToPushScreen(
            context, ImagePreviewPage(imageUrls: [selectedImage.path]));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.FILE_PLASEHOLDER_SVG,
              color: Constant.BLACK_SECONDARY,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                selectedImage.path.split('/').last,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceCard() {
    final data = widget.jsonInvoiceData;
    return _buildCard(
      title: "Invoice Details",
      child: _buildDetails({
        "Vendor": data["vendorName"] ?? "N/A",
        "Invoice Date": data["invoiceDate"] ?? "N/A",
        "Invoice Number": data["invoiceNo"] ?? "N/A",
        "Delivery Date": data["deliveryDate"] ?? "N/A",
        "Gross Amount": "${data["grossAmount"]}" ?? "0.00",
        "Scheme Discount": data["schemaDiscount"] ?? "N/A",
        "Taxable Amount": data["taxableAmount"] ?? "N/A",
        "CGST": data["cgst"] ?? "N/A",
        "SGST": data["sgst"] ?? "N/A",
        "Net Total": data["netTotal"]?.toString() ?? "0.00",
        "Round Off": data["roundOff"] ?? "N/A",
        "Invoice Amount": data["invoiceAmount"]?.toString() ?? "0.00",
      }),
    );
  }

  List<Widget> _buildProductCards() {
    return widget.fuelTypeData.map((fuel) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _buildCard(
          title:
              "${fuel['productCategory'] ?? 'N/A'} - ${fuel['productType'] ?? 'N/A'}",
          child: _buildDetails({
            "Product Name": fuel['productName'] ?? 'N/A',
            "Price": "${(fuel['price'] ?? 0).toDouble().toStringAsFixed(2)}",
            "UOM Quantity":
                (fuel['uomQuantity'] ?? 0).toDouble().toStringAsFixed(2),
          }),
        ),
      );
    }).toList();
  }

  Widget _buildSubmitButton() {
    return Container(
      color: Constant.WHITE_PRIMARY,
      height: Constant.CONTAINER_SIZE_50,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_15,
          vertical: Constant.SIZE_05,
        ),
        child: ElevatedButton(
          onPressed: _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            foregroundColor: Constant.WHITE_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
            ),
            padding: EdgeInsets.symmetric(
              vertical: Constant.SIZE_10,
            ),
          ),
          child: Text(
            widget.isEdit ? 'Update' : 'Submit',
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final selectedImage = ref.read(selectedImageProvider);

    if (selectedImage == null) return;

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.UPDATE_SUBMISSION_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        if (!mounted) return;
        setState(() => _isLoading = true);

        try {
          final params = {
            'petrolPumpID': petrolPumpId,
            'fuelDataKey': "nonFuelData",
            'jsonInvoiceData': widget.isEdit
                ? ref.read(invoiceFormProvider).toUpdateJson()
                : ref.read(invoiceFormProvider).toJson(),
            "fuelTypeKey": "products",
            'jsonFuelTypesData': widget.isEdit
                ? _updateNonFuelTypeJsonData()
                : _addNonFuelTypeJsonData(),
            'filekeyname': "invoicePdf",
            "invoicePdf": Utils.getValidFile(selectedImage),
            'url': widget.isEdit
                ? NetworkUrl.updateNonFuelPurchaseUrl
                : NetworkUrl.addNonFuelPurchaseUrl,
          };

          final response = widget.isEdit
              ? await ref.read(updatePurchaseFuelProvider(params).future)
              : await ref.read(purchaseFuelProvider(params).future);

          if (!mounted) return;

          final message = response.message ?? StringsUtil.SOMETHING_WENT_WRONG;
          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getPurchaseListProvider);
            await Utils.showSuccessDialogueBox(
              // ignore: use_build_context_synchronously
              context: context,
              title: ImageAndSvgUtils.SUCESS,
              message: message,
              buttonLabel: "Non-fuel",
            );
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
            // ignore: use_build_context_synchronously
            NavUtil.navigateToPushScreen(context, const PurchaseListScreen());
          } else {
            setState(() => _isLoading = false);
            Utils.showToasts(
              message,
              context,
              ToastGravity.CENTER,
            );
          }
        } catch (e) {
          Utils.printLog("Submission error: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  List<Map<String, dynamic>> _addNonFuelTypeJsonData() {
    final fuelList = ref.read(addedProductsProvider);
    return fuelList.map((e) => e.toJson()).toList();
  }

  List<Map<String, dynamic>> _updateNonFuelTypeJsonData() {
    final fuelList = ref.read(addedProductsProvider);
    return fuelList.map((e) => e.toUpdateJson()).toList();
  }

  Widget _buildCard({String? title, required Widget child}) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            const SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildDetails(Map<String, String> data) {
    final entries = data.entries.toList();

    return Column(
      children: List.generate(entries.length, (index) {
        final entry = entries[index];
        final isCurrencyField =
            entry.key.toLowerCase() == 'gross amount'.toLowerCase() ||
                entry.key.toLowerCase() == 'invoice amount'.toLowerCase() ||
                entry.key.toLowerCase() == 'price'.toLowerCase();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side key
                  Expanded(
                    child: Text(
                      entry.key,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        FontWeight.w400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ),
                  const Text(": "),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isCurrencyField)
                                SvgPicture.asset(
                                  ImageAndSvgUtils.RUPEE_SVG,
                                  width: Constant.CONTAINER_SIZE_12,
                                  height: Constant.CONTAINER_SIZE_12,
                                ),
                              SizedBox(
                                width: Constant.SIZE_04,
                              ),
                              Flexible(
                                child: Text(
                                  entry.value,
                                  textAlign: TextAlign.right,
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w500,
                                    Constant.CONTAINER_SIZE_16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Add divider except for the last item
            if (index != entries.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Divider(
                  color: Constant.BLACK_SECONDARY_1.withOpacity(0.1),
                  height: 0.06,
                ),
              ),
          ],
        );
      }),
    );
  }

  // Widget _buildDetails(Map<String, String> data) {
  //   return Column(
  //     children: data.entries.map((entry) {
  //       return Padding(
  //         padding: const EdgeInsets.symmetric(vertical: 6),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Expanded(
  //               child: Text(
  //                 entry.key,
  //                 style: AppStyles.customTextStyle(
  //                   context,
  //                   Constant.BLACK_SECONDARY,
  //                   FontWeight.w400,
  //                   Constant.CONTAINER_SIZE_14,
  //                 ),
  //               ),
  //             ),
  //             const Text(":"),
  //             Expanded(
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.end,
  //                 children: [
  //                   Flexible(
  //                     child: Text(
  //                       entry.value,
  //                       textAlign: TextAlign.right,
  //                       style: AppStyles.customTextStyle(
  //                         context,
  //                         Constant.BLACK_PRIMARY,
  //                         FontWeight.w500,
  //                         Constant.CONTAINER_SIZE_16,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             if (index != entries.length - 1) const Divider(),
  //           ],
  //         ),
  //       );
  //     }).toList(),
  //   );
  // }
}
