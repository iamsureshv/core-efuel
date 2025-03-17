import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/preview_credit_request.dart';
import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';
import 'package:efuelsoft/provider/FuelAndNonFuelProvider/fuel_non_fuel_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class FuelCreditRequestScreen extends ConsumerStatefulWidget {
  const FuelCreditRequestScreen({super.key});

  @override
  _FuelCreditRequestScreenState createState() =>
      _FuelCreditRequestScreenState();
}

class _FuelCreditRequestScreenState
    extends ConsumerState<FuelCreditRequestScreen> {
  final Uuid uuid = Uuid(); // UUID generator

  List<FuelCreditVehicleListModel> vehicleList = [];

  // @override
  // void initState() {
  //   super.initState();
  //   vehicleList.add(FuelCreditVehicleListModel(
  //     id: //i want to pass unique ID,
  //     driverFullName: "",
  //     vehicleNumber: "",
  //     fuelType: null,
  //     fillType: null,
  //     createdBy: "",
  //     createdByEmailId: "",
  //     customerId: "",
  //     requestedLiters: "",
  //     fullTank: false,
  //     amount: null,
  //   ));
  // }

  // void addVehicle() {
  //   setState(() {
  //     vehicleList.add(FuelCreditVehicleListModel{
  //       "driverFullName": "",
  //       "vehicleNumber": "",
  //       "fuelType": null,
  //       "fillType": null,
  //       "createdBy": "",
  //       "createdByEmailId": "",
  //       "customerId": "",
  //       "requestedLiters": "",
  //       "fullTank": false,
  //       "amount": null
  //     });
  //   });
  // }

  // void removeVehicle(int index) {
  //   if (index > 0) {
  //     setState(() {
  //       vehicleList.removeAt(index);
  //     });
  //   }
  // }

  @override
  void initState() {
    super.initState();
    vehicleList.add(FuelCreditVehicleListModel(
      id: uuid.v4(), // Generate unique ID
      driverFullName: "",
      vehicleNumber: "",
      fuelType: null,
      fillType: null,
      createdBy: "",
      createdByEmailId: "",
      customerId: "",
      requestedLiters: "",
      fullTank: false,
      amount: null,
    ));
  }

  void addVehicle() {
    setState(() {
      vehicleList.add(FuelCreditVehicleListModel(
        id: uuid.v4(), // Generate unique ID
        driverFullName: "",
        vehicleNumber: "",
        fuelType: null,
        fillType: null,
        createdBy: "",
        createdByEmailId: "",
        customerId: "",
        requestedLiters: "",
        fullTank: false,
        amount: null,
      ));
    });
  }

  void removeVehicle(String id) {
    setState(() {
      vehicleList.removeWhere((vehicle) => vehicle.id.toString() == id);
    });
  }
// }

  void submitVehicleData() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewScreen(vehicleDetails: vehicleList),
      ),
    );
    Utils.printLog("Sending to API Vehicle List: $vehicleList");
  }

  @override
  Widget build(BuildContext context) {
    final selectedCreditCustomer = ref.watch(selectedCreditCustomerProvider);

    return Scaffold(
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
                title: "Unsaved Changes Detected",
                message:
                    "You have unsaved data on this page. If you go back, all changes will be lost. Do you want to continue?",
                onConfirm: () {
                  Future.delayed(const Duration(milliseconds: 50), () {
                    NavUtil.onBackPressed(context);
                  });
                });
          },
        ),
        actions: [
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
                selectedCreditCustomer!.customerName ?? "",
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
                      onRemove: index == 0
                          ? null
                          : () => removeVehicle(vehicleList[index].id),
                      onUpdate: (updatedData) {
                        setState(() {
                          vehicleList[index] = updatedData;
                        });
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
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_15,
              ),
            ),
            child: Text(
              'Continue',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }
}

class VehicleForm extends ConsumerStatefulWidget {
  final FuelCreditVehicleListModel vehicleData;
  final VoidCallback? onRemove;
  final int index;
  final Function(FuelCreditVehicleListModel) onUpdate;

  const VehicleForm({
    super.key,
    required this.index,
    required this.vehicleData,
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
  String? fillType;
  bool fullTank = false;

  @override
  void initState() {
    super.initState();
    driverController =
        TextEditingController(text: widget.vehicleData.driverFullName);
    vehicleController =
        TextEditingController(text: widget.vehicleData.vehicleNumber);
    litresController =
        TextEditingController(text: widget.vehicleData.requestedLiters);
    fuelType = widget.vehicleData.fuelType;
    fillType = widget.vehicleData.fillType;
    fullTank = widget.vehicleData.fullTank;
  }

  void updateVehicleData() {
    final selectedCreditCustomer = ref.watch(selectedCreditCustomerProvider);

    widget.onUpdate(FuelCreditVehicleListModel(
        id: widget.vehicleData.id,
        driverFullName: driverController.text,
        vehicleNumber: vehicleController.text,
        fuelType: fuelType,
        fillType: fillType,
        createdBy: selectedCreditCustomer!.createdBy ?? "",
        createdByEmailId: selectedCreditCustomer.createdByEmailId ?? "",
        customerId: selectedCreditCustomer.id.toString(),
        requestedLiters: litresController.text,
        fullTank: fullTank,
        amount: 100));
  }

  @override
  Widget build(BuildContext context) {
    final validationState =
        ref.watch(fuelAndNonFuelNotifierProvider)[widget.vehicleData.id] ??
            ValidationState();

    return Container(
      decoration: AppStyles.decoration(context),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "1. Vehicle",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                const Spacer(),
                if (widget.onRemove != null)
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
                  child: buildTextField(
                    context,
                    "Driver Full Name*",
                    "Enter Text",
                    driverController,
                    validationState.driverFullNameError,
                    onChanged: (value) => ref
                        .watch(fuelAndNonFuelNotifierProvider.notifier)
                        .setDriverName(widget.vehicleData.id, value),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildTextField(
                    context,
                    "Vehicle Number*",
                    "Enter Number",
                    vehicleController,
                    validationState.vehicleNumberError,
                    onChanged: (value) => ref
                        .read(fuelAndNonFuelNotifierProvider.notifier)
                        .setVehicleNumber(widget.vehicleData.id, value),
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
                    label: "Fuel Type*",
                    selectedValue: fuelType ?? "",
                    selecedType: "fuel_type",
                    onSelected: (val) {
                      setState(() => fuelType = val);
                      updateVehicleData();
                    },
                  ),
                ),
                const SizedBox(width: 10),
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
              ],
            ),
            const SizedBox(height: 10),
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
                        .read(fuelAndNonFuelNotifierProvider.notifier)
                        .setLiters(widget.vehicleData.id, value),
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
                          onChanged: (value) {
                            setState(() => fullTank = value ?? false);
                            updateVehicleData();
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
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey),
                            color: Colors.grey[200],
                          ),
                          child: Text(
                            "",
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
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
          ],
          keyboardType: TextInputType.visiblePassword,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: hintText,
            hintStyle: AppStyles.placeholder(context),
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
            showCommonDropdownBottomSheet(
              ref: ref,
              context: context,
              title: label,
              selectedType: selecedType,
              onSelected: onSelected,
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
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
