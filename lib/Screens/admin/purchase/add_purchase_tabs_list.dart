import 'package:efuelsoft/Screens/admin/purchase/add_fuel_purchase_screen.dart';
import 'package:efuelsoft/Screens/admin/purchase/add_non_fuel_purchase.dart';
import 'package:efuelsoft/Screens/admin/purchase/purchase_list_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_non_fuel_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/invoice_provider.dart';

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
      if (widget.isSelected == PurchaseStockTab.fuel) {
      } else {
        nonFuelEditData = widget.nonFuelData;
      }
    }
  }

  bool isInvoiceDataEntered(Map<String, dynamic> data) {
    return (data['vendorName']?.toString().trim().isNotEmpty ?? false) ||
        (data['invoiceDate']?.toString().trim().isNotEmpty ?? false) ||
        (data['deliveryDate']?.toString().trim().isNotEmpty ?? false) ||
        (data['invoiceNo']?.toString().trim().isNotEmpty ?? false) ||
        (data['roundOff']?.toString().trim().isNotEmpty ?? false) ||
        ((data['invoiceAmount'] ?? 0) != 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final jsonInvoiceData = ref.read(invoiceProvider).toJson();
    Utils.printLog("Json Invoice Data: $jsonInvoiceData");
    final hasEnteredData = isInvoiceDataEntered(jsonInvoiceData);

    return WillPopScope(
      onWillPop: () async {
        if (hasEnteredData) {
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
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () => {
              if (hasEnteredData)
                {
                  Utils.showCustomDialogueBox(
                    context: context,
                    title: StringsUtil.UNDO_HEADER,
                    message: StringsUtil.UNDO_MESSAGE,
                    onConfirm: () => NavUtil.onBackPressed(context),
                  ),
                }
              else
                {
                  NavUtil.onBackPressed(context),
                }
            },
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

                              setState(
                                  () => selectedTab = PurchaseStockTab.fuel);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedTab == PurchaseStockTab.fuel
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
                                selectedTab == PurchaseStockTab.fuel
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

                              setState(
                                  () => selectedTab = PurchaseStockTab.nonFuel);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  selectedTab == PurchaseStockTab.nonFuel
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
                                selectedTab == PurchaseStockTab.nonFuel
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