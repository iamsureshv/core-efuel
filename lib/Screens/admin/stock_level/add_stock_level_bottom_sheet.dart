import 'package:efuelsoft/model/fuel_stock_levels_model.dart';
import 'package:efuelsoft/model/non_fuel_stock_level_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/AddFuelAndNonFuelStockLevelProvider/fuel_and_non_fuel_stock_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _tankNumberController = TextEditingController();
  final TextEditingController _tankCapacityController = TextEditingController();
  final TextEditingController _currentLevelController = TextEditingController();
// Non-fuel stock fields
  final TextEditingController _uomQuantityController = TextEditingController();
  final TextEditingController _expirationDateController =
      TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _productNameController = TextEditingController();

  String? selectedProductCategory;
  String? selectedProductType;
  String? selectedProductName;
  String currentMonth = '';
  String currentDate = '';
  bool _isLoading = false;
  String selectedLeaveType = '';
  String? selectedHalfDay;
  DateTime? selectedDate;

  String? productType;
  String? productName;
  String? productCategory;
  int? stockId;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if (widget.fuelStock != null) {
      stockId = widget.fuelStock!.id;
      productType = widget.fuelStock!.fuelType;
      _tankNumberController.text = widget.fuelStock!.tank.toString();
      _tankCapacityController.text = widget.fuelStock!.tankCapacity.toString();
      _currentLevelController.text = widget.fuelStock!.currentStock.toString();
    }

    if (widget.nonFuelStock != null) {
      stockId = widget.nonFuelStock!.id;
      _productNameController.text = widget.nonFuelStock!.productName ?? "";
      _uomQuantityController.text =
          widget.nonFuelStock!.quantity.toString() ?? "";
      _priceController.text = widget.nonFuelStock!.price.toString();
      _fromDateController.text = widget.nonFuelStock!.expiryDay ?? "";
    }
    selectedLeaveType = widget.selectedLeaveType;
  }

  @override
  Widget build(BuildContext context) {
    final fuelANdNonFuelStock = ref.watch(fuelAndNonFuelStockProvider);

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
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                if (selectedLeaveType.isEmpty)
                  Text(
                    widget.isEdit ? "Update Stock" : "Add Stock",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                if (selectedLeaveType.isEmpty) const SizedBox(height: 10),
                if (selectedLeaveType.isEmpty) _buildRadioOption("Fuel Stock"),
                if (selectedLeaveType.isEmpty)
                  _buildRadioOption("Non-fuel Stock"),
                const SizedBox(height: 10),
                if (selectedLeaveType == "Fuel Stock") ...[
                  Text(
                    widget.isEdit ? "Update Fuel Stock" : "Add Fuel Stock",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildDropdownField(
                          context,
                          label: "Fuel Type*",
                          selectedValue: productType ?? "",
                          selecedType: "fuel_type",
                          onSelected: (val) {
                            setState(() => productType = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          "Tank No*",
                          _tankNumberController,
                          fuelANdNonFuelStock.tankNumberError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelStockProvider)
                              .setTankNumber(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "Tank Capacity*",
                          _tankCapacityController,
                          fuelANdNonFuelStock.tankCapacityError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelStockProvider)
                              .setTankCapacity(value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTextField(
                          "Current Stock Level*",
                          _currentLevelController,
                          fuelANdNonFuelStock.currentStockLevelError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelStockProvider)
                              .setCurrentStockLevel(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ] else if (selectedLeaveType == "Non-fuel Stock") ...[
                  Text(
                    widget.isEdit
                        ? "Update Non-fuel Stock Request"
                        : "Add Non-fuel Stock Request",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildDropdownField(
                          context,
                          label: "Product Category*",
                          selectedValue: productCategory ?? "",
                          selecedType: "product_category",
                          onSelected: (val) {
                            setState(() => productCategory = val);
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
                          onSelected: (val) {
                            setState(() => productType = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(
                    "Product Name*",
                    _productNameController,
                    fuelANdNonFuelStock.productNameError,
                    onChanged: (value) => ref
                        .read(fuelAndNonFuelStockProvider)
                        .setProductName(value),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "UOM/Quantity*",
                          _uomQuantityController,
                          fuelANdNonFuelStock.uomQuantityError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelStockProvider)
                              .setUomQuantity(value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDateField(
                            "Expiration Date*", _fromDateController),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "Price*",
                          _priceController,
                          fuelANdNonFuelStock.priceError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelStockProvider)
                              .setPrice(value),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constant.GREEN_PRIMARY,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: selectedLeaveType.isEmpty
                      ? null
                      : () async {
                          // bool validation = ref
                          //     .read(fuelAndNonFuelStockProvider)
                          //     .validateStockLevel(
                          //       context,
                          //       _currentLevelController.text,
                          //       _tankNumberController.text,
                          //       _tankCapacityController.text,
                          //     );

                          // bool validation = ref
                          //     .read(fuelAndNonFuelStockProvider)
                          //     .validateNonFuelStockLevel(
                          //       context,
                          //       _productNameController.text,
                          //       _uomQuantityController.text,
                          //       _priceController.text,
                          //     );
                          // validation = true;
                          // if (validation) {
                          setState(() {
                            _isLoading = true;
                          });
                          try {
                            final params = {
                              'jsonData': selectedLeaveType == "Fuel Stock"
                                  ? getFuelData()
                                  : getNonFuelData(),
                              'url': selectedLeaveType == "Fuel Stock"
                                  ? widget.isEdit
                                      ? NetworkUrl.updateFuelStockUrl
                                      : NetworkUrl.createFuelStockUrl
                                  : widget.isEdit
                                      ? NetworkUrl.updateNonFuelStockUrl
                                      : NetworkUrl.createNonFuelStockUrl,
                            };
                            Utils.printLog("Json Params $params");
                            final SuccessErrorMessageModel responseData;

                            if (selectedLeaveType == "Fuel Stock") {
                              responseData = await ref.read(
                                  leaveShiftRequestProvider(params).future);
                            } else {
                              responseData = await ref.read(
                                  leaveShiftRequestProvider(params).future);
                            }
                            if (responseData != null) {
                              String? message =
                                  responseData.message?.isNotEmpty == true
                                      ? responseData.message
                                      : responseData.error;

                              Utils.printLog("Final Message: $message");

                              if (message != null && message.isNotEmpty) {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  Utils.showToasts(
                                      message, context, ToastGravity.CENTER);
                                });
                              }
                              ref.invalidate(getNonFuelStockLevelsProvider);

                              ref.invalidate(getFuelStockLevelsProvider);

                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                });
                              }

                              // ignore: use_build_context_synchronously
                              NavUtil.onBackPressed(context);
                            }
                          } catch (e) {
                            setState(() {
                              _isLoading = false;
                            });
                            Utils.printLog(
                                'Error in Deletion button onPressed: $e');
                          }
                          // } else {
                          //   Utils.showToasts("Please select mandatory fields",
                          //       context, ToastGravity.CENTER);
                          // }
                        },
                  child: Text(widget.isEdit ? "Update" : "Submit",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.WHITE_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
                ),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SizedBox(height: 330, child: Center(child: ColorLoader3())),
          ),
        Positioned(
          top: -50,
          right: 12,
          child: GestureDetector(
            onTap: () {
              Utils.printLog("Bottom cloase button clicked");
              setState(() {
                _fromDateController.clear();
                _toDateController.clear();
                _purposeController.clear();
                selectedLeaveType = '';
              });
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.close,
                size: 24,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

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

  Widget _buildTextField(
    String label,
    controller,
    String? errorText, {
    // bool isReadOnly = false,
    required Function(String) onChanged,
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
        TextField(
          controller: controller,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          ],
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "Enter Number",
            hintStyle: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: errorText,
            // Default Border
            // border: const OutlineInputBorder(),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.3, // Reduce border width here
              ),
            ),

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

            errorStyle: const TextStyle(
              color: Colors.transparent,
              fontSize: 0,
            ),
          ),
          onChanged: onChanged,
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

  // Show the second bottom sheet for Half a Day selection
  Widget _buildDateField(
      String label, TextEditingController selectedController) {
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
        TextFormField(
          readOnly: true,
          controller: selectedController,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          onTap: () => _selectDate(label),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: const Color(0xFF666666),
                height: 18.8,
                width: 15,
              ),
              onPressed: () => _selectDate(label),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "DD/MM/YYYY",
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
        ),
      ],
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
      if (widget.isEdit) "id": 7,
      "category": productCategory,
      "productType": productType,
      "productName": _productNameController.text,
      "quantity": _uomQuantityController.text,
      "expirationDate": _fromDateController.text,
      "price": _priceController.text
    };

    return data;
  }

  Map<String, dynamic> getFuelData() {
    final data = {
      if (widget.isEdit) "id": stockId,
      "fuelType": productType,
      "tankCapacity": double.tryParse(_tankCapacityController.text),
      "currentStock": double.tryParse(_currentLevelController.text),
      "petrolPumpId": 2,
      "tankNumber": int.tryParse(_tankNumberController.text)
    };

    return data;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _fromDateController.dispose();
    _toDateController.dispose();
    _purposeController.dispose();
    selectedLeaveType = '';
    super.dispose();
  }
}
