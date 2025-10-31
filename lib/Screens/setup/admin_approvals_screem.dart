import 'package:efuelsoft/common/app_imports.dart';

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
            'Cash Hand Over To The Owner'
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
        SizedBox(height: Constant.CONTAINER_SIZE_12),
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
              margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
              child: Row(
                children: [
                  Container(
                    height: Constant.CONTAINER_SIZE_24,
                    width: Constant.CONTAINER_SIZE_24,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            isSelected ? Constant.GREEN_PRIMARY : Colors.grey,
                        width: Constant.SIZE_01,
                      ),
                      borderRadius: BorderRadius.circular(Constant.SIZE_05),
                      color: isSelected
                          ? Constant.GREEN_PRIMARY
                          : Constant.transparent,
                    ),
                    child: isSelected
                        ? Icon(Icons.check,
                            size: Constant.CONTAINER_SIZE_16,
                            color: Constant.WHITE_PRIMARY)
                        : null,
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_12),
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
