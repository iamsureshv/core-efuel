import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  final sharedPreferences = await SharedPreferences.getInstance();
  return sharedPreferences;
});

final sharedUtilityProvider = Provider<SharedUtility?>((ref) {
  final sharedPrefs = ref.watch(sharedPreferencesProvider).maybeWhen(
        data: (prefs) => prefs,
        orElse: () => null,
      );
  if (sharedPrefs == null) {
    return null; // Return null instead of throwing an error
  }
  return SharedUtility(sharedPreferences: sharedPrefs);
});

class SharedUtility {
  SharedUtility({
    required this.sharedPreferences,
  });

  final SharedPreferences sharedPreferences;

  String getStringValue(val) {
    return sharedPreferences.getString(val) ?? '';
  }

  // void setStringValue({required String value}) {
  //   sharedPreferences.setString(StringsUtil.sharedDarkModeKey, value);
  // }

  void removeValue(String key) {
    sharedPreferences.remove(key);
  }

  void clearAll() {
    sharedPreferences.clear();
  }
}
