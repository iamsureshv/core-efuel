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
        ? ['Expense', 'Dg Fueling']
        : [
            'Expense',
            'ITPS',
            'CCMS',
            'UPI',
            'Paytm',
            'Online Banking',
            'Bank Deposit'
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
              : 'Select the accepted payment methods',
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
            activeColor: Constant.GREEN_PRIMARY,
            onChanged: (val) {
              setState(() {
                isApproval
                    ? approvalNotifier.toggleApproval(entry.key)
                    : approvalNotifier.toggleTransaction(entry.key);
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 0),
          );
        }).toList(),
      ],
    );
  }
}
