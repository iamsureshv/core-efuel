import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
<<<<<<< Updated upstream
import 'package:efuelsoft/Screens/admin/purchase/add_fuel_purchase_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_fuel_types_data_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_non_fuel_purchase.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_fuel_purchase_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/preview_non_fuel_purchase_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_fuel_purchase_model.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
=======
import 'package:efuelsoft/Screens/admin/stock_level/add_stock_level_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/stock_level/stock_variation_list.dart';
import 'package:efuelsoft/model/non_fuel_sale_list_model.dart';
import 'package:efuelsoft/model/sales_calculation_list.dart';
>>>>>>> Stashed changes
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
<<<<<<< Updated upstream
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
=======
>>>>>>> Stashed changes
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
<<<<<<< Updated upstream
import 'package:flutter/services.dart';
=======
>>>>>>> Stashed changes
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
<<<<<<< Updated upstream
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

enum StockTab { fuel, nonFuel }

class PurchaseTabScreen extends ConsumerStatefulWidget {
  const PurchaseTabScreen(
      {super.key,
      required this.isEdit,
      required this.isSelected,
      this.fuelData,
      this.nonFuelData});

  final bool isEdit;
  final StockTab isSelected;
  final ViewNonFuelPurchaseModel? nonFuelData;
  final ViewNonFuelPurchase? fuelData;
=======

enum StockTab { currentStock, stockVariation }

class PurchaseTabScreen extends ConsumerStatefulWidget {
  const PurchaseTabScreen({super.key});
>>>>>>> Stashed changes

  @override
  ConsumerState<PurchaseTabScreen> createState() => _PurchaseTabScreenState();
}

class _PurchaseTabScreenState extends ConsumerState<PurchaseTabScreen> {
<<<<<<< Updated upstream
  StockTab selectedTab = StockTab.fuel;
  bool _isLoading = false;

