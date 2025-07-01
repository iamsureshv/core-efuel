import 'package:efuelsoft/provider/common_form_fields_validation_provider/common_fields_validation_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final commonFormFieldsValidationProvider =
    ChangeNotifierProvider((ref) => CommonFieldsValidationNotifier());
