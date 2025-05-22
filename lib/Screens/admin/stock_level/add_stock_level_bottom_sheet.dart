import 'package:efuelsoft/model/fuel_stock_levels_model.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_notifier.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_datefield.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  final _toDateController = TextEditingController();
  final _purposeController = TextEditingController();
  final _tankNumberController = TextEditingController();
  final _tankCapacityController = TextEditingController();
  final _currentLevelController = TextEditingController();
  final _uomQuantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _productNameController = TextEditingController();

  String? selectedProductCategory;
  String? selectedProductType;
  String? selectedProductName;
  String selectedLeaveType = '';
  String fuelType = '';
  bool _isLoading = false;

  String? productType;
  String? productName;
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

    final fuelStock = widget.fuelStock;
    final nonFuelStock = widget.nonFuelStock;

    // if (fuelStock != null) {
    //   stockId = fuelStock.id;
    //   fuelType = fuelStock.fuelType ?? "";
    //   _tankNumberController.text = fuelStock.tank.toString();
    //   _tankCapacityController.text = fuelStock.tankCapacity.toString();
    //   _currentLevelController.text = fuelStock.currentStock.toString();
    // }

    // if (nonFuelStock != null) {
    //   stockId = nonFuelStock.id;
    //   _productNameController.text = nonFuelStock.productName ?? "";
    //   _uomQuantityController.text = nonFuelStock.quantity?.toString() ?? "";
    //   _priceController.text = nonFuelStock.price.toString();
    //   _fromDateController.text = nonFuelStock.expiryDay ?? "";
    // }

    if (fuelStock != null) {
      stockId = fuelStock.id;
      fuelType = fuelStock.fuelType ?? "";
      _tankNumberController.text = fuelStock.tank.toString();
      _tankCapacityController.text = fuelStock.tankCapacity.toString();
      _currentLevelController.text = fuelStock.currentStock.toString();

      // Save initial values for comparison
      _initialFuelType = fuelStock.fuelType;
      _initialTankNumber = fuelStock.tank.toString();
      _initialTankCapacity = fuelStock.tankCapacity.toString();
      _initialCurrentStock = fuelStock.currentStock.toString();
    }

    if (nonFuelStock != null) {
      stockId = nonFuelStock.id;
      _productNameController.text = nonFuelStock.productName ?? "";
      _uomQuantityController.text = nonFuelStock.quantity?.toString() ?? "";
      _priceController.text = nonFuelStock.price.toString();
      _fromDateController.text = nonFuelStock.expiryDay ?? "";

      // productCategory = nonFuelStock.productCategory;
      // productType = nonFuelStock.productType;

      // Save initial values
      _initialProductName = nonFuelStock.productName ?? "";
      _initialUomQuantity = nonFuelStock.quantity?.toString() ?? "";
      _initialPrice = nonFuelStock.price.toString();
      _initialExpiryDate = nonFuelStock.expiryDay ?? "";
      // _initialProductCategory = nonFuelStock.productCategory;
      // _initialProductType = nonFuelStock.productType;
    }

    selectedLeaveType = widget.selectedLeaveType;
  }

  @override
  Widget build(BuildContext context) {
    final stockProvider = ref.watch(fuelAndNonFuelStockProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            color: Colors.white,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopHandle(),
                _buildHeader(context),
                const SizedBox(height: 10),
                if (selectedLeaveType.isEmpty) ...[
                  _buildRadioOption("Fuel Stock"),
                  _buildRadioOption("Non-fuel Stock"),
                  const SizedBox(height: 10),
                ],
                if (selectedLeaveType == "Fuel Stock")
                  _buildFuelForm(stockProvider),
                if (selectedLeaveType == "Non-fuel Stock")
                  _buildNonFuelForm(stockProvider),
                const SizedBox(height: 10),
                _buildSubmitButton(context),
              ],
            ),
          ),
        ),
        if (_isLoading) _buildLoader(),
        _buildCloseButton(context),
      ],
    );
  }

  Widget _buildTopHandle() => Center(
        child: Container(
          width: 50,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

  Widget _buildHeader(BuildContext context) => selectedLeaveType.isEmpty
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
                  selectedValue: fuelType ?? "",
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
                  onChanged: (value) => fuelProvider.setTankCapacity(value),
                  isNumberEnable: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CommonTextFieldWidget(
                  header: "Current Stock Level*",
                  placeholder: "Enter Number*",
                  errorText: fuelProvider.currentStockLevelError,
                  controller: _currentLevelController,
                  onChanged: (value) =>
                      fuelProvider.setCurrentStockLevel(value),
                  isNumberEnable: true,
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
                  onSelected: (val) => setState(() => productCategory = val),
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
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CommonTextFieldWidget(
            header: "Product Name",
            placeholder: "Enter Name*",
            errorText: nonFuelProvider.productNameError,
            controller: _productNameController,
            onChanged: (value) => nonFuelProvider.setProductName(value),
            isNumberEnable: false,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CommonTextFieldWidget(
                  header: "UOM/Quantity*",
                  placeholder: "Enter Number",
                  errorText: nonFuelProvider.uomQuantityError,
                  controller: _uomQuantityController,
                  onChanged: (value) => nonFuelProvider.setUomQuantity(value),
                  isNumberEnable: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: CommonDateFieldWidget(
                header: "Expiration Date*",
                controller: _fromDateController,
                errorText: nonFuelProvider.expirationDateError,
                onTaped: (label) {
                  _selectDate(label);
                  nonFuelProvider.setExpirationDate(label);
                },
              )),
            ],
          ),
          const SizedBox(height: 10),
          CommonTextFieldWidget(
            header: "Price*",
            placeholder: "Enter Number",
            errorText: nonFuelProvider.priceError,
            controller: _priceController,
            onChanged: (value) => nonFuelProvider.setPrice(value),
            isNumberEnable: true,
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
      onPressed: selectedLeaveType.isEmpty ? null : _handleSubmit,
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
    final provider = ref.read(fuelAndNonFuelStockProvider);
    final isFuel = selectedLeaveType == "Fuel Stock";

    final isValid = isFuel
        ? provider.validateStockLevel(
            context,
            fuelType,
            _currentLevelController.text,
            _tankNumberController.text,
            _tankCapacityController.text,
          )
        : provider.validateNonFuelStockLevel(
            context,
            _productNameController.text,
            _uomQuantityController.text,
            _fromDateController.text,
            _priceController.text,
          );

    if (!isValid) {
      Utils.showToasts(
          "Please fill all mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    final isChanged = isFuel
        ? _initialFuelType != fuelType ||
            _initialTankNumber != _tankNumberController.text ||
            _initialTankCapacity != _tankCapacityController.text ||
            _initialCurrentStock != _currentLevelController.text
        : _initialProductName != _productNameController.text ||
            _initialUomQuantity != _uomQuantityController.text ||
            _initialPrice != _priceController.text ||
            _initialExpiryDate != _fromDateController.text ||
            _initialProductCategory != productCategory ||
            _initialProductType != productType;

    if (widget.isEdit && !isChanged) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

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

  Widget _buildLoader() => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(height: 320, child: Center(child: ColorLoader3())),
      );

  Widget _buildCloseButton(BuildContext context) => Positioned(
        top: -50,
        right: 12,
        child: GestureDetector(
          onTap: () {
            _fromDateController.clear();
            _toDateController.clear();
            _purposeController.clear();
            selectedLeaveType = '';
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
            ),
            child: const Icon(Icons.close, size: 24, color: Colors.black),
          ),
        ),
      );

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
          onTap: () {
            ref.invalidate(searchQueryProvider);
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : const Color(0xFF666666),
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
                Icon(Icons.arrow_drop_down,
                    color: isDisabled ? Colors.grey : Colors.black),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLeaveType = title;
        });
      },
      child: Row(
        children: [
          Radio<String>(
            value: title,
            groupValue: selectedLeaveType,
            onChanged: (value) {
              setState(() {
                selectedLeaveType = value!;
              });
            },
          ),
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ],
      ),
    );
  }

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
      "productName": _productNameController.text,
      "quantity": _uomQuantityController.text,
      "expirationDate": _fromDateController.text,
      "petrolPumpId": 2,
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
      "petrolPumpId": 2,
      "tankNumber": int.tryParse(_tankNumberController.text)
    };

    return data;
  }
}
