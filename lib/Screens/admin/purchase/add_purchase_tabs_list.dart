import 'package:efuelsoft/Screens/admin/purchase/add_fuel_purchase_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_non_fuel_purchase.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_non_fuel_purchase_invoice_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';
import 'package:flutter/foundation.dart';

enum PurchaseStockTab { fuel, nonFuel }

class PurchaseTabScreen extends ConsumerStatefulWidget {
  const PurchaseTabScreen(
      {super.key,
      required this.isEdit,
      required this.isSelected,
      this.fuelData,
      this.nonFuelData});

  final bool isEdit;
  final PurchaseStockTab isSelected;
  final ViewNonFuelPurchaseModel? nonFuelData;
  final ViewNonFuelPurchase? fuelData;

  @override
  ConsumerState<PurchaseTabScreen> createState() => _PurchaseTabScreenState();
}

class _PurchaseTabScreenState extends ConsumerState<PurchaseTabScreen> {
  PurchaseStockTab selectedTab = PurchaseStockTab.fuel;
  ViewNonFuelPurchaseModel? nonFuelEditData;

  Map<String, dynamic>? initialInvoiceData; // store initial state

  @override
  void initState() {
    super.initState();

    if (widget.isEdit) {
      selectedTab = widget.isSelected;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            if (selectedTab == PurchaseStockTab.nonFuel) {
              initialInvoiceData = ref.read(invoiceFormProvider).toJson();
              Utils.printLog(
                  "Initial Invoice Non-fuel Data: $initialInvoiceData");
            } else {
              initialInvoiceData = ref.read(invoiceProvider).toJson();
              Utils.printLog("Initial Invoice Fuel Data: $initialInvoiceData");
            }
          }
        });
      });
    }
  }

  /// ✅ Generic reusable validation
  bool _isInvoiceDataEntered(Map<String, dynamic> data, PurchaseStockTab type) {
    final fuelFields = [
      'vendorName',
      'invoiceNo',
      'invoiceDate',
      'deliveryDate',
      'roundOff',
    ];

    final nonFuelFields = [
      'vendorName',
      'invoiceNo',
      'invoiceDate',
      'deliveryDate',
      'grossAmount',
      'schemeDiscount',
      'taxableAmount',
      'cgst',
      'sgst',
      'netTotal',
      'roundOff',
    ];

    final fieldsToCheck =
        type == PurchaseStockTab.nonFuel ? nonFuelFields : fuelFields;

    for (final field in fieldsToCheck) {
      final value = data[field]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return true;
      }
    }

    // Invoice amount check (common for both Fuel & NonFuel)
    final invoiceAmount = data['invoiceAmount'];
    if (invoiceAmount != null && invoiceAmount.toString().trim().isNotEmpty) {
      if (double.tryParse(invoiceAmount.toString()) != 0.0) {
        return true;
      }
    }

    return false;
  }

  /// Checks if user changed anything (used for Edit mode)
  bool isEdited(Map<String, dynamic> current) {
    if (initialInvoiceData == null) return false; // not loaded yet
    return !mapEquals(initialInvoiceData, current);
  }

  Future<bool> _handleBackPress(BuildContext context) async {
    final jsonInvoiceData = selectedTab == PurchaseStockTab.nonFuel
        ? ref.watch(invoiceFormProvider).toJson()
        : ref.watch(invoiceProvider).toJson();

    Utils.printLog("Json Invoice Data: $jsonInvoiceData");

    final hasEnteredData = _isInvoiceDataEntered(jsonInvoiceData, selectedTab);

    if (!widget.isEdit && hasEnteredData) {
      // Add mode: user typed something → show confirmation
      await Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () => NavUtil.onBackPressed(context),
      );
    } else if (widget.isEdit && isEdited(jsonInvoiceData)) {
      // Edit mode: data actually changed → show confirmation
      await Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () => NavUtil.onBackPressed(context),
      );
    } else {
      NavUtil.onBackPressed(context);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _handleBackPress(context),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () => _handleBackPress(context),
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          title: widget.isEdit ? "Edit Purchase" : "Add Purchase",
          backgroundColor: Constant.WHITE_SECONDARY,
        ),
        body: SafeArea(
          child: Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              children: [
                if (!widget.isEdit) _buildTabSelector(),

                // Tab content
                Expanded(
                  child: selectedTab == PurchaseStockTab.fuel
                      ? FuelPurchaseScreen(
                          isEdit: widget.isEdit, fuelData: widget.fuelData)
                      : NonFuelPurchaseScreen(
                          isEdit: widget.isEdit,
                          nonFuelEditData: widget.nonFuelData),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Constant.TAB_COLOR,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: PurchaseStockTab.values.map((tab) {
          final isSelected = tab == selectedTab;
          final label = tab == PurchaseStockTab.fuel ? 'Fuel' : 'Non-fuel';

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: TextButton(
                onPressed: () {
                  ref.invalidate(selectedImageProvider);
                  ref.invalidate(fuelListProvider);
                  ref.invalidate(addedProductsProvider);
                  setState(() => selectedTab = tab);
                },
                style: TextButton.styleFrom(
                  backgroundColor:
                      isSelected ? Constant.GREEN_PRIMARY : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Text(
                  label,
                  style: AppStyles.customTextStyle(
                    context,
                    isSelected
                        ? Constant.WHITE_PRIMARY
                        : Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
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
