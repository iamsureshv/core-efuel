
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';

// class AdminApprovalsScreen extends ConsumerStatefulWidget {
//   const AdminApprovalsScreen({Key? key}) : super(key: key);

//   @override
//   _AdminApprovalsScreen createState() => _AdminApprovalsScreen();
// }

// class _AdminApprovalsScreen extends ConsumerState<AdminApprovalsScreen> {
//   final ScrollController scrollController = ScrollController();
//   final GlobalKey _othersFieldKey = GlobalKey();


//   final Map<String, bool> approval = {
//     'Expense': false,
//     'Dg Fueling': false,
  
//   };


//   final Map<String, bool> transactionMethod = {
//     'Expense': false,
//     'ITPS': false,
//     'CCMS': false,
//     'UPI': false,
//     'Paytm': false,
//     'Online Banking': false,
//     'Bank Deposit': false,
  
//   };



//   final List<TextEditingController> otherFuelControllers = [];

//   void _scrollToOthersField() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final context = _othersFieldKey.currentContext;
//       if (context != null) {
//         Scrollable.ensureVisible(
//           context,
//           duration: const Duration(milliseconds: 500),
//           curve: Curves.easeInOut,
//         );
//       }
//     });
//   }

//   void _addNewOtherFuelField() {
//     setState(() {
//       otherFuelControllers.add(TextEditingController());
//     });
//     // Optionally scroll to the new "Others" field
//     // _scrollToOthersField();
//   }

//   void _removeLastOtherFuelField() {
//     if (otherFuelControllers.isNotEmpty) {
//       setState(() {
//         otherFuelControllers.removeLast();
//       });
//     }
//   }

//   @override
//   void dispose() {
//     for (var controller in otherFuelControllers) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {

//        final int fuelindex = ref.watch(intialsetupindex);
//     final Map<String, bool> selectedItems =
//         fuelindex == 8 ? approval : transactionMethod;
//     return
//        Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Select whether approval is mandatory for these tasks',
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//           const SizedBox(height: 12),
      
//           // Fuel type checkboxes
//           ...selectedItems.entries.map((entry) {
//             return CheckboxListTile(
//               title: Text(
//                 entry.key,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//               value: entry.value,
//               onChanged: (val) {
//                 setState(() {
//                   selectedItems[entry.key] = val!;
//                   if (entry.key == 'Others' && val == true && otherFuelControllers.isEmpty) {
//                     _addNewOtherFuelField();
//                   }
//                 });
//               },
//               controlAffinity: ListTileControlAffinity.leading,
//             );
//           }).toList(),
      
//           // "Others" section
//           if (selectedItems['Others'] == true) ...[
//             const SizedBox(height: 8),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ...otherFuelControllers.asMap().entries.map((entry) {
//                   int index = entry.key;
//                   TextEditingController controller = entry.value;
      
//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 12),
//                     child: TextField(
//                       key: index == otherFuelControllers.length - 1
//                           ? _othersFieldKey
//                           : null,
//                       controller: controller,
//                       decoration: InputDecoration(
//                         hintText: 'Enter Text...',
//                         hintStyle: AppStyles.customTextStyle(
//                           context,
//                           Constant.GREYISH_BLUE,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                         filled: true,
//                         fillColor: Constant.WHITE_SECONDARY,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 12),
//                       ),
//                     ),
//                   );
//                 }).toList(),
      
//                 Row(
//                   children: [
//                     if (otherFuelControllers.length > 1)
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: _removeLastOtherFuelField,
//                           icon: Icon(Icons.remove_circle, color: Constant.RED_PRIMARY),
//                           label: Text(
//                             "Remove",
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.RED_PRIMARY,
//                               Constant.FONT_WEIGHT_500,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                           ),
//                           style: OutlinedButton.styleFrom(
//                             side: const BorderSide(color: Constant.RED_PRIMARY),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                       ),
//                     if (otherFuelControllers.length > 1)
//                       const SizedBox(width: 12),
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: _addNewOtherFuelField,
//                         icon: Icon(Icons.add, color: Constant.GREEN_PRIMARY),
//                         label: Text(
//                           "Add",
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.GREEN_PRIMARY,
//                             Constant.FONT_WEIGHT_500,
//                             Constant.CONTAINER_SIZE_14,
//                           ),
//                         ),
//                         style: OutlinedButton.styleFrom(
//                           side: BorderSide(color: Constant.GREEN_PRIMARY),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ],
//         ],
//       );
  
