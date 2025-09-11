import 'package:efuelsoft/common/app_imports.dart';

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
  String userRole = "";

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allFuelTypesUrl,
    });

    final fuelTypes = ref.watch(getFuelTypeListProvider(params));

    return Padding(
      padding: EdgeInsets.only(
          left: Constant.CONTAINER_SIZE_16,
          right: Constant.CONTAINER_SIZE_16,
          top: Constant.SIZE_10),
      child: Stack(
        children: [
          fuelTypes.when(
              data: (fuelTypes) {
                final fuelType = fuelTypes.fuelList;
                if (fuelType == null) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      "No Data Available",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  );
                }

                for (final type in fuelType) {
                  _controllers.putIfAbsent(type, () => TextEditingController());
                }

                return _buildForm(context, fuelType);
              },
              loading: () => SizedBox(
                  height: Constant.CONTAINER_SIZE_250,
                  width: double.infinity,
                  child: Center(child: ColorLoader3())),
              error: (err, stack) {
                Utils.printLog("$err");
                return SizedBox(
                  height: Constant.CONTAINER_SIZE_250,
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
                    child: Center(
                      child: Text(
                        "$err",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    ),
                  ),
                );
              }),
          if (_isLoading)
            SizedBox(
                height: Constant.CONTAINER_SIZE_250,
                child: Center(child: ColorLoader3())),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<String> fuelTypes) {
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
            spacing: Constant.CONTAINER_SIZE_12,
            runSpacing: Constant.CONTAINER_SIZE_12,
            children: fuelTypes.asMap().entries.map((entry) {
              final index = entry.key;
              final fuelType = entry.value;

              final isLast = index == fuelTypes.length - 1;

              return SizedBox(
                width: (MediaQuery.of(context).size.width - 32 - 12) / 2,
                child: Consumer(builder: (context, ref, _) {
                  final error =
                      ref.watch(sellerMarginProvider).fuelTypeErrors[fuelType];
                  return CommonTextFieldWidget(
                    header: "$fuelType*",
                    placeholder: StringsUtil.ENTER_AMOUNT,
                    errorText: error,
                    controller: _controllers[fuelType]!,
                    onChanged: (value) => ref
                        .read(sellerMarginProvider.notifier)
                        .setFuelTypeAmount(fuelType, value),
                    isDecimalEnable: true,
                    isLastField: isLast,
                  );
                }),
              );
            }).toList(),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          if (userRole == "ADMIN") _buildSubmitButton(fuelTypes),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(List<String> fuelTypes) {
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
        child: Text('Update',
            style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      ),
    );
  }

  void _handleSubmit(List<String> fuelTypes) {
    FocusScope.of(context).requestFocus(FocusNode());

    final notifier = ref.read(sellerMarginProvider.notifier);

    for (final fuelType in fuelTypes) {
      final value = _controllers[fuelType]!.text;
      notifier.setFuelTypeAmount(fuelType, value);
    }

    final updatedState = ref.read(sellerMarginProvider);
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

      final message = (response.message?.isNotEmpty ?? false)
          ? response.message
          : response.error;

      final statusCode = response.statusCode ?? 500;

      if (!mounted) return;

      Utils.showToasts(
          message ?? "Something went wrong", context, ToastGravity.CENTER);

      setState(() => _isLoading = false);

      if (statusCode == 200) {
        NavUtil.onBackPressed(context);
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
              'petrolPumpId': petrolPumpId,
            })
        .toList();
  }
}
