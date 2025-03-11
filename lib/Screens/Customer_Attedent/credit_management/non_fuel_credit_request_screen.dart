import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/preview_non_fuel_credit_request.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NonFuelCreditRequestScreen extends ConsumerStatefulWidget {
  const NonFuelCreditRequestScreen({super.key});

  @override
  _NonFuelCreditRequestScreenState createState() =>
      _NonFuelCreditRequestScreenState();
}

class _NonFuelCreditRequestScreenState
    extends ConsumerState<NonFuelCreditRequestScreen> {
  List<Map<String, dynamic>> vehicleList = [];
  final TextEditingController driverController = TextEditingController();
  final TextEditingController vehicleController = TextEditingController();
  @override
  void initState() {
    super.initState();
    // Ensure the first vehicle is always present
    vehicleList.add({
      "driverFullName": "",
      "vehicleNumber": "",
      "fuelType": null,
      "fillType": null,
      "requestedLiters": "",
      "fullTank": false,
      "amount": null,
    });
  }

  void addVehicle() {
    setState(() {
      vehicleList.add({
        "driverFullName": "",
        "vehicleNumber": "",
        "fuelType": null,
        "fillType": null,
        "requestedLiters": "",
        "fullTank": false,
        "amount": null
      });
    });
  }

  void removeVehicle(int index) {
    if (index > 0) {
      // Prevent removing the first vehicle
      setState(() {
        vehicleList.removeAt(index);
      });
    }
  }

  void submitData() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PreviewNonFuelCreditScreen(vehicleDetails: [
          {
            "driverFullName": "Raghu",
            "vehicleNumber": "TH-01-AB-1234",
            "createdBy": "Gagan",
            "customerId": 8,
            "fuelType": "MS",
            "fillType": "Jar",
            "amount": 3500.0,
            "requestedLiters": 50.0
          },
          {
            "driverFullName": "Ravi",
            "vehicleNumber": "TH-02-CD-1234",
            "createdBy": "Yash",
            "customerId": 8,
            "fuelType": "HSD",
            "fillType": "Vehicle",
            "amount": 3500.0,
            "requestedLiters": 50.0
          }
        ]),
      ),
    );

    print("Sending to API: $vehicleList");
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
          "Non Fuel Credit Request",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () async {
            await Utils.showCustomDialogueBox(
                context: context,
                title: "Unsaved Changes Detected",
                message:
                    "You have unsaved data on this page. If you go back, all changes will be lost. Do you want to continue?",
                onConfirm: () {
                  Future.delayed(const Duration(milliseconds: 100), () {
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
               selectedCreditCustomer!.customerName.toString(),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_24,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: AppStyles.decoration(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: buildTextField(context,
                                controller: driverController,
                                label: "Driver Full Name*",
                                hintText: "Enter Text"),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: buildTextField(context,
                                controller: vehicleController,
                                label: "Vehicle Number*",
                                hintText: "Enter Number"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: vehicleList.length,
                  padding: const EdgeInsets.only(bottom: 40),
                  itemBuilder: (context, index) {
                    return VehicleForm(
                      vehicleData: vehicleList[index],
                      onRemove: index == 0
                          ? null
                          : () => removeVehicle(
                              index), // Disable remove for first vehicle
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
      // Floating Action Button
      floatingActionButton: Container(
        margin: EdgeInsets.all(0),
        color: Constant.WHITE_SECONDARY,
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.circular(Constant.SIZE_00),
        // ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Consumer(
                builder: (context, ref, child) {
                  // final totalPrice = ref.watch(totalPriceProvider);
                  return Text('Total Amount: ',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)
                      // style: const TextStyle(
                      //   fontSize: 16,
                      //   fontWeight: FontWeight.bold,
                      // ),
                      );
                },
              ),
              ElevatedButton(
                onPressed: submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff06883E),
                  foregroundColor: Constant.WHITE_PRIMARY,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                  ),
                ),
                child: Text(
                  StringsUtil.CONTINUE_LABEL,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(BuildContext context,
      {required String label,
      required String hintText,
      required TextEditingController controller}) {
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
}

class VehicleForm extends StatefulWidget {
  final Map<String, dynamic> vehicleData;
  final VoidCallback? onRemove;
  final Function(Map<String, dynamic>) onUpdate;

  const VehicleForm({
    super.key,
    required this.vehicleData,
    required this.onRemove,
    required this.onUpdate,
  });

  @override
  _VehicleFormState createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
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
        TextEditingController(text: widget.vehicleData["driverFullName"]);
    vehicleController =
        TextEditingController(text: widget.vehicleData["vehicleNumber"]);
    litresController =
        TextEditingController(text: widget.vehicleData["requestedLiters"]);
    fuelType = widget.vehicleData["fuelType"];
    fillType = widget.vehicleData["fillType"];
    fullTank = widget.vehicleData["fullTank"];
  }

  void updateVehicleData() {
    widget.onUpdate({
      "driverFullName": driverController.text,
      "vehicleNumber": vehicleController.text,
      "fuelType": fuelType,
      "fillType": fillType,
      "requestedLiters": litresController.text,
      "fullTank": fullTank,
      "amount": 100
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppStyles.decoration(context),
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // const SizedBox(height: 10),
                    if (widget.onRemove != null) const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: buildDropdownField(context,
                              items: ["Diesel", "Petrol"],
                              label: "Product Category*", onChanged: (val) {
                            setState(() => fuelType = val);
                            updateVehicleData();
                          }),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildDropdownField(context,
                              items: ["Full", "Half"],
                              label: "Product Name*", onChanged: (val) {
                            setState(() => fillType = val);
                            updateVehicleData();
                          }),
                        )
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: buildDropdownField(context,
                              items: ["Diesel", "Petrol"],
                              label: "Product Type*", onChanged: (val) {
                            setState(() => fuelType = val);
                            updateVehicleData();
                          }),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildTextField(context,
                              controller: litresController,
                              label: "UOM/Qty*",
                              hintText: "Enter Number"),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
              child: widget.onRemove != null
                  ? Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: widget.onRemove,
                      ),
                    )
                  : Container())
        ],
      ),
    );
  }

  Widget buildTextField(BuildContext context,
      {required String label,
      required String hintText,
      required TextEditingController controller}) {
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
          keyboardType:
              TextInputType.visiblePassword, // Removes language switcher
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

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required List<String> items,
      required Null Function(dynamic val) onChanged}) {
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
        DropdownButtonFormField<String>(
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: "Please Select",
            hintStyle: AppStyles.placeholder(context),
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
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}
