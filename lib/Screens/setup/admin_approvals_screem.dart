import 'package:efuelsoft/provider/initialsetup_Provider/approval_transaction_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminApprovalsScreen extends ConsumerStatefulWidget {
  const AdminApprovalsScreen({Key? key}) : super(key: key);

  @override
  AdminApprovalsScreenState createState() => AdminApprovalsScreenState();
}

class AdminApprovalsScreenState extends ConsumerState<AdminApprovalsScreen> {
  @override
  Widget build(BuildContext context) {
    final approvalState = ref.watch(approvalProvider);
    final approvalNotifier = ref.read(approvalProvider.notifier);
    final int setupIndex = ref.watch(intialsetupindex);
    final bool isApproval = setupIndex == 8;

    // Define labels
    final List<String> labels = isApproval
        ? ['Other Expense', 'DG Fueling']
        : [
            'CCMS',
            'ITPS',
            'UPI Payments',
            'Online Payment',
            'Bank deposit/CDMS',
            'Cash Hand Over to the Owner'
          ];

    // Map label to selected state
    final Map<String, bool> selectedItems = {
      for (var key in labels)
        key: isApproval
            ? approvalState.selectedApproval.contains(key)
            : approvalState.selectedTransaction.contains(key),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isApproval
              ? 'Select whether approval is mandatory for these tasks'
              : 'Which payment methods do you want to enable for transactions?',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
          softWrap: true,
        ),
        const SizedBox(height: 12),
        // ...selectedItems.entries.map((entry) {
        //   return CheckboxListTile(
        //     title: Text(
        //       entry.key,
        //       style: AppStyles.customTextStyle(
        //         context,
        //         Constant.BLACK_PRIMARY,
        //         Constant.FONT_WEIGHT_500,
        //         Constant.CONTAINER_SIZE_16,
        //       ),
        //     ),
        //     value: entry.value,
        //     activeColor: Constant.GREEN_PRIMARY,

        //     controlAffinity: ListTileControlAffinity.leading,
        //     contentPadding: const EdgeInsets.symmetric(horizontal: 0),
        //   );
        // }).toList(),

        ...selectedItems.entries.map((entry) {
          final isSelected = entry.value;
          return GestureDetector(
            onTap: () {
              setState(() {
                isApproval
                    ? approvalNotifier.toggleApproval(entry.key)
                    : approvalNotifier.toggleTransaction(entry.key);
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    height: 24,
                    width: 24,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            isSelected ? Constant.GREEN_PRIMARY : Colors.grey,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(5),
                      color: isSelected
                          ? Constant.GREEN_PRIMARY
                          : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
