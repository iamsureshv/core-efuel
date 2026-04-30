// import 'package:efuelsoft/common/app_imports.dart';

// final expandedIndexProvider = StateProvider<int?>((ref) => null);

// class InitialSetupScreen extends ConsumerStatefulWidget {
//   const InitialSetupScreen({super.key});

//   @override
//   ConsumerState<InitialSetupScreen> createState() => _InitialSetupScreenState();
// }

// class _InitialSetupScreenState extends ConsumerState<InitialSetupScreen>
//     with TickerProviderStateMixin {
//   final GlobalKey<FormState> _pumpFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> _fuelTypesFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> _nonfuelTypesFormKey = GlobalKey<FormState>();
//   bool _isLoading = false;
//   final List<String> titles = [
//     'Pump Details',
//     'Fuel Types',
//     'Non-fuel Products',
//     'Fuel Storage and Capacity',
//     'Non-fuel Stock',
//     'Operational Hours',
//     'Fuel Price',
//     'Sales Margin',
//     'Admin Approvals',
//     'Transaction',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   fetchLoginUserDetails() async {
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     ref.read(dropdownProvider.notifier).fetchDropdownData(pumpId);

//     setState(() {});
//   }

//   List<int> invalidSteps = [];

//   Widget getExpandedContent(int index) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.invalidate(intialsetupindex);
//       ref.read(intialsetupindex.notifier).state = index;
//     });
//     switch (index) {
//       case 0:
//         return PetrolpumpDetails(formKey: _pumpFormKey);
//       case 1:
//         return InitialFuelTypes(formKey: _fuelTypesFormKey, index: 1);
//       case 2:
//         return InitialFuelTypes(formKey: _nonfuelTypesFormKey, index: 2);
//       case 3:
//         return const FuelStorageCapacitySection();
//       case 4:
//         return const NonFuelStockForm();
//       case 5:
//         return const OperationalHoursPage();
//       case 6:
//         return const FuelPriceScreen();
//       case 7:
//         return const DealerMarginScreen();
//       case 8:
//         return const AdminApprovalsScreen();
//       case 9:
//         return const AdminApprovalsScreen();
//       default:
//         return const Text("No content available.");
//     }
//   }

//   bool validateAllSteps(BuildContext context) {
//     invalidSteps.clear();

//     final isPetrolPumpValid =
//         ref.read(pumpDetailsProvider.notifier).validateAllFields();

//     final fuelState = ref.read(fuelSelectionProvider);
//     final fuelStorageState = ref.read(fuelTankProvider);
//     final nonFuelStockItems = ref.read(nonFuelStockProvider);

//     bool isValid = true;

//     if (!isPetrolPumpValid) {
//       invalidSteps.add(0);
//       isValid = false;
//     }

//     final hasFuelData = fuelState.selectedFuelItems.isNotEmpty ||
//         fuelState.customFuelOthers.isNotEmpty;
//     if (!hasFuelData) {
//       invalidSteps.add(1);
//       isValid = false;
//     }

//     final hasNonFuelData = fuelState.selectedNonFuelItems.isNotEmpty ||
//         fuelState.customNonFuelOthers.isNotEmpty;
//     if (!hasNonFuelData) {
//       invalidSteps.add(2);
//       isValid = false;
//     }

//     final validFuelStorage = fuelStorageState.any((tank) =>
//         tank.fuelType != null &&
//         tank.tankNo.trim().isNotEmpty &&
//         tank.tankCapacity.trim().isNotEmpty &&
//         tank.availableFuel.trim().isNotEmpty);
//     if (!validFuelStorage) {
//       invalidSteps.add(3);
//       isValid = false;
//     }

//     final validNonFuelStock = nonFuelStockItems.any((item) =>
//         item.selectedCategory != null &&
//         item.selectedBrand != null &&
//         item.productType.trim().isNotEmpty &&
//         item.stockQuantity.trim().isNotEmpty &&
//         item.price.trim().isNotEmpty);
//     if (!validNonFuelStock) {
//       invalidSteps.add(4);
//       isValid = false;
//     }

