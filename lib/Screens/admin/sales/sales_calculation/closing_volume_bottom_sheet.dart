import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/view_sales_calculation_model.dart';
import 'package:efuelsoft/provider/SalesCalculationProvider/edit_sales_calculation_notifier.dart';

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
        ref.watch(salesCalculationCacheProvider).closingResponses;

    final AsyncValue<List<ClosingVolumeFuelTypeModel>> fuelTypes = widget.isEdit
        ? AsyncValue.data(
            cachedClosingResponses.map((e) => e.toFuelTypeModel()).toList())
        : ref.watch(getClosingVolumeProvider(params));

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          fuelTypes.when(
            data: (fuelTypeList) {
              if (fuelTypeList.isEmpty) {
                return Center(
                  child: Text(
                    "No Fuel Types Available",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                );
              }

              // Populate controllers
              for (final fuelType in fuelTypeList) {
                final fuelKey = fuelType.fuelType ?? '';
                final tankNumbers = fuelType.tankNumbers ?? [];
                final volumes = fuelType.closingVolume ?? [];

                for (int i = 0; i < tankNumbers.length; i++) {
                  final fieldKey = "$fuelKey-${tankNumbers[i]}";
                  final value =
                      (volumes.length > i) ? volumes[i].toString() : '';

                  if (!_controllers.containsKey(fieldKey)) {
                    final controller = TextEditingController(text: value);
                    _controllers[fieldKey] = controller;
                    _initialValues[fieldKey] = value;
                  }
                }
              }

              return _buildForm(context, fuelTypeList);
            },
            loading: () =>
                SizedBox(height: 250, child: Center(child: ColorLoader3())),
            error: (err, stack) {
              Utils.printLog("err $err");
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Error: $err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              );
            },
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

  Widget _buildForm(
      BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopIndicator(),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          Text(widget.header,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_20)),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: fuelTypes.expand((fuelType) {
              final fuelKey = fuelType.fuelType ?? '';
              final tankNumbers = fuelType.tankNumbers ?? [];

              return tankNumbers.map((tankNo) {
                final fieldKey = '$fuelKey-$tankNo';
                return SizedBox(
                  width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
                  child: Consumer(builder: (context, ref, _) {
                    final error = ref
                        .watch(sellerMarginProvider)
                        .fuelTypeErrors[fuelType];
                    return CommonTextFieldWidget(
                      header: "$fuelKey - Tank $tankNo",
                      placeholder: "Enter Volume",
                      errorText: error,
                      controller: _controllers[fieldKey]!,
                      onChanged: (value) {
                        ref
                            .read(sellerMarginProvider.notifier)
                            .setFuelTypeAmount(fieldKey, value);
                      },
                      isNumberEnable: true,
                      isLastField: false,
                    );
                  }),
                );
              });
            }).toList(),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _buildSubmitButton(fuelTypes),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }

  Widget _buildTopIndicator() => Center(
        child: Container(
          width: Constant.CONTAINER_SIZE_40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _buildSubmitButton(List<ClosingVolumeFuelTypeModel> fuelTypes) {
    return SizedBox(
      width: double.infinity,
      height: Constant.CONTAINER_SIZE_48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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

    for (final fuelType in fuelTypes) {
      final fuelKey = fuelType.fuelType ?? '';
      final tankNumbers = fuelType.tankNumbers ?? [];

      for (final tank in tankNumbers) {
        final key = "$fuelKey-$tank";
        final value = _controllers[key]?.text ?? '';

        if (widget.isEdit && value != _initialValues[key]) {
          hasChanges = true;
        }

        notifier.setFuelTypeAmount(key, value);
      }
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Update",
      message:
          "Please ensure the sales margin details entered are accurate. Do you want to proceed?",
      onConfirm: () => _submitToApi(fuelTypes),
    );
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

      if (tankNumbers.length != fuelStockIds.length) {
        Utils.printLog(
            '⚠️ Mismatch: $fuelKey has ${tankNumbers.length} tanks and ${fuelStockIds.length} stockIds');
      }

      for (int i = 0; i < safeLength; i++) {
        final tank = tankNumbers[i];
        final fuelStockId = fuelStockIds[i];
        final key = "$fuelKey-$tank";

        final text = _controllers[key]?.text.trim() ?? '';
        final closingVolDouble = double.tryParse(text);
        final closingVol = closingVolDouble?.round();

        if (closingVol != null) {
          if (mergedInputs.containsKey(fuelKey)) {
            final existing = mergedInputs[fuelKey]!;
            existing.tankNumbers?.add(tank);
            existing.fuelStockIds?.add(fuelStockId);
            existing.closingVolume?.add(closingVol);
          } else {
            mergedInputs[fuelKey] = ClosingVolumeInputs(
              fuelType: fuelKey,
              tankNumbers: [tank],
              fuelStockIds: [fuelStockId],
              closingVolume: [closingVol],
            );
          }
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
//     var params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': NetworkUrl.closingVolumeUrl,
//     });

//     final fuelTypes = ref.watch(getClosingVolumeProvider(params));

//     return Padding(
//       padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
//       child: Stack(
//         children: [
//           fuelTypes.when(
//             data: (fuelTypeList) {
//               if (fuelTypeList == null || fuelTypeList.isEmpty) {
//                 return Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: Text(
//                     "No Fuel Types Available",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 );
//               }

//               for (final type in fuelTypeList) {
//                 final fuelKey = type.fuelType ?? '';
//                 if (!_controllers.containsKey(fuelKey)) {
//                   _controllers[fuelKey] = TextEditingController();
//                 }
//               }

//               return _buildForm(context, fuelTypeList);
//             },
//             loading: () =>
//                 SizedBox(height: 250, child: Center(child: ColorLoader3())),
//             error: (err, stack) {
//               Utils.printLog("$err");
//               return SizedBox(
//                 height: 250,
//                 child: Padding(
//                   padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
//                   child: Text(
//                     "Error: $err",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//           if (_isLoading)
//             SizedBox(
//                 height: Constant.CONTAINER_SIZE_250,
//                 child: Center(child: ColorLoader3())),
//         ],
//       ),
//     );
//   }

//   Widget _buildForm(
//       BuildContext context, List<ClosingVolumeFuelTypeModel> fuelTypes) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildTopIndicator(),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           Text(widget.header,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   FontWeight.w600, Constant.CONTAINER_SIZE_20)),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           Wrap(
//             spacing: 12,
//             runSpacing: 12,
//             children: fuelTypes.expand((fuelType) {
//               final fuelKey = fuelType.fuelType ?? '';
//               final tankNumbers = fuelType.tankNumbers ?? [];

//               return tankNumbers.map((tankNo) {
//                 // Unique key using fuelType + tankNo
//                 final fieldKey = '$fuelKey-$tankNo';

//                 // Initialize controller if not already present
//                 if (!_controllers.containsKey(fieldKey)) {
//                   _controllers[fieldKey] = TextEditingController();
//                 }

//                 return SizedBox(
//                   width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
//                   child: Consumer(builder: (context, ref, _) {
//                     final error = ref
//                         .watch(sellerMarginProvider)
//                         .fuelTypeErrors[fuelType];

//                     return CommonTextFieldWidget(
//                       header: "$fuelKey - Tank $tankNo",
//                       placeholder: "Enter Volume",
//                       errorText: error,
//                       controller:
//                           _controllers[fieldKey] ?? TextEditingController(),
//                       onChanged: (value) {
//                         ref
//                             .read(sellerMarginProvider.notifier)
//                             .setFuelTypeAmount(fieldKey, value);
//                       },
//                       isNumberEnable: true,
//                       isLastField: false,
//                     );
//                   }),
//                 );
//               });
//             }).toList(),
//           ),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           _buildSubmitButton(fuelTypes),
//           SizedBox(height: Constant.CONTAINER_SIZE_20),
//         ],
//       ),
//     );
//   }

//   Widget _buildTopIndicator() {
//     return Center(
//       child: Container(
//         width: Constant.CONTAINER_SIZE_40,
//         height: 4,
//         decoration: BoxDecoration(
//           color: Colors.grey[400],
//           borderRadius: BorderRadius.circular(2),
//         ),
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
//             borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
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

//     for (final fuelType in fuelTypes) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];

//       for (final tank in tankNumbers) {
//         final key = "$fuelKey-$tank";
//         final value = _controllers[key]?.text ?? '';
//         notifier.setFuelTypeAmount(key, value);
//       }
//     }

//     final updatedState = ref.read(sellerMarginProvider);

//     Utils.showCustomDialogueBox(
//       context: context,
//       title: "Confirm Update",
//       message:
//           "Please ensure the sales margin details entered are accurate. Do you want to proceed?",
//       onConfirm: () => _submitToApi(fuelTypes),
//     );
//   }

//   Future<void> _submitToApi(List<ClosingVolumeFuelTypeModel> fuelTypes) async {
//     setState(() => _isLoading = true);

//     final Map<String, ClosingVolumeInputs> mergedInputs = {};

//     for (final fuelType in fuelTypes) {
//       final fuelKey = fuelType.fuelType ?? '';
//       final tankNumbers = fuelType.tankNumbers ?? [];
//       final fuelStockIds = fuelType.stockIds ?? [];

//       for (int i = 0; i < tankNumbers.length; i++) {
//         final tank = tankNumbers[i];
//         final fuelStockId = (i < fuelStockIds.length) ? fuelStockIds[i] : null;

//         final key = "$fuelKey-$tank";
//         final text = _controllers[key]?.text.trim() ?? '';
//         final closingVol = int.tryParse(text);

//         if (closingVol != null && fuelStockId != null) {
//           if (mergedInputs.containsKey(fuelKey)) {
//             final existing = mergedInputs[fuelKey]!;

//             existing.tankNumbers?.add(tank);
//             existing.fuelStockIds?.add(fuelStockId);
//             existing.closingVolume?.add(closingVol);
//           } else {
//             mergedInputs[fuelKey] = ClosingVolumeInputs(
//               fuelType: fuelKey,
//               tankNumbers: [tank],
//               fuelStockIds: [fuelStockId],
//               closingVolume: [closingVol],
//             );
//           }
//         }
//       }
//     }

//     final mergedList = mergedInputs.values.toList();
//     ref.read(salesCalculationProvider.notifier).setClosingVolumes(mergedList);

//     final savedData = ref.read(salesCalculationProvider);
//     final closingVolumeInputs = savedData.closingVolumeInputs;

//     Utils.printLog(
//       "Saved closingVolumeInputs: ${jsonEncode(closingVolumeInputs?.map((e) => e.toJson()).toList())}",
//     );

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
