import 'package:efuelsoft/provider/CSOReportsProvider/cso_reports_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dsoReportsFormProvider =
    StateNotifierProvider<DispensingUnitFormNotifier, CsoReportsState>(
  (ref) => DispensingUnitFormNotifier(),
);
