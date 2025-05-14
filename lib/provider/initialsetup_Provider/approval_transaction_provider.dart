import 'package:efuelsoft/model/approval_trsnscation_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final approvalProvider =
    StateNotifierProvider<ApprovalNotifier, ApprovalTransactionModel>((ref) {
  return ApprovalNotifier();
});

class ApprovalNotifier extends StateNotifier<ApprovalTransactionModel> {
  ApprovalNotifier()
      : super(ApprovalTransactionModel(
          selectedApproval: [],
          selectedCustomApproval: [],
          selectedTransaction: [],
          selectedCustomTransaction: [],
        ));

  void toggleApproval(String value) {
    final list = [...state.selectedApproval];
    if (list.contains(value)) {
      list.remove(value);
    } else {
      list.add(value);
    }
    state = state.copyWith(selectedApproval: list);
  }

  void toggleTransaction(String value) {
    final list = [...state.selectedTransaction];
    if (list.contains(value)) {
      list.remove(value);
    } else {
      list.add(value);
    }
    state = state.copyWith(selectedTransaction: list);
  }

  void updateCustomApprovals(List<String> values) {
    state = state.copyWith(selectedCustomApproval: values);
  }

  void updateCustomTransactions(List<String> values) {
    state = state.copyWith(selectedCustomTransaction: values);
  }
}
