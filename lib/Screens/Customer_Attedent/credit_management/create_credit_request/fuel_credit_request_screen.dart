import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/preview_fuel_credit_request.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';

class FuelCreditRequestScreen extends ConsumerStatefulWidget {
  const FuelCreditRequestScreen({
    super.key,
    required this.isEdit,
    required this.customerID,
    required this.customerName,
  });

  final bool isEdit;
  final int customerID;
  final String customerName;

  @override
  ConsumerState<FuelCreditRequestScreen> createState() =>
      _FuelCreditRequestScreenState();
}

class _FuelCreditRequestScreenState
    extends ConsumerState<FuelCreditRequestScreen> {
  final uuid = const Uuid();
  late List<FuelCreditVehicleListModel> vehicleList;
  List<FuelCreditVehicleListModel> originalVehicleList = [];
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    vehicleList = [];
    _initialize();
  }

  Future<void> _initialize() async {
    await _fetchUserDetails();
    if (widget.isEdit) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadEditableVehicles());
    } else {
      _addEmptyVehicle();
    }
  }

  Future<void> _fetchUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  void _loadEditableVehicles() {
    final editableVehicles = ref.read(selectedPendingCreditProvider);
    if (editableVehicles?.isNotEmpty ?? false) {
      final details = editableVehicles!.first.vehicleDetails;
      vehicleList = details?.map(_mapEditableVehicle).toList() ?? [];
      originalVehicleList = vehicleList.map((v) => v.copy()).toList();
      setState(() {});
    }
  }

  FuelCreditVehicleListModel _mapEditableVehicle(vehicle) =>
      FuelCreditVehicleListModel(
        id: vehicle.creditId?.toString() ?? uuid.v4(),
        driverFullName: vehicle.driverName?.trim().isNotEmpty == true
            ? vehicle.driverName!
            : (vehicle.recipientName ?? ''),
        vehicleNumber: vehicle.vehicleNumber ?? "",
        fuelType: vehicle.fuelType,
        fillType: vehicle.fillType,
        creditId: vehicle.creditId,
        petrolPumpId: petrolPumpId,
        createdByUserId: loginUserId,
        customerId: widget.customerID,
        requestedLiters: vehicle.requestedLitres ?? 0.0,
        fullTank: false,
        price: vehicle.price ?? 0.0,
      );

  void _addEmptyVehicle() {
    vehicleList.add(FuelCreditVehicleListModel(
      id: uuid.v4(),
      driverFullName: "",
      vehicleNumber: "",
      petrolPumpId: petrolPumpId,
      fuelType: null,
      fillType: "Vehicle",
      creditId: null,
      createdByUserId: loginUserId,
      customerId: widget.customerID,
      requestedLiters: 0.0,
      fullTank: false,
      price: null,
    ));
    setState(() {});
  }

  void _removeVehicle(String id) {
    setState(() => vehicleList.removeWhere((v) => v.id == id));
  }

  bool _hasListChanged() {
    if (vehicleList.length != originalVehicleList.length) return true;
    for (int i = 0; i < vehicleList.length; i++) {
      if (vehicleList[i] != originalVehicleList[i]) return true;
    }
    return false;
  }

  void _onSubmit() {
    if (widget.isEdit && !_hasListChanged()) {
      Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
      return;
    }

    final isValid = vehicleList.every((v) =>
        v.driverFullName.isNotEmpty &&
        v.fuelType != null &&
        v.price != 0.0 &&
        v.fillType != null);

    if (!isValid) {
      Utils.showToasts(
          "Please fill all mandatory fields", context, ToastGravity.CENTER);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewScreen(
          userName: widget.customerName,
          customerId: widget.customerID,
          vehicleDetails: List.from(vehicleList),
          isEdit: widget.isEdit,
        ),
      ),
    );
  }

  Future<bool> _onBackPressed() async {
    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.UNDO_HEADER,
      message: StringsUtil.UNDO_MESSAGE,
      onConfirm: () {
        Future.delayed(const Duration(milliseconds: 50),
            () => NavUtil.onBackPressed(context));
      },
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedPendingCreditProvider, (prev, next) {
      if (widget.isEdit && next != null) _loadEditableVehicles();
    });

    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(),
        body: _buildBody(context),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _buildSubmitButton(context),
      ),
    );
  }

  AppBar _buildAppBar() => AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Fuel Credit Request",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => _onBackPressed(),
        ),
        actions: [
          if (!widget.isEdit)
            IconButton(
              icon: Icon(Icons.add,
                  color: Constant.GREEN_PRIMARY,
                  size: Constant.CONTAINER_SIZE_30),
              onPressed: _addEmptyVehicle,
            ),
        ],
      );

  Widget _buildBody(BuildContext context) => Container(
        color: Constant.WHITE_SECONDARY,
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.customerName,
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
                  itemBuilder: (context, index) => VehicleForm(
                    index: index,
                    vehicleData: vehicleList[index],
                    isEdit: widget.isEdit,
                    petrolPumpId: petrolPumpId,
                    customerId: widget.customerID,
                    loginUserId: loginUserId,
                    onRemove: index == 0
                        ? null
                        : () => _removeVehicle(vehicleList[index].id),
                    onUpdate: (updated) =>
                        setState(() => vehicleList[index] = updated),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildSubmitButton(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_10),
          child: ElevatedButton(
            onPressed: _onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              padding:
                  EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_15),
            ),
            child: Text(
              'Continue',
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      );
}

