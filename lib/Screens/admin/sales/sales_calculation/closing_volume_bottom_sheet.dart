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

              // Populate controllers
              for (final fuelType in fuelTypeList) {
                final fuelKey = fuelType.fuelType ?? '';
                final tankNumbers = fuelType.tankNumbers ?? [];
                final volumes = fuelType.closingVolume ?? [];

                for (int i = 0; i < tankNumbers.length; i++) {
                  final fieldKey = "$fuelKey-${tankNumbers[i]}";
                  final value =
                      (volumes.length > i) ? volumes[i].toString() : '';

                  // if (!_controllers.containsKey(fieldKey)) {
                  //   // On edit, prefer cached (value) instead of provider
                  //   final initialText = widget.isEdit
                  //       ? value
                  //       : ref.read(closingVolumeProvider)[fieldKey] ?? value;

                  //   final controller = TextEditingController(text: initialText);

                  //   controller.addListener(() {
                  //     ref
                  //         .read(closingVolumeProvider.notifier)
                  //         .setValue(fieldKey, controller.text);
                  //   });

                  //   _controllers[fieldKey] = controller;
                  //   _initialValues[fieldKey] = value;
                  // } else {
                  //   // 🔑 Update controller text when editing to ensure prefill
                  //   if (widget.isEdit) {
                  //     _controllers[fieldKey]!.text = value;
                  //   }
                  // }

                  if (!_controllers.containsKey(fieldKey)) {
                    final initialText = widget.isEdit
                        ? value
                        : ref.read(closingVolumeProvider)[fieldKey] ?? value;

                    final controller = TextEditingController(text: initialText);

                    controller.addListener(() {
                      ref
                          .read(closingVolumeProvider.notifier)
                          .setValue(fieldKey, controller.text);
                    });

                    _controllers[fieldKey] = controller;
                    _initialValues[fieldKey] = value;

                    // 🔥 ensure provider also has this prefilled value
                    if (initialText.isNotEmpty) {
                      ref
                          .read(closingVolumeProvider.notifier)
                          .setValue(fieldKey, initialText);
                    }
                  } else {
                    if (widget.isEdit) {
                      _controllers[fieldKey]!.text = value;

                      // 🔥 also sync updated text into provider
                      if (value.isNotEmpty) {
                        ref
                            .read(closingVolumeProvider.notifier)
                            .setValue(fieldKey, value);
                      }
                    }
                  }
                }
              }

              return _buildForm(context, fuelTypeList);
            },
            loading: () =>
                SizedBox(height: 250, child: Center(child: ColorLoader3())),
            error: (err, stack) {
              Utils.printLog("err $err");
              return SizedBox(
                height: 250,
                child: Padding(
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
          const DragIndicatorWidget(),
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
                      header: "$fuelKey T$tankNo",
                      placeholder: "Enter Volume",
                      errorText: error,
                      controller: _controllers[fieldKey]!,
                      onChanged: (value) {
                        ref
                            .read(sellerMarginProvider.notifier)
                            .setFuelTypeAmount(fieldKey, value);
                      },
                      isDecimalEnable: true,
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
    FocusScope.of(context).requestFocus(FocusNode());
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
