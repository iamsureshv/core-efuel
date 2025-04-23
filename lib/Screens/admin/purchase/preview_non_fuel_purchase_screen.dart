import 'package:efuelsoft/Screens/admin/purchase/add_non_fuel_purchase.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_invoice_model.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PreviewNonFuelPurchaseScreen extends ConsumerStatefulWidget {
  const PreviewNonFuelPurchaseScreen(
      {super.key,
      required this.isEdit,
      required this.fuelTypeData,
      required this.jsonInvoiceData});

  final bool isEdit;
  final List<Map<String, dynamic>> fuelTypeData;
  final Map<String, dynamic> jsonInvoiceData;
  @override
  ConsumerState<PreviewNonFuelPurchaseScreen> createState() =>
      _PreviewNonFuelPurchaseScreenState();
}

class _PreviewNonFuelPurchaseScreenState
    extends ConsumerState<PreviewNonFuelPurchaseScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    Utils.printLog("Fuel Type Data ${widget.jsonInvoiceData}");
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          // NavUtil.navigateToPushScreen(context, DashboardScreen()),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit
            ? "Update Non-fuel Purchase"
            : "Add Non-fuel Purchase",

        // title: "Add Purchase",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    decoration: AppStyles.listCardContainerDecoration(context),
                    padding: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        _buildSectionTitle("Invoice PDF"),
                        if (selectedImage != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: Constant.WHITE_SECONDARY,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.image, color: Colors.black54),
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
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'remove') {
                                      ref.invalidate(selectedImageProvider);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem<String>(
                                      value: 'remove',
                                      child: Text('Remove'),
                                    ),
                                  ],
                                  icon: const Icon(Icons.more_vert),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCard(
                    title: "Invoice Details",
                    child: _buildDetails({
                      "Vendor": widget.jsonInvoiceData["vendorName"] ?? "N/A",
                      "Invoice Date":
                          widget.jsonInvoiceData["invoiceDate"] ?? "N/A",
                      "Invoice Number":
                          widget.jsonInvoiceData["invoiceNo"] ?? "N/A",
                      "Delivery Date":
                          widget.jsonInvoiceData["deliveryDate"] ?? "N/A",
                      "Scheme  Discount":
                          widget.jsonInvoiceData["schemaDiscount"] ?? "N/A",
                      "Taxable Amount":
                          widget.jsonInvoiceData["taxableAmount"] ?? "N/A",
                      "CGST": widget.jsonInvoiceData["cgst"] ?? "N/A",
                      "SGST": widget.jsonInvoiceData["sgst"] ?? "N/A",
                      "Net Total":
                          widget.jsonInvoiceData["netTotal"]?.toString() ??
                              "0.00",
                      "Round Off": widget.jsonInvoiceData["roundOff"] ?? "N/A",
                      "Invoice Amount":
                          widget.jsonInvoiceData["invoiceAmount"]?.toString() ??
                              "0.00",
                    }),
                  ),
                  const SizedBox(height: 16),
                  ...widget.fuelTypeData.map((fuel) {
                    final String productCategory =
                        fuel['productCategory'] ?? 'N/A';
                    final String productType = fuel['productType'] ?? 'N/A';
                    final String productName = fuel['productName'] ?? 'N/A';
                    final double price = (fuel['price'] ?? 0.0) * 1.0;
                    final double uomQuantity =
                        (fuel['uomQuantity'] ?? 0.0) * 1.0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCard(
                          title: "$productCategory - $productType",
                          child: _buildDetails({
                            "Product Name": productName,
                            "Price": "₹ ${price.toStringAsFixed(2)}",
                            "UOM Quantity": uomQuantity.toStringAsFixed(2),
                          }),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
            if (_isLoading)
              Positioned.fill(
                child: Center(child: ColorLoader3()),
              ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: () async {
              // if (selectedTab == StockTab.fuel) {
              final selectedImage = ref.watch(selectedImageProvider);

              Utils.printLog("Submitting Non fuel Purchase");
              //   final selectedImage = ref.watch(selectedImageProvider);

              if (selectedImage != null) {
                final selectedImage = ref.watch(selectedImageProvider);

                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });
                }

                try {
                  final params = {
                    'petrolPumpID': 2,
                    'fuelDataKey': "nonFuelData",
                    'jsonInvoiceData': widget.isEdit
                        ? ref.read(invoiceFormProvider).toUpdateJson()
                        : ref.read(invoiceFormProvider).toJson(),
                    "fuelTypeKey": "products",
                    'jsonFuelTypesData': widget.isEdit
                        ? updateNonFuelTypeJsonData()
                        : addNonFuelTypeJsonData(),
                    'filekeyname': "invoicePdf",
                    "invoicePdf": selectedImage,
                    'url': widget.isEdit
                        ? NetworkUrl.updateNonFuelPurchaseUrl
                        : NetworkUrl.addNonFuelPurchaseUrl,
                  };
                  Utils.printLog("Json Params $params");

                  final SuccessErrorMessageModel responseData;
                  if (widget.isEdit) {
                    responseData = await ref
                        .read(updatePurchaseFuelProvider(params).future);
                  } else {
                    responseData =
                        await ref.read(purchaseFuelProvider(params).future);
                  }
                  if (responseData != null) {
                    String? message = responseData.message?.isNotEmpty == true
                        ? responseData.message
                        : responseData.error;

                    Utils.printLog("Final Message: $message");

                    if (message != null && message.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Utils.showToasts(message, context, ToastGravity.CENTER);
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                        NavUtil.navigateToPushScreen(
                            context, PurchaseListScreen());
                        ref.invalidate(getPurchaseListProvider);
                        ref.invalidate(getFuelPurchaseListProvider);
                      });
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_10,
              ),
            ),
            child: Text(
              widget.isEdit ? 'Update' : 'Submit',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
      // );
    );
  }

  List<Map<String, dynamic>> addNonFuelTypeJsonData() {
    final fuelList = ref.watch(addedProductsProvider);
    Utils.printLog("Adding non fuel type unit");
    final list = fuelList.map((entry) => entry.toJson()).toList();
    Utils.printLog("Adding non fuel type unit $list");

    return list;
  }

  List<Map<String, dynamic>> updateNonFuelTypeJsonData() {
    final fuelList = ref.watch(addedProductsProvider);
    Utils.printLog("Adding non fuel type unit");
    final list = fuelList.map((entry) => entry.toUpdateJson()).toList();
    Utils.printLog("Adding non fuel type unit $list");

    return list;
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.topLeft,
      child: Text(title,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20)
          // style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
    );
  }

  // Widget _buildCard({required Widget child}) {
  //   return Container(
  //     decoration: AppStyles.listCardContainerDecoration(context),

  //     child: Padding(
  //       padding: const EdgeInsets.all(16),
  //       child: child,
  //     ),
  //   );
  // }

  Widget _buildCard({String? title, required Widget child}) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20)
                  // style: const TextStyle(
                  //   fontSize: 16,
                  //   fontWeight: FontWeight.w600,
                  // ),
                  ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(Map<String, String> data) {
    return Column(
      children: data.entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                  child: Text(e.key,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_14))),
              Text(":"),
              Expanded(
                  child: Align(
                alignment: Alignment.topRight,
                child: Text(e.value,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16)),
              )),
            ],
          ),
        );
      }).toList(),
    );
  }
}
