class ApprovalTransactionModel {
  final List<String> selectedApproval;
  final List<String> selectedCustomApproval;
  final List<String> selectedTransaction;
  final List<String> selectedCustomTransaction;

  ApprovalTransactionModel({
    required this.selectedApproval,
    required this.selectedCustomApproval,
    required this.selectedTransaction,
    required this.selectedCustomTransaction,
  });

  ApprovalTransactionModel copyWith({
    List<String>? selectedApproval,
    List<String>? selectedCustomApproval,
    List<String>? selectedTransaction,
    List<String>? selectedCustomTransaction,
  }) {
    return ApprovalTransactionModel(
      selectedApproval: selectedApproval ?? this.selectedApproval,
      selectedCustomApproval: selectedCustomApproval ?? this.selectedCustomApproval,
      selectedTransaction: selectedTransaction ?? this.selectedTransaction,
      selectedCustomTransaction: selectedCustomTransaction ?? this.selectedCustomTransaction,
    );
  }
}