//     final fuelPriceState = ref.read(fuelPriceProvider);
//     final validFuelPrice = ref.read(fuelPriceProvider.notifier).validateAll();
//     final enteredFuelPriceCount = fuelPriceState
//         .where((model) => model.price.text.trim().isNotEmpty)
//         .length;
//     Utils.printLog(" validFuelPrice ::;:;;;;;;;;;;;;;;; $validFuelPrice");
//     Utils.printLog(
//         " validFuelPrice ::;:;;;;;;;;;;;;;;; $enteredFuelPriceCount");
//     if (!validFuelPrice || enteredFuelPriceCount < 1) {
//       invalidSteps.add(6);
//       isValid = false;
//     }

//     final dealerMargins = ref.read(dealerMarginProvider);

// // Check if all margins are valid
//     final validDealerMargin = dealerMargins.margins.values.every(
//       (margin) => margin.trim().isNotEmpty,
//     );

//     // final validDealerMargin =
//     //     ref.read(dealerMarginProvider.notifier).validateAll();
//     if (!validDealerMargin || enteredFuelPriceCount < 1) {
//       invalidSteps.add(7);
//       isValid = false;
//     }

//     final transactions = ref.read(approvalProvider);
//     final hasTransactions = transactions.selectedTransaction.isNotEmpty;
//     final hasApprovals = transactions.selectedApproval.isNotEmpty;
//     if (!hasApprovals) {
//       invalidSteps.add(8);
//       isValid = false;
//     }
//     if (!hasTransactions) {
//       invalidSteps.add(9);
//       isValid = false;
//     }

//     if (!isValid) {
//       Utils.showToasts(StringsUtil.PLEASE_COMPLETE_ALL_BEFORE_SUBMISSION,
//           context, ToastGravity.CENTER);
//     }

//     setState(() {});
//     return isValid;
//   }

//   void _submitUpdate() async {
//     setState(() => _isLoading = true);

//     try {
//       final params = {'partUrl': NetworkUrl.logoutApiUrl};

//       final response = await ref.read(postApiThroughUrlProvider(params).future);

//       final message = response.message?.isNotEmpty == true
//           ? response.message
//           : response.error;

//       if (message?.isNotEmpty == true) {
//         // ignore: use_build_context_synchronously
//         Utils.showToasts(message!, context, ToastGravity.CENTER);

//         if (mounted) {
//           setState(() => _isLoading = false);
//           NavUtil.clearAndNavigateTo(context, const LoginScreen());
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final expandedIndex = ref.watch(expandedIndexProvider);
//     final pumpDetails = ref.watch(pumpDetailsProvider);
//     final fuelPriceState = ref.read(fuelPriceProvider);
//     Utils.printLog(" fuelPriceState :::: $fuelPriceState");
//     return WillPopScope(
//       onWillPop: () async {
//         Utils.showExitConfirmationDialog(context);
//         return true;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           surfaceTintColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             StringsUtil.INTIAL_SETUP,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           actions: [
//             IconButton(
//               // onPressed: onPressed,
//               onPressed: () {
//                 Utils.showCustomDialogueBox(
//                   context: context,
//                   title: StringsUtil.CONFIRM_LOG_OUT_TITLE,
//                   message: StringsUtil.ARE_YOU_SURE_LOGOUT_SUB_TITLE,
//                   onConfirm: _submitUpdate,
//                 );
//               },
//               icon: const Icon(Icons.logout, color: Constant.GREEN_PRIMARY),
//             )
//           ],
//           centerTitle: true,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           elevation: 0,
//           automaticallyImplyLeading: false,
//         ),
//         backgroundColor: Constant.WHITE_SECONDARY,
//         body: SafeArea(
//           child: Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Padding(
//                   padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
//                   child: Column(
//                     children: [
//                       Padding(
//                         padding: EdgeInsets.symmetric(
//                             horizontal: Constant.CONTAINER_SIZE_14,
//                             vertical: Constant.SIZE_08),
//                         child: Text(
//                           StringsUtil.COMPLETE_YOUR_INTIAL_SETUP_TO_START_TEXT,
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_500,
//                             Constant.CONTAINER_SIZE_18,
//                           ),
//                         ),
//                       ),

