import 'package:efuelsoft/Screens/setup/admin_approvals_screem.dart';
import 'package:efuelsoft/Screens/setup/dealerMargin_screen.dart';
import 'package:efuelsoft/Screens/setup/fuel_storage_capacity.dart';
import 'package:efuelsoft/Screens/setup/fuel_types.dart';
import 'package:efuelsoft/Screens/setup/nonFueltype_StorageDetails_Screen.dart';
import 'package:efuelsoft/Screens/setup/operation_time_screen.dart';
import 'package:efuelsoft/Screens/setup/petrolPump_Details.dart';
import 'package:efuelsoft/Screens/setup/price_details.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/fuel_selection_provider.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/pumpdetails_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  Widget getExpandedContent(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(intialsetupindex);
      ref.read(intialsetupindex.notifier).state = index;
    });
    switch (index) {
      case 0:
        return PetrolpumpDetails(formKey: _pumpFormKey);
      case 1:
        return FuelTypes(formKey: _fuelTypesFormKey , index: 1,);
      case 2:
        return FuelTypes(formKey: _nonfuelTypesFormKey ,index: 2,);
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
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(intialsetupindex.notifier).state = 8;
        });
        return AdminApprovalsScreen();
      case 9:
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(intialsetupindex.notifier).state = 9;
        });
        return AdminApprovalsScreen();
      default:
        return const Text("No content available.");
    }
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
                const Divider(),
                ListView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // prevent nested scroll
                  itemCount: titles.length,
                  itemBuilder: (context, index) {
                    final isExpanded = expandedIndex == index;

                    return Column(
                      children: [
                        ListTile(
                          // onTap: () {
                          //   ref.read(expandedIndexProvider.notifier).state =
                          //       expandedIndex == index ? null : index;
                          // },

                          onTap: () async {
                            bool isValid = true;

                              if (index > 0) {
                                // isValid = _pumpFormKey.currentState?.validate() ?? false;
                             isValid=   pumpDetails.pumpName.isNotEmpty;

                              }

                            if (index > 1) {
                              final fuelState = ref.read(fuelSelectionProvider);
                              final hasFuelData =
                                  fuelState.selectedFuelItems.isNotEmpty ||
                                      fuelState.customFuelOthers.isNotEmpty;
                              // Utils.printLog("hasFuelData  :::: ${fuelState.selectedFuelItems.first}");
                              if (!hasFuelData) {
                                isValid = false;
                                // ScaffoldMessenger.of(context).showSnackBar(
                                //   const SnackBar(content: Text("Please complete Fuel Types before continuing.")),
                                // );
                                // return;
                              } else {
                                isValid = true;
                              }
                            }

                            if (index > 2 && isValid) {
                              final fuelState = ref.read(fuelSelectionProvider);
                              final hasFuelData =
                                  fuelState.selectedNonFuelItems.isNotEmpty ||
                                      fuelState.customNonFuelOthers.isNotEmpty;
                              // Utils.printLog("hasFuelData  :::: ${fuelState.selectedNonFuelItems.first}");
                              Utils.printLog(" isValid   ::: $isValid");
                              if (!hasFuelData) {
                                isValid = false;
                              }
                            }

                            if (!isValid) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        "Please complete previous steps before proceeding.")),
                              );
                              return;
                            }

                            ref.read(expandedIndexProvider.notifier).state =
                                isExpanded ? null : index;
                          },

                          title: Text(
                            '${index + 1}. ${titles[index]}',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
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
                        )
                      ],
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF057A55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {},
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
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     final expandedIndex = ref.watch(expandedIndexProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Initial Setup',
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
//         centerTitle: true,
//         backgroundColor: Constant.WHITE_SECONDARY,
//         elevation: 0,
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             child: Text(
//               "Complete your initial setup to start managing your fuel station.",
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_18),
//             ),
//           ),
//           const Divider(),
        

//           Expanded(
//   child: ListView.builder(
//     itemCount: titles.length,
//     itemBuilder: (context, index) {
//       final isExpanded = expandedIndex == index;

//       return Column(
//         children: [
//           ListTile(
//             onTap: () async {
//             },
//             title: Text(
//               '${index + 1}. ${titles[index]}',
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_600,
//                 Constant.CONTAINER_SIZE_20),
//             ),
//             trailing: Icon(isExpanded ? Icons.remove : Icons.add),
//           ),
//           AnimatedSize(
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.easeInOut,
//             child: ClipRect(
//               child: isExpanded
//                   ? Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: getExpandedContent(index),
//                     )
//                   : const SizedBox.shrink(),
//             ),
//           )
//         ],
//       );
//     },
//   ),
// ),

//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//             child: SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF057A55),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 onPressed: () {},
//                 child: Text("Continue",
//                     style: AppStyles.customTextStyle(
//                         context,
//                         Constant.WHITE_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16)),
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
