import 'package:efuelsoft/provider/CreateProfitAndLossProvider/create_profit_loss_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final createProfitLossFormProvider =
    StateNotifierProvider<ProfitAndLossFormNotifier, ProfitAndLossFormState>(
  (ref) => ProfitAndLossFormNotifier(),
);