//                       /// Setup Steps
//                       ListView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: titles.length,
//                         itemBuilder: (context, index) {
//                           final isExpanded = expandedIndex == index;
//                           final isInvalid = invalidSteps.contains(index);

//                           return Column(
//                             children: [
//                               ListTile(
//                                 onTap: () async {
//                                   bool isValid = true;
//                                   invalidSteps.clear();

//                                   if (index > 0) {
//                                     isValid = pumpDetails.pumpName.isNotEmpty;
//                                     if (!isValid) invalidSteps.add(0);
//                                   }

//                                   if (index > 1 && isValid) {
//                                     final fuelState =
//                                         ref.read(fuelSelectionProvider);
//                                     final hasFuelData = fuelState
//                                             .selectedFuelItems.isNotEmpty ||
//                                         fuelState.customFuelOthers.isNotEmpty;
//                                     isValid = hasFuelData;
//                                     if (!isValid) invalidSteps.add(1);
//                                   }

//                                   if (index > 2 && isValid) {
//                                     final fuelState =
//                                         ref.read(fuelSelectionProvider);
//                                     final hasFuelData = fuelState
//                                             .selectedNonFuelItems.isNotEmpty ||
//                                         fuelState
//                                             .customNonFuelOthers.isNotEmpty;
//                                     isValid = hasFuelData;
//                                     if (!isValid) invalidSteps.add(2);
//                                   }

//                                   if (index > 3 && isValid) {
//                                     final fuelStorageState =
//                                         ref.read(fuelTankProvider);
//                                     isValid = fuelStorageState.any((tank) =>
//                                         tank.fuelType != null &&
//                                         tank.tankNo.trim().isNotEmpty &&
//                                         tank.tankCapacity.trim().isNotEmpty &&
//                                         tank.availableFuel.trim().isNotEmpty);
//                                     if (!isValid) invalidSteps.add(3);
//                                     // if(index>4)
//                                   }
//                                   if (index > 4 && isValid) {
//                                     final nonFuelStockItems =
//                                         ref.read(nonFuelStockProvider);
//                                     isValid = nonFuelStockItems.any((item) =>
//                                         item.selectedCategory != null &&
//                                         item.selectedBrand != null &&
//                                         item.productType.trim().isNotEmpty &&
//                                         item.stockQuantity.trim().isNotEmpty &&
//                                         item.price.trim().isNotEmpty);
//                                     if (!isValid) invalidSteps.add(4);
//                                   }

//                                   final fuelPriceState =
//                                       ref.read(fuelPriceProvider);
//                                   final validFuelPrice = ref
//                                       .read(fuelPriceProvider.notifier)
//                                       .validateAll();
//                                   final enteredFuelPriceCount = fuelPriceState
//                                       .where((model) =>
//                                           model.price.text.trim().isNotEmpty)
//                                       .length;
//                                   Utils.printLog(
//                                       " validFuelPrice ::;:;;;;;;;;;;;;;;; $validFuelPrice");
//                                   Utils.printLog(
//                                       " validFuelPrice ::;:;;;;;;;;;;;;;;; $enteredFuelPriceCount");

//                                   if (index > 6 && (isValid)) {
//                                     bool validation = true;
//                                     if (!validFuelPrice ||
//                                         enteredFuelPriceCount < 1) {
//                                       validation = false;
//                                     } else {
//                                       validation = true;
//                                     }
//                                     isValid = validation;
//                                     if (!isValid) invalidSteps.add(6);
//                                   }

//                                   if (index > 7 && isValid) {
//                                     final dealerMargins =
//                                         ref.read(dealerMarginProvider);

