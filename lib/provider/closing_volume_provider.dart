import 'package:efuelsoft/common/app_imports.dart';

class ClosingVolumeNotifier extends StateNotifier<Map<String, String>> {
  ClosingVolumeNotifier() : super({});

  void setValue(String key, String value) {
    state = {...state, key: value};
  }

  String? getValue(String key) {
    return state[key];
  }

  void clear() {
    state = {};
  }
}

final closingVolumeProvider =
    StateNotifierProvider<ClosingVolumeNotifier, Map<String, String>>(
        (ref) => ClosingVolumeNotifier());
