import 'package:efuelsoft/common/app_imports.dart';

class FuelInputBottomSheet extends ConsumerStatefulWidget {
  final String fuelType;
  final int? existingId;

  const FuelInputBottomSheet({
    super.key,
    required this.fuelType,
    this.existingId,
  });

  @override
  ConsumerState<FuelInputBottomSheet> createState() =>
      _FuelInputBottomSheetState();
}

class _FuelInputBottomSheetState extends ConsumerState<FuelInputBottomSheet> {
  final TextEditingController litresController = TextEditingController();
  final TextEditingController baseValueController = TextEditingController();
  final TextEditingController vatController = TextEditingController();
  final TextEditingController tcsController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existingEntry =
        ref.read(fuelListProvider.notifier).getByFuelType(widget.fuelType);

    Utils.printLog("Existing Entery $existingEntry");
    if (existingEntry != null) {
      litresController.text = existingEntry.litres.toString();
      baseValueController.text = existingEntry.baseValue.toString();
      vatController.text = existingEntry.vat.toString();
      tcsController.text = existingEntry.tcs.toString();
      amountController.text = existingEntry.amount.toString();
    }
  }

  void _calculateTotalAmount() {
    final base = double.tryParse(baseValueController.text) ?? 0.0;

    double vat = 0.0;
    final fuel = widget.fuelType.toUpperCase();

    if (fuel == "MS" || fuel == "XP95") {
      vat = base * 0.28;
      vatController.text = vat.toStringAsFixed(2);
    } else if (fuel == "HSD" || fuel == "XG") {
      vat = base * 0.24;
      vatController.text = vat.toStringAsFixed(2);
    } else {
      vat = double.tryParse(vatController.text) ?? 0.0;
    }

    ref.read(addPurchaseProvider.notifier).setVat(vat.toStringAsFixed(2));

    final tcs = double.tryParse(tcsController.text) ?? 0.0;
    final total = base + vat + tcs;
    amountController.text = total.toStringAsFixed(2);

    ref.read(addPurchaseProvider.notifier).setMsAmount(amountController.text);
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addPurchaseProvider);
    final fuel = widget.fuelType.toUpperCase();

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DragIndicatorWidget(),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              Text(
                widget.fuelType,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              Row(
                children: [
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "${widget.fuelType} (In Liter)*",
                      placeholder: StringsUtil.ENTER_NUMBER,
                      errorText: validationState.litresError,
                      controller: litresController,
                      onChanged: (value) {
                        ref
                            .watch(addPurchaseProvider.notifier)
                            .setLitres(value);
                      },
                      isDecimalEnable: true,
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Base Value*",
                      placeholder: StringsUtil.ENTER_NUMBER,
                      errorText: validationState.baseValueError,
                      controller: baseValueController,
                      onChanged: (value) {
                        _calculateTotalAmount();
                        ref
                            .watch(addPurchaseProvider.notifier)
                            .setBaseValue(value);
                      },
                      isDecimalEnable: true,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.SIZE_10),
              Row(
                children: [
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "VAT*",
                      placeholder: StringsUtil.ENTER_NUMBER,
                      errorText: validationState.vatError,
                      controller: vatController,
                      onChanged: (value) {
                        _calculateTotalAmount();
                        ref.watch(addPurchaseProvider.notifier).setVat(value);
                      },
                      isDecimalEnable: true,
                      isReadOnly: fuel == "MS" ||
                          fuel == "XP95" ||
                          fuel == "HSD" ||
                          fuel == "XG",

                      // isReadOnly: widget.fuelType.toUpperCase() == "MS" ||
                      //     widget.fuelType.toUpperCase() == "HSD",
                    ),
                  ),
                  SizedBox(height: Constant.SIZE_10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "TCS*",
                      placeholder: StringsUtil.ENTER_NUMBER,
                      errorText: validationState.tcsError,
                      controller: tcsController,
                      onChanged: (value) {
                        _calculateTotalAmount();
                        ref.watch(addPurchaseProvider.notifier).setTcs(value);
                      },
                      isDecimalEnable: true,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Constant.SIZE_10),
              CommonTextFieldWidget(
                header: "${widget.fuelType} Amount*",
                placeholder: StringsUtil.ENTER_NUMBER,
                errorText: validationState.msAmountError,
                controller: amountController,
                onChanged: (value) =>
                    ref.watch(addPurchaseProvider.notifier).setMsAmount(value),
                isReadOnly: true,
                isDecimalEnable: true,
              ),
              SizedBox(height: Constant.CONTAINER_SIZE_20),
              SizedBox(
                width: double.infinity,
                height: Constant.CONTAINER_SIZE_48,
                child: ElevatedButton(
                  style: AppStyles.alertBoxButtonStyle(),
                  //  ElevatedButton.styleFrom(
                  //   backgroundColor: Constant.GREEN_PRIMARY,
                  //   foregroundColor: Constant.WHITE_PRIMARY,
                  //   shape: RoundedRectangleBorder(
                  //     borderRadius: BorderRadius.circular(Constant.SIZE_10),
                  //   ),
                  //   padding: EdgeInsets.symmetric(
                  //     vertical: Constant.CONTAINER_SIZE_12,
                  //   ),
                  // ),
                  onPressed: () {
                    final notifier = ref.read(addPurchaseProvider.notifier);
                    notifier.setLitres(litresController.text);
                    notifier.setBaseValue(baseValueController.text);
                    notifier.setVat(vatController.text);
                    notifier.setTcs(tcsController.text);
                    notifier.setMsAmount(amountController.text);

                    if (notifier.isValid) {
                      final entry = FuelEntry(
                        id: widget.existingId,
                        fuelType: widget.fuelType,
                        litres: double.tryParse(litresController.text) ?? 0.0,
                        baseValue:
                            double.tryParse(baseValueController.text) ?? 0.0,
                        vat: double.tryParse(vatController.text) ?? 0.0,
                        tcs: double.tryParse(tcsController.text) ?? 0.0,
                        amount: double.tryParse(amountController.text) ?? 0.0,
                      );

                      ref.read(fuelListProvider.notifier).addOrUpdate(entry);
                      Utils.printLog("New Entry ${entry.toJson()}");

                      Navigator.pop(context);
                    } else {
                      Utils.showToasts(StringsUtil.MANDATORY_FIELDS_TEXT,
                          context, ToastGravity.CENTER);
                    }
                  },
                  child: Text(
                    StringsUtil.SUBMIT_TEXT,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