// // Check if all margins are valid
//                                     final validDealerMargin =
//                                         dealerMargins.margins.values.every(
//                                       (margin) => margin.trim().isNotEmpty,
//                                     );
//                                     bool validation = true;
//                                     if (!validDealerMargin ||
//                                         enteredFuelPriceCount < 1) {
//                                       validation = false;
//                                     } else {
//                                       validation = true;
//                                     }
//                                     isValid = validation;
//                                     if (!isValid) invalidSteps.add(7);
//                                   }

//                                   if (index > 8 && isValid) {
//                                     final transactions =
//                                         ref.read(approvalProvider);
//                                     // final hasTransactions = transactions
//                                     //     .selectedTransaction.isNotEmpty;
//                                     isValid = transactions
//                                         .selectedApproval.isNotEmpty;

//                                     //   isValid = transactions
//                                     // .selectedTransaction.isNotEmpty;

//                                     if (!isValid) invalidSteps.add(8);
//                                     // if (!hasTransactions) {
//                                     //   invalidSteps.add(8);
//                                     //   isValid = false;
//                                     // }
//                                   }

//                                   if (!isValid) {
//                                     setState(() {});
//                                     Utils.showToasts(
//                                         StringsUtil
//                                             .PLEASE_COMPLETE_BEFORE_SETPS,
//                                         context,
//                                         ToastGravity.CENTER);
//                                     return;
//                                   }

//                                   setState(() {
//                                     ref
//                                         .read(expandedIndexProvider.notifier)
//                                         .state = isExpanded ? null : index;
//                                   });
//                                 },
//                                 title: Text(
//                                   '${index + 1}. ${titles[index]}',
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     invalidSteps.contains(index)
//                                         ? Colors.red
//                                         : Constant.BLACK_PRIMARY,
//                                     Constant.FONT_WEIGHT_600,
//                                     Constant.CONTAINER_SIZE_20,
//                                   ),
//                                 ),
//                                 trailing:
//                                     Icon(isExpanded ? Icons.remove : Icons.add),
//                               ),
//                               AnimatedSize(
//                                 duration: const Duration(milliseconds: 300),
//                                 curve: Curves.easeInOut,
//                                 child: ClipRect(
//                                   child: isExpanded
//                                       ? Container(
//                                           margin: EdgeInsets.symmetric(
//                                             vertical:
//                                                 Constant.CONTAINER_SIZE_16,
//                                           ),
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Constant.CONTAINER_SIZE_12),
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius:
//                                                 BorderRadius.circular(8),
//                                           ),
//                                           child: getExpandedContent(index),
//                                         )
//                                       : const SizedBox.shrink(),
//                                 ),
//                               ),
//                               if (index != titles.length - 1)
//                                 Divider(
//                                   height: 1,
//                                   thickness: 1,
//                                   color: Constant.GREYISH_BLUE,
//                                   indent: Constant.CONTAINER_SIZE_16,
//                                   endIndent: Constant.CONTAINER_SIZE_16,
//                                 ),
//                             ],
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               if (_isLoading) const Center(child: ColorLoader3())
//             ],
//           ),
//         ),
//         bottomNavigationBar: Padding(
//           padding: EdgeInsets.symmetric(
//             horizontal: Constant.SIZE_08,
//             vertical: Constant.SIZE_05,
//           ),
//           child: SizedBox(
//             width: double.infinity,
//             height: Constant.CONTAINER_SIZE_50,
//             child: ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Constant.GREEN_PRIMARY,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               onPressed: () async {
//                 if (!validateAllSteps(context)) return;

//                 NavUtil.navigateToPushScreen(
//                     context, const InitialSetupPreviewScreen());
//               },
//               child: Text(
//                 StringsUtil.CONTINUE_LABEL,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.WHITE_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



// ─────────────────────────────────────────────────────────────────────────────
// FILE 2: initial_setup_screen.dart  (full updated file)
// ─────────────────────────────────────────────────────────────────────────────

