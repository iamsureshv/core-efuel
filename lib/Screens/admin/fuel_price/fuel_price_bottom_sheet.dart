import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_notifier.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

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
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  bool _isLoading = false;
  String selectedTabName = "MS";
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.CONTAINER_SIZE_10),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDragHandle(),
                _buildHeader(context),
                _buildTabButtons(context),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildPriceField(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_10),
                _buildRemarksField(validationState),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                _buildSubmitButton(context),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading) _buildLoader(),
      ],
    );
  }

  /// UI Components
  Widget _buildDragHandle() => Center(
        child: Container(
          width: Constant.CONTAINER_SIZE_40,
          height: Constant.SIZE_04,
          decoration: BoxDecoration(
            color: Colors.grey[400],
            borderRadius: BorderRadius.circular(Constant.SIZE_02),
          ),
        ),
      );

  Widget _buildHeader(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            top: Constant.CONTAINER_SIZE_16,
            bottom: Constant.CONTAINER_SIZE_16),
        child: Text(
          widget.header,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      );

  Widget _buildTabButtons(BuildContext context) {
    final dropdownData = ref.watch(dropdownProvider);
    final fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "CNG" && item != "Others")
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(fuelTypes.length, (index) {
          return Padding(
            padding: EdgeInsets.only(right: Constant.SIZE_08),
            child: _buildTabButton(fuelTypes[index], index),
          );
        }),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTabIndex = index;
          selectedTabName = title;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_13,
          vertical: Constant.SIZE_08,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
          border: Border.all(color: Constant.GREYISH_BLUE, width: 0.5),
        ),
        child: Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ),
    );
  }

  Widget _buildPriceField(AddExpensesState validationState) =>
      CommonTextFieldWidget(
        header: "Fuel Price*",
        placeholder: "Enter Number",
        errorText: validationState.volumeError,
        controller: priceController,
        onChanged: (value) =>
            ref.read(addExpensesProvider.notifier).setVolume(value),
        isNumberEnable: true,
      );

  Widget _buildRemarksField(AddExpensesState validationState) =>
      CommonTextFieldWidget(
        header: "Remarks*",
        placeholder: "Enter Remarks",
        errorText: validationState.totalAmountError,
        controller: descriptionController,
        onChanged: (value) =>
            ref.read(addExpensesProvider.notifier).setTotalAmount(value),
        isNumberEnable: false,
        maxLength: 200,
        maxLines: Constant.MAX_LINE_4,
      );

  Widget _buildSubmitButton(BuildContext context) => SizedBox(
        width: double.infinity,
        height: Constant.CONTAINER_SIZE_48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            foregroundColor: Constant.WHITE_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
            ),
            padding: EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_12),
          ),
          onPressed: () => _handleSubmit(context),
          child: Text(
            'Update',
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      );

  Widget _buildLoader() => SizedBox(
        height: Constant.CONTAINER_SIZE_320,
        child: Center(child: ColorLoader3()),
      );

  /// Logic & Submission
  void _handleSubmit(BuildContext context) {
    FocusScope.of(context).unfocus();

    final isValid = ref.read(addExpensesProvider.notifier).login(
          context,
          priceController.text,
          descriptionController.text,
        );

    if (!isValid) {
      Utils.showToasts(
          "Please fill all mandatory fields", context, ToastGravity.CENTER);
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
          final params = {
            'jsonData': getFuelUpdateJsonData(),
            'url': NetworkUrl.updateFuelPriceUrl,
          };

          final response = await ref.read(updatePutApiProvider(params).future);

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
      },
    );
  }

  Map<String, dynamic> getFuelUpdateJsonData() => {
        "fuelType": selectedTabName,
        "price": double.tryParse(priceController.text),
        "petrolPumpId": petrolPumpId,
        "remark": descriptionController.text,
        "userId": loginUserId,
      };
}