  bool isFuelSelected = true;
  List<Map<String, dynamic>> selectedFuelTypes = [];
  final TextEditingController roundOffController = TextEditingController();
  String? invoiceDate;
  String? deliveryDate;
  ViewNonFuelPurchaseModel? nonFuelEditData;
  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      selectedTab = widget.isSelected;
      if (widget.isSelected == StockTab.fuel) {
      } else {
        nonFuelEditData = widget.nonFuelData;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () =>
              NavUtil.navigateToPushScreen(context, PurchaseListScreen()),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: widget.isEdit ? "Update Purchase" : "Add Purchase",
=======
  StockTab selectedTab = StockTab.currentStock;
  bool _isLoading = false;

  String selectedMonth = "All";

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Add Purchase",
>>>>>>> Stashed changes
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
<<<<<<< Updated upstream
          child: Stack(
            children: [
              Column(
                children: [
                  if (!widget.isEdit)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                ref.invalidate(selectedImageProvider);

                                setState(() => selectedTab = StockTab.fuel);
                              },
                              style: TextButton.styleFrom(
                                backgroundColor: selectedTab == StockTab.fuel
                                    ? Constant.GREEN_PRIMARY
                                    : Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                'Fuel',
                                style: AppStyles.customTextStyle(
                                  context,
                                  selectedTab == StockTab.fuel
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                ref.invalidate(selectedImageProvider);

                                setState(() => selectedTab = StockTab.nonFuel);
                              },
                              style: TextButton.styleFrom(
                                backgroundColor: selectedTab == StockTab.nonFuel
                                    ? Constant.GREEN_PRIMARY
                                    : Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                'Non-fuel',
                                style: AppStyles.customTextStyle(
                                  context,
                                  selectedTab == StockTab.nonFuel
                                      ? Constant.WHITE_PRIMARY
                                      : Constant.BLACK_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Tab content
                  Expanded(
                    child: selectedTab == StockTab.fuel
                        ? FuelPurchaseScreen(
                            isEdit: widget.isEdit, fuelData: widget.fuelData)
                        : NonFuelPurchaseScreen(
                            isEdit: widget.isEdit,
                            nonFuelEditData: widget.nonFuelData),
                  ),
                ],
              ),
              if (_isLoading) Center(child: ColorLoader3()),
=======
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = StockTab.currentStock);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: selectedTab == StockTab.currentStock
                              ? Constant.GREEN_PRIMARY
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Fuel',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == StockTab.currentStock
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          setState(() => selectedTab = StockTab.stockVariation);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              selectedTab == StockTab.stockVariation
                                  ? Constant.GREEN_PRIMARY
                                  : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          'Non-fuel',
                          style: AppStyles.customTextStyle(
                            context,
                            selectedTab == StockTab.stockVariation
                                ? Constant.WHITE_PRIMARY
                                : Constant.BLACK_PRIMARY,
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tab content
              Expanded(
                child: selectedTab == StockTab.currentStock
                    ? _buildCurrentStockTab(ref)
                    : const StockVariationScreen(),
              ),
>>>>>>> Stashed changes
            ],
          ),
        ),
      ),
<<<<<<< Updated upstream
      // bottomNavigationBar: Container(
      //   margin: const EdgeInsets.all(0),
      //   color: Constant.WHITE_PRIMARY,
      //   height: Constant.CONTAINER_SIZE_50,
      //   child: Padding(
      //     padding: EdgeInsets.symmetric(
      //         horizontal: Constant.CONTAINER_SIZE_15,
      //         vertical: Constant.SIZE_05),
      //     child: ElevatedButton(
      //       onPressed: () async {
      //         if (selectedTab == StockTab.fuel) {
      //           final selectedImage = ref.watch(selectedImageProvider);
      //           // Access the notifier instance
      //           final invoiceNotifier = ref.watch(invoiceProvider.notifier);

      //           // Trigger validation
      //           // final isValid = invoiceNotifier.validate(ref.read(invoiceFormProvider).toJson(),);
      //           // if (isValid) {
      //             NavUtil.navigateToPushScreen(
      //                 context,
      //                 PreviewFuelPurchaseScreen(
      //                   isEdit: widget.isEdit,
      //                   jsonInvoiceData: ref.read(invoiceProvider).toJson(),
      //                   fuelTypeData: addFuelTypeJsonData(),
      //                 ));
      //           // } else {
      //           //   NavUtil.navigateToPushScreen(
      //           //       context,
      //           //       PreviewNonFuelPurchaseScreen(
      //           //         isEdit: widget.isEdit,
      //           //         jsonInvoiceData:  ref.read(invoiceFormProvider).toJson(),
      //           //         fuelTypeData: addNonFuelTypeJsonData(),
      //           //       ));
      //           // }

      //           //   Utils.printLog("Submitting fuel Purchase");

      //           //   if (selectedImage != null) {
      //           //     final selectedImage = ref.watch(selectedImageProvider);

      //           //     if (mounted) {
      //           //       setState(() {
      //           //         _isLoading = true;
      //           //       });
      //           //     }

      //           //     try {
      //           //       final params = {
      //           //         'petrolPumpID': 2,
      //           //         'fuelDataKey': "fuelData",
      //           //         'jsonInvoiceData': widget.isEdit
      //           //             ? ref.read(invoiceProvider).toUpdateJson()
      //           //             : ref.read(invoiceProvider).toJson(),
      //           //         "fuelTypeKey": "fuelTypes",
      //           //         'jsonFuelTypesData': widget.isEdit
      //           //             ? updateFuelTypeJsonData()
      //           //             : addFuelTypeJsonData(),
      //           //         'filekeyname': "invoicePdf",
      //           //         "invoicePdf": selectedImage,
      //           //         'url': widget.isEdit
      //           //             ? NetworkUrl.updatePurchaseUrl
      //           //             : NetworkUrl.addPurchaseUrl,
      //           //       };
      //           //       Utils.printLog("Json Params $params");
      //           //       final SuccessErrorMessageModel responseData;
      //           //       if (widget.isEdit) {
      //           //         responseData = await ref
      //           //             .read(updatePurchaseFuelProvider(params).future);
      //           //       } else {
      //           //         responseData =
      //           //             await ref.read(purchaseFuelProvider(params).future);
      //           //       }

      //           //       if (responseData != null) {
      //           //         String? message = responseData.message?.isNotEmpty == true
      //           //             ? responseData.message
      //           //             : responseData.error;

      //           //         Utils.printLog("Final Message: $message");

      //           //         if (message != null && message.isNotEmpty) {
      //           //           WidgetsBinding.instance.addPostFrameCallback((_) {
      //           //             Utils.showToasts(
      //           //                 message, context, ToastGravity.CENTER);
      //           //             if (mounted) {
      //           //               setState(() {
      //           //                 _isLoading = false;
      //           //               });
      //           //             }
      //           //             NavUtil.navigateToPushScreen(
      //           //                 context, PurchaseListScreen());
      //           //             ref.invalidate(getPurchaseListProvider);
      //           //           });
      //           //         }
      //           //       }
      //           //     } catch (e) {
      //           //       if (mounted) {
      //           //         setState(() {
      //           //           _isLoading = false;
      //           //         });
      //           //       }
      //           //     }
      //           //   } else {
      //           //     Utils.showToasts("please upload invoice PDF", context,
      //           //         ToastGravity.CENTER);
      //           //   }
      //           // } else {
      //           //   Utils.printLog("Submitting Non fuel Purchase");
      //           //   final selectedImage = ref.watch(selectedImageProvider);

      //           //   if (selectedImage != null) {
      //           //     final selectedImage = ref.watch(selectedImageProvider);

      //           //     if (mounted) {
      //           //       setState(() {
      //           //         _isLoading = true;
      //           //       });
      //           //     }

      //           //     try {
      //           //       final params = {
      //           //         'petrolPumpID': 2,
      //           //         'fuelDataKey': "nonFuelData",
      //           //         'jsonInvoiceData': widget.isEdit
      //           //             ? ref.read(invoiceFormProvider).toUpdateJson()
      //           //             : ref.read(invoiceFormProvider).toJson(),
      //           //         "fuelTypeKey": "products",
      //           //         'jsonFuelTypesData': widget.isEdit
      //           //             ? updateNonFuelTypeJsonData()
      //           //             : addNonFuelTypeJsonData(),
      //           //         'filekeyname': "invoicePdf",
      //           //         "invoicePdf": selectedImage,
      //           //         'url': widget.isEdit
      //           //             ? NetworkUrl.updateNonFuelPurchaseUrl
      //           //             : NetworkUrl.addNonFuelPurchaseUrl,
      //           //       };
      //           //       Utils.printLog("Json Params $params");

      //           //       final SuccessErrorMessageModel responseData;
      //           //       if (widget.isEdit) {
      //           //         responseData = await ref
      //           //             .read(updatePurchaseFuelProvider(params).future);
      //           //       } else {
      //           //         responseData =
      //           //             await ref.read(purchaseFuelProvider(params).future);
      //           //       }
      //           //       if (responseData != null) {
      //           //         String? message = responseData.message?.isNotEmpty == true
      //           //             ? responseData.message
      //           //             : responseData.error;

      //           //         Utils.printLog("Final Message: $message");

      //           //         if (message != null && message.isNotEmpty) {
      //           //           WidgetsBinding.instance.addPostFrameCallback((_) {
      //           //             Utils.showToasts(
      //           //                 message, context, ToastGravity.CENTER);
      //           //             if (mounted) {
      //           //               setState(() {
      //           //                 _isLoading = false;
      //           //               });
      //           //             }
      //           //             NavUtil.navigateToPushScreen(
      //           //                 context, PurchaseListScreen());
      //           //             ref.invalidate(getPurchaseListProvider);
      //           //           });
      //           //         }
      //           //       }
      //           //     } catch (e) {
      //           //       if (mounted) {
      //           //         setState(() {
      //           //           _isLoading = false;
      //           //         });
      //           //       }
      //           //     }
      //           // } else {
      //           //   Utils.showToasts("please upload invoice PDF", context,
      //           //       ToastGravity.CENTER);
      //           // }
      //         }
      //       },
      //       style: ElevatedButton.styleFrom(
      //         backgroundColor: const Color(0xff06883E),
      //         foregroundColor: Constant.WHITE_PRIMARY,
      //         shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
      //         ),
      //         padding: EdgeInsets.symmetric(
      //           vertical: Constant.CONTAINER_SIZE_10,
      //         ),
      //       ),
      //       child: Text(
      //         widget.isEdit ? 'Update' : 'Submit',
      //         style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
      //             FontWeight.w500, Constant.CONTAINER_SIZE_16),
      //       ),
      //     ),
      //   ),
      // ),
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
}

class FuelInputDialog extends ConsumerStatefulWidget {
  final String fuelType;

