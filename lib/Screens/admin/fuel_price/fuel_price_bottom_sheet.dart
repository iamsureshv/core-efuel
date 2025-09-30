import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/fuel_price_details_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_notifier.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';

class FuelPriceBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const FuelPriceBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<FuelPriceBottomSheet> createState() =>
      _FuelPriceBottomSheetState();
}

class _FuelPriceBottomSheetState extends ConsumerState<FuelPriceBottomSheet> {
  final Map<String, TextEditingController> priceControllers = {};
  final Map<String, TextEditingController> remarkControllers = {};
  int loginUserId = 0;
  int petrolPumpId = 0;
  String roleName = "";
  bool isShowEdit = false;
  Map<String, String> originalPrices = {};
  bool _isLoading = false;
  String selectedTabName = "";
  int selectedTabIndex = 0;
  bool _isInitialized = false;
  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID) ?? 0;
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID) ??
            0;
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    _isInitialized = true;
    roleName = role;
    Utils.printLog("ROle: $roleName");
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.fuelPriceDetailsUrl,
    });

    final fuelPrice = ref.watch(getFuelPriceDetailsProvider(params));

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.SIZE_10),
          child: fuelPrice.when(
            data: (data) => data == null || data.isEmpty
                ? _buildEmptyState(context)
                : _buildFuelForm(context, data, validationState),
            loading: () => SizedBox(
                height: Constant.CONTAINER_SIZE_250,
                width: double.infinity,
                child: Center(child: ColorLoader3())),
            error: (err, stack) => _buildErrorState(context, err),
          ),
        ),
        if (_isLoading) _buildLoader(),
      ],
    );
  }

  Widget _buildFuelForm(BuildContext context, List<FuelPriceDetails> data,
      AddExpensesState validationState) {
    final fuelTypes = data.map((e) => e.fuelType ?? '').toList();

    // Initialize selected tab
    selectedTabName = selectedTabName.isNotEmpty
        ? selectedTabName
        : fuelTypes.firstOrNull ?? '';

    // Initialize controllers
    for (final fuel in data) {
      final fuelType = fuel.fuelType ?? '';
      final price = (fuel.price ?? '').toString();
      originalPrices[fuelType] = price;
      priceControllers.putIfAbsent(
          fuelType, () => TextEditingController(text: fuel.price?.toString()));
      remarkControllers.putIfAbsent(fuelType, () => TextEditingController());
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DragIndicatorWidget(),
          _buildHeader(context),
          _buildTabButtons(context, fuelTypes),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          _buildPriceField(validationState),
          SizedBox(height: Constant.SIZE_10),
          if (isShowEdit && roleName != StringsUtil.ROLE_ADMIN)
            _buildRemarksField(validationState),
          SizedBox(height: Constant.CONTAINER_SIZE_24),
          if (isShowEdit) _buildSubmitButton(context, data),
          SizedBox(height: Constant.CONTAINER_SIZE_20),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.header,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() {
                isShowEdit = true;
              }),
              child: SvgPicture.asset(
                ImageAndSvgUtils.EDIT_SVG,
                color: Constant.GREEN_PRIMARY,
              ),
            ),
          ],
        ),
      );

  Widget _buildTabButtons(BuildContext context, List<String> fuelTypes) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(fuelTypes.length, (index) {
          final title = fuelTypes[index];
          final isSelected = selectedTabIndex == index;

          return Padding(
            padding: EdgeInsets.only(right: Constant.SIZE_08),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTabIndex = index;
                  selectedTabName = title;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Constant.CONTAINER_SIZE_13,
                    vertical: Constant.SIZE_08),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Constant.BLACK_PRIMARY
                      : Constant.transparent,
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                  border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
                ),
                child: Text(
                  title,
                  style: AppStyles.customTextStyle(
                    context,
                    isSelected
                        ? Constant.WHITE_PRIMARY
                        : Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPriceField(AddExpensesState validationState) =>
      CommonTextFieldWidget(
          header: "Fuel Price*",
          placeholder: "Enter Number",
          errorText: validationState.volumeError,
          controller:
              priceControllers[selectedTabName] ?? TextEditingController(),
          onChanged: (value) => ref
              .read(addExpensesProvider.notifier)
              .setVolume(value, selectedTabName),
          isDecimalEnable: true,
          isReadOnly: !isShowEdit,
          showErrorText: true);

  Widget _buildRemarksField(AddExpensesState validationState) =>
      CommonTextFieldWidget(
        header: "Remarks",
        placeholder: "Enter Remarks",
        errorText: validationState.totalAmountError,
        controller:
            remarkControllers[selectedTabName] ?? TextEditingController(),
        onChanged: (value) =>
            ref.read(addExpensesProvider.notifier).setTotalAmount(value),
        isNumberEnable: false,
        maxLength: Constant.MAX_LINE_200,
        maxLines: Constant.MAX_LINE_4,
      );

  Widget _buildSubmitButton(
          BuildContext context, List<FuelPriceDetails> data) =>
      SizedBox(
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
          onPressed: () => _handleSubmit(context, data),
          child: const Text('Update'),
        ),
      );

  Widget _buildLoader() => SizedBox(
        height: Constant.CONTAINER_SIZE_320,
        child: Center(child: ColorLoader3()),
      );

  Widget _buildEmptyState(BuildContext context) => SizedBox(
        height: Constant.CONTAINER_SIZE_250,
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
          child: Center(
            child: Text(
              "No fuel types available.",
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      );

  Widget _buildErrorState(BuildContext context, Object error) => SizedBox(
        height: Constant.CONTAINER_SIZE_250,
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
          child: Text(
            "Error: $error",
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                FontWeight.w500, Constant.CONTAINER_SIZE_16),
          ),
        ),
      );

  void _handleSubmit(BuildContext context, List<FuelPriceDetails> data) {
    FocusScope.of(context).requestFocus(FocusNode());

    final fuelsToUpdate = <FuelPriceDetails>[];

    for (final fuel in data) {
      final fuelType = fuel.fuelType ?? '';
      final priceText = priceControllers[fuelType]?.text.trim() ?? '';
      final originalPrice = originalPrices[fuelType] ?? '';

      print("Fuel: $fuelType");
      print("Original Price: $originalPrice");
      print("Current Price: $priceText");
      if (priceText.isEmpty) {
        Utils.showToasts(
          "Price is required for $fuelType",
          context,
          ToastGravity.CENTER,
        );
        return;
      }
      if (double.tryParse(priceText) == null) {
        Utils.showToasts(
          "Enter a valid price for $fuelType",
          context,
          ToastGravity.CENTER,
        );
        return;
      }

      if (priceText != originalPrice) {
        fuelsToUpdate.add(fuel);
      }
    }

    if (fuelsToUpdate.isEmpty) {
      Utils.showToasts(
        "No changes detected",
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Approval?",
      message:
          "Updating the fuel price will affect reports and financial calculations. Are you sure you want to proceed?",
      onConfirm: () async {
        setState(() => _isLoading = true);
        try {
          final fuelList = _getFuelUpdateJsonList(fuelsToUpdate);
          Utils.printLog("Fuel List to Update: $fuelList");

          final params = {
            'jsonData': fuelList,
            'url': NetworkUrl.updateFuelPriceUrl,
          };

          final response = await ref.read(updatePutApiProvider(params).future);
          final message = (response.message?.isNotEmpty ?? false)
              ? response.message
              : response.error;

          final statusCode = response.statusCode ?? 500;

          Utils.showToasts(
            message ?? StringsUtil.SOMETHING_WENT_WRONG,
            context,
            ToastGravity.CENTER,
          );

          setState(() => _isLoading = false);

          if (statusCode == 200) {
            if (mounted) NavUtil.onBackPressed(context);
            ref.invalidate(getFuelPriceDetailsProvider);
          }
        } catch (e) {
          Utils.showToasts(
            "Failed to update fuel prices",
            context,
            ToastGravity.CENTER,
          );
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  List<Map<String, dynamic>> _getFuelUpdateJsonList(
      List<FuelPriceDetails> data) {
    return data.map((fuel) {
      final fuelType = fuel.fuelType ?? '';
      return {
        "fuelType": fuelType,
        "price":
            double.tryParse(priceControllers[fuelType]?.text.trim() ?? '') ??
                0.0,
        "remark": remarkControllers[fuelType]?.text ?? '',
        "petrolPumpId": petrolPumpId,
        "userId": loginUserId,
      };
    }).toList();
  }

  @override
  void dispose() {
    for (final controller in priceControllers.values) {
      controller.dispose();
    }
    for (final controller in remarkControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
