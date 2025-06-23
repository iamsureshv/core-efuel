import 'package:efuelsoft/Screens/setup/admin_approvals_screem.dart';
import 'package:efuelsoft/Screens/setup/dealer_margin_screen.dart';
import 'package:efuelsoft/Screens/setup/fuel_storage_capacity.dart';
import 'package:efuelsoft/Screens/setup/fuel_types.dart';
import 'package:efuelsoft/Screens/setup/non_fuel_type_stock.dart';
import 'package:efuelsoft/Screens/setup/operation_time_screen.dart';
import 'package:efuelsoft/Screens/setup/petrol_pump_details.dart';
import 'package:efuelsoft/Screens/setup/preview_screen.dart';
import 'package:efuelsoft/Screens/setup/price_details.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/approval_transaction_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/dealerMargin_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuelPrice_model.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_storage_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/nonFuel_StockDetails_Provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/shift_time_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

final expandedIndexProvider = StateProvider<int?>((ref) => null);

class InitialSetupScreen extends ConsumerStatefulWidget {
  const InitialSetupScreen({super.key});

  @override
  ConsumerState<InitialSetupScreen> createState() => _InitialSetupScreenState();
}

class _InitialSetupScreenState extends ConsumerState<InitialSetupScreen>
    with TickerProviderStateMixin {
  final GlobalKey<FormState> _pumpFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _fuelTypesFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _nonfuelTypesFormKey = GlobalKey<FormState>();

  final List<String> titles = [
    'Pump Details',
    'Fuel Types',
    'Non-fuel Products',
    'Fuel Storage and Capacity',
    'Non-fuel Stock',
    'Operational Hours',
    'Fuel Price',
    'Dealer Margin',
    'Admin Approvals',
    'Transaction',
  ];

  List<int> invalidSteps = [];

  Widget getExpandedContent(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(intialsetupindex);
      ref.read(intialsetupindex.notifier).state = index;
    });
    switch (index) {
      case 0:
        return PetrolpumpDetails(formKey: _pumpFormKey);
      case 1:
        return FuelTypes(formKey: _fuelTypesFormKey, index: 1);
      case 2:
        return FuelTypes(formKey: _nonfuelTypesFormKey, index: 2);
      case 3:
        return FuelStorageCapacitySection();
      case 4:
        return NonFuelStockForm();
      case 5:
        return OperationalHoursPage();
      case 6:
        return FuelPriceScreen();
      case 7:
        return DealerMarginScreen();
      case 8:
        return const AdminApprovalsScreen();
      case 9:
        return const AdminApprovalsScreen();
      default:
        return const Text("No content available.");
    }
  }

  bool validateAllSteps(BuildContext context) {
    invalidSteps.clear();

    final isPetrolPumpValid =
        ref.read(pumpDetailsProvider.notifier).validateAllFields();

    final fuelState = ref.read(fuelSelectionProvider);
    final fuelStorageState = ref.read(fuelTankProvider);
    final nonFuelStockItems = ref.read(nonFuelStockProvider);
    final fuelPriceList = ref.read(fuelPriceProvider);

    bool isValid = true;

    Utils.printLog("Is Petrol Pump $isPetrolPumpValid");

    // if (!isPetrolPumpValid) {
    //   invalidSteps.add(0);
    //   isValid = false;
    // }

    // final hasFuelData = fuelState.selectedFuelItems.isNotEmpty ||
    //     fuelState.customFuelOthers.isNotEmpty;
    // if (!hasFuelData) {
    //   invalidSteps.add(1);
    //   isValid = false;
    // }

    // final hasNonFuelData = fuelState.selectedNonFuelItems.isNotEmpty ||
    //     fuelState.customNonFuelOthers.isNotEmpty;
    // if (!hasNonFuelData) {
    //   invalidSteps.add(2);
    //   isValid = false;
    // }

    // final validFuelStorage = fuelStorageState.any((tank) =>
    //     tank.fuelType != null &&
    //     tank.tankNo.trim().isNotEmpty &&
    //     tank.tankCapacity.trim().isNotEmpty &&
    //     tank.availableFuel.trim().isNotEmpty);
    // if (!validFuelStorage) {
    //   invalidSteps.add(3);
    //   isValid = false;
    // }

    // final validNonFuelStock = nonFuelStockItems.any((item) =>
    //     item.selectedCategory != null &&
    //     item.selectedBrand != null &&
    //     item.productType.trim().isNotEmpty &&
    //     item.stockQuantity.trim().isNotEmpty &&
    //     item.price.trim().isNotEmpty &&
    //     item.expirationDate != null);
    // if (!validNonFuelStock) {
    //   invalidSteps.add(4);
    //   isValid = false;
    // }

    // final validFuelPrice = fuelPriceList.any((entry) =>
    //     entry.fuelType != null &&
    //     entry.fuelType!.trim().isNotEmpty &&
    //     entry.price.trim().isNotEmpty);
    // if (!validFuelPrice) {
    //   invalidSteps.add(6);
    //   isValid = false;
    // }

    // if (!isValid) {
    //   Utils.showToast("Please complete all required steps before submitting.");
    // }

    setState(() {}); // Trigger UI update
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    final expandedIndex = ref.watch(expandedIndexProvider);
    final pumpDetails = ref.watch(pumpDetailsProvider);

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.WHITE_SECONDARY,
        title: Text(
          'Initial Setup',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        centerTitle: true,
        backgroundColor: Constant.WHITE_SECONDARY,
        elevation: 0,
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    "Complete your initial setup to start managing your fuel station.",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ),

                /// Setup Steps
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: titles.length,
                  itemBuilder: (context, index) {
                    final isExpanded = expandedIndex == index;
                    final isInvalid = invalidSteps.contains(index);

                    return Column(
                      children: [
                        ListTile(
                          onTap: () async {
                            // bool isValid = true;
                            // invalidSteps.clear();

                            // if (index > 0) {
                            //   isValid = pumpDetails.pumpName.isNotEmpty;
                            //   if (!isValid) invalidSteps.add(0);
                            // }

                            // if (index > 1 && isValid) {
                            //   final fuelState = ref.read(fuelSelectionProvider);
                            //   final hasFuelData =
                            //       fuelState.selectedFuelItems.isNotEmpty ||
                            //           fuelState.customFuelOthers.isNotEmpty;
                            //   isValid = hasFuelData;
                            //   if (!isValid) invalidSteps.add(1);
                            // }

                            // if (index > 2 && isValid) {
                            //   final fuelState = ref.read(fuelSelectionProvider);
                            //   final hasFuelData =
                            //       fuelState.selectedNonFuelItems.isNotEmpty ||
                            //           fuelState.customNonFuelOthers.isNotEmpty;
                            //   isValid = hasFuelData;
                            //   if (!isValid) invalidSteps.add(2);
                            // }

                            // if (index > 3 && isValid) {
                            //   final fuelStorageState =
                            //       ref.read(fuelTankProvider);
                            //   isValid = fuelStorageState.any((tank) =>
                            //       tank.fuelType != null &&
                            //       tank.tankNo.trim().isNotEmpty &&
                            //       tank.tankCapacity.trim().isNotEmpty &&
                            //       tank.availableFuel.trim().isNotEmpty);
                            //   if (!isValid) invalidSteps.add(3);
                            //   // if(index>4)
                            // }
                            // if (index > 4 && isValid) {
                            //   final nonFuelStockItems =
                            //       ref.read(nonFuelStockProvider);
                            //   isValid = nonFuelStockItems.any((item) =>
                            //       item.selectedCategory != null &&
                            //       item.selectedBrand != null &&
                            //       item.productType.trim().isNotEmpty &&
                            //       item.stockQuantity.trim().isNotEmpty &&
                            //       item.price.trim().isNotEmpty &&
                            //       item.expirationDate != null);
                            //   if (!isValid) invalidSteps.add(4);
                            //   // if(index>4)
                            // }

                            // if (index > 6 && isValid) {
                            //   final fuelPriceList = ref.read(fuelPriceProvider);

                            //   isValid = fuelPriceList.any((entry) =>
                            //       entry.fuelType != null &&
                            //       entry.fuelType!.trim().isNotEmpty &&
                            //       entry.price.trim().isNotEmpty);

                            //   if (!isValid) invalidSteps.add(6);
                            //   // if(index>4)
                            // }

                            // if (!isValid) {
                            //   setState(() {});
                            //   Utils.showToast(
                            //       "Please complete previous steps before proceeding");
                            //   return;
                            // }

                            setState(() {
                              ref.read(expandedIndexProvider.notifier).state =
                                  isExpanded ? null : index;
                            });
                          },
                          title: Text(
                            '${index + 1}. ${titles[index]}',
                            style: AppStyles.customTextStyle(
                              context,
                              invalidSteps.contains(index)
                                  ? Colors.red
                                  : Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                          trailing: Icon(isExpanded ? Icons.remove : Icons.add),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: ClipRect(
                            child: isExpanded
                                ? Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: getExpandedContent(index),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (!validateAllSteps(context)) return;

              final fuelState = ref.read(fuelSelectionProvider);

              final body = {
                "request": {
                  "petrolPumpName": pumpDetails.pumpName ?? "",
                  "OMC": pumpDetails.omc ?? "",
                  "longitude": 77.5946 ?? "",
                  "latitude": 12.9719 ?? "",
                  "address": pumpDetails.address ?? "",
                  "state": pumpDetails.state ?? "",
                  "city": pumpDetails.city ?? "",
                  "zipCode": pumpDetails.zipCode ?? "",
                  "companyEmail": pumpDetails.email ?? "",
                  "userId": 7,
                },
              };

              Utils.printLog("Submitting JSON data: $body");

              NavUtil.navigateToPushScreen(
                  context, InitialSetupPreviewScreen());
            },
            child: Text(
              "Continue",
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
