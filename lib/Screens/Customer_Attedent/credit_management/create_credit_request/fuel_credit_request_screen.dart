import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/preview_fuel_credit_request.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';
import 'package:efuelsoft/model/get_credit_list_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_api_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

class FuelCreditRequestScreen extends ConsumerStatefulWidget {
  const FuelCreditRequestScreen({super.key, required this.isEdit});

  final bool isEdit;

  @override
  _FuelCreditRequestScreenState createState() =>
      _FuelCreditRequestScreenState();
}

class _FuelCreditRequestScreenState
    extends ConsumerState<FuelCreditRequestScreen> {
  final Uuid uuid = const Uuid();

  List<FuelCreditVehicleListModel> vehicleList = [];
  List<FuelCreditVehicleListModel> originalVehicleList = [];

  int loginUserId = 0;
  int petrolPumpId = 0;
  int selectedCustomerId = 0;
  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    final selectedCreditCustomer = ref.read(selectedCreditListProvider);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      selectedCustomerId = selectedCreditCustomer?.customerId ?? 0;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
    if (widget.isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        getEditableVehicleList(); // Fetch data only once
      });
    } else {
      vehicleList.add(FuelCreditVehicleListModel(
        id: uuid.v4(),
        driverFullName: "",
        vehicleNumber: "",
        petrolPumpId: petrolPumpId,
        fuelType: null,
        fillType: "Vehicle",
        createdBy: "",
        creditId: null,
        createdByEmailId: "",
        customerId: selectedCustomerId.toString(),
        requestedLiters: "",
        fullTank: false,
        price: null,
      ));
    }
  }

  void getEditableVehicleList() {
    final editableVehicle = ref.read(selectedPendingCreditProvider);
    final selectedCreditCustomer = ref.read(selectedCreditListProvider);

    if (editableVehicle != null && editableVehicle.isNotEmpty) {
      setState(() {
        vehicleList = editableVehicle.first.vehicleDetails?.map((item) {
              return FuelCreditVehicleListModel(
                id: item.creditId.toString(),
                driverFullName: (item.driverName?.trim().isNotEmpty ?? false)
                    ? item.driverName!
                    : (item.recipientName ?? ''),
                vehicleNumber: item.vehicleNumber ?? "",
                fuelType: item.fuelType,
                fillType: item.fillType,
                creditId: item.creditId,
                petrolPumpId: petrolPumpId,
                createdBy: selectedCreditCustomer?.createdBy ?? "",
                createdByEmailId:
                    selectedCreditCustomer?.createdByEmailId ?? "",
                customerId: selectedCreditCustomer?.customerId.toString() ?? "",
                requestedLiters: item.requestedLitres?.toString() ?? "",
                fullTank: false,
                price: null,
              );
            }).toList() ??
            [];

        originalVehicleList =
            List.from(vehicleList.map((e) => e.copy())); // make a deep copy
      });
    }
  }

  void addVehicle() {
    setState(() {
      vehicleList.add(FuelCreditVehicleListModel(
        id: uuid.v4(),
        driverFullName: "",
        vehicleNumber: "",
        fuelType: null,
        fillType: null,
        createdBy: "",
        creditId: null,
        createdByEmailId: "",
        customerId: selectedCustomerId.toString(),
        petrolPumpId: petrolPumpId,
        requestedLiters: "",
        fullTank: false,
        price: null,
      ));
    });
  }

  void removeVehicle(String id) {
    setState(() {
      vehicleList.removeWhere((vehicle) => vehicle.id.toString() == id);
    });
  }

  bool _isListEqual(
      List<FuelCreditVehicleListModel> a, List<FuelCreditVehicleListModel> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void submitVehicleData() {
    bool isValid = true;

    if (widget.isEdit) {
      final isChanged = !_isListEqual(vehicleList, originalVehicleList);
      if (!isChanged) {
        Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
        return;
      }
    }

    for (var vehicle in vehicleList) {
      if (vehicle.driverFullName.isEmpty ||
          vehicle.fuelType == null ||
          vehicle.fillType == null) {
        isValid = false;
        break;
      }
    }

    if (isValid) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewScreen(
            vehicleDetails: List.from(vehicleList),
            isEdit: widget.isEdit,
          ),
        ),
      );

      Utils.printLog("Sending to API Vehicle List: $vehicleList");
    } else {
      Utils.showToasts(
          "Please fill all mandatory fields", context, ToastGravity.CENTER);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedPendingCreditProvider, (previous, next) {
      if (widget.isEdit && next != null) {
        setState(() {
          getEditableVehicleList();
        });
      }
    });
    final isEdit = widget.isEdit;
    final selectedCredit = isEdit
        ? ref.watch(selectedCreditListProvider)
        : ref.watch(selectedCreditCustomerProvider);

    return WillPopScope(
      onWillPop: () async {
        Utils.showCustomDialogueBox(
          context: context,
          title: StringsUtil.UNDO_HEADER,
          message: StringsUtil.UNDO_MESSAGE,
          onConfirm: () {
            Future.delayed(const Duration(milliseconds: 50), () {
              NavUtil.onBackPressed(context);
            });
          },
        );

        return false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Fuel Credit Request",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              Utils.showCustomDialogueBox(
                context: context,
                title: StringsUtil.UNDO_HEADER,
                message: StringsUtil.UNDO_MESSAGE,
                onConfirm: () {
                  Future.delayed(const Duration(milliseconds: 50), () {
                    NavUtil.onBackPressed(context);
                  });
                },
              );
            },
          ),
          actions: [
            if (!widget.isEdit)
              IconButton(
                icon: Icon(Icons.add,
                    color: Constant.GREEN_PRIMARY,
                    size: Constant.CONTAINER_SIZE_30),
                onPressed: addVehicle,
              ),
          ],
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getSelectedCustomerName(selectedCredit, isEdit),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_24,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: vehicleList.length,
                    padding: const EdgeInsets.only(bottom: 50),
                    itemBuilder: (context, index) {
                      return VehicleForm(
                        index: index,
                        vehicleData: vehicleList[index],
                        isEdit: widget.isEdit,
                        petrolPumpId: petrolPumpId,
                        onRemove: index == 0
                            ? null
                            : () => removeVehicle(vehicleList[index].id),
                        onUpdate: (updatedData) {
                          setState(() {
                            vehicleList[index] = updatedData;
                          });
                          Utils.printLog("Updated Vehicle List: $vehicleList");
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_15,
                vertical: Constant.CONTAINER_SIZE_10),
            child: ElevatedButton(
              onPressed: submitVehicleData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Constant.CONTAINER_SIZE_15,
                ),
              ),
              child: Text(
                'Continue',
                style: AppStyles.customTextStyle(
                    context,
                    Constant.WHITE_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Retrieves the selected customer name based on the edit mode.
String _getSelectedCustomerName(Object? selectedCredit, bool isEdit) {
  if (isEdit) {
    return (selectedCredit as GetCreditListModel?)?.customerName ?? "";
  } else {
    return (selectedCredit as CreditApprovalListModel?)?.customerName ?? "";
  }
}

class VehicleForm extends ConsumerStatefulWidget {
  final FuelCreditVehicleListModel vehicleData;
  final bool isEdit;
  final VoidCallback? onRemove;
  final int petrolPumpId;
  final int index;
  final Function(FuelCreditVehicleListModel) onUpdate;

  const VehicleForm({
    super.key,
    required this.index,
    required this.petrolPumpId,
    required this.vehicleData,
    required this.isEdit,
    required this.onRemove,
    required this.onUpdate,
  });

  @override
  _VehicleFormState createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<VehicleForm> {
  late TextEditingController driverController;
  late TextEditingController vehicleController;
  late TextEditingController litresController;
  String? fuelType;
  String? fillType = "Vehicle";
  bool fullTank = false;

  @override
  void initState() {
    super.initState();
    driverController =
        TextEditingController(text: widget.vehicleData.driverFullName);
    vehicleController = TextEditingController(
        text: widget.vehicleData.vehicleNumber.toUpperCase());
    litresController =
        TextEditingController(text: widget.vehicleData.requestedLiters);
    fuelType = widget.vehicleData.fuelType;
    fillType = widget.vehicleData.fillType;
    fullTank = widget.vehicleData.fullTank;

    // Add listeners to update vehicle data
    driverController.addListener(updateVehicleData);
    vehicleController.addListener(updateVehicleData);
    litresController.addListener(updateVehicleData);
  }

  @override
  void dispose() {
    driverController.dispose();
    vehicleController.dispose();
    litresController.dispose();
    super.dispose();
  }

  void updateVehicleData() {
    if (widget.isEdit) {
      final selectedCreditCustomer = ref.watch(selectedCreditListProvider);
      Utils.printLog("I Am In Edit");
      widget.onUpdate(
        FuelCreditVehicleListModel(
          id: widget.vehicleData.creditId.toString(),
          driverFullName: driverController.text,
          vehicleNumber: vehicleController.text.toUpperCase(),
          creditId: widget.vehicleData.creditId,
          fuelType: fuelType,
          fillType: fillType,
          createdBy: selectedCreditCustomer?.createdBy ?? "",
          createdByEmailId: selectedCreditCustomer?.createdByEmailId ?? "",
          customerId: selectedCreditCustomer?.customerId.toString() ?? "",
          requestedLiters: litresController.text,
          fullTank: fullTank,
          petrolPumpId: widget.petrolPumpId,
          price: double.parse(
            calculateAmount().toStringAsFixed(2),
          ),
        ),
      );
    } else {
      final selectedCreditCustomer = ref.watch(selectedCreditCustomerProvider);
      Utils.printLog("I Am In Create ${selectedCreditCustomer?.createdBy}");

      widget.onUpdate(
        FuelCreditVehicleListModel(
          id: widget.vehicleData.id,
          driverFullName: driverController.text,
          vehicleNumber: vehicleController.text.toUpperCase(),
          fuelType: fuelType,
          fillType: fillType,
          petrolPumpId: widget.petrolPumpId,
          creditId: widget.vehicleData.creditId,
          createdBy: selectedCreditCustomer?.createdBy ?? "",
          createdByEmailId: selectedCreditCustomer?.createdByEmailId ?? "",
          customerId: selectedCreditCustomer?.id.toString() ?? "",
          requestedLiters: litresController.text,
          fullTank: fullTank,
          price: double.parse(
            calculateAmount().toStringAsFixed(2),
          ),
        ),
      );
    }
  }

  double getFuelPrice() {
    final productPrices = ref.watch(getProductPriceListProvider("Fuel"));

    if (fuelType == null) return 0.0;

    return productPrices.maybeWhen(
      data: (prices) {
        if (prices.isEmpty) return 0.0;

        final fuelData = prices.firstWhere(
          (element) => element.fuelType == fuelType,
          orElse: () =>
              PriceDetailsModel(quantity: "1L", fuelType: "", price: 0.0),
        );

        return double.tryParse(fuelData.price.toString()) ?? 0.0;
      },
      orElse: () => 0.0,
    );
  }

  double calculateAmount() {
    double litres = double.tryParse(litresController.text) ?? 0.0;
    double pricePerLitre = getFuelPrice();
    return litres * pricePerLitre;
  }

  @override
  Widget build(BuildContext context) {
    final validationState =
        ref.watch(fuelAndNonFuelProvider)[widget.vehicleData.id] ??
            FuelAndNonFuelState();
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "${widget.index + 1}    ${fillType ?? "Vehicle"}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                const Spacer(),
                if (widget.onRemove != null && !widget.isEdit)
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: widget.onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: buildDropdownField(
                    context,
                    label: "Fill Type*",
                    selectedValue: fillType ?? "",
                    selecedType: "fill_type",
                    onSelected: (val) {
                      setState(() => fillType = val);
                      updateVehicleData();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildDropdownField(
                    context,
                    label: "Fuel Type*",
                    selectedValue: fuelType ?? "",
                    selecedType: "fuel_type",
                    onSelected: (val) {
                      setState(() => fuelType = val);
                      updateVehicleData();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: buildTextField(
                    context,
                    (fillType?.toLowerCase() == "jar")
                        ? "Recipient Name*"
                        : "Driver Full Name*",
                    "Enter Text",
                    driverController,
                    validationState.driverFullNameError,
                    onChanged: (value) => ref
                        .read(fuelAndNonFuelProvider.notifier)
                        .setDriverName(widget.vehicleData.id, value),
                  ),
                ),
                const SizedBox(width: 10),
                (fillType?.toLowerCase() != "jar")
                    ? Expanded(
                        child: buildTextField(
                          context,
                          "Vehicle Number*",
                          "Enter Number",
                          vehicleController,
                          validationState.vehicleNumberError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelProvider.notifier)
                              .setVehicleNumber(
                                widget.vehicleData.id,
                                value.toUpperCase(),
                              ),
                        ),
                      )
                    : Expanded(
                        child: buildTextField(
                          context,
                          "Litres *",
                          "Enter Number",
                          litresController,
                          validationState.litersError,
                          onChanged: (value) => ref
                              .read(fuelAndNonFuelProvider.notifier)
                              .setLiters(widget.vehicleData.id, value),
                          enabled: !fullTank,
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 10),
            if (fillType?.toLowerCase() != "jar")
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: buildTextField(
                      context,
                      "Litres *",
                      "Enter Number",
                      litresController,
                      validationState.litersError,
                      onChanged: (value) => ref
                          .read(fuelAndNonFuelProvider.notifier)
                          .setLiters(widget.vehicleData.id, value),
                      enabled: !fullTank,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: fullTank,
                            activeColor: Constant.BLACK_PRIMARY,
                            visualDensity: VisualDensity.comfortable,
                            onChanged: litresController.text.isNotEmpty
                                ? null
                                : (value) {
                                    setState(() {
                                      fullTank = value ?? false;
                                      if (fullTank) {
                                        litresController.clear();

                                        ref
                                            .read(
                                                fuelAndNonFuelProvider.notifier)
                                            .setLiters(
                                                widget.vehicleData.id, "h",
                                                fullTank: true);
                                      }
                                      updateVehicleData();
                                    });
                                  },
                          ),
                          Text(
                            "Full Tank",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            if (!fullTank)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Amount*",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 8),
                          alignment: Alignment.topLeft,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey),
                            color: Constant.WHITE_SECONDARY,
                          ),
                          child: Text(
                            "₹ ${calculateAmount().toStringAsFixed(2)}",
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: Container())
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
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
    bool isNumericField = label == "Litres *";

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

            inputFormatters: isNumericField
                ? [FilteringTextInputFormatter.digitsOnly] // Allow only numbers
                : [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX) // Default filter
                  ],
            keyboardType: isNumericField
                ? TextInputType.number // Number keyboard for numeric input
                : TextInputType.text, // Default keyboard for other inputs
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

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected}) {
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
            showModalBottomSheet(
              backgroundColor: Constant.WHITE_PRIMARY,
              context: context,
              isScrollControlled: false,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (context) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                initialSelectedValue: selectedValue,
                onSelected: onSelected,
              ),
            );
            // }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Color(0xFF666666),
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
