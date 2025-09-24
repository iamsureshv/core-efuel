import 'package:efuelsoft/common/app_imports.dart';

class TankerFieldError {
  final String? observedDensity;
  final String? observedTemp;
  final String? correctedDensity;

  TankerFieldError({
    this.observedDensity,
    this.observedTemp,
    this.correctedDensity,
  });

  bool get hasError =>
      observedDensity != null ||
      observedTemp != null ||
      correctedDensity != null;
}

class TankerData {
  final String fuelType;
  final CreateDensityRegisterModel model;
  final List<TankerFieldError> errors;

  TankerData({
    required this.fuelType,
    required this.model,
    required this.errors,
  });
}

class DensityRegisterNotifier extends StateNotifier<List<TankerData>> {
  DensityRegisterNotifier() : super([]);

  void addOrUpdateFullModel(String fuelType, CreateDensityRegisterModel model) {
    final entries = model.tankerDetailsRequests ?? [];
    final errors = List.generate(entries.length, (_) => TankerFieldError());

    final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);
    final newData = TankerData(
      fuelType: fuelType,
      model: model,
      errors: errors,
    );

    if (existingIndex != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex) newData else state[i],
      ];
    } else {
      state = [...state, newData];
    }
  }

  void updateFieldAndClearError({
    required String fuelType,
    required int index,
    required String fieldName,
    required String newValue,
  }) {
    final tankData = state.firstWhereOrNull((e) => e.fuelType == fuelType);
    if (tankData == null) return;

    final oldEntries = tankData.model.tankerDetailsRequests ?? [];
    if (index < 0 || index >= oldEntries.length) return;

    final updatedEntries = [...oldEntries];
    final entry = updatedEntries[index];

    final updatedEntry = TankerDetailsRequests(
      tankName: fieldName == 'tankNumber' ? newValue : entry.tankName,
      observedDensity:
          fieldName == "observedDensity" ? newValue : entry.observedDensity,
      observedTemp: fieldName == "observedTemp" ? newValue : entry.observedTemp,
      densityAt15degCel:
          fieldName == "correctedDensity" ? newValue : entry.densityAt15degCel,
    );
    updatedEntries[index] = updatedEntry;

    final updatedModel = tankData.model.copyWith(
      tankerDetailsRequests: updatedEntries,
    );

    final updatedErrors = [...tankData.errors];
    final error = updatedErrors[index];
    updatedErrors[index] = TankerFieldError(
      observedDensity:
          fieldName == "observedDensity" ? null : error.observedDensity,
      observedTemp: fieldName == "observedTemp" ? null : error.observedTemp,
      correctedDensity:
          fieldName == "correctedDensity" ? null : error.correctedDensity,
    );

    state = [
      for (final item in state)
        if (item.fuelType == fuelType)
          TankerData(
            fuelType: fuelType,
            model: updatedModel,
            errors: updatedErrors,
          )
        else
          item,
    ];
  }

  /// 🔥 New: Update standalone (non-tanker) fields
  void updateStandaloneField({
    required String fuelType,
    required String fieldName,
    required String newValue,
    int? chamberIndex,
  }) {
    final tankData = state.firstWhereOrNull((e) => e.fuelType == fuelType);
    if (tankData == null) return;

    final model = tankData.model;

    // update receipt details
    ReciptDetailsReq updatedRecipt =
        model.reciptDetailsReq ?? ReciptDetailsReq();

    if (fieldName == "receiptQuantity") {
      updatedRecipt = ReciptDetailsReq(
        receiptQuantity: double.tryParse(newValue) ?? 0,
        chamber1: updatedRecipt.chamber1,
        chamber2: updatedRecipt.chamber2,
        chamber3: updatedRecipt.chamber3,
        chamber4: updatedRecipt.chamber4,
        density15DegCelPerChalan: updatedRecipt.density15DegCelPerChalan,
      );
    } else if (fieldName == "challanDensity") {
      updatedRecipt = ReciptDetailsReq(
        receiptQuantity: updatedRecipt.receiptQuantity,
        chamber1: updatedRecipt.chamber1,
        chamber2: updatedRecipt.chamber2,
        chamber3: updatedRecipt.chamber3,
        chamber4: updatedRecipt.chamber4,
        density15DegCelPerChalan: newValue,
      );
    } else if (fieldName.startsWith("chamber") && chamberIndex != null) {
      switch (chamberIndex) {
        case 1:
          updatedRecipt = updatedRecipt.copyWith(chamber1: newValue);
          break;
        case 2:
          updatedRecipt = updatedRecipt.copyWith(chamber2: newValue);
          break;
        case 3:
          updatedRecipt = updatedRecipt.copyWith(chamber3: newValue);
          break;
        case 4:
          updatedRecipt = updatedRecipt.copyWith(chamber4: newValue);
          break;
      }
    }

    // update pre-decantation
    PredecantationdensityReq? preDec = model.predecantationdensityReq;
    if (fieldName == "preObsDensity") {
      preDec = PredecantationdensityReq(
        observedDensity: newValue,
        observedTempreture: preDec?.observedTempreture,
        densityAt15DegCel: preDec?.densityAt15DegCel,
      );
    }

    // update post-decantation
    PredecantationdensityReq? postDec = model.postDecantationDensityReq;
    if (fieldName == "postObsDensity") {
      postDec = PredecantationdensityReq(
        observedDensity: newValue,
        observedTempreture: postDec?.observedTempreture,
        densityAt15DegCel: postDec?.densityAt15DegCel,
      );
    }

    // update remark
    DensityDetailsRequest? densityReq = model.densityDetailsRequest;
    if (fieldName == "remark") {
      densityReq = DensityDetailsRequest(
        id: densityReq?.id,
        date: densityReq?.date,
        fuelType: densityReq?.fuelType,
        remark: newValue,
        petrolpumpId: densityReq?.petrolpumpId,
        userId: densityReq?.userId,
      );
    }

    // build final updated model
    final updatedModel = model.copyWith(
      reciptDetailsReq: updatedRecipt,
      predecantationdensityReq: preDec,
      postDecantationDensityReq: postDec,
      densityDetailsRequest: densityReq,
    );

    // update state
    state = [
      for (final item in state)
        if (item.fuelType == fuelType)
          TankerData(
            fuelType: fuelType,
            model: updatedModel,
            errors: tankData.errors,
          )
        else
          item,
    ];
  }

  bool validateAll() {
    bool allValid = true;

    final updatedState = state.map((data) {
      final entries = data.model.tankerDetailsRequests ?? [];
      final newErrors = <TankerFieldError>[];

      for (final entry in entries) {
        final obs = entry.observedDensity?.trim();
        final temp = entry.observedTemp?.trim();
        final corr = entry.densityAt15degCel?.trim();

        final error = TankerFieldError(
          observedDensity: obs == null || obs.isEmpty ? 'Required' : null,
          observedTemp: temp == null || temp.isEmpty ? 'Required' : null,
          correctedDensity: corr == null || corr.isEmpty ? 'Required' : null,
        );

        if (error.hasError) allValid = false;
        newErrors.add(error);
      }

      return TankerData(
        fuelType: data.fuelType,
        model: data.model,
        errors: newErrors,
      );
    }).toList();

    state = updatedState;
    return allValid;
  }

  TankerFieldError? getError(String fuelType, int index) {
    return state.firstWhereOrNull((e) => e.fuelType == fuelType)?.errors[index];
  }
}

// class DensityRegisterNotifier extends StateNotifier<List<TankerData>> {
//   DensityRegisterNotifier() : super([]);

//   void addOrUpdateFullModel(String fuelType, CreateDensityRegisterModel model) {
//     final entries = model.tankerDetailsRequests ?? [];
//     final errors = List.generate(entries.length, (_) => TankerFieldError());

//     final existingIndex = state.indexWhere((e) => e.fuelType == fuelType);
//     final newData = TankerData(
//       fuelType: fuelType,
//       model: model,
//       errors: errors,
//     );

//     if (existingIndex != -1) {
//       state = [
//         for (int i = 0; i < state.length; i++)
//           if (i == existingIndex) newData else state[i],
//       ];
//     } else {
//       state = [...state, newData];
//     }
//   }

//   void updateFieldAndClearError({
//     required String fuelType,
//     required int index,
//     required String fieldName,
//     required String newValue,
//   }) {
//     final tankData = state.firstWhereOrNull((e) => e.fuelType == fuelType);
//     if (tankData == null) return;

//     final oldEntries = tankData.model.tankerDetailsRequests ?? [];
//     if (index < 0 || index >= oldEntries.length) return;

//     final updatedEntries = [...oldEntries];
//     final entry = updatedEntries[index];

//     final updatedEntry = TankerDetailsRequests(
//       tankName: fieldName == 'tankNumber' ? newValue : entry.tankName,
//       observedDensity:
//           fieldName == "observedDensity" ? newValue : entry.observedDensity,
//       observedTemp: fieldName == "observedTemp" ? newValue : entry.observedTemp,
//       densityAt15degCel:
//           fieldName == "correctedDensity" ? newValue : entry.densityAt15degCel,
//     );
//     updatedEntries[index] = updatedEntry;

