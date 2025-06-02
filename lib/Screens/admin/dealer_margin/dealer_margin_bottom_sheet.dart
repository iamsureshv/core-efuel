import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/DealersMarginProvider/dealers_margin_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class DealerMarginBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const DealerMarginBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<DealerMarginBottomSheet> createState() =>
      _DealerMarginBottomSheetState();
}

class _DealerMarginBottomSheetState
    extends ConsumerState<DealerMarginBottomSheet> {
  final Map<String, TextEditingController> _controllers = {};
  bool _isLoading = false;

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dropdownData = ref.watch(dropdownProvider);
    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "Others" && item != "CNG")
        .toList();

    // Create controllers
    for (final type in fuelTypes) {
      _controllers.putIfAbsent(type, () => TextEditingController());
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          _buildForm(context, fuelTypes),
          if (_isLoading)
            SizedBox(height: 320, child: Center(child: ColorLoader3())),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<String> fuelTypes) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopIndicator(),
          const SizedBox(height: 16),
          Text(widget.header,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_20)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: fuelTypes.asMap().entries.map((entry) {
              final index = entry.key;
              final fuelType = entry.value;

              final isLast = index == fuelTypes.length - 1;

              return SizedBox(
                width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
                child: Consumer(builder: (context, ref, _) {
                  final error =
                      ref.watch(addExpensesProvider).fuelTypeErrors[fuelType];
                  return CommonTextFieldWidget(
                    header: fuelType,
                    placeholder: "Enter Text",
                    errorText: error,
                    controller: _controllers[fuelType]!,
                    onChanged: (value) => ref
                        .read(addExpensesProvider.notifier)
                        .setFuelTypeAmount(fuelType, value),
                    isNumberEnable: true,
                    isLastField: isLast,
                  );
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _buildSubmitButton(fuelTypes),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTopIndicator() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(List<String> fuelTypes) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.GREEN_PRIMARY,
          foregroundColor: Constant.WHITE_PRIMARY,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          ),
        ),
        onPressed: () => _handleSubmit(fuelTypes),
        child: Text('Update',
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      ),
    );
  }

  void _handleSubmit(List<String> fuelTypes) {
    FocusScope.of(context).unfocus();

    final notifier = ref.read(addExpensesProvider.notifier);

    for (final fuelType in fuelTypes) {
      final value = _controllers[fuelType]!.text;
      notifier.setFuelTypeAmount(fuelType, value);
    }

    final updatedState = ref.read(addExpensesProvider);
    final hasError = updatedState.fuelTypeErrors.isNotEmpty;

    if (hasError) {
      Utils.showToasts(
          "Please fill all the mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Update",
      message:
          "Please ensure the sales margin details entered are accurate. Do you want to proceed?",
      onConfirm: () => _submitToApi(),
    );
  }

  Future<void> _submitToApi() async {
    setState(() => _isLoading = true);
    final jsonData = getSellarUpdateJsonData();

    final params = {
      'jsonData': jsonData,
      'url': NetworkUrl.updateSellerMarginUrl,
    };

    Utils.printLog("Params $params");

    try {
      final response = await ref.read(updateListPutApiProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;

      if (message != null && message.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Utils.showToasts(message, context, ToastGravity.CENTER);
          if (mounted) setState(() => _isLoading = false);
          NavUtil.navigateToPushScreen(context, DashboardScreen());
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> getSellarUpdateJsonData() {
    return _controllers.entries
        .where((e) => int.tryParse(e.value.text.trim()) != null)
        .map((e) => {
              'fuelType': e.key,
              'number': int.parse(e.value.text.trim()),
              'petrolPumpId': 2,
            })
        .toList();
  }
}