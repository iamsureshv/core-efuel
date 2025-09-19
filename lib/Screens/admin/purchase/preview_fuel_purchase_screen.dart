import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';

class PreviewFuelPurchaseScreen extends ConsumerStatefulWidget {
  const PreviewFuelPurchaseScreen({
    super.key,
    required this.isEdit,
    required this.fuelTypeData,
    required this.jsonInvoiceData,
  });

  final bool isEdit;
  final List<Map<String, dynamic>> fuelTypeData;
  final Map<String, dynamic> jsonInvoiceData;

  @override
  ConsumerState<PreviewFuelPurchaseScreen> createState() =>
      _PreviewFuelPurchaseScreenState();
}

class _PreviewFuelPurchaseScreenState
    extends ConsumerState<PreviewFuelPurchaseScreen> {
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
          _buildPreviewBody(selectedImage),
          if (_isLoading) Center(child: ColorLoader3()),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _buildSubmitButton(selectedImage),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () => NavUtil.onBackPressed(context),
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: "Preview",
      backgroundColor: Constant.WHITE_SECONDARY,
    );
  }

  Widget _buildPreviewBody(File? selectedImage) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCard(
              title: "Invoice PDF", child: _buildPdfPreview(selectedImage)),
          const SizedBox(height: 16),
          _buildInvoiceDetails(),
          const SizedBox(height: 16),
          ..._buildFuelTypeCards(),
           const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildPdfPreview(File? selectedImage) {
    if (selectedImage == null) return const SizedBox.shrink();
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
            // const Icon(Icons.image, color: Colors.black54),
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

  Widget _buildInvoiceDetails() {
    final data = widget.jsonInvoiceData;
    return _buildCard(
      title: "Invoice Details",
      child: _buildDetails({
        "Vendor": data["vendorName"] ?? "N/A",
        "Invoice Date": data["invoiceDate"] ?? "N/A",
        "Invoice Number": data["invoiceNo"] ?? "N/A",
        "Delivery Date": data["deliveryDate"] ?? "N/A",
        "Round Off": data["roundOff"]?.toString() ?? "0.0",
        "Amount": data["invoiceAmount"]?.toString() ?? "0.0",
      }),
    );
  }

  List<Widget> _buildFuelTypeCards() {
    return widget.fuelTypeData.map((fuel) {
      final fuelType = fuel['fuelType'] ?? 'Fuel';
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _buildCard(
          title: fuelType,
          child: _buildDetails({
            "$fuelType (In Liter)": (fuel['litres'] ?? 0.0).toStringAsFixed(2),
            "Base Value": (fuel['baseValue'] ?? 0.0).toStringAsFixed(2),
            "VAT": (fuel['vat'] ?? 0.0).toStringAsFixed(2),
            "TCS": (fuel['tcs'] ?? 0.0).toStringAsFixed(2),
            "$fuelType Amount":
                "₹ ${(fuel['amount'] ?? 0.0).toStringAsFixed(2)}",
          }),
        ),
      );
    }).toList();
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
            // Add divider except for the last item
            if (index != entries.length - 1) Padding(
              padding: const EdgeInsets.symmetric(vertical:   8.0),
              child:  Divider(color: Constant.BLACK_SECONDARY_1.withOpacity(0.1), height: 0.06,),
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
  //             // Left side key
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
  //             const Text(": "),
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
  //           ],
  //         ),
  //       );

  //     }).toList(),
  //   );
  // }

  Widget _buildSubmitButton(File? selectedImage) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_15,
          vertical: Constant.SIZE_08,
        ),
        child: ElevatedButton(
          onPressed: () => _handleSubmit(selectedImage),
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

  Future<void> _handleSubmit(File? selectedImage) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit ? "Confirm Update" : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? "Are you sure you want to update this fuel purchase?"
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: () async {
        setState(() => _isLoading = true);

        try {
          final params = {
            'petrolPumpID': petrolPumpId,
            'fuelDataKey': "fuelData",
            'jsonInvoiceData': widget.isEdit
                ? ref.read(invoiceProvider).toUpdateJson()
                : ref.read(invoiceProvider).toJson(),
            "fuelTypeKey": "fuelTypes",
            'jsonFuelTypesData':
                widget.isEdit ? _getUpdatedFuelData() : _getAddedFuelData(),
            'filekeyname': "invoicePdf",
            "invoicePdf": selectedImage,
            'url': widget.isEdit
                ? NetworkUrl.updatePurchaseUrl
                : NetworkUrl.addPurchaseUrl,
          };

          final response = widget.isEdit
              ? await ref.read(updatePurchaseFuelProvider(params).future)
              : await ref.read(purchaseFuelProvider(params).future);

          if (!mounted) return;

          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : (response.error?.isNotEmpty ?? false)
                  ? response.error
                  : 'Something went wrong';

          final statusCode = response.statusCode ?? 500;

          if (!mounted) return;

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            ref.invalidate(getPurchaseListProvider);
            await Utils.showSuccessDialogueBox(
              // ignore: use_build_context_synchronously
              context: context,
              title: ImageAndSvgUtils.SUCESS,
              message: message!,
              buttonLabel: "Fuel",
            );
            // ignore: use_build_context_synchronously
            NavUtil.onBackPressed(context);
            // ignore: use_build_context_synchronously
            NavUtil.navigateToPushScreen(context, const PurchaseListScreen());
          } else {
            setState(() => _isLoading = false);
            Utils.showToasts(
              message!,
              context,
              ToastGravity.CENTER,
            );
          }
        } catch (e) {
          Utils.printLog("Error during submission: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  List<Map<String, dynamic>> _getAddedFuelData() {
    final fuelList = ref.read(fuelListProvider);
    return fuelList.map((e) => e.toJson()).toList();
  }

  List<Map<String, dynamic>> _getUpdatedFuelData() {
    final fuelList = ref.read(fuelListProvider);
    return fuelList.map((e) => e.toUpdateJson()).toList();
  }
}
