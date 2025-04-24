import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dispensingUnitFormProvider =
    StateNotifierProvider<DispensingUnitFormNotifier, DispensingUnitFormState>(
  (ref) => DispensingUnitFormNotifier(),
);
// final dispensingUnitFormProvider =
//     StateNotifierProvider<DispensingUnitFormNotifier, DispensingUnitFormState>(
//   (ref) => DispensingUnitFormNotifier(),
// );