//   }
// }

import 'package:efuelsoft/provider/initialsetup_Provider/approval_transaction_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class AdminApprovalsScreen extends ConsumerStatefulWidget {
  const AdminApprovalsScreen({Key? key}) : super(key: key);

  @override
  _AdminApprovalsScreen createState() => _AdminApprovalsScreen();
}

class _AdminApprovalsScreen extends ConsumerState<AdminApprovalsScreen> {
  final ScrollController scrollController = ScrollController();
  final GlobalKey _othersFieldKey = GlobalKey();
  final List<TextEditingController> otherFuelControllers = [];

  void _scrollToOthersField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _othersFieldKey.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _addNewOtherFuelField() {
    setState(() {
      otherFuelControllers.add(TextEditingController());
    });
  }

  void _removeLastOtherFuelField() {
    if (otherFuelControllers.isNotEmpty) {
      setState(() {
        otherFuelControllers.removeLast();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final state = ref.read(approvalProvider);
      final isApproval = ref.read(intialsetupindex) == 8;
      final customList = isApproval
          ? state.selectedCustomApproval
          : state.selectedCustomTransaction;

      for (var val in customList) {
        otherFuelControllers.add(TextEditingController(text: val));
      }
    });
  }

  List<Widget> _buildOthersField(bool isApproval, ApprovalNotifier notifier) {
    return [
      const SizedBox(height: 8),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...otherFuelControllers.asMap().entries.map((entry) {
            final index = entry.key;
            final controller = entry.value;

            controller.removeListener(() {});
            controller.addListener(() {
              final values = otherFuelControllers.map((e) => e.text).where((e) => e.trim().isNotEmpty).toList();
              if (isApproval) {
                notifier.updateCustomApprovals(values);
              } else {
                notifier.updateCustomTransactions(values);
              }
            });

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                key: index == otherFuelControllers.length - 1 ? _othersFieldKey : null,
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Enter Text...',
                  hintStyle: AppStyles.customTextStyle(
                    context,
                    Constant.GREYISH_BLUE,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  filled: true,
                  fillColor: Constant.WHITE_SECONDARY,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
              ),
            );
          }).toList(),
          Row(
            children: [
              if (otherFuelControllers.length > 1)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _removeLastOtherFuelField,
                    icon: Icon(Icons.remove_circle, color: Constant.RED_PRIMARY),
                    label: Text(
                      "Remove",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.RED_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Constant.RED_PRIMARY),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              if (otherFuelControllers.length > 1)
                const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addNewOtherFuelField,
                  icon: Icon(Icons.add, color: Constant.GREEN_PRIMARY),
                  label: Text(
                    "Add",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Constant.GREEN_PRIMARY),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    for (var controller in otherFuelControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final approvalState = ref.watch(approvalProvider);
    final approvalNotifier = ref.read(approvalProvider.notifier);
    final int fuelIndex = ref.watch(intialsetupindex);
    final bool isApproval = fuelIndex == 8;

    final Map<String, bool> selectedItems = isApproval
        ? {
            for (var key in ['Expense', 'Dg Fueling'])
              key: approvalState.selectedApproval.contains(key),
            'Others': approvalState.selectedCustomApproval.isNotEmpty,
          }
        : {
            for (var key in ['Expense', 'ITPS', 'CCMS', 'UPI', 'Paytm', 'Online Banking', 'Bank Deposit'])
              key: approvalState.selectedTransaction.contains(key),
            'Others': approvalState.selectedCustomTransaction.isNotEmpty,
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select whether approval is mandatory for these tasks',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 12),
        ...selectedItems.entries.map((entry) {
          return CheckboxListTile(
            title: Text(
              entry.key,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            value: entry.value,
            onChanged: (val) {
              setState(() {
                if (entry.key != 'Others') {
                  isApproval
                      ? approvalNotifier.toggleApproval(entry.key)
                      : approvalNotifier.toggleTransaction(entry.key);
                } else {
                  if (val == true && otherFuelControllers.isEmpty) {
                    _addNewOtherFuelField();
                  } else if (val == false) {
                    otherFuelControllers.clear();
                    isApproval
                        ? approvalNotifier.updateCustomApprovals([])
                        : approvalNotifier.updateCustomTransactions([]);
                  }
                }
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
          );
        }).toList(),
        if (selectedItems['Others'] == true)
          ..._buildOthersField(isApproval, approvalNotifier),
      ],
    );
  }
}
