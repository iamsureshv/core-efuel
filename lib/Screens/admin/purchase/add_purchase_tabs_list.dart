import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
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
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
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

  @override
  ConsumerState<PurchaseTabScreen> createState() => _PurchaseTabScreenState();
}

class _PurchaseTabScreenState extends ConsumerState<PurchaseTabScreen> {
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
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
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
                                ref.invalidate(fuelListProvider);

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
            ],
          ),
        ),
      ),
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