  const FuelInputDialog({super.key, required this.fuelType});

  @override
  ConsumerState<FuelInputDialog> createState() => _FuelInputDialogState();
}

class _FuelInputDialogState extends ConsumerState<FuelInputDialog>
    with WidgetsBindingObserver {
  double keyboardHeight = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final newKeyboardHeight = WidgetsBinding.instance.window.viewInsets.bottom /
        WidgetsBinding.instance.window.devicePixelRatio;

    setState(() {
      keyboardHeight = newKeyboardHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Bottom Sheet
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.only(bottom: 0),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.only(top: 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: FuelInputBottomSheet(fuelType: widget.fuelType),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: (keyboardHeight + 410),
          right: 16,
          child: GestureDetector(
            onTap: () {
              ref.invalidate(addPurchaseProvider);
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                  ),
                ],
              ),
              child: const Icon(Icons.close, size: 20),
            ),
          ),
        ),
      ],
=======
      floatingActionButton: FloatingActionButton(
        backgroundColor: Constant.GREEN_PRIMARY,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_50),
        ),
        foregroundColor: Constant.WHITE_PRIMARY,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            useSafeArea: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_20)),
            ),
            builder: (BuildContext context) {
              return Padding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: const AddStockLevelBottomSheet(
                  selectedLeaveType: '',
                  isEdit: false,
                ),
              );
            },
          );
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  Widget _buildCurrentStockTab(WidgetRef ref) {
    final selectedImage = ref.watch(selectedImageProvider);

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Invoice Pdf",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w600,
                          Constant.CONTAINER_SIZE_20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const DottedBoxCaptureButton(),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 14),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class FuelCard extends StatelessWidget {
  final String title;
  final String capacity;
  final String value;
  final String quantity;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const FuelCard({
    super.key,
    required this.title,
    required this.capacity,
    required this.quantity,
    required this.value,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      title,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_18,
                      ),
                    ),
                    Text(
                      " / $capacity",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      value,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    Text(
                      " / $quantity",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            top: 4,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, size: 18),
              onSelected: (String result) {
                if (result == 'edit') {
                  onEdit();
                } else if (result == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem<String>(
                  value: 'remove',
                  child: Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NonFuelStockGroupedView extends ConsumerStatefulWidget {
  const NonFuelStockGroupedView({super.key});

  @override
  ConsumerState<NonFuelStockGroupedView> createState() =>
      _NonFuelStockGroupedViewState();
}

class _NonFuelStockGroupedViewState
    extends ConsumerState<NonFuelStockGroupedView> {
  int selectedCategoryIndex = 0;
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final nonFuelStocksAsync = ref.watch(getNonFuelStockLevelsProvider(""));

    return nonFuelStocksAsync.when(
      data: (response) {
        final groupedData = response.nonFuelStockList;
        if (groupedData == null || groupedData.isEmpty) {
          return const Center(child: Text("No Data Found"));
        }

        final selectedCategory = groupedData[selectedCategoryIndex];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: groupedData.length,
                itemBuilder: (context, index) {
                  final isSelected = index == selectedCategoryIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategoryIndex = index;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Container(
                        padding: const EdgeInsets.only(top: 10),
                        margin: EdgeInsets.zero,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: isSelected
                                  ? Constant.BLACK_PRIMARY
                                  : Constant.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Text(
                          groupedData[index].category ?? "",
                          style: AppStyles.customTextStyle(
                            context,
                            isSelected
                                ? Constant.BLACK_PRIMARY
                                : Constant.BLACK_SECONDARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_18,
                          ).copyWith(
                            height: 1.0, // Tighter line height
                          ),
                          textAlign: TextAlign.center,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: selectedCategory.productType!.map((productType) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.5,
                        children: productType.product!.map((product) {
                          return NonFuelCard(
                            title: productType.productType ?? "",
                            subtitle: product.productName ?? "",
                            quantity: product.quantity ?? 0,
                            price:
                                "₹ ${product.price?.toStringAsFixed(0) ?? '0'}",
                            onEdit: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                useSafeArea: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(
                                          Constant.CONTAINER_SIZE_20)),
                                ),
                                builder: (BuildContext context) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                        bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom),
                                    child: AddStockLevelBottomSheet(
                                        selectedLeaveType: 'Fuel Stock',
                                        isEdit: true,
                                        nonFuelStock: product),
                                  );
                                },
                              );
                              // Handle edit logic
                            },
                            onRemove: () {
                              Utils.showCustomDialogueBox(
                                context: context,
                                title: "Confirm Deletion?",
                                message:
                                    "Are you sure you want to delete this? This action cannot be undone.",
                                onConfirm: () async {
                                  Utils.printLog("Delete button clicked");

                                  try {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    final params = {
                                      "id": product.id!,
                                      "fuelType": "Non-fuel"
                                    };
                                    Utils.printLog("Json Params $params");

                                    final responseData = await ref
                                        .read(deleteApiProvider(params).future);

                                    if (responseData != null) {
                                      String? message =
                                          responseData.message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error;

                                      Utils.printLog("Final Message: $message");

                                      if (message != null &&
                                          message.isNotEmpty) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          Utils.showToasts(message, context,
                                              ToastGravity.CENTER);
                                          ref.invalidate(
                                              getNonFuelStockLevelsProvider);
                                        });
                                      }

                                      if (mounted) {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                      // // ignore: use_build_context_synchronously
                                      // NavUtil.onBackPressed(context);
                                    } else {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }
                                  } catch (e) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    Utils.printLog(
                                        'Error in Deletion button onPressed: $e');
                                  }
                                },
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (err, stack) => Center(
        child: Text("Error: $err"),
      ),
    );
  }
}

class NonFuelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int quantity;
  final String price;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const NonFuelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.quantity,
    required this.price,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      quantity.toString(),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20,
                      ),
                    ),
                    Text(
                      price,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            top: 4,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, size: 18),
              onSelected: (String result) {
                if (result == 'edit') {
                  onEdit();
                } else if (result == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem<String>(
                  value: 'remove',
                  child: Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
>>>>>>> Stashed changes
    );
  }
}

class DottedBoxCaptureButton extends ConsumerStatefulWidget {
  const DottedBoxCaptureButton({super.key});

  @override
  ConsumerState<DottedBoxCaptureButton> createState() =>
      _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState
    extends ConsumerState<DottedBoxCaptureButton> {
  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "Please upload the invoice for this purchase",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
              textAlign: TextAlign.center,
            ),
            Text(
              "Supported formats: PDF maximum size 5MB",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w400, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  pickPdfFile(
                    context,
                  );
                },
                icon: SvgPicture.asset(ImageAndSvgUtils.UPLOAD_SVG),
                label: Text(
                  "Upload Invoice",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
            )
          ],
        ),
      ),
    );
  }

  void pickPdfFile(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      File pdfFile = File(result.files.single.path!);
      int fileSizeInBytes = pdfFile.lengthSync();
      double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      if (fileSizeInMB <= 5) {
        ref.read(selectedImageProvider.notifier).setImage(pdfFile);
      } else {
        Utils.showToasts(
            "File size should not exceed 5MB.",
            // ignore: use_build_context_synchronously
            context,
            ToastGravity.CENTER);
      }
    } else {
      // ignore: use_build_context_synchronously
      Utils.showToasts("No PDF file selected..", context, ToastGravity.CENTER);
    }
  }
}