class VehicleForm extends ConsumerStatefulWidget {
  final FuelCreditVehicleListModel vehicleData;
  final bool isEdit;
  final VoidCallback? onRemove;
  final int petrolPumpId;
  final int loginUserId;
  final int customerId;
  final int index;
  final Function(FuelCreditVehicleListModel) onUpdate;

  const VehicleForm({
    super.key,
    required this.index,
    required this.petrolPumpId,
    required this.loginUserId,
    required this.customerId,
    required this.vehicleData,
    required this.isEdit,
    required this.onRemove,
    required this.onUpdate,
  });

  @override
  ConsumerState<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<VehicleForm> {
  late TextEditingController driverController;
  late TextEditingController vehicleController;
  late TextEditingController litresController;
  String? fuelType;
  String? fillType = "Vehicle";
  bool fullTank = false;
  double? fuelPrice;

  @override
  void initState() {
    super.initState();
    driverController =
        TextEditingController(text: widget.vehicleData.driverFullName);
    vehicleController = TextEditingController(
        text: widget.vehicleData.vehicleNumber.toUpperCase());
    litresController = TextEditingController(
        text: widget.vehicleData.requestedLiters?.toString() ?? '');
    fuelType = widget.vehicleData.fuelType;
    fillType = widget.vehicleData.fillType;
    fullTank = widget.vehicleData.fullTank;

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
    final updatedModel = FuelCreditVehicleListModel(
      id: widget.vehicleData.id,
      driverFullName: driverController.text,
      vehicleNumber: vehicleController.text.toUpperCase(),
      fuelType: fuelType,
      fillType: fillType,
      petrolPumpId: widget.petrolPumpId,
      creditId: widget.vehicleData.creditId,
      createdByUserId: widget.loginUserId,
      customerId: widget.customerId,
      requestedLiters: double.tryParse(litresController.text),
      fullTank: fullTank,
      price: calculateAmount(),
    );
    widget.onUpdate(updatedModel);
  }

  double calculateAmount() {
    final litres = double.tryParse(litresController.text) ?? 0.0;
    if (fuelPrice == null ||
        fuelType == null ||
        (fillType?.toLowerCase() == "vehicle" && fullTank)) {
      return 0.0;
    }
    return litres * fuelPrice!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    fetchFuelPrice();
  }

  void fetchFuelPrice() {
    final productPrices = ref.read(getProductPriceListProvider("Fuel"));

    productPrices.whenData((prices) {
      final match = prices.firstWhere(
        (e) => e.fuelType == fuelType,
        orElse: () =>
            PriceDetailsModel(quantity: "1L", fuelType: "", price: 0.0),
      );

      setState(() {
        fuelPrice = match.price ?? 0.0;
      });

      updateVehicleData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final validationState =
        ref.watch(fuelAndNonFuelProvider)[widget.vehicleData.id] ??
            FuelAndNonFuelState();

    final isJar = fillType?.toLowerCase() == "jar";

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: AppStyles.cardContainerDecoration(context),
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
                  child: _buildDropdownField(
                    context,
                    label: "Fill Type*",
                    selectedValue: fillType ?? '',
                    selecedType: "fill_type",
                    onSelected: (val) {
                      setState(() => fillType = val);

                      if (val == "Jar") {
                        setState(() => fullTank = false);
                      }
                      updateVehicleData();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildDropdownField(
                    context,
                    label: "Fuel Type*",
                    selectedValue: fuelType ?? '',
                    selecedType: "fuel_type",
                    onSelected: (val) {
                      fetchFuelPrice();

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
                  child: CommonTextFieldWidget(
                    header: isJar ? "Recipient Name*" : "Driver Full Name*",
                    placeholder: "Enter Name",
                    errorText: validationState.driverFullNameError,
                    controller: driverController,
                  ),
                ),
                const SizedBox(width: 10),
                isJar
                    ? Expanded(
                        child: CommonTextFieldWidget(
                          header: "Litres*",
                          placeholder: "Enter Number",
                          errorText: validationState.litersError,
                          controller: litresController,
                          isDecimalEnable: true,
                        ),
                      )
                    : Expanded(
                        child: CommonTextFieldWidget(
                          header: "Vehicle Number*",
                          placeholder: "Enter Number",
                          errorText: validationState.vehicleNumberError,
                          controller: vehicleController,
                        ),
                      )
              ],
            ),
            const SizedBox(height: 10),
            if (!isJar)
              Row(
                children: [
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Litres*",
                      placeholder: "Enter Number",
                      errorText: validationState.litersError,
                      controller: litresController,
                      isDecimalEnable: true,
                      isReadOnly: fullTank,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Row(
                        children: [
                          Checkbox(
                            value: fullTank,
                            activeColor: Constant.BLACK_PRIMARY,
                            visualDensity: VisualDensity.comfortable,
                            onChanged: (value) {
                              setState(() {
                                fullTank = value ?? false;
                                if (fullTank) litresController.clear();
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
            if ((isJar || (!isJar && !fullTank)))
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
                      Expanded(child: Container()),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    BuildContext context, {
    required String label,
    required String selectedValue,
    required String selecedType,
    required Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                FontWeight.w400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () {
            ref.invalidate(searchQueryProvider);
            showModalBottomSheet(
              context: context,
              backgroundColor: Constant.WHITE_PRIMARY,
              isScrollControlled: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16))),
              builder: (_) => CommonDropdownBottomSheet(
                selectedType: selecedType,
                title: label,
                initialSelectedValue: selectedValue ?? '',
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF666666),
                width: 0.3,
              ),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedValue.isEmpty ? "Please Select" : selectedValue,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_14),
                  ),
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  color: Constant.BLACK_PRIMARY,
                  height: Constant.SIZE_08,
                  width: Constant.SIZE_08,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// class VehicleForm extends ConsumerStatefulWidget {
//   final FuelCreditVehicleListModel vehicleData;
//   final bool isEdit;
//   final VoidCallback? onRemove;
//   final int petrolPumpId;
//   final int loginUserId;
//   final int customerId;
//   final int index;
//   final Function(FuelCreditVehicleListModel) onUpdate;

//   const VehicleForm({
//     super.key,
//     required this.index,
//     required this.petrolPumpId,
//     required this.loginUserId,
//     required this.customerId,
//     required this.vehicleData,
//     required this.isEdit,
//     required this.onRemove,
//     required this.onUpdate,
//   });

//   @override
//   ConsumerState<VehicleForm> createState() => _VehicleFormState();
// }

// class _VehicleFormState extends ConsumerState<VehicleForm> {
//   late TextEditingController driverController;
//   late TextEditingController vehicleController;
//   late TextEditingController litresController;
//   String? fuelType;
//   String? fillType = "Vehicle";
//   bool fullTank = false;

//   @override
//   void initState() {
//     super.initState();
//     driverController =
//         TextEditingController(text: widget.vehicleData.driverFullName);
//     vehicleController = TextEditingController(
//         text: widget.vehicleData.vehicleNumber.toUpperCase());
//     litresController = TextEditingController(
//         text: widget.vehicleData.requestedLiters.toString());
//     fuelType = widget.vehicleData.fuelType;
//     fillType = widget.vehicleData.fillType;
//     fullTank = widget.vehicleData.fullTank;

//     driverController.addListener(updateVehicleData);
//     vehicleController.addListener(updateVehicleData);
//     litresController.addListener(updateVehicleData);
//   }

//   @override
//   void dispose() {
//     driverController.dispose();
//     vehicleController.dispose();
//     litresController.dispose();
//     super.dispose();
//   }

//   void updateVehicleData() {
//     final updatedModel = FuelCreditVehicleListModel(
//       id: widget.vehicleData.id,
//       driverFullName: driverController.text,
//       vehicleNumber: vehicleController.text.toUpperCase(),
//       fuelType: fuelType,
//       fillType: fillType,
//       petrolPumpId: widget.petrolPumpId,
//       creditId: widget.vehicleData.creditId,
//       createdByUserId: widget.loginUserId,
//       customerId: widget.customerId,
//       requestedLiters: double.tryParse(litresController.text),
//       fullTank: fullTank,
//       price: calculateAmount(),
//     );
//     widget.onUpdate(updatedModel);
//   }

//   double calculateAmount() {
//     double litres = double.tryParse(litresController.text) ?? 0.0;
//     double pricePerLitre = getFuelPrice();
//     return litres * pricePerLitre;
//   }

//   double getFuelPrice() {
//     final productPrices = ref.watch(getProductPriceListProvider("Fuel"));
//     if (fuelType == null) return 0.0;

//     return productPrices.maybeWhen(
//       data: (prices) {
//         final match = prices.firstWhere(
//           (e) => e.fuelType == fuelType,
//           orElse: () =>
//               PriceDetailsModel(quantity: "1L", fuelType: "", price: 0.0),
//         );

//         return match.price ?? 0.0;
//       },
//       orElse: () => 0.0,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final validationState =
//         ref.watch(fuelAndNonFuelProvider)[widget.vehicleData.id] ??
//             FuelAndNonFuelState();

//     final isJar = fillType?.toLowerCase() == "jar";

//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 5),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Text(
//                   "${widget.index + 1}    ${fillType ?? "Vehicle"}",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//                 const Spacer(),
//                 if (widget.onRemove != null && !widget.isEdit)
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.grey),
//                     onPressed: widget.onRemove,
//                   ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildDropdownField(
//                     context,
//                     label: "Fill Type*",
//                     selectedValue: fillType ?? '',
//                     selecedType: "fill_type",
//                     onSelected: (val) {
//                       setState(() => fillType = val);

//                       if (val == "Jar") {
//                         setState(() {
//                           fullTank = false;
//                         });
//                       }
//                       updateVehicleData();
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: _buildDropdownField(
//                     context,
//                     label: "Fuel Type*",
//                     selectedValue: fuelType ?? '',
//                     selecedType: "fuel_type",
//                     onSelected: (val) {
//                       setState(() => fuelType = val);
//                       updateVehicleData();
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: isJar ? "Recipient Name*" : "Driver Full Name*",
//                     placeholder: "Enter Name",
//                     errorText: validationState.driverFullNameError,
//                     controller: driverController,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 isJar
//                     ? Expanded(
//                         child: CommonTextFieldWidget(
//                           header: "Litres*",
//                           placeholder: "Enter Number",
//                           errorText: validationState.litersError,
//                           controller: litresController,
//                           isDecimalEnable: true,
//                         ),
//                       )
//                     : Expanded(
//                         child: CommonTextFieldWidget(
//                           header: "Vehicle Number*",
//                           placeholder: "Enter Number",
//                           errorText: validationState.vehicleNumberError,
//                           controller: vehicleController,
//                         ),
//                       )
//               ],
//             ),
//             const SizedBox(height: 10),
//             if (!isJar)
//               Row(
//                 children: [
//                   Expanded(
//                     child: CommonTextFieldWidget(
//                       header: "Litres*",
//                       placeholder: "Enter Number",
//                       errorText: validationState.litersError,
//                       controller: litresController,
//                       isDecimalEnable: true,
//                       isReadOnly: fullTank,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.only(top: 20.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Checkbox(
//                             value: fullTank,
//                             activeColor: Constant.BLACK_PRIMARY,
//                             visualDensity: VisualDensity.comfortable,
//                             onChanged: (value) {
//                               setState(() {
//                                 fullTank = value ?? false;
//                                 if (fullTank) {
//                                   litresController.clear();
//                                 }
//                                 updateVehicleData();
//                               });
//                             },
//                           ),
//                           Text(
//                             "Full Tank",
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.BLACK_PRIMARY,
//                               FontWeight.w400,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             const SizedBox(height: 10),
//             if ((isJar || (!isJar && !fullTank)))
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Amount*",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                   const SizedBox(height: 5),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                               vertical: 12, horizontal: 8),
//                           alignment: Alignment.topLeft,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(6),
//                             border: Border.all(color: Colors.grey),
//                             color: Constant.WHITE_SECONDARY,
//                           ),
//                           child: Text(
//                             "₹ ${calculateAmount().toStringAsFixed(2)}",
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.BLACK_PRIMARY,
//                               FontWeight.w400,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                           ),
//                         ),
//                       ),
//                       Expanded(child: Container())
//                     ],
//                   ),
//                 ],
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDropdownField(
//     BuildContext context, {
//     required String label,
//     required String selectedValue,
//     required String selecedType,
//     required Function(String) onSelected,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 FontWeight.w400, Constant.CONTAINER_SIZE_14)),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: () {
//             ref.invalidate(searchQueryProvider);
//             showModalBottomSheet(
//               context: context,
//               backgroundColor: Constant.WHITE_PRIMARY,
//               isScrollControlled: true,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(Constant.CONTAINER_SIZE_16))),
//               builder: (_) => CommonDropdownBottomSheet(
//                 selectedType: selecedType,
//                 title: label,
//                 initialSelectedValue: selectedValue ?? '',
//                 onSelected: onSelected,
//               ),
//             );
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: const Color(0xFF666666),
//                 width: 0.3,
//               ),
//               color: Colors.white,
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedValue?.isEmpty ?? true
//                         ? "Please Select"
//                         : selectedValue,
//                     overflow: TextOverflow.ellipsis,
//                     style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_14),
//                   ),
//                 ),
//                 SvgPicture.asset(
//                   ImageAndSvgUtils.ARROW_DOWN_SVG,
//                   color: Constant.BLACK_PRIMARY,
//                   height: Constant.SIZE_08,
//                   width: Constant.SIZE_08,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }






// import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/create_credit_request/preview_fuel_credit_request.dart';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';

// class FuelCreditRequestScreen extends ConsumerStatefulWidget {
//   const FuelCreditRequestScreen(
//       {super.key,
//       required this.isEdit,
//       required this.customerID,
//       required this.customerName});

//   final bool isEdit;
//   final int customerID;
//   final String customerName;

//   @override
//   _FuelCreditRequestScreenState createState() =>
//       _FuelCreditRequestScreenState();
// }

// class _FuelCreditRequestScreenState
//     extends ConsumerState<FuelCreditRequestScreen> {
//   final Uuid uuid = const Uuid();

//   List<FuelCreditVehicleListModel> vehicleList = [];
//   List<FuelCreditVehicleListModel> originalVehicleList = [];

//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   int selectedCustomerId = 0;
//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//       selectedCustomerId = widget.customerID;
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//     if (widget.isEdit) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         getEditableVehicleList();
//       });
//     } else {
//       vehicleList.add(FuelCreditVehicleListModel(
//         id: uuid.v4(),
//         driverFullName: "",
//         vehicleNumber: "",
//         petrolPumpId: petrolPumpId,
//         fuelType: null,
//         fillType: "Vehicle",
//         creditId: null,
//         createdByUserId: loginUserId,
//         customerId: selectedCustomerId,
//         requestedLiters: 0.0,
//         fullTank: false,
//         price: null,
//       ));
//     }
//   }

//   void getEditableVehicleList() {
//     final editableVehicle = ref.read(selectedPendingCreditProvider);

//     if (editableVehicle != null && editableVehicle.isNotEmpty) {
//       setState(() {
//         vehicleList = editableVehicle.first.vehicleDetails?.map((item) {
//               return FuelCreditVehicleListModel(
//                 id: item.creditId.toString(),
//                 driverFullName: (item.driverName?.trim().isNotEmpty ?? false)
//                     ? item.driverName!
//                     : (item.recipientName ?? ''),
//                 vehicleNumber: item.vehicleNumber ?? "",
//                 fuelType: item.fuelType,
//                 fillType: item.fillType,
//                 creditId: item.creditId,
//                 petrolPumpId: petrolPumpId,
//                 createdByUserId: loginUserId,
//                 customerId: selectedCustomerId,
//                 requestedLiters: item.requestedLitres ?? 0.0,
//                 fullTank: false,
//                 price: item.price ?? 0.0,
//               );
//             }).toList() ??
//             [];

//         originalVehicleList = List.from(vehicleList.map((e) => e.copy()));
//       });
//     }
//   }

//   void addVehicle() {
//     setState(() {
//       vehicleList.add(FuelCreditVehicleListModel(
//         id: uuid.v4(),
//         driverFullName: "",
//         vehicleNumber: "",
//         fuelType: null,
//         fillType: null,
//         creditId: null,
//         createdByUserId: loginUserId,
//         customerId: selectedCustomerId,
//         petrolPumpId: petrolPumpId,
//         requestedLiters: 0.0,
//         fullTank: false,
//         price: null,
//       ));
//     });
//   }

//   void removeVehicle(String id) {
//     setState(() {
//       vehicleList.removeWhere((vehicle) => vehicle.id.toString() == id);
//     });
//   }

//   bool _isListEqual(
//       List<FuelCreditVehicleListModel> a, List<FuelCreditVehicleListModel> b) {
//     if (a.length != b.length) return false;
//     for (int i = 0; i < a.length; i++) {
//       if (a[i] != b[i]) return false;
//     }
//     return true;
//   }

//   void submitVehicleData() {
//     bool isValid = true;

//     if (widget.isEdit) {
//       final isChanged = !_isListEqual(vehicleList, originalVehicleList);
//       if (!isChanged) {
//         Utils.showToasts("No changes detected", context, ToastGravity.CENTER);
//         return;
//       }
//     }

//     for (var vehicle in vehicleList) {
//       Utils.printLog("PRICE ${vehicle.price}");
//       if (vehicle.driverFullName.isEmpty ||
//           vehicle.fuelType == null ||
//           vehicle.price == 0.0 ||
//           vehicle.fillType == null) {
//         isValid = false;
//         break;
//       }
//     }

//     if (isValid) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => PreviewScreen(
//             userName: widget.customerName,
//             customerId: selectedCustomerId,
//             vehicleDetails: List.from(vehicleList),
//             isEdit: widget.isEdit,
//           ),
//         ),
//       );

//       Utils.printLog("Sending to API Vehicle List: $vehicleList");
//     } else {
//       Utils.showToasts(
//           "Please fill all mandatory fields", context, ToastGravity.CENTER);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     ref.listen(selectedPendingCreditProvider, (previous, next) {
//       if (widget.isEdit && next != null) {
//         setState(() {
//           getEditableVehicleList();
//         });
//       }
//     });

//     return WillPopScope(
//       onWillPop: () async {
//         Utils.showCustomDialogueBox(
//           context: context,
//           title: StringsUtil.UNDO_HEADER,
//           message: StringsUtil.UNDO_MESSAGE,
//           onConfirm: () {
//             Future.delayed(const Duration(milliseconds: 50), () {
//               NavUtil.onBackPressed(context);
//             });
//           },
//         );

//         return false;
//       },
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: AppBar(
//           surfaceTintColor: Constant.transparent,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             "Fuel Credit Request",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios),
//             onPressed: () {
//               Utils.showCustomDialogueBox(
//                 context: context,
//                 title: StringsUtil.UNDO_HEADER,
//                 message: StringsUtil.UNDO_MESSAGE,
//                 onConfirm: () {
//                   Future.delayed(const Duration(milliseconds: 50), () {
//                     NavUtil.onBackPressed(context);
//                   });
//                 },
//               );
//             },
//           ),
//           actions: [
//             if (!widget.isEdit)
//               IconButton(
//                 icon: Icon(Icons.add,
//                     color: Constant.GREEN_PRIMARY,
//                     size: Constant.CONTAINER_SIZE_30),
//                 onPressed: addVehicle,
//               ),
//           ],
//         ),
//         body: Container(
//           color: Constant.WHITE_SECONDARY,
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   widget.customerName,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w600,
//                     Constant.CONTAINER_SIZE_24,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: vehicleList.length,
//                     padding: const EdgeInsets.only(bottom: 50),
//                     itemBuilder: (context, index) {
//                       return VehicleForm(
//                         index: index,
//                         vehicleData: vehicleList[index],
//                         isEdit: widget.isEdit,
//                         petrolPumpId: petrolPumpId,
//                         customerId: selectedCustomerId,
//                         loginUserId: loginUserId,
//                         onRemove: index == 0
//                             ? null
//                             : () => removeVehicle(vehicleList[index].id),
//                         onUpdate: (updatedData) {
//                           setState(() {
//                             vehicleList[index] = updatedData;
//                           });
//                           Utils.printLog("Updated Vehicle List: $vehicleList");
//                         },
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//         floatingActionButton: SizedBox(
//           width: double.infinity,
//           child: Padding(
//             padding: EdgeInsets.symmetric(
//                 horizontal: Constant.CONTAINER_SIZE_15,
//                 vertical: Constant.SIZE_10),
//             child: ElevatedButton(
//               onPressed: submitVehicleData,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Constant.GREEN_PRIMARY,
//                 foregroundColor: Constant.WHITE_PRIMARY,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                 ),
//                 padding: EdgeInsets.symmetric(
//                   vertical: Constant.CONTAINER_SIZE_15,
//                 ),
//               ),
//               child: Text(
//                 'Continue',
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.WHITE_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_16),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class VehicleForm extends ConsumerStatefulWidget {
//   final FuelCreditVehicleListModel vehicleData;
//   final bool isEdit;
//   final VoidCallback? onRemove;
//   final int petrolPumpId;
//   final int loginUserId;
//   final int customerId;

//   final int index;
//   final Function(FuelCreditVehicleListModel) onUpdate;

//   const VehicleForm({
//     super.key,
//     required this.index,
//     required this.petrolPumpId,
//     required this.loginUserId,
//     required this.customerId,
//     required this.vehicleData,
//     required this.isEdit,
//     required this.onRemove,
//     required this.onUpdate,
//   });

//   @override
//   _VehicleFormState createState() => _VehicleFormState();
// }

// class _VehicleFormState extends ConsumerState<VehicleForm> {
//   late TextEditingController driverController;
//   late TextEditingController vehicleController;
//   late TextEditingController litresController;
//   String? fuelType;
//   String? fillType = "Vehicle";
//   bool fullTank = false;

//   @override
//   void initState() {
//     super.initState();
//     driverController =
//         TextEditingController(text: widget.vehicleData.driverFullName);
//     vehicleController = TextEditingController(
//         text: widget.vehicleData.vehicleNumber.toUpperCase());
//     litresController = TextEditingController(
//         text: widget.vehicleData.requestedLiters.toString());
//     fuelType = widget.vehicleData.fuelType;
//     fillType = widget.vehicleData.fillType;
//     fullTank = widget.vehicleData.fullTank;

//      driverController.addListener(updateVehicleData);
//     vehicleController.addListener(updateVehicleData);
//     litresController.addListener(updateVehicleData);
//   }

//   @override
//   void dispose() {
//     driverController.dispose();
//     vehicleController.dispose();
//     litresController.dispose();
//     super.dispose();
//   }

//   void updateVehicleData() {
//     if (widget.isEdit) {
//       Utils.printLog("I Am In Edit");
//       widget.onUpdate(
//         FuelCreditVehicleListModel(
//           id: widget.vehicleData.creditId.toString(),
//           driverFullName: driverController.text,
//           vehicleNumber: vehicleController.text.toUpperCase(),
//           creditId: widget.vehicleData.creditId,
//           fuelType: fuelType,
//           fillType: fillType,
//           createdByUserId: widget.loginUserId,
//           customerId: widget.customerId ?? 0,
//           requestedLiters: double.tryParse(litresController.text),
//           fullTank: fullTank,
//           petrolPumpId: widget.petrolPumpId,
//           price: double.parse(
//             calculateAmount().toStringAsFixed(2),
//           ),
//         ),
//       );
//     } else {
//       widget.onUpdate(
//         FuelCreditVehicleListModel(
//           id: widget.vehicleData.id,
//           driverFullName: driverController.text,
//           vehicleNumber: vehicleController.text.toUpperCase(),
//           fuelType: fuelType,
//           fillType: fillType,
//           petrolPumpId: widget.petrolPumpId,
//           creditId: widget.vehicleData.creditId,
//           createdByUserId: widget.loginUserId,
//           customerId: widget.customerId,
//           requestedLiters: double.tryParse(litresController.text),
//           fullTank: fullTank,
//           price: double.parse(
//             calculateAmount().toStringAsFixed(2),
//           ),
//         ),
//       );
//     }
//   }

//   double getFuelPrice() {
//     final productPrices = ref.watch(getProductPriceListProvider("Fuel"));

//     if (fuelType == null) return 0.0;

//     return productPrices.maybeWhen(
//       data: (prices) {
//         if (prices.isEmpty) return 0.0;

//         final fuelData = prices.firstWhere(
//           (element) => element.fuelType == fuelType,
//           orElse: () =>
//               PriceDetailsModel(quantity: "1L", fuelType: "", price: 0.0),
//         );

//         return double.tryParse(fuelData.price.toString()) ?? 0.0;
//       },
//       orElse: () => 0.0,
//     );
//   }

//   double calculateAmount() {
//     double litres = double.tryParse(litresController.text) ?? 0.0;
//     double pricePerLitre = getFuelPrice();
//     return litres * pricePerLitre;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final validationState =
//         ref.watch(fuelAndNonFuelProvider)[widget.vehicleData.id] ??
//             FuelAndNonFuelState();
//     return Container(
//       decoration: AppStyles.listCardContainerDecoration(context),
//       margin: const EdgeInsets.symmetric(vertical: 5),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Text(
//                   "${widget.index + 1}    ${fillType ?? "Vehicle"}",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//                 const Spacer(),
//                 if (widget.onRemove != null && !widget.isEdit)
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.grey),
//                     onPressed: widget.onRemove,
//                   ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: buildDropdownField(
//                     context,
//                     label: "Fill Type*",
//                     selectedValue: fillType ?? "",
//                     selecedType: "fill_type",
//                     onSelected: (val) {
//                       setState(() => fillType = val);
//                       updateVehicleData();
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: buildDropdownField(
//                     context,
//                     label: "Fuel Type*",
//                     selectedValue: fuelType ?? "",
//                     selecedType: "fuel_type",
//                     onSelected: (val) {
//                       setState(() => fuelType = val);
//                       updateVehicleData();
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(
//                   child: buildTextField(
//                     context,
//                     (fillType?.toLowerCase() == "jar")
//                         ? "Recipient Name*"
//                         : "Driver Full Name*",
//                     "Enter Text",
//                     driverController,
//                     validationState.driverFullNameError,
//                     onChanged: (value) => ref
//                         .read(fuelAndNonFuelProvider.notifier)
//                         .setDriverName(widget.vehicleData.id, value),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 (fillType?.toLowerCase() != "jar")
//                     ? Expanded(
//                         child: buildTextField(
//                           context,
//                           "Vehicle Number*",
//                           "Enter Number",
//                           vehicleController,
//                           validationState.vehicleNumberError,
//                           onChanged: (value) => ref
//                               .read(fuelAndNonFuelProvider.notifier)
//                               .setVehicleNumber(
//                                 widget.vehicleData.id,
//                                 value.toUpperCase(),
//                               ),
//                         ),
//                       )
//                     : Expanded(
//                         child: buildTextField(
//                           context,
//                           "Litres *",
//                           "Enter Number",
//                           litresController,
//                           validationState.litersError,
//                           onChanged: (value) => ref
//                               .read(fuelAndNonFuelProvider.notifier)
//                               .setLiters(widget.vehicleData.id, value),
//                           enabled: !fullTank,
//                         ),
//                       ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             if (fillType?.toLowerCase() != "jar")
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Expanded(
//                     child: buildTextField(
//                       context,
//                       "Litres*",
//                       "Enter Number",
//                       litresController,
//                       validationState.litersError,
//                       onChanged: (value) => ref
//                           .read(fuelAndNonFuelProvider.notifier)
//                           .setLiters(widget.vehicleData.id, value),
//                       enabled: !fullTank,
//                     ),
//                   ),
//                   const SizedBox(width: 10),

//                 ],
//               ),
//             const SizedBox(height: 10),

//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(
//     BuildContext context,
//     String label,
//     String hintText,
//     TextEditingController controller,
//     String? errorText, {
//     required Function(String) onChanged,
//     bool enabled = true,
//     bool autoCaptialTrue = true,
//   }) {
//     bool isNumericField = label == "Litres *";

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         SizedBox(
//           height: 45,
//           child: TextField(
//             controller: controller,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//             textCapitalization: TextCapitalization.characters,
//             enabled: enabled,

//             inputFormatters: isNumericField
//                 ? [FilteringTextInputFormatter.digitsOnly] // Allow only numbers
//                 : [
//                     FilteringTextInputFormatter.deny(
//                         StringsUtil.EMOJI_DENY_REGEX) // Default filter
//                   ],
//             keyboardType: isNumericField
//                 ? TextInputType.number // Number keyboard for numeric input
//                 : TextInputType.text, // Default keyboard for other inputs
//             decoration: InputDecoration(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 10),
//               hintText: hintText,
//               hintStyle: AppStyles.customTextStyle(
//                 context,
//                 const Color(0xFFC6C6C6),
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),

//               filled: true,
//               fillColor: Colors.white,
//               // Default Border
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.3, // Reduce border width here
//                 ),
//               ),
//               errorText: errorText,
//               errorStyle: const TextStyle(
//                 color: Colors.transparent,
//                 fontSize: 0,
//               ),
//               // Focused Border (When clicked)
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF007A4D), // Green Border when focused
//                   width: 1.5,
//                 ),
//               ),

//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.2, // Reduced width
//                 ),
//               ),

//               // Error Border
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Colors.red, // Error color
//                   width: 1.5,
//                 ),
//               ),
//             ),
//             onChanged: onChanged,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildDropdownField(BuildContext context,
//       {required String label,
//       required String selectedValue,
//       required String selecedType,
//       required Function(String) onSelected}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: () {
//             showModalBottomSheet(
//               backgroundColor: Constant.WHITE_PRIMARY,
//               context: context,
//               isScrollControlled: false,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(Constant.CONTAINER_SIZE_16))),
//               builder: (context) => CommonDropdownBottomSheet(
//                 selectedType: selecedType,
//                 title: label,
//                 initialSelectedValue: selectedValue,
//                 onSelected: onSelected,
//               ),
//             );
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(
//                 color: Color(0xFF666666),
//                 width: 0.3,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   selectedValue.isEmpty ? "Please Select" : selectedValue,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_14,
//                   ),
//                 ),
//                 const Icon(Icons.arrow_drop_down, color: Colors.grey),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
// //850