import 'package:efuelsoft/Screens/setup/closing_balance_screen.dart';
import 'package:efuelsoft/common/app_imports.dart';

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
  bool _isLoading = false;

  // ── Step 11 added ──────────────────────────────────────────────────────────
  final List<String> titles = [
    'Pump Details',
    'Fuel Types',
    'Non-fuel Products',
    'Fuel Storage and Capacity',
    'Non-fuel Stock',
    'Operational Hours',
    'Fuel Price',
    'Sales Margin',
    'Admin Approvals',
    'Transaction',
    'Closing Balance',   // index 10
  ];

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    ref.read(dropdownProvider.notifier).fetchDropdownData(pumpId);
    setState(() {});
  }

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
        return InitialFuelTypes(formKey: _fuelTypesFormKey, index: 1);
      case 2:
        return InitialFuelTypes(formKey: _nonfuelTypesFormKey, index: 2);
      case 3:
        return const FuelStorageCapacitySection();
      case 4:
        return const NonFuelStockForm();
      case 5:
        return const OperationalHoursPage();
      case 6:
        return const FuelPriceScreen();
      case 7:
        return const DealerMarginScreen();
      case 8:
        return const AdminApprovalsScreen();
      case 9:
        return const AdminApprovalsScreen();
      case 10:                                    // ← NEW
        return const ClosingBalanceScreen();
      default:
        return const Text("No content available.");
    }
  }

  bool validateAllSteps(BuildContext context) {
    invalidSteps.clear();

    final isPetrolPumpValid =
        ref.read(pumpDetailsProvider.notifier).validateAllFields();

    final fuelState        = ref.read(fuelSelectionProvider);
    final fuelStorageState = ref.read(fuelTankProvider);
    final nonFuelStockItems = ref.read(nonFuelStockProvider);

    bool isValid = true;

    if (!isPetrolPumpValid) {
      invalidSteps.add(0);
      isValid = false;
    }

    final hasFuelData = fuelState.selectedFuelItems.isNotEmpty ||
        fuelState.customFuelOthers.isNotEmpty;
    if (!hasFuelData) {
      invalidSteps.add(1);
      isValid = false;
    }

    final hasNonFuelData = fuelState.selectedNonFuelItems.isNotEmpty ||
        fuelState.customNonFuelOthers.isNotEmpty;
    if (!hasNonFuelData) {
      invalidSteps.add(2);
      isValid = false;
    }

    final validFuelStorage = fuelStorageState.any((tank) =>
        tank.fuelType != null &&
        tank.tankNo.trim().isNotEmpty &&
        tank.tankCapacity.trim().isNotEmpty &&
        tank.availableFuel.trim().isNotEmpty);
    if (!validFuelStorage) {
      invalidSteps.add(3);
      isValid = false;
    }

    final validNonFuelStock = nonFuelStockItems.any((item) =>
        item.selectedCategory != null &&
        item.selectedBrand != null &&
        item.productType.trim().isNotEmpty &&
        item.stockQuantity.trim().isNotEmpty &&
        item.price.trim().isNotEmpty);
    if (!validNonFuelStock) {
      invalidSteps.add(4);
      isValid = false;
    }

    final fuelPriceState = ref.read(fuelPriceProvider);
    final validFuelPrice =
        ref.read(fuelPriceProvider.notifier).validateAll();
    final enteredFuelPriceCount = fuelPriceState
        .where((model) => model.price.text.trim().isNotEmpty)
        .length;
    if (!validFuelPrice || enteredFuelPriceCount < 1) {
      invalidSteps.add(6);
      isValid = false;
    }

    final dealerMargins = ref.read(dealerMarginProvider);
    final validDealerMargin = dealerMargins.margins.values
        .every((margin) => margin.trim().isNotEmpty);
    if (!validDealerMargin || enteredFuelPriceCount < 1) {
      invalidSteps.add(7);
      isValid = false;
    }

    final transactions = ref.read(approvalProvider);
    if (!transactions.selectedApproval.isNotEmpty) {
      invalidSteps.add(8);
      isValid = false;
    }
    if (!transactions.selectedTransaction.isNotEmpty) {
      invalidSteps.add(9);
      isValid = false;
    }

    // ── Validate Closing Balance (step 10) ────────────────────────────────────
    final closingBalance = ref.read(closingBalanceProvider).trim();
    final parsedBalance  = double.tryParse(closingBalance);
    if (closingBalance.isEmpty || parsedBalance == null) {
      invalidSteps.add(10);
      isValid = false;
    }

    if (!isValid) {
      Utils.showToasts(
        StringsUtil.PLEASE_COMPLETE_ALL_BEFORE_SUBMISSION,
        context,
        ToastGravity.CENTER,
      );
    }

    setState(() {});
    return isValid;
  }

  void _submitUpdate() async {
    setState(() => _isLoading = true);

    try {
      final params = {'partUrl': NetworkUrl.logoutApiUrl};

      final response =
          await ref.read(postApiThroughUrlProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message?.isNotEmpty == true) {
        // ignore: use_build_context_synchronously
        Utils.showToasts(message!, context, ToastGravity.CENTER);

        if (mounted) {
          setState(() => _isLoading = false);
          NavUtil.clearAndNavigateTo(context, const LoginScreen());
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final expandedIndex = ref.watch(expandedIndexProvider);
    final pumpDetails   = ref.watch(pumpDetailsProvider);
    final fuelPriceState = ref.read(fuelPriceProvider);
    Utils.printLog(" fuelPriceState :::: $fuelPriceState");

    return WillPopScope(
      onWillPop: () async {
        Utils.showExitConfirmationDialog(context);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.WHITE_SECONDARY,
          title: Text(
            StringsUtil.INTIAL_SETUP,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                Utils.showCustomDialogueBox(
                  context: context,
                  title: StringsUtil.CONFIRM_LOG_OUT_TITLE,
                  message: StringsUtil.ARE_YOU_SURE_LOGOUT_SUB_TITLE,
                  onConfirm: _submitUpdate,
                );
              },
              icon: const Icon(Icons.logout, color: Constant.GREEN_PRIMARY),
            )
          ],
          centerTitle: true,
          backgroundColor: Constant.WHITE_SECONDARY,
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding:
                      EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Constant.CONTAINER_SIZE_14,
                          vertical: Constant.SIZE_08,
                        ),
                        child: Text(
                          StringsUtil
                              .COMPLETE_YOUR_INTIAL_SETUP_TO_START_TEXT,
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
                          final isInvalid  = invalidSteps.contains(index);

                          return Column(
                            children: [
                              ListTile(
                                onTap: () async {
                                  bool isValid = true;
                                  invalidSteps.clear();

                                  if (index > 0) {
                                    isValid = pumpDetails.pumpName.isNotEmpty;
                                    if (!isValid) invalidSteps.add(0);
                                  }

                                  if (index > 1 && isValid) {
                                    final fuelState =
                                        ref.read(fuelSelectionProvider);
                                    final hasFuelData =
                                        fuelState.selectedFuelItems
                                                .isNotEmpty ||
                                            fuelState.customFuelOthers
                                                .isNotEmpty;
                                    isValid = hasFuelData;
                                    if (!isValid) invalidSteps.add(1);
                                  }

                                  if (index > 2 && isValid) {
                                    final fuelState =
                                        ref.read(fuelSelectionProvider);
                                    final hasFuelData =
                                        fuelState.selectedNonFuelItems
                                                .isNotEmpty ||
                                            fuelState.customNonFuelOthers
                                                .isNotEmpty;
                                    isValid = hasFuelData;
                                    if (!isValid) invalidSteps.add(2);
                                  }

                                  if (index > 3 && isValid) {
                                    final fuelStorageState =
                                        ref.read(fuelTankProvider);
                                    isValid = fuelStorageState.any((tank) =>
                                        tank.fuelType != null &&
                                        tank.tankNo.trim().isNotEmpty &&
                                        tank.tankCapacity.trim().isNotEmpty &&
                                        tank.availableFuel.trim().isNotEmpty);
                                    if (!isValid) invalidSteps.add(3);
                                  }

                                  if (index > 4 && isValid) {
                                    final nonFuelStockItems =
                                        ref.read(nonFuelStockProvider);
                                    isValid = nonFuelStockItems.any((item) =>
                                        item.selectedCategory != null &&
                                        item.selectedBrand != null &&
                                        item.productType.trim().isNotEmpty &&
                                        item.stockQuantity.trim().isNotEmpty &&
                                        item.price.trim().isNotEmpty);
                                    if (!isValid) invalidSteps.add(4);
                                  }

                                  final fuelPriceState2 =
                                      ref.read(fuelPriceProvider);
                                  final validFuelPrice = ref
                                      .read(fuelPriceProvider.notifier)
                                      .validateAll();
                                  final enteredFuelPriceCount =
                                      fuelPriceState2
                                          .where((model) => model
                                              .price.text.trim().isNotEmpty)
                                          .length;

                                  if (index > 6 && isValid) {
                                    isValid = validFuelPrice &&
                                        enteredFuelPriceCount >= 1;
                                    if (!isValid) invalidSteps.add(6);
                                  }

                                  if (index > 7 && isValid) {
                                    final dealerMargins =
                                        ref.read(dealerMarginProvider);
                                    final validDealerMargin =
                                        dealerMargins.margins.values.every(
                                      (margin) => margin.trim().isNotEmpty,
                                    );
                                    isValid = validDealerMargin &&
                                        enteredFuelPriceCount >= 1;
                                    if (!isValid) invalidSteps.add(7);
                                  }

                                  if (index > 8 && isValid) {
                                    final transactions =
                                        ref.read(approvalProvider);
                                    isValid = transactions
                                        .selectedApproval.isNotEmpty;
                                    if (!isValid) invalidSteps.add(8);
                                  }

                                  // ── Guard for Closing Balance step ───────
                                  if (index > 10 && isValid) {
                                    final cb = ref
                                        .read(closingBalanceProvider)
                                        .trim();
                                    isValid = cb.isNotEmpty &&
                                        double.tryParse(cb) != null;
                                    if (!isValid) invalidSteps.add(10);
                                  }

                                  if (!isValid) {
                                    setState(() {});
                                    Utils.showToasts(
                                      StringsUtil.PLEASE_COMPLETE_BEFORE_SETPS,
                                      context,
                                      ToastGravity.CENTER,
                                    );
                                    return;
                                  }

                                  setState(() {
                                    ref
                                        .read(expandedIndexProvider.notifier)
                                        .state = isExpanded ? null : index;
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
                                trailing: Icon(
                                    isExpanded ? Icons.remove : Icons.add),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                child: ClipRect(
                                  child: isExpanded
                                      ? Container(
                                          margin: EdgeInsets.symmetric(
                                            vertical:
                                                Constant.CONTAINER_SIZE_16,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                                Constant.CONTAINER_SIZE_12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: getExpandedContent(index),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                              if (index != titles.length - 1)
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Constant.GREYISH_BLUE,
                                  indent: Constant.CONTAINER_SIZE_16,
                                  endIndent: Constant.CONTAINER_SIZE_16,
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (_isLoading) const Center(child: ColorLoader3()),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Constant.SIZE_08,
            vertical: Constant.SIZE_05,
          ),
          child: SizedBox(
            width: double.infinity,
            height: Constant.CONTAINER_SIZE_50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                if (!validateAllSteps(context)) return;
                NavUtil.navigateToPushScreen(
                    context, const InitialSetupPreviewScreen());
              },
              child: Text(
                StringsUtil.CONTINUE_LABEL,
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
      ),
    );
  }
}