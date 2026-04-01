import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
import 'package:efuelsoft/provider/closing_volume_provider.dart';

class ClosingVolumeBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final String? saleId;
  final String? saleDate;
  final String openingBalance;

  const ClosingVolumeBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    required this.saleDate,
    required this.openingBalance,
    this.saleId,
  });

  @override
  ConsumerState<ClosingVolumeBottomSheet> createState() =>
      _ClosingVolumeBottomSheetState();
}

class _ClosingVolumeBottomSheetState
    extends ConsumerState<ClosingVolumeBottomSheet> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _initialValues = {};
  bool _isLoading = false;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.closingVolumeUrl,
    });

    final cachedClosingResponses =
        ref.read(salesCalculationCacheProvider).closingResponses;

    /// ✅ In edit mode: use cache if available, otherwise fetch from network
    /// In create mode: always fetch from network
    final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes;
    if (widget.isEdit && cachedClosingResponses.isNotEmpty) {
      // Cache has data — use it (data state, no network call)
      fuelTypes = AsyncValue.data(
          cachedClosingResponses.map((e) => e.toFuelTypeModel()).toList());
    } else {
      // Cache is empty or not editing — fetch from network
      fuelTypes = ref.watch(getClosingVolumeProvider(params));
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          fuelTypes.when(
            data: (fuelTypeList) {
              if (fuelTypeList.isEmpty) {
                return const _NoFuelTypesWidget();
              }

              _initializeControllers(fuelTypeList);
              return _buildForm(context, fuelTypeList);
            },
            loading: () =>
                SizedBox(height: 250, child: Center(child: ColorLoader3())),
            error: (err, _) => _ErrorWidget(err.toString()),
          ),
          if (_isLoading)
            SizedBox(
              height: Constant.CONTAINER_SIZE_250,
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  /// ✅ Controller + provider sync setup (fixed to restore latest values)
  void _initializeControllers(List<ClosingVolumeFuelTypeModel> fuelTypeList) {
    final currentProviderValues = ref.read(closingVolumeProvider);

    for (final fuelType in fuelTypeList) {
      final fuelKey = fuelType.fuelType ?? '';
      final tankNumbers = fuelType.tankNumbers ?? [];
      final volumes = fuelType.closingVolume ?? [];

      for (int i = 0; i < tankNumbers.length; i++) {
        final fieldKey = "$fuelKey-${tankNumbers[i]}";

        // ✅ Prefer latest provider value, else API value
        final valueFromProvider = currentProviderValues[fieldKey];
        final apiValue = (volumes.length > i) ? volumes[i].toString() : '';
        final effectiveValue = valueFromProvider ?? apiValue;

        if (!_controllers.containsKey(fieldKey)) {
          final controller = TextEditingController(text: effectiveValue);

          controller.addListener(() {
            ref
                .read(closingVolumeProvider.notifier)
                .setValue(fieldKey, controller.text);
          });

          _controllers[fieldKey] = controller;
          _initialValues[fieldKey] = apiValue;

          // ✅ Sync back into provider if non-empty
          if (effectiveValue.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref
                  .read(closingVolumeProvider.notifier)
                  .setValue(fieldKey, effectiveValue);
            });
          }
        } else {
          // ✅ If controller exists, update its text only if it differs
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final controller = _controllers[fieldKey]!;
            if (controller.text != effectiveValue) {
              controller.value = controller.value.copyWith(
                text: effectiveValue,
                selection:
                    TextSelection.collapsed(offset: effectiveValue.length),
                composing: TextRange.empty,
              );
            }

            if (effectiveValue.isNotEmpty) {
              ref
                  .read(closingVolumeProvider.notifier)
                  .setValue(fieldKey, effectiveValue);
            }
          });
        }
      }
    }
  }

  Widget _buildForm(
      BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragIndicatorWidget(),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          Text(widget.header,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_20)),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _FuelTypeFields(
            fuelTypes: fuelTypes,
            controllers: _controllers,
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _buildSubmitButton(fuelTypes),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_10),
          ),
        ),
        onPressed: () => _handleSubmit(fuelTypes),
        child: Text('Continue',
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      ),
    );
  }

  void _handleSubmit(List<ClosingVolumeFuelTypeModel> fuelTypes) {
    FocusScope.of(context).unfocus();
    final notifier = ref.read(sellerMarginProvider.notifier);
    bool hasChanges = false;
    bool allFilled = true;

    for (final fuelType in fuelTypes) {
      final fuelKey = fuelType.fuelType ?? '';
      final tankNumbers = fuelType.tankNumbers ?? [];

      for (final tank in tankNumbers) {
        final key = "$fuelKey-$tank";
        final value = _controllers[key]?.text.trim() ?? '';

        if (value.isEmpty) {
          allFilled = false;
        }

        if (widget.isEdit && value != _initialValues[key]) {
          hasChanges = true;
        }

        notifier.setFuelTypeAmount(key, value);
      }
    }

    if (!allFilled) {
      Utils.showToasts(
        "Please fill all the closing data fields",
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    // if (widget.isEdit && !hasChanges) {
    //   Utils.showToasts(
    //     "No changes detected",
    //     context,
    //     ToastGravity.CENTER,
    //   );
    //   return;
    // }

    _submitToApi(fuelTypes);
  }

  Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
    setState(() => _isLoading = true);

    final Map<String, ClosingVolumeInputs> mergedInputs = {};

    for (final fuelType in fuelTypes) {
      final fuelKey = fuelType.fuelType ?? '';
      final tankNumbers = fuelType.tankNumbers ?? [];
      final fuelStockIds = fuelType.stockIds ?? [];

      final int safeLength = [
        tankNumbers.length,
        fuelStockIds.length,
      ].reduce((a, b) => a < b ? a : b);

      for (int i = 0; i < safeLength; i++) {
        final tank = tankNumbers[i];
        final fuelStockId = fuelStockIds[i];
        final key = "$fuelKey-$tank";

        final text = _controllers[key]?.text.trim() ?? '';
        final closingVolDouble = double.tryParse(text);
        final closingVol = closingVolDouble?.round();

        if (closingVol != null) {
          mergedInputs.putIfAbsent(
            fuelKey,
            () => ClosingVolumeInputs(
              fuelType: fuelKey,
              tankNumbers: [],
              fuelStockIds: [],
              closingVolume: [],
            ),
          );

          final existing = mergedInputs[fuelKey]!;
          existing.tankNumbers?.add(tank);
          existing.fuelStockIds?.add(fuelStockId);
          existing.closingVolume?.add(closingVol);
        }
      }
    }

    final mergedList = mergedInputs.values.toList();
    Utils.printLog(
        "✅ Final Closing Volumes: ${mergedList.map((e) => e.toJson()).toList()}");

    ref.read(salesCalculationProvider.notifier).setClosingVolumes(mergedList);

    setState(() => _isLoading = false);

    NavUtil.navigateToPushScreen(
      context,
      SaleCalculationPreview(
        isEdit: widget.isEdit,
        saleId: widget.saleId,
        saleDate: widget.saleDate,
        openingBalance: widget.openingBalance,
      ),
    );
  }
}


class _FuelTypeFields extends ConsumerWidget {
  final List<ClosingVolumeFuelTypeModel> fuelTypes;
  final Map<String, TextEditingController> controllers;

  const _FuelTypeFields({
    required this.fuelTypes,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: fuelTypes.expand((fuelType) {
        final fuelKey = fuelType.fuelType ?? '';

        // ✅ SORT tank numbers properly
        final tankNumbers = [...?fuelType.tankNumbers]
          ..sort((a, b) => a.compareTo(b));

        return tankNumbers.map((tankNo) {
          final fieldKey = '$fuelKey-$tankNo';
          final error =
              ref.watch(sellerMarginProvider).fuelTypeErrors[fuelType];

          return SizedBox(
            width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
            child: CommonTextFieldWidget(
              header: "$fuelKey T$tankNo",
              placeholder: "Enter Volume",
              errorText: error,
              controller: controllers[fieldKey]!,
              onChanged: (value) {
                ref
                    .read(sellerMarginProvider.notifier)
                    .setFuelTypeAmount(fieldKey, value);
              },
              isDecimal: true,
              isLastField: false,
            ),
          );
        });
      }).toList(),
    );
  }
}

// class _FuelTypeFields extends ConsumerWidget {
//   final List<ClosingVolumeFuelTypeModel> fuelTypes;
//   final Map<String, TextEditingController> controllers;

//   const _FuelTypeFields({
//     required this.fuelTypes,
//     required this.controllers,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Wrap(
//       spacing: 12,
//       runSpacing: 12,
//       children: fuelTypes.expand((fuelType) {
//         final fuelKey = fuelType.fuelType ?? '';
//         final tankNumbers = fuelType.tankNumbers ?? [];

//         return tankNumbers.map((tankNo) {
//           final fieldKey = '$fuelKey-$tankNo';
//           final error =
//               ref.watch(sellerMarginProvider).fuelTypeErrors[fuelType];

//           return SizedBox(
//             width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
//             child: CommonTextFieldWidget(
//               header: "$fuelKey T$tankNo",
//               placeholder: "Enter Volume",
//               errorText: error,
//               controller: controllers[fieldKey]!,
//               onChanged: (value) {
//                 ref
//                     .read(sellerMarginProvider.notifier)
//                     .setFuelTypeAmount(fieldKey, value);
//               },
//               isDecimal: true,
//               isLastField: false,
//             ),
//           );
//         });
//       }).toList(),
//     );
//   }
// }

