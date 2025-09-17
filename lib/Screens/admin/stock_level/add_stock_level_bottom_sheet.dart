import 'package:efuelsoft/model/fuel_stock_levels_model.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_notifier.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_datefield.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/custom_radio_button_widget.dart';
import 'package:efuelsoft/widgets/drag_indicator_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class AddStockLevelBottomSheet extends ConsumerStatefulWidget {
  const AddStockLevelBottomSheet(
      {super.key,
      required this.selectedLeaveType,
      required this.isEdit,
      this.fuelStock,
      this.nonFuelStock});

  final String selectedLeaveType;
  final FuelStockList? fuelStock;
  final Product? nonFuelStock;

  final bool isEdit;

  @override
  _AddStockLevelBottomSheetState createState() =>
      _AddStockLevelBottomSheetState();
}

class _AddStockLevelBottomSheetState
    extends ConsumerState<AddStockLevelBottomSheet> {
  final _fromDateController = TextEditingController();
  final _tankNumberController = TextEditingController();
  final _tankCapacityController = TextEditingController();
  final _currentLevelController = TextEditingController();
  final _uomQuantityController = TextEditingController();
  final _priceController = TextEditingController();

  String? selectedProductCategory;
  String? selectedProductType;
  String? selectedProductName;
  String selectedStockType = '';
  String fuelType = '';
  bool _isLoading = false;

  String? productType;
  String? productCategory;
  int? stockId;

  // For Fuel
  String? _initialFuelType;
  String? _initialTankNumber;
  String? _initialTankCapacity;
  String? _initialCurrentStock;

// For Non-Fuel
  String? _initialProductName;
  String? _initialUomQuantity;
  String? _initialPrice;
  String? _initialExpiryDate;
  String? _initialProductCategory;
  String? _initialProductType;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    final fuelStock = widget.fuelStock;
    final nonFuelStock = widget.nonFuelStock;

    if (fuelStock != null) {
      stockId = fuelStock.id;
      fuelType = fuelStock.fuelType ?? "";
      _tankNumberController.text = fuelStock.tank.toString();

      final tankCapacityValue = fuelStock.tankCapacity != null
          ? (fuelStock.tankCapacity! * 1000)
          : null;

      final currentStockValue = fuelStock.currentStock != null
          ? (fuelStock.currentStock! * 1000)
          : null;

      _tankCapacityController.text = tankCapacityValue != null
          ? tankCapacityValue
              .toStringAsFixed(tankCapacityValue % 1 == 0 ? 0 : 2)
          : "";

      _currentLevelController.text = currentStockValue != null
          ? currentStockValue
              .toStringAsFixed(currentStockValue % 1 == 0 ? 0 : 2)
          : "";

      _initialFuelType = fuelStock.fuelType;
      _initialTankNumber = fuelStock.tank.toString();
      _initialTankCapacity = _tankCapacityController.text;
      _initialCurrentStock = _currentLevelController.text;
    }

    if (nonFuelStock != null) {
      stockId = nonFuelStock.id;
      selectedProductName = nonFuelStock.productName;
      productCategory = nonFuelStock.productCategory;
      productType = nonFuelStock.productType;
      _uomQuantityController.text = nonFuelStock.quantity?.toString() ?? "";
      _priceController.text = nonFuelStock.price.toString();
      _fromDateController.text = Utils.StockformatDate(nonFuelStock.expiryDay);

      // Save initial values
      _initialProductName = nonFuelStock.productName ?? "";
      _initialUomQuantity = nonFuelStock.quantity?.toString() ?? "";
      _initialPrice = nonFuelStock.price.toString();
      _initialExpiryDate = Utils.StockformatDate(nonFuelStock.expiryDay);

      _initialProductCategory = nonFuelStock.productCategory;
      _initialProductType = nonFuelStock.productType;
    }

    selectedStockType = widget.selectedLeaveType;
  }

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stockProvider = ref.watch(fuelAndNonFuelStockProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DragIndicatorWidget(),
              const SizedBox(height: 10),
              _buildHeader(context),
              const SizedBox(height: 16),
              if (selectedStockType.isEmpty) ...[
                _buildRadioOption("Fuel Stock"),
                const SizedBox(height: 12),
                _buildRadioOption("Non-fuel Stock"),
                const SizedBox(height: 10),
              ],
              if (selectedStockType == "Fuel Stock")
                _buildFuelForm(stockProvider),
              if (selectedStockType == "Non-fuel Stock")
                _buildNonFuelForm(stockProvider),
              const SizedBox(height: 16),
              _buildSubmitButton(context),
            ],
          ),
        ),
        if (_isLoading) _buildLoader(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) => selectedStockType.isEmpty
      ? Text(
          widget.isEdit ? "Update Stock" : "Add Stock",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        )
      : const SizedBox();

  Widget _buildFuelForm(FuelAndNonFuelStockState fuelProvider) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Fuel"),
          Row(
            children: [
              Expanded(
                child: buildDropdownField(
                  context,
                  label: "Fuel Type*",
                  selectedValue: fuelType,
                  selecedType: "fuel_type",
                  onSelected: (val) {
                    ref.read(fuelAndNonFuelStockProvider).setFuelType(val);
                    setState(() => fuelType = val);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Tank No*",
                  placeholder: "Enter Number*",
                  errorText: fuelProvider.tankNumberError,
                  controller: _tankNumberController,
                  onChanged: (value) => fuelProvider.setTankNumber(value),
                  isNumberEnable: true,
                  isReadOnly: widget.isEdit ? true : false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Tank Capacity*",
                  placeholder: "Enter Number*",
                  errorText: fuelProvider.tankCapacityError,
                  controller: _tankCapacityController,
                  onChanged: (value) {
                    fuelProvider.setTankCapacity(value);
                    setState(() {});
                  },
                  isDecimalEnable: true,
                  isReadOnly: widget.isEdit ? true : false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Current Stock Level*",
                  placeholder: "Enter Number*",
                  errorText: fuelProvider.currentStockLevelError,
                  controller: _currentLevelController,
                  onChanged: (value) {
                    final double? capacity =
                        double.tryParse(_tankCapacityController.text);
                    final double? stock = double.tryParse(value);

                    if (capacity != null && stock != null && stock > capacity) {
                      Utils.showToasts(
                        "Current stock cannot exceed tank capacity",
                        context,
                        ToastGravity.CENTER,
                      );
                      _currentLevelController.clear();
                    } else {
                      fuelProvider.setCurrentStockLevel(value);
                    }

                    setState(() {});
                  },
                  isDecimalEnable: true,
                ),
              ),
            ],
          ),
        ],
      );

  Widget _buildNonFuelForm(FuelAndNonFuelStockState nonFuelProvider) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Non-fuel"),
          Row(
            children: [
              Expanded(
                child: buildDropdownField(
                  context,
                  label: "Product Category*",
                  selectedValue: productCategory ?? "",
                  selecedType: "product_category",
                  onSelected: (val) {
                    setState(() {
                      productCategory = val;
                      selectedProductName = '';
                      productType = '';
                    });
                    ref
                        .read(dropdownProvider.notifier)
                        .updateDropdowns(val, petrolPumpId);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildDropdownField(
                  context,
                  label: "Product Type*",
                  selectedValue: productType ?? "",
                  selecedType: "product_type",
                  onSelected: (val) => setState(() => productType = val),
                  isDisabled: productCategory?.isEmpty ?? true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: buildDropdownField(
                  context,
                  label: "Product Name*",
                  selectedValue: selectedProductName ?? "",
                  selecedType: "product_name",
                  onSelected: (val) =>
                      setState(() => selectedProductName = val),
                  isDisabled: productCategory?.isEmpty ?? true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "UOM/Quantity*",
                  placeholder: "Enter Number",
                  errorText: nonFuelProvider.uomQuantityError,
                  controller: _uomQuantityController,
                  onChanged: (value) => nonFuelProvider.setUomQuantity(value),
                  isDecimalEnable: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: CommonDateFieldWidget(
                header: "Expiration Date",
                controller: _fromDateController,
                errorText: nonFuelProvider.expirationDateError,
                onTaped: (label) {
                  _selectDate(label);
                  nonFuelProvider.setExpirationDate(label);
                },
              )),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Price*",
                  placeholder: "Enter Number",
                  errorText: nonFuelProvider.priceError,
                  controller: _priceController,
                  onChanged: (value) => nonFuelProvider.setPrice(value),
                  isDecimalEnable: true,
                  isLastField: true,
                ),
              ),
            ],
          ),
        ],
      );

  Widget _buildSubmitButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Constant.GREEN_PRIMARY,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: selectedStockType.isEmpty ? null : _handleSubmit,
      child: Text(
        widget.isEdit ? "Update" : "Submit",
        style: AppStyles.customTextStyle(
          context,
          Constant.WHITE_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).requestFocus(FocusNode());
    final provider = ref.read(fuelAndNonFuelStockProvider);
    final isFuel = selectedStockType == "Fuel Stock";

    final isValid = isFuel
        ? provider.validateStockLevel(
            context,
            fuelType,
            _tankNumberController.text,
            _tankCapacityController.text,
            _currentLevelController.text,
          )
        : provider.validateNonFuelStockLevel(
            context,
            selectedProductName ?? '',
            _uomQuantityController.text,
            _fromDateController.text,
            _priceController.text,
          );

    if (!isValid) {
      Utils.showToasts(
          StringsUtil.MANDATORY_FIELDS_TEXT, context, ToastGravity.CENTER);
      return;
    }

    final isChanged = isFuel
        ? _initialFuelType != fuelType ||
            _initialTankNumber != _tankNumberController.text ||
            _initialTankCapacity != _tankCapacityController.text ||
            _initialCurrentStock != _currentLevelController.text
        : _initialProductName != selectedProductName ||
            _initialUomQuantity != _uomQuantityController.text ||
            _initialPrice != _priceController.text ||
            _initialExpiryDate != _fromDateController.text ||
            _initialProductCategory != productCategory ||
            _initialProductType != productType;

    if (widget.isEdit && !isChanged) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATE_HEADER
          : StringsUtil.CONFIRM_SUBMISSION,
      message: widget.isEdit
          ? StringsUtil.CONFIRM_UPDATE_MSG
          : StringsUtil.CONFIRM_SUBMISSION_MSG,
      onConfirm: _submitStockData,
    );
  }

  Future<void> _submitStockData() async {
    setState(() => _isLoading = true);
    final isFuel = selectedStockType == "Fuel Stock";

    try {
      final params = {
        'jsonData': isFuel ? getFuelData() : getNonFuelData(),
        'url': isFuel
            ? (widget.isEdit
                ? NetworkUrl.updateFuelStockUrl
                : NetworkUrl.createFuelStockUrl)
            : (widget.isEdit
                ? NetworkUrl.updateNonFuelStockUrl
                : NetworkUrl.createNonFuelStockUrl),
      };

      final response = await ref.read(leaveShiftRequestProvider(params).future);

      final message = response.message?.isNotEmpty == true
          ? response.message
          : response.error;
      if (message?.isNotEmpty == true) {
        Utils.showToasts(
          message!,
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );
      }

      ref.invalidate(getFuelStockLevelsProvider);
      ref.invalidate(getNonFuelStockLevelsProvider);
      if (mounted) NavUtil.onBackPressed(context);
    } catch (e) {
      Utils.printLog('Submit Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSectionTitle(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          widget.isEdit ? "Update $label Stock" : "Add $label Stock",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      );

  Widget _buildLoader() =>
      SizedBox(height: 300, child: Center(child: ColorLoader3()));

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected,
      bool isDisabled = false}) {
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
        GestureDetector(
          onTap: isDisabled
              ? null
              : () {
                  ref.invalidate(searchQueryProvider);

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "",
                    child: CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      initialSelectedValue: selectedValue,
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.SIZE_10),
            height: Constant.CONTAINER_SIZE_48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue.isEmpty ? "Please Select" : selectedValue,
                    style: AppStyles.customTextStyle(
                      context,
                      isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                SizedBox(
                  height: Constant.CONTAINER_SIZE_14,
                  width: Constant.CONTAINER_SIZE_14,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption(String title) => GestureDetector(
        onTap: () => setState(() => selectedStockType = title),
        child: Row(
          children: [
            CustomRadioButton(
              value: title,
              groupValue: selectedStockType ?? '',
              onChanged: (value) {
                setState(() => selectedStockType = value!);
              },
              borderWidth: 1.5,
              size: Constant.CONTAINER_SIZE_24,
              selectedColor: Constant.GREEN_PRIMARY,
              unselectedColor: Constant.BLACK_PRIMARY,
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_12),
            Expanded(
              child: Text(
                title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(const Duration(days: 0)),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        Utils.printLog('Selected Date: $date');
        String formattedDate = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          _fromDateController.text = formattedDate;
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  Map<String, dynamic> getNonFuelData() {
    final data = {
      if (widget.isEdit) "id": stockId,
      "category": productCategory,
      "productType": productType,
      "productName": selectedProductName,
      "quantity": _uomQuantityController.text,
      "expirationDate": _fromDateController.text,
      "petrolPumpId": petrolPumpId,
      "price": _priceController.text
    };

    return data;
  }

  Map<String, dynamic> getFuelData() {
    final data = {
      if (widget.isEdit) "id": stockId,
      "fuelType": fuelType,
      "tankCapacity": double.tryParse(_tankCapacityController.text),
      "currentStock": double.tryParse(_currentLevelController.text),
      "petrolPumpId": petrolPumpId,
      "tankNumber": int.tryParse(_tankNumberController.text)
    };

    return data;
  }
}