//     final updatedModel = tankData.model.copyWith(
//       tankerDetailsRequests: updatedEntries,
//     );

//     final updatedErrors = [...tankData.errors];
//     final error = updatedErrors[index];
//     updatedErrors[index] = TankerFieldError(
//       observedDensity:
//           fieldName == "observedDensity" ? null : error.observedDensity,
//       observedTemp: fieldName == "observedTemp" ? null : error.observedTemp,
//       correctedDensity:
//           fieldName == "correctedDensity" ? null : error.correctedDensity,
//     );

//     state = [
//       for (final item in state)
//         if (item.fuelType == fuelType)
//           TankerData(
//             fuelType: fuelType,
//             model: updatedModel,
//             errors: updatedErrors,
//           )
//         else
//           item,
//     ];
//   }

//   bool validateAll() {
//     bool allValid = true;

//     final updatedState = state.map((data) {
//       final entries = data.model.tankerDetailsRequests ?? [];
//       final newErrors = <TankerFieldError>[];

//       for (final entry in entries) {
//         final obs = entry.observedDensity?.trim();
//         final temp = entry.observedTemp?.trim();
//         final corr = entry.densityAt15degCel?.trim();

//         final error = TankerFieldError(
//           observedDensity: obs == null || obs.isEmpty ? 'Required' : null,
//           observedTemp: temp == null || temp.isEmpty ? 'Required' : null,
//           correctedDensity: corr == null || corr.isEmpty ? 'Required' : null,
//         );

//         if (error.hasError) allValid = false;
//         newErrors.add(error);
//       }

//       return TankerData(
//         fuelType: data.fuelType,
//         model: data.model,
//         errors: newErrors,
//       );
//     }).toList();

//     state = updatedState;
//     return allValid;
//   }

//   TankerFieldError? getError(String fuelType, int index) {
//     return state.firstWhereOrNull((e) => e.fuelType == fuelType)?.errors[index];
//   }
// }

final densityRegisterProvider =
    StateNotifierProvider<DensityRegisterNotifier, List<TankerData>>(
  (ref) => DensityRegisterNotifier(),
);

extension DensityRegisterNotifierValidation on DensityRegisterNotifier {
  /// Validates only the tanker data for the given fuelType.
  /// Returns true if all tanks have required fields, else false.
  bool validate(String fuelType) {
    bool allValid = true;

    final index = state.indexWhere((data) => data.fuelType == fuelType);
    if (index == -1)
      return false; // no data for this fuelType, consider invalid

    final data = state[index];
    final entries = data.model.tankerDetailsRequests ?? [];
    final newErrors = <TankerFieldError>[];

    for (final entry in entries) {
      final obs = entry.observedDensity?.trim();
      final temp = entry.observedTemp?.trim();
      final corr = entry.densityAt15degCel?.trim();

      final error = TankerFieldError(
        observedDensity: obs == null || obs.isEmpty ? 'Required' : null,
        observedTemp: temp == null || temp.isEmpty ? 'Required' : null,
        correctedDensity: corr == null || corr.isEmpty ? 'Required' : null,
      );

      if (error.hasError) allValid = false;
      newErrors.add(error);
    }

    // Update errors only for this fuelType
    final updatedState = [...state];
    updatedState[index] = TankerData(
      fuelType: fuelType,
      model: data.model,
      errors: newErrors,
    );

    state = updatedState;
    return allValid;
  }
}
