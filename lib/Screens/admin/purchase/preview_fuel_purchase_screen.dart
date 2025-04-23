import 'package:efuelsoft/Screens/admin/purchase/purchase_invoice_model.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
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

class PreviewFuelPurchaseScreen extends ConsumerStatefulWidget {
  const PreviewFuelPurchaseScreen(
      {super.key,
      required this.isEdit,
      required this.fuelTypeData,
      required this.jsonInvoiceData});

  final bool isEdit;
  final List<Map<String, dynamic>> fuelTypeData;
  final Map<String, dynamic> jsonInvoiceData;
  @override
  ConsumerState<PreviewFuelPurchaseScreen> createState() =>
      _PreviewFuelPurchaseScreenState();
}

bool _isLoading = false;

class _PreviewFuelPurchaseScreenState
    extends ConsumerState<PreviewFuelPurchaseScreen> {
  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () =>
              NavUtil.navigateToPushScreen(context, DashboardScreen()),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Update Fuel Purchase" : "Add Fuel Purchase",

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
                                // Show only the file name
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
                                // PopupMenuButton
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
                  // _buildSectionTitle("Invoice Details"),
                  _buildCard(
                    title: "Invoice Details", // "MS" or "XP 95"

                    child: _buildDetails({
                      "Vendor": widget.jsonInvoiceData["vendorName"] ?? "N/A",
                      "Invoice Date":
                          widget.jsonInvoiceData["invoiceDate"] ?? "N/A",
                      "Invoice Number":
                          widget.jsonInvoiceData["invoiceNumber"] ?? "N/A",
                      "Delivery Date":
                          widget.jsonInvoiceData["deliveryDate"] ?? "N/A",
                      "Round Off":
                          widget.jsonInvoiceData["roundOff"]?.toString() ??
                              "0.00",
                    }),
                  ),
                  const SizedBox(height: 16),
                  ...widget.fuelTypeData.map((fuel) {
                    final String fuelType = fuel['fuelType'] ?? '';
                    final double litres = fuel['litres'] ?? 0.0;
                    final double baseValue = fuel['baseValue'] ?? 0.0;
                    final double vat = fuel['vat'] ?? 0.0;
                    final double tcs = fuel['tcs'] ?? 0.0;
                    final double amount = fuel['amount'] ?? 0.0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCard(
                          title: fuelType, // "MS" or "XP 95"
                          child: _buildDetails({
                            "$fuelType (In Liter)": litres.toStringAsFixed(2),
                            "Base Value": baseValue.toStringAsFixed(2),
                            "VAT": vat.toStringAsFixed(2),
                            "TCS": tcs.toStringAsFixed(2),
                            "$fuelType Amount":
                                "₹ ${amount.toStringAsFixed(2)}",
                          }),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  }),
                ],
              ),
            ),

            if (_isLoading) Center(child: ColorLoader3()),

            // if(_isLoading)
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_08),
          child: ElevatedButton(
            onPressed: () async {
              // if (selectedTab == StockTab.fuel) {
              // final selectedImage = ref.watch(selectedImageProvider);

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
                    'fuelDataKey': "fuelData",
                    'jsonInvoiceData': widget.isEdit
                        ? ref.read(invoiceProvider).toUpdateJson()
                        : ref.read(invoiceProvider).toJson(),
                    "fuelTypeKey": "fuelTypes",
                    'jsonFuelTypesData': widget.isEdit
                        ? updateFuelTypeJsonData()
                        : addFuelTypeJsonData(),
                    'filekeyname': "invoicePdf",
                    "invoicePdf": selectedImage,
                    'url': widget.isEdit
                        ? NetworkUrl.updatePurchaseUrl
                        : NetworkUrl.addPurchaseUrl,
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
              } else {
                Utils.showToasts(
                    "please upload invoice PDF", context, ToastGravity.CENTER);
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

  List<Map<String, dynamic>> addFuelTypeJsonData() {
    final fuelList = ref.watch(fuelListProvider);
    Utils.printLog("Adding fuel type unit");
    final list = fuelList.map((entry) => entry.toJson()).toList();
    Utils.printLog("Adding fuel type unit $list");

    return list;
  }

  List<Map<String, dynamic>> updateFuelTypeJsonData() {
    final fuelList = ref.watch(fuelListProvider);
    Utils.printLog("Adding fuel type unit");
    final list = fuelList.map((entry) => entry.toUpdateJson()).toList();
    Utils.printLog("Adding fuel type unit $list");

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
                  child: Text(e.key + " :",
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
