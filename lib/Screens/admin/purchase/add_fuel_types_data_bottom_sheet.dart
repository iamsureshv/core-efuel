import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class FuelInputBottomSheet extends ConsumerStatefulWidget {
  final String fuelType;

  FuelInputBottomSheet({
    super.key,
    required this.fuelType,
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

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addPurchaseProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.fuelType,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: buildTextField(
                      context,
                      "MS (In Liter)*",
                      "Enter Number",
                      litresController,
                      validationState.litresError,
                      onChanged: (value) => ref
                          .watch(addPurchaseProvider.notifier)
                          .setLitres(value),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: buildTextField(
                        context,
                        "Base Value*",
                        "Enter Number",
                        baseValueController,
                        validationState.baseValueError, onChanged: (value) {
                      ref
                          .watch(addPurchaseProvider.notifier)
                          .setBaseValue(value);
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: buildTextField(
                      context,
                      "VAT*",
                      "Enter Number",
                      vatController,
                      validationState.vatError,
                      onChanged: (value) =>
                          ref.watch(addPurchaseProvider.notifier).setVat(value),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: buildTextField(
                      context,
                      "TCS*",
                      "Enter Number",
                      tcsController,
                      validationState.tcsError,
                      onChanged: (value) =>
                          ref.watch(addPurchaseProvider.notifier).setTcs(value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              buildTextField(
                context,
                "MS Amount*",
                "Enter Number",
                amountController,
                validationState.msAmountError,
                onChanged: (value) =>
                    ref.watch(addPurchaseProvider.notifier).setMsAmount(value),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff06883E),
                    foregroundColor: Constant.WHITE_PRIMARY,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    ),
                    padding: EdgeInsets.symmetric(
                      vertical: Constant.CONTAINER_SIZE_12,
                    ),
                  ),
                  onPressed: () {
                    final notifier = ref.read(addPurchaseProvider.notifier);
                    notifier.setLitres(litresController.text);
                    notifier.setBaseValue(baseValueController.text);
                    notifier.setVat(vatController.text);
                    notifier.setTcs(tcsController.text);
                    notifier.setMsAmount(amountController.text);

                    if (notifier.isValid) {
                      final id = DateTime.now().millisecondsSinceEpoch;
                      final entry = FuelEntry(
                        id: id,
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
                      Utils.showToasts("Please fill all mandatory fields",
                          context, ToastGravity.CENTER);
                    }
                  },
                  child: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool enabled = true,
    bool autoCaptialTrue = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 45,
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            textCapitalization: TextCapitalization.characters,
            enabled: enabled,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              hintText: hintText,
              hintStyle: AppStyles.customTextStyle(
                context,
                const Color(0xFFC6C6C6),
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),

              filled: true,
              fillColor: Colors.white,
              // Default Border
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF666666),
                  width: 0.3, // Reduce border width here
                ),
              ),
              errorText: errorText,
              errorStyle: const TextStyle(
                color: Colors.transparent,
                fontSize: 0,
              ),
              // Focused Border (When clicked)
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF007A4D), // Green Border when focused
                  width: 1.5,
                ),
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF666666),
                  width: 0.2, // Reduced width
                ),
              ),

              // Error Border
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Colors.red, // Error color
                  width: 1.5,
                ),
              ),
            ),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
