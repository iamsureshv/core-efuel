import 'package:efuelsoft/model/pump_detail_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PumpDetailsNotifier extends StateNotifier<PumpDetails> {
  PumpDetailsNotifier() : super(PumpDetails());

  void updatePumpName(String name) {
    state = state.copyWith(pumpName: name);
  }

  void updateOMC(String omc) {
    state = state.copyWith(omc: omc);
  }

  void updateState(String stateName) {
    state = state.copyWith(state: stateName);
  }

  void updateCity(String city) {
    state = state.copyWith(city: city);
  }

  void updateAddress(String address) {
    state = state.copyWith(address: address);
  }

  void updateZipCode(String zipCode) {
    state = state.copyWith(zipCode: zipCode);
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email);
  }
}
final pumpDetailsProvider =
    StateNotifierProvider<PumpDetailsNotifier, PumpDetails>(
        (ref) => PumpDetailsNotifier());