class _NoFuelTypesWidget extends StatelessWidget {
  const _NoFuelTypesWidget();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Center(
        child: Text(
          "No Fuel Types Available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String error;
  const _ErrorWidget(this.error);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          "Error: $error",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }
}

extension ClosingVolumeMapper on ClosingVolumeResponses {
  ClosingVolumeFuelTypeModel toFuelTypeModel() {
    return ClosingVolumeFuelTypeModel(
      fuelType: fuelType ?? '',
      stockIds: fuelStockIds ?? [],
      tankNumbers: tankNumbers ?? [],
      closingVolume: (closingVolume ?? []).whereType<double>().toList(),
    );
  }
}








// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
// import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
// import 'package:efuelsoft/provider/closing_volume_provider.dart';

// class ClosingVolumeBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;
//   final String? saleId;
//   final String? saleDate;
//   final String openingBalance;

//   const ClosingVolumeBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//     required this.saleDate,
//     required this.openingBalance,
//     this.saleId,
//   });

//   @override
//   ConsumerState<ClosingVolumeBottomSheet> createState() =>
//       _ClosingVolumeBottomSheetState();
// }

// class _ClosingVolumeBottomSheetState
//     extends ConsumerState<ClosingVolumeBottomSheet> {
//   final Map<String, TextEditingController> _controllers = {};
//   final Map<String, String> _initialValues = {};
//   bool _isLoading = false;
//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   Future<void> fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//         Utils.printLog("Closing Volume - Fetched UserId: $userId, PumpId: $pumpId");
//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   @override
//   void dispose() {
//     for (final controller in _controllers.values) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//        Utils.printLog("Closing Volume - Fetched  PumpId: $petrolPumpId");
//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.closingVolumeUrl,
//     });

//     final cachedClosingResponses =
//         ref.read(salesCalculationCacheProvider).closingResponses;

// Utils.printLog(
//   "🔍 ClosingVolume | isEdit=${widget.isEdit} | cacheCount=${cachedClosingResponses.length}",
// );
//     final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes = widget.isEdit
//         ? AsyncValue.data(
//             cachedClosingResponses.map((e) => e.toFuelTypeModel()).toList())
//         : 
//         ref.watch(getClosingVolumeProvider(params));

//     return Padding(
//       padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
//       child: Stack(
//         children: [
//           fuelTypes.when(
//             data: (fuelTypeList) {
//               if (fuelTypeList.isEmpty) {
//                 return const _NoFuelTypesWidget();
//               }

//               _initializeControllers(fuelTypeList);
//               return _buildForm(context, fuelTypeList);
//             },
//             loading: () =>
//                 SizedBox(height: 250, child: Center(child: ColorLoader3())),
//             error: (err, _) => _ErrorWidget(err.toString()),
//           ),
//           if (_isLoading)
//             SizedBox(
//               height: Constant.CONTAINER_SIZE_250,
//               child: Center(child: ColorLoader3()),
//             ),
//         ],
//       ),
//     );
//   }

//   /// ✅ Controller + provider sync setup (fixed to restore latest values)
//   void _initializeControllers(List<ClosingVolumeFuelTypeModel> fuelTypeList) {
//     final currentProviderValues = ref.read(closingVolumeProvider);

//     for (final fuelType in fuelTypeList) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];
//       final volumes = fuelType.closingVolume ?? [];

//       for (int i = 0; i < tankNumbers.length; i++) {
//         final fieldKey = "$fuelKey-${tankNumbers[i]}";

//         // ✅ Prefer latest provider value, else API value
//         final valueFromProvider = currentProviderValues[fieldKey];
//         final apiValue = (volumes.length > i) ? volumes[i].toString() : '';
//         final effectiveValue = valueFromProvider ?? apiValue;

//         if (!_controllers.containsKey(fieldKey)) {
//           final controller = TextEditingController(text: effectiveValue);

//           controller.addListener(() {
//             ref
//                 .read(closingVolumeProvider.notifier)
//                 .setValue(fieldKey, controller.text);
//           });

//           _controllers[fieldKey] = controller;
//           _initialValues[fieldKey] = apiValue;

//           // ✅ Sync back into provider if non-empty
//           if (effectiveValue.isNotEmpty) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               ref
//                   .read(closingVolumeProvider.notifier)
//                   .setValue(fieldKey, effectiveValue);
//             });
//           }
//         } else {
//           // ✅ If controller exists, update its text only if it differs
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             final controller = _controllers[fieldKey]!;
//             if (controller.text != effectiveValue) {
//               controller.value = controller.value.copyWith(
//                 text: effectiveValue,
//                 selection:
//                     TextSelection.collapsed(offset: effectiveValue.length),
//                 composing: TextRange.empty,
//               );
//             }

//             if (effectiveValue.isNotEmpty) {
//               ref
//                   .read(closingVolumeProvider.notifier)
//                   .setValue(fieldKey, effectiveValue);
//             }
//           });
//         }
//       }
//     }
//   }

//   Widget _buildForm(
//       BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const DragIndicatorWidget(),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           Text(widget.header,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   FontWeight.w600, Constant.CONTAINER_SIZE_20)),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           _FuelTypeFields(
//             fuelTypes: fuelTypes,
//             controllers: _controllers,
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           _buildSubmitButton(fuelTypes),
//           SizedBox(height: Constant.CONTAINER_SIZE_20),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SizedBox(
//       width: double.infinity,
//       height: Constant.CONTAINER_SIZE_48,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Constant.GREEN_PRIMARY,
//           foregroundColor: Constant.WHITE_PRIMARY,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(Constant.SIZE_10),
//           ),
//         ),
//         onPressed: () => _handleSubmit(fuelTypes),
//         child: Text('Continue',
//             style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                 FontWeight.w500, Constant.CONTAINER_SIZE_16)),
//       ),
//     );
//   }

//   void _handleSubmit(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     FocusScope.of(context).unfocus();
//     final notifier = ref.read(sellerMarginProvider.notifier);
//     bool hasChanges = false;
//     bool allFilled = true;

//     for (final fuelType in fuelTypes) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];

//       for (final tank in tankNumbers) {
//         final key = "$fuelKey-$tank";
//         final value = _controllers[key]?.text.trim() ?? '';

//         if (value.isEmpty) {
//           allFilled = false;
//         }

//         if (widget.isEdit && value != _initialValues[key]) {
//           hasChanges = true;
//         }

//         notifier.setFuelTypeAmount(key, value);
//       }
//     }

//     if (!allFilled) {
//       Utils.showToasts(
//         "Please fill all the closing data fields",
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     _submitToApi(fuelTypes);
//   }

//   Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
//     setState(() => _isLoading = true);

//     final Map<String, ClosingVolumeInputs> mergedInputs = {};

//     for (final fuelType in fuelTypes) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];
//       final fuelStockIds = fuelType.stockIds ?? [];

//       final int safeLength = [
//         tankNumbers.length,
//         fuelStockIds.length,
//       ].reduce((a, b) => a < b ? a : b);

//       for (int i = 0; i < safeLength; i++) {
//         final tank = tankNumbers[i];
//         final fuelStockId = fuelStockIds[i];
//         final key = "$fuelKey-$tank";

//         final text = _controllers[key]?.text.trim() ?? '';
//         final closingVolDouble = double.tryParse(text);
//         final closingVol = closingVolDouble?.round();

//         if (closingVol != null) {
//           mergedInputs.putIfAbsent(
//             fuelKey,
//             () => ClosingVolumeInputs(
//               fuelType: fuelKey,
//               tankNumbers: [],
//               fuelStockIds: [],
//               closingVolume: [],
//             ),
//           );

//           final existing = mergedInputs[fuelKey]!;
//           existing.tankNumbers?.add(tank);
//           existing.fuelStockIds?.add(fuelStockId);
//           existing.closingVolume?.add(closingVol);
//         }
//       }
//     }

//     final mergedList = mergedInputs.values.toList();
//     Utils.printLog(
//         "✅ Final Closing Volumes: ${mergedList.map((e) => e.toJson()).toList()}");

//     ref.read(salesCalculationProvider.notifier).setClosingVolumes(mergedList);

//     setState(() => _isLoading = false);

//     NavUtil.navigateToPushScreen(
//       context,
//       SaleCalculationPreview(
//         isEdit: widget.isEdit,
//         saleId: widget.saleId,
//         saleDate: widget.saleDate,
//         openingBalance: widget.openingBalance,
//       ),
//     );
//   }
// }

// /// Updated _FuelTypeFields with global serial tank numbers:
// class _FuelTypeFields extends ConsumerWidget {
//   final List<ClosingVolumeFuelTypeModel> fuelTypes;
//   final Map<String, TextEditingController> controllers;

//   const _FuelTypeFields({
//     required this.fuelTypes,
//     required this.controllers,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // Flatten all tanks into a single list to assign global serial T1, T2...
//     final flattenedTanks = <Map<String, dynamic>>[];

//     for (final fuelType in fuelTypes) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];

//       for (final tankNo in tankNumbers) {
//         flattenedTanks.add({
//           'fuelKey': fuelKey,
//           'tankNo': tankNo,
//           'fuelTypeModel': fuelType,
//         });
//       }
//     }

//     return Wrap(
//       spacing: 12,
//       runSpacing: 12,
//       children: List.generate(flattenedTanks.length, (index) {
//         final item = flattenedTanks[index];
//         final fuelKey = item['fuelKey'] as String;
//         final tankNo = item['tankNo'] as int;
//         final fuelTypeModel = item['fuelTypeModel'] as ClosingVolumeFuelTypeModel;

//         final fieldKey = '$fuelKey-$tankNo';
//         final error = ref.watch(sellerMarginProvider).fuelTypeErrors[fuelTypeModel];

//         final serialTankNo = index + 1; // Global serial tank number

//         return SizedBox(
//           width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
//           child: CommonTextFieldWidget(
//             header: "$fuelKey T$serialTankNo",
//             placeholder: "Enter Volume",
//             errorText: error,
//             controller: controllers[fieldKey]!,
//             onChanged: (value) {
//               ref.read(sellerMarginProvider.notifier).setFuelTypeAmount(fieldKey, value);
//             },
//             isDecimal: true,
//             isLastField: false,
//           ),
//         );
//       }),
//     );
//   }
// }

// class _NoFuelTypesWidget extends StatelessWidget {
//   const _NoFuelTypesWidget();

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 250,
//       child: Center(
//         child: Text(
//           "No Fuel Types Available",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _ErrorWidget extends StatelessWidget {
//   final String error;
//   const _ErrorWidget(this.error);

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 250,
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Text(
//           "Error: $error",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       ),
//     );
//   }
// }

// extension ClosingVolumeMapper on ClosingVolumeResponses {
//   ClosingVolumeFuelTypeModel toFuelTypeModel() {
//     return ClosingVolumeFuelTypeModel(
//       fuelType: fuelType ?? '',
//       stockIds: fuelStockIds ?? [],
//       tankNumbers: tankNumbers ?? [],
//       closingVolume: (closingVolume ?? []).whereType<double>().toList(),
//     );
//   }
// }



// import 'dart:convert';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
// import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
// import 'package:efuelsoft/provider/closing_volume_provider.dart';

// class ClosingVolumeBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;
//   final String? saleId;
//   final String? saleDate;
//   final String openingBalance;

//   const ClosingVolumeBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//     required this.saleDate,
//     required this.openingBalance,
//     this.saleId,
//   });

//   @override
//   ConsumerState<ClosingVolumeBottomSheet> createState() =>
//       _ClosingVolumeBottomSheetState();
// }

// class _ClosingVolumeBottomSheetState
//     extends ConsumerState<ClosingVolumeBottomSheet> {
//   final Map<String, TextEditingController> _controllers = {};
//   final Map<String, String> _initialValues = {};

//   bool _isLoading = false;
//   int petrolPumpId = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadPumpId();
//   }

//   Future<void> _loadPumpId() async {
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     for (final c in _controllers.values) {
//       c.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.closingVolumeUrl,
//     });

//     final cachedResponses =
//         ref.read(salesCalculationCacheProvider).closingResponses;

//     final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes =
//         widget.isEdit
//             ? AsyncValue.data(
//                 cachedResponses.map((e) => e.toFuelTypeModel()).toList(),
//               )
//             : ref.watch(getClosingVolumeProvider(params));

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: fuelTypes.when(
//         loading: () =>
//             const SizedBox(height: 250, child: Center(child: ColorLoader3())),
//         error: (e, _) => _ErrorWidget(e.toString()),
//         data: (list) {
//           if (list.isEmpty) return const _NoFuelTypesWidget();
//           _initializeControllers(list);
//           return _buildForm(context, list);
//         },
//       ),
//     );
//   }

//   // --------------------------------------------------
//   // CONTROLLER INITIALIZATION (CREATE + EDIT SAFE)
//   // --------------------------------------------------
//   void _initializeControllers(List<ClosingVolumeFuelTypeModel> list) {
//     final providerValues = ref.read(closingVolumeProvider);

//     for (final fuel in list) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final apiVolumes = fuel.closingVolume ?? [];

//       for (int i = 0; i < tanks.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';

//         final apiValue = i < apiVolumes.length
//             ? apiVolumes[i].toString()
//             : '';

//         final providerValue = providerValues[key];
//         final effectiveValue = providerValue ?? apiValue;

//         if (!_controllers.containsKey(key)) {
//           final controller =
//               TextEditingController(text: effectiveValue);

//           controller.addListener(() {
//             ref
//                 .read(closingVolumeProvider.notifier)
//                 .setValue(key, controller.text);
//           });

//           _controllers[key] = controller;
//           _initialValues[key] = apiValue;

//           if (effectiveValue.isNotEmpty) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               ref
//                   .read(closingVolumeProvider.notifier)
//                   .setValue(key, effectiveValue);
//             });
//           }
//         }
//       }
//     }
//   }

//   // --------------------------------------------------
//   // UI
//   // --------------------------------------------------
//   Widget _buildForm(
//       BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const DragIndicatorWidget(),
//           const SizedBox(height: 12),
//           Text(widget.header,
//               style: AppStyles.customTextStyle(
//                   context, Constant.BLACK_PRIMARY,
//                   FontWeight.w600, 20)),
//           const SizedBox(height: 16),
//           _FuelTypeFields(fuelTypes: fuelTypes, controllers: _controllers),
//           const SizedBox(height: 20),
//           _buildSubmitButton(fuelTypes),
//         ],
//       ),
//     );
//   }

//     Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SizedBox(
//       width: double.infinity,
//       height: Constant.CONTAINER_SIZE_48,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Constant.GREEN_PRIMARY,
//           foregroundColor: Constant.WHITE_PRIMARY,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(Constant.SIZE_10),
//           ),
//         ),
//         onPressed: () => _handleSubmit(fuelTypes),
//         child: Text('Continue',
//             style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                 FontWeight.w500, Constant.CONTAINER_SIZE_16)),
//       ),
//     );
//   }

//   // --------------------------------------------------
//   // SUBMIT
//   // --------------------------------------------------
//   void _handleSubmit(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     bool allFilled = true;

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         final key = '${fuel.fuelType}-$tank';
//         if (_controllers[key]?.text.trim().isEmpty ?? true) {
//           allFilled = false;
//         }
//       }
//     }

//     if (!allFilled) {
//       Utils.showToasts(
//         "Please fill all the closing data fields",
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     _submitToApi(fuelTypes);
//   }

//   Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
//     setState(() => _isLoading = true);

//     final Map<String, ClosingVolumeInputs> merged = {};

//     for (final fuel in fuelTypes) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final stockIds = fuel.stockIds ?? [];

//       for (int i = 0; i < tanks.length && i < stockIds.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';
//         final value =
//             double.tryParse(_controllers[key]?.text ?? '');

//         if (value != null) {
//           merged.putIfAbsent(
//             fuelKey,
//             () => ClosingVolumeInputs(
//               fuelType: fuelKey,
//               tankNumbers: [],
//               fuelStockIds: [],
//               closingVolume: [],
//             ),
//           );

//           merged[fuelKey]!
//             ..tankNumbers!.add(tanks[i])
//             ..fuelStockIds!.add(stockIds[i])
//             ..closingVolume!.add(value.round());
//         }
//       }
//     }

//     ref
//         .read(salesCalculationProvider.notifier)
//         .setClosingVolumes(merged.values.toList());

//     setState(() => _isLoading = false);

//     NavUtil.navigateToPushScreen(
//       context,
//       SaleCalculationPreview(
//         isEdit: widget.isEdit,
//         saleId: widget.saleId,
//         saleDate: widget.saleDate,
//         openingBalance: widget.openingBalance,
//       ),
//     );
//   }
// }

// // --------------------------------------------------
// // FUEL FIELDS
// // --------------------------------------------------
// class _FuelTypeFields extends ConsumerWidget {
//   final List<ClosingVolumeFuelTypeModel> fuelTypes;
//   final Map<String, TextEditingController> controllers;

//   const _FuelTypeFields({
//     required this.fuelTypes,
//     required this.controllers,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final items = <Map<String, dynamic>>[];

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         items.add({'fuel': fuel, 'tank': tank});
//       }
//     }

//     return Wrap(
//       spacing: 12,
//       runSpacing: 12,
//       children: List.generate(items.length, (i) {
//         final fuel = items[i]['fuel'] as ClosingVolumeFuelTypeModel;
//         final tank = items[i]['tank'] as int;
//         final key = '${fuel.fuelType}-$tank';

//         return SizedBox(
//           width: (MediaQuery.of(context).size.width - 44) / 2,
//           child: CommonTextFieldWidget(
//             header: '${fuel.fuelType} T${i + 1}',
//             controller: controllers[key]!,
//             placeholder: 'Enter Volume',
//             isDecimal: true,
//           ),
//         );
//       }),
//     );
//   }
// }

// // --------------------------------------------------
// // HELPERS
// // --------------------------------------------------
// class _NoFuelTypesWidget extends StatelessWidget {
//   const _NoFuelTypesWidget();

//   @override
//   Widget build(BuildContext context) {
//     return const SizedBox(
//       height: 250,
//       child: Center(child: Text("No Fuel Types Available")),
//     );
//   }
// }

// class _ErrorWidget extends StatelessWidget {
//   final String error;
//   const _ErrorWidget(this.error);

//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text("Error: $error"));
//   }
// }

// // --------------------------------------------------
// // ✅ REQUIRED EXTENSION (FIXES YOUR ERROR)
// // --------------------------------------------------
// extension ClosingVolumeMapper on ClosingVolumeResponses {
//   ClosingVolumeFuelTypeModel toFuelTypeModel() {
//     return ClosingVolumeFuelTypeModel(
//       fuelType: fuelType ?? '',
//       stockIds: fuelStockIds ?? [],
//       tankNumbers: tankNumbers ?? [],
//       closingVolume:
//           (closingVolume ?? []).map((e) => e).toList(),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
// import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
// import 'package:efuelsoft/provider/closing_volume_provider.dart';

// class ClosingVolumeBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;
//   final String? saleId;
//   final String? saleDate;
//   final String openingBalance;

//   const ClosingVolumeBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//     required this.saleDate,
//     required this.openingBalance,
//     this.saleId,
//   });

//   @override
//   ConsumerState<ClosingVolumeBottomSheet> createState() =>
//       _ClosingVolumeBottomSheetState();
// }

// class _ClosingVolumeBottomSheetState
//     extends ConsumerState<ClosingVolumeBottomSheet> {
//   final Map<String, TextEditingController> _controllers = {};
//   final Map<String, String> _initialValues = {};

//   bool _isLoading = false;
//   int petrolPumpId = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadPumpId();
//   }

//   Future<void> _loadPumpId() async {
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     if (mounted) {
//       setState(() {});
//     }
//   }

//   @override
//   void dispose() {
//     for (final c in _controllers.values) {
//       c.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ✅ IMPORTANT FIX: Wait until petrolPumpId is loaded
//     if (petrolPumpId == 0) {
//       return const Padding(
//         padding: EdgeInsets.all(16),
//         child: SizedBox(
//           height: 250,
//           child: Center(child: ColorLoader3()),
//         ),
//       );
//     }

//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.closingVolumeUrl,
//     });

//     final cachedResponses =
//         ref.read(salesCalculationCacheProvider).closingResponses;

//     final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes =
//         widget.isEdit
//             ? AsyncValue.data(
//                 cachedResponses.map((e) => e.toFuelTypeModel()).toList(),
//               )
//             : ref.watch(getClosingVolumeProvider(params));

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: fuelTypes.when(
//         loading: () =>
//             const SizedBox(height: 250, child: Center(child: ColorLoader3())),
//         error: (e, _) => _ErrorWidget(e.toString()),
//         data: (list) {
//           if (list.isEmpty) return const _NoFuelTypesWidget();
//           _initializeControllers(list);
//           return _buildForm(context, list);
//         },
//       ),
//     );
//   }

//   // --------------------------------------------------
//   // CONTROLLER INITIALIZATION
//   // --------------------------------------------------
//   void _initializeControllers(List<ClosingVolumeFuelTypeModel> list) {
//     final providerValues = ref.read(closingVolumeProvider);

//     for (final fuel in list) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final apiVolumes = fuel.closingVolume ?? [];

//       for (int i = 0; i < tanks.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';

//         final apiValue =
//             i < apiVolumes.length ? apiVolumes[i].toString() : '';

//         final providerValue = providerValues[key];
//         final effectiveValue = providerValue ?? apiValue;

//         if (!_controllers.containsKey(key)) {
//           final controller = TextEditingController(text: effectiveValue);

//           controller.addListener(() {
//             ref
//                 .read(closingVolumeProvider.notifier)
//                 .setValue(key, controller.text);
//           });

//           _controllers[key] = controller;
//           _initialValues[key] = apiValue;

//           if (effectiveValue.isNotEmpty) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               ref
//                   .read(closingVolumeProvider.notifier)
//                   .setValue(key, effectiveValue);
//             });
//           }
//         }
//       }
//     }
//   }

//   // --------------------------------------------------
//   // UI
//   // --------------------------------------------------
//   Widget _buildForm(
//       BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const DragIndicatorWidget(),
//           const SizedBox(height: 12),
//           Text(
//             widget.header,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w600,
//               20,
//             ),
//           ),
//           const SizedBox(height: 16),
//           _FuelTypeFields(fuelTypes: fuelTypes, controllers: _controllers),
//           const SizedBox(height: 20),
//           _buildSubmitButton(fuelTypes),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SizedBox(
//       width: double.infinity,
//       height: Constant.CONTAINER_SIZE_48,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Constant.GREEN_PRIMARY,
//           foregroundColor: Constant.WHITE_PRIMARY,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(Constant.SIZE_10),
//           ),
//         ),
//         onPressed: () => _handleSubmit(fuelTypes),
//         child: Text(
//           'Continue',
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.WHITE_PRIMARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//       ),
//     );
//   }

//   // --------------------------------------------------
//   // SUBMIT
//   // --------------------------------------------------
//   void _handleSubmit(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     bool allFilled = true;

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         final key = '${fuel.fuelType}-$tank';
//         if (_controllers[key]?.text.trim().isEmpty ?? true) {
//           allFilled = false;
//         }
//       }
//     }

//     if (!allFilled) {
//       Utils.showToasts(
//         "Please fill all the closing data fields",
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     _submitToApi(fuelTypes);
//   }

//   Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
//     setState(() => _isLoading = true);

//     final Map<String, ClosingVolumeInputs> merged = {};

//     for (final fuel in fuelTypes) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final stockIds = fuel.stockIds ?? [];

//       for (int i = 0; i < tanks.length && i < stockIds.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';
//         final value =
//             double.tryParse(_controllers[key]?.text ?? '');

//         if (value != null) {
//           merged.putIfAbsent(
//             fuelKey,
//             () => ClosingVolumeInputs(
//               fuelType: fuelKey,
//               tankNumbers: [],
//               fuelStockIds: [],
//               closingVolume: [],
//             ),
//           );

//           merged[fuelKey]!
//             ..tankNumbers!.add(tanks[i])
//             ..fuelStockIds!.add(stockIds[i])
//             ..closingVolume!.add(value.round());
//         }
//       }
//     }

//      print("Closing Volume Payload to API:");
//   for (var entry in merged.entries) {
//     print(
//         "${entry.key}: tanks=${entry.value.tankNumbers}, stockIds=${entry.value.fuelStockIds}, closingVolumes=${entry.value.closingVolume}");
//   }

//     ref
//         .read(salesCalculationProvider.notifier)
//         .setClosingVolumes(merged.values.toList());

//     setState(() => _isLoading = false);

//     NavUtil.navigateToPushScreen(
//       context,
//       SaleCalculationPreview(
//         isEdit: widget.isEdit,
//         saleId: widget.saleId,
//         saleDate: widget.saleDate,
//         openingBalance: widget.openingBalance,
//       ),
//     );
//   }
// }

// // --------------------------------------------------
// // FUEL FIELDS
// // --------------------------------------------------
// class _FuelTypeFields extends ConsumerWidget {
//   final List<ClosingVolumeFuelTypeModel> fuelTypes;
//   final Map<String, TextEditingController> controllers;

//   const _FuelTypeFields({
//     required this.fuelTypes,
//     required this.controllers,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final items = <Map<String, dynamic>>[];

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         items.add({'fuel': fuel, 'tank': tank});
//       }
//     }

//     return Wrap(
//       spacing: 12,
//       runSpacing: 12,
//       children: List.generate(items.length, (i) {
//         final fuel = items[i]['fuel'] as ClosingVolumeFuelTypeModel;
//         final tank = items[i]['tank'] as int;
//         final key = '${fuel.fuelType}-$tank';

//         return SizedBox(
//           width: (MediaQuery.of(context).size.width - 44) / 2,
//           child: CommonTextFieldWidget(
//             header: '${fuel.fuelType} T${i + 1}',
//             controller: controllers[key]!,
//             placeholder: 'Enter Volume',
//             isDecimal: true,
//           ),
//         );
//       }),
//     );
//   }
// }

// // --------------------------------------------------
// // HELPERS
// // --------------------------------------------------
// class _NoFuelTypesWidget extends StatelessWidget {
//   const _NoFuelTypesWidget();

//   @override
//   Widget build(BuildContext context) {
//     return const SizedBox(
//       height: 250,
//       child: Center(child: Text("No Fuel Types Available")),
//     );
//   }
// }

// class _ErrorWidget extends StatelessWidget {
//   final String error;
//   const _ErrorWidget(this.error);

//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text("Error: $error"));
//   }
// }

// // --------------------------------------------------
// // EXTENSION
// // --------------------------------------------------
// extension ClosingVolumeMapper on ClosingVolumeResponses {
//   ClosingVolumeFuelTypeModel toFuelTypeModel() {
//     return ClosingVolumeFuelTypeModel(
//       fuelType: fuelType ?? '',
//       stockIds: fuelStockIds ?? [],
//       tankNumbers: tankNumbers ?? [],
//       closingVolume: (closingVolume ?? []).toList(),
//     );
//   }
// }


// import 'dart:convert';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
// import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';
// import 'package:efuelsoft/provider/closing_volume_provider.dart';

// class ClosingVolumeBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final bool isEdit;
//   final String? saleId;
//   final String? saleDate;
//   final String openingBalance;

//   const ClosingVolumeBottomSheet({
//     super.key,
//     required this.header,
//     required this.isEdit,
//     required this.saleDate,
//     required this.openingBalance,
//     this.saleId,
//   });

//   @override
//   ConsumerState<ClosingVolumeBottomSheet> createState() =>
//       _ClosingVolumeBottomSheetState();
// }

// class _ClosingVolumeBottomSheetState
//     extends ConsumerState<ClosingVolumeBottomSheet> {
//   final Map<String, TextEditingController> _controllers = {};
//   bool _isLoading = false;
//   int petrolPumpId = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadPumpId();
//   }

//   Future<void> _loadPumpId() async {
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     if (mounted) setState(() {});
//   }

//   @override
//   void dispose() {
//     for (final c in _controllers.values) c.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (petrolPumpId == 0) {
//       return const Padding(
//         padding: EdgeInsets.all(16),
//         child: SizedBox(height: 250, child: Center(child: ColorLoader3())),
//       );
//     }

//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.closingVolumeUrl,
//     });

//     final cachedResponses =
//         ref.watch(salesCalculationCacheProvider).closingResponses;

//       Utils.printLog(cachedResponses.isEmpty
//           ? "No cached closing volume responses"
//           : "Cached responses count: ${cachedResponses.length}, first fuel type: ${cachedResponses.iterator.current.fuelType}");

//     final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes =
//         widget.isEdit
//             ? AsyncValue.data(
//                 cachedResponses.map((e) => e.toFuelTypeModel()).toList(),
//               )
//             : ref.watch(getClosingVolumeProvider(params));

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Card(
//           color: Colors.grey[100],
//           margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           child: Padding(
//             padding: const EdgeInsets.all(8),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('Debug — petrolPumpId: $petrolPumpId  cacheCount: ${cachedResponses.length}'),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing: 8,
//                   children: [
//                     ElevatedButton(
//                       onPressed: () => ref.refresh(getClosingVolumeProvider(params)),
//                       child: const Text('Refetch'),
//                     ),
//                     ElevatedButton(
//                       onPressed: () => ref.read(salesCalculationCacheProvider.notifier).clearData(),
//                       child: const Text('Clear Cache'),
//                     ),
//                   ],
//                 ),
//                 if (cachedResponses.isNotEmpty) ...[
//                   const SizedBox(height: 8),
//                   Text('Cached first: ${cachedResponses.first.toString()}',
//                       maxLines: 2, overflow: TextOverflow.ellipsis),
//                 ],
//               ],
//             ),
//           ),
//         ),

//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: fuelTypes.when(
//             loading: () =>
//                 const SizedBox(height: 250, child: Center(child: ColorLoader3())),
//             error: (e, _) => _ErrorWidget(e.toString()),
//             data: (list) {
//               if (list.isEmpty) return const _NoFuelTypesWidget();
//               _initializeControllers(list);
//               return _buildForm(context, list);
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   // --------------------------------------------------
//   // CONTROLLER INITIALIZATION
//   // --------------------------------------------------
//   void _initializeControllers(List<ClosingVolumeFuelTypeModel> list) {
//     final providerValues = ref.watch(closingVolumeProvider);

//     for (final fuel in list) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final apiVolumes = fuel.closingVolume ?? [];

//       for (int i = 0; i < tanks.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';
//         final apiValue = i < apiVolumes.length ? apiVolumes[i].toString() : '';
//         final providerValue = providerValues[key];
//         final effectiveValue = providerValue ?? apiValue;

//         if (!_controllers.containsKey(key)) {
//           final controller = TextEditingController(text: effectiveValue);
//           controller.addListener(() {
//             ref.read(closingVolumeProvider.notifier).setValue(key, controller.text);
//           });

//           _controllers[key] = controller;

//           // Immediately update provider
//           if (effectiveValue.isNotEmpty) {
//             ref.read(closingVolumeProvider.notifier).setValue(key, effectiveValue);
//           }
//         }
//       }
//     }
//   }

//   // --------------------------------------------------
//   // UI
//   // --------------------------------------------------
//   Widget _buildForm(BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const DragIndicatorWidget(),
//           const SizedBox(height: 12),
//           Text(widget.header,
//               style: AppStyles.customTextStyle(
//                   context, Constant.BLACK_PRIMARY, FontWeight.w600, 20)),
//           const SizedBox(height: 16),
//           _FuelTypeFields(fuelTypes: fuelTypes, controllers: _controllers),
//           const SizedBox(height: 20),
//           _buildSubmitButton(fuelTypes),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SizedBox(
//       width: double.infinity,
//       height: Constant.CONTAINER_SIZE_48,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Constant.GREEN_PRIMARY,
//           foregroundColor: Constant.WHITE_PRIMARY,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(Constant.SIZE_10),
//           ),
//         ),
//         onPressed: () => _handleSubmit(fuelTypes),
//         child: Text(
//           'Continue',
//           style: AppStyles.customTextStyle(
//               context, Constant.WHITE_PRIMARY, FontWeight.w500, Constant.CONTAINER_SIZE_16),
//         ),
//       ),
//     );
//   }

//   // --------------------------------------------------
//   // SUBMIT
//   // --------------------------------------------------
//   void _handleSubmit(List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     bool allFilled = true;

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         final key = '${fuel.fuelType}-$tank';
//         if (_controllers[key]?.text.trim().isEmpty ?? true) allFilled = false;
//       }
//     }

//     if (!allFilled) {
//       Utils.showToasts(
//         "Please fill all the closing data fields",
//         context,
//         ToastGravity.CENTER,
//       );
//       return;
//     }

//     _submitToApi(fuelTypes);
//   }

//   Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
//     setState(() => _isLoading = true);
//     final Map<String, ClosingVolumeInputs> merged = {};

//     for (final fuel in fuelTypes) {
//       final fuelKey = fuel.fuelType ?? '';
//       final tanks = fuel.tankNumbers ?? [];
//       final stockIds = fuel.stockIds ?? [];

//       for (int i = 0; i < tanks.length && i < stockIds.length; i++) {
//         final key = '$fuelKey-${tanks[i]}';
//         final value = double.tryParse(_controllers[key]?.text ?? '');
//         if (value != null) {
//           merged.putIfAbsent(
//             fuelKey,
//             () => ClosingVolumeInputs(
//               fuelType: fuelKey,
//               tankNumbers: [],
//               fuelStockIds: [],
//               closingVolume: [],
//             ),
//           );

//           merged[fuelKey]!
//             ..tankNumbers!.add(tanks[i])
//             ..fuelStockIds!.add(stockIds[i])
//             ..closingVolume!.add(value.round());
//         }
//       }
//     }

//     debugPrint("Closing Volume Payload to API:");
//     for (var entry in merged.entries) {
//       debugPrint(
//           "${entry.key}: tanks=${entry.value.tankNumbers}, stockIds=${entry.value.fuelStockIds}, closingVolumes=${entry.value.closingVolume}");
//     }

//     ref.read(salesCalculationProvider.notifier).setClosingVolumes(merged.values.toList());
//     setState(() => _isLoading = false);

//     NavUtil.navigateToPushScreen(
//       context,
//       SaleCalculationPreview(
//         isEdit: widget.isEdit,
//         saleId: widget.saleId,
//         saleDate: widget.saleDate,
//         openingBalance: widget.openingBalance,
//       ),
//     );
//   }
// }

// // --------------------------------------------------
// // FUEL FIELDS
// // --------------------------------------------------
// class _FuelTypeFields extends ConsumerWidget {
//   final List<ClosingVolumeFuelTypeModel> fuelTypes;
//   final Map<String, TextEditingController> controllers;

//   const _FuelTypeFields({
//     required this.fuelTypes,
//     required this.controllers,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final items = <Map<String, dynamic>>[];

//     for (final fuel in fuelTypes) {
//       for (final tank in fuel.tankNumbers ?? []) {
//         items.add({'fuel': fuel, 'tank': tank});
//       }
//     }

//     return Wrap(
//       spacing: 12,
//       runSpacing: 12,
//       children: List.generate(items.length, (i) {
//         final fuel = items[i]['fuel'] as ClosingVolumeFuelTypeModel;
//         final tank = items[i]['tank'] as int;
//         final key = '${fuel.fuelType}-$tank';

//         return SizedBox(
//           width: (MediaQuery.of(context).size.width - 44) / 2,
//           child: CommonTextFieldWidget(
//             header: '${fuel.fuelType} T${i + 1}',
//             controller: controllers[key]!,
//             placeholder: 'Enter Volume',
//             isDecimal: true,
//           ),
//         );
//       }),
//     );
//   }
// }

// // --------------------------------------------------
// // HELPERS
// // --------------------------------------------------
// class _NoFuelTypesWidget extends StatelessWidget {
//   const _NoFuelTypesWidget();

//   @override
//   Widget build(BuildContext context) {
//     return const SizedBox(
//       height: 250,
//       child: Center(child: Text("No Fuel Types ")),
//     );
//   }
// }

// class _ErrorWidget extends StatelessWidget {
//   final String error;
//   const _ErrorWidget(this.error);

//   @override
//   Widget build(BuildContext context) {
//     return Center(child: Text("Error: $error"));
//   }
// }

// // --------------------------------------------------
// // EXTENSION
// // --------------------------------------------------
// extension ClosingVolumeMapper on ClosingVolumeResponses {
//   ClosingVolumeFuelTypeModel toFuelTypeModel() {
//     return ClosingVolumeFuelTypeModel(
//       fuelType: fuelType ?? '',
//       stockIds: fuelStockIds ?? [],
//       tankNumbers: tankNumbers ?? [],
//       closingVolume: (closingVolume ?? []).toList(),
//     );
//   }
// }

