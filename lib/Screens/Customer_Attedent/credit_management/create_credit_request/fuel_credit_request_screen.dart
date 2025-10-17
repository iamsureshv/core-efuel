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
  String userTypes = "";
  String? selectedCustomerName;
  String? selectedCustomerId;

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
    userTypes =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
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

  bool _hasChanges() {
    if (vehicleList.length != originalVehicleList.length) return true;

    for (int i = 0; i < vehicleList.length; i++) {
      if (vehicleList[i] != originalVehicleList[i]) {
        return true; // Found a change
      }
    }
    return false; // No changes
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
        assignedToUserId: (userTypes == "ADMIN" || userTypes == "MANAGER")
            ? int.tryParse(selectedCustomerId ?? '') ?? 0
            : loginUserId,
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
      requestedLiters: null,
      fullTank: false,
      price: null,
      assignedToUserId: (userTypes == "ADMIN" || userTypes == "MANAGER")
          ? int.tryParse(selectedCustomerId ?? '') ?? 0
          : loginUserId,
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

    final isValid = vehicleList.every((v) {
      final isDriverValid = v.driverFullName.isNotEmpty;
      final isFuelTypeValid = v.fuelType != null;
      final isFillTypeValid = v.fillType != null;

      final isVehicleNumberValid =
          v.fillType == "Vehicle" ? v.vehicleNumber.isNotEmpty : true;

      final isPriceValid =
          v.fullTank ? true : (v.price != null && v.price! > 0);

      return isDriverValid &&
          isFuelTypeValid &&
          isFillTypeValid &&
          isVehicleNumberValid &&
          isPriceValid;
    });

    if (!isValid) {
      Utils.showToasts(
        StringsUtil.MANDATORY_FIELDS_TEXT,
        context,
        ToastGravity.CENTER,
      );
      return;
    }

    if (userTypes != "CUSTOMER_ATTENDANT" &&
        (selectedCustomerId == null || selectedCustomerId!.isEmpty)) {
      Utils.showToasts(
          "Please select a Customer Attendant", context, ToastGravity.CENTER);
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

  bool _hasUnsavedVehicleData() {
    for (final vehicle in vehicleList) {
      if ((vehicle.driverFullName.trim().isNotEmpty) ||
          (vehicle.vehicleNumber.trim().isNotEmpty) ||
          (vehicle.fuelType?.trim().isNotEmpty ?? false) ||
          (vehicle.requestedLiters != null && vehicle.requestedLiters! > 0) ||
          (vehicle.price != null && vehicle.price! > 0) ||
          vehicle.fullTank == true) {
        print("Unsaved vehicle data detected:");
        print(vehicle.toString());

        return true;
      }
    }
    return false;
  }

  Future<bool> _onBackPressed() async {
    if (_hasUnsavedVehicleData()) {
      Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () {
          Future.delayed(const Duration(milliseconds: 50),
              () => NavUtil.onBackPressed(context));
        },
      );
    } else {
      NavUtil.onBackPressed(context);
    }

    return false;
  }

  Future<bool> _onEditBackPressed() async {
    Utils.printLog("on edit pressed");
    if (_hasChanges()) {
      Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () {
          Future.delayed(const Duration(milliseconds: 50),
              () => NavUtil.onBackPressed(context));
        },
      );
    } else {
      NavUtil.onBackPressed(context);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedPendingCreditProvider, (prev, next) {
      if (widget.isEdit && next != null) _loadEditableVehicles();
    });

    return WillPopScope(
      onWillPop: (widget.isEdit) ? _onEditBackPressed : _onBackPressed,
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
          widget.isEdit ? "Edit Fuel Credit Request" : "Fuel Credit Request",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () =>
              (widget.isEdit) ? _onEditBackPressed() : _onBackPressed(),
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
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.customerName,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_24,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: Constant.SIZE_08),
              if (userTypes != "CUSTOMER_ATTENDANT")
                buildCustomerListDropDown(context),
              SizedBox(height: Constant.SIZE_10),
              Expanded(
                child: ListView.builder(
                  itemCount: vehicleList.length,
                  padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_50),
                  itemBuilder: (context, index) => VehicleForm(
                    index: index,
                    vehicleData: vehicleList[index],
                    isEdit: widget.isEdit,
                    petrolPumpId: petrolPumpId,
                    customerId: widget.customerID,
                    selectedCustomerId: selectedCustomerId,
                    userTypes: userTypes,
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

  Widget buildCustomerListDropDown(BuildContext context) {
    var params = jsonEncode({
      'petrolPumpId': petrolPumpId,
    });
    return ref.watch(getCustomerAttendantListProvider(params)).when(
          data: (data) {
            if (data.isEmpty) {
              return const Center(child: Text("No Data Available"));
            }

            final customerMap = <String, String>{};

            for (var e in data) {
              final name = e.customerAttendantName?.trim();
              final id = e.id?.toString();
              if (name != null && name.isNotEmpty && id != null) {
                customerMap[name] = id;
              }
            }

            final customerNames = customerMap.keys.toList();

            return Container(
              height: Constant.CONTAINER_SIZE_45,
              margin: EdgeInsets.only(bottom: Constant.SIZE_10),
              child: _buildSelectionField(
                context: context,
                title: "Customer Attendant",
                items: customerNames,
                selectedValue: selectedCustomerName,
                selectedFilter: selectedCustomerName != null,
                onItemSelected: (value) {
                  Utils.printLog("Selected Customer: $value");
                  setState(() {
                    selectedCustomerName = value;
                    selectedCustomerId = customerMap[value];
                    Utils.printLog("Selected Customer ID: $selectedCustomerId");
                  });
                },
              ),
            );
          },
          loading: () => const Center(child: ColorLoader3()),
          error: (_, __) => _buildErrorWidget(context),
        );
  }

  Widget _buildSelectionField({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedValue,
    required bool? selectedFilter,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            showSelectionBottomSheet(
              context: context,
              title: title,
              items: items,
              selectedFilter: selectedFilter,
              selectedValue: selectedValue,
              onItemSelected: onItemSelected,
            );
          },
          child: Container(
            height: Constant.CONTAINER_SIZE_40,
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(selectedValue ?? title,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14),
                      textAlign: TextAlign.left,
                      overflow: TextOverflow.ellipsis),
                ),
                selectedFilter!
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedCustomerName = null;
                            selectedCustomerId = null;
                          });
                        },
                        child: SizedBox(
                          height: Constant.SIZE_10,
                          width: Constant.SIZE_10,
                          child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG),
                        ),
                      )
                    : GestureDetector(
                        onTap: () {
                          showSelectionBottomSheet(
                            context: context,
                            title: title,
                            items: items,
                            selectedFilter: selectedFilter,
                            selectedValue: selectedValue,
                            onItemSelected: onItemSelected,
                          );
                        },
                        child: SizedBox(
                          height: Constant.SIZE_10,
                          width: Constant.SIZE_10,
                          child:
                              SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                        ),
                      )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Center(
      child: Text(
        "No customer attendants found.",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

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
              StringsUtil.CONTINUE_LABEL,
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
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
  final String? selectedCustomerId;
  final String userTypes;
  final int customerId;
  final int index;
  final Function(FuelCreditVehicleListModel) onUpdate;

  const VehicleForm({
    super.key,
    required this.index,
    required this.petrolPumpId,
    required this.loginUserId,
    required this.customerId,
    this.selectedCustomerId,
    required this.userTypes,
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

  double fuelPrice = 0.0;
  bool hasFetchedPrices = false;
  Map<String, double> _fuelPriceMap = {};

  @override
  void initState() {
    super.initState();

    driverController =
        TextEditingController(text: widget.vehicleData.driverFullName);
    vehicleController =
        TextEditingController(text: widget.vehicleData.vehicleNumber);
    litresController = TextEditingController(
      text: widget.vehicleData.requestedLiters?.toString() ?? '',
    );

    fuelType = widget.vehicleData.fuelType;
    fillType = widget.vehicleData.fillType;
    fullTank = widget.vehicleData.fullTank;

    driverController.addListener(updateVehicleData);
    vehicleController.addListener(updateVehicleData);
    litresController.addListener(updateVehicleData);

    fetchFuelPricesOnce();
  }

  @override
  void dispose() {
    driverController.dispose();
    vehicleController.dispose();
    litresController.dispose();
    super.dispose();
  }

  Future<void> fetchFuelPricesOnce() async {
    if (hasFetchedPrices) return;

    try {
      final prices = await ref.read(getProductPriceListProvider("Fuel").future);

      if (prices.isEmpty) {
        return;
      }

      final map = {
        for (var p in prices)
          if (p.fuelType != null && p.price != null) p.fuelType!: p.price!
      };

      final fetchedPrice = map[fuelType ?? ''] ?? 0.0;

      setState(() {
        _fuelPriceMap = map;
        fuelPrice = fetchedPrice;
        hasFetchedPrices = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        updateVehicleData();
      });
    } catch (e) {
      debugPrint(" Error fetching fuel prices: $e");
    }
  }

  void updateFuelPriceAndAmount() {
    if (_fuelPriceMap.isEmpty) {
      return;
    }

    final price = _fuelPriceMap[fuelType ?? ''] ?? 0.0;

    setState(() {
      fuelPrice = price;
    });

    updateVehicleData();
  }

  void updateVehicleData() {
    final litres = double.tryParse(litresController.text) ?? 0.0;
    final calculatedAmount = calculateAmount();

    final updatedModel = FuelCreditVehicleListModel(
      id: widget.vehicleData.id,
      driverFullName: driverController.text,
      vehicleNumber: vehicleController.text,
      fuelType: fuelType,
      fillType: fillType,
      petrolPumpId: widget.petrolPumpId,
      creditId: widget.vehicleData.creditId,
      createdByUserId: widget.loginUserId,
      customerId: widget.customerId,
      requestedLiters: litres,
      fullTank: fullTank,
      price: calculatedAmount,
      assignedToUserId:
          (widget.userTypes == "ADMIN" || widget.userTypes == "MANAGER")
              ? int.tryParse(widget.selectedCustomerId ?? '') ?? 0
              : widget.loginUserId,
    );

    widget.onUpdate(updatedModel);
  }

  double calculateAmount() {
    if (fullTank) return 0.0;

    final litres = double.tryParse(litresController.text) ?? 0.0;
    if (fuelType == null || fuelPrice == 0.0 || litres == 0.0) {
      return 0.0;
    }
    return litres * fuelPrice;
  }

  @override
  Widget build(BuildContext context) {
    final validationState =
        ref.watch(fuelAndNonFuelProvider)[widget.vehicleData.id] ??
            FuelAndNonFuelState();
    final isJar = fillType?.toLowerCase() == "jar";

    final amount = calculateAmount();

    return Container(
      margin: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "${widget.index + 1}.  ${fillType ?? "Vehicle"}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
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
            SizedBox(height: Constant.SIZE_10),
            Row(
              children: [
                Expanded(
                  child: _buildDropdownField(
                    context,
                    label: "Fill Type*",
                    selectedValue: fillType ?? '',
                    selecedType: "fill_type",
                    onSelected: (val) {
                      setState(() {
                        fillType = val;
                        fullTank = false;
                        litresController.clear();
                      });
                      updateVehicleData();
                    },
                  ),
                ),
                SizedBox(width: Constant.SIZE_10),
                Expanded(
                  child: _buildDropdownField(
                    context,
                    label: "Fuel Type*",
                    selectedValue: fuelType ?? '',
                    selecedType: "fuel_type",
                    onSelected: hasFetchedPrices
                        ? (val) {
                            debugPrint(" Fuel type selected: $val");
                            setState(() {
                              fuelType = val;
                            });
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              updateFuelPriceAndAmount();
                            });
                          }
                        : (_) {
                            debugPrint(
                                " Fuel prices not yet loaded. Please wait.");
                            Utils.showToasts(
                                "Fuel prices are still loading. Try again shortly.",
                                context,
                                ToastGravity.CENTER);
                          },
                  ),
                ),
              ],
            ),
            SizedBox(height: Constant.SIZE_10),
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
                SizedBox(width: Constant.SIZE_10),
                isJar
                    ? Expanded(
                        child: CommonTextFieldWidget(
                          header: "Litres*",
                          placeholder: "Enter Number",
                          errorText: validationState.litersError,
                          controller: litresController,
                          isDecimalEnable: true,
                          isReadOnly: fuelType == null,
                        ),
                      )
                    : Expanded(
                        child: CommonTextFieldWidget(
                          header: "Vehicle Number*",
                          placeholder: "Enter Number",
                          errorText: validationState.vehicleNumberError,
                          controller: vehicleController,
                        ),
                      ),
              ],
            ),
            SizedBox(height: Constant.SIZE_10),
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
                        isReadOnly: fuelType == null || fullTank),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: Constant.CONTAINER_SIZE_20),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            fullTank = !fullTank;
                            if (fullTank) litresController.clear();
                          });
                          updateVehicleData();
                        },
                        child: Container(
                          margin:
                              EdgeInsets.symmetric(vertical: Constant.SIZE_06),
                          child: Row(
                            children: [
                              Container(
                                height: Constant.CONTAINER_SIZE_24,
                                width: Constant.CONTAINER_SIZE_24,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: fullTank
                                          ? Constant.GREEN_PRIMARY
                                          : Colors.grey,
                                      width: Constant.SIZE_01),
                                  borderRadius:
                                      BorderRadius.circular(Constant.SIZE_05),
                                  color: fullTank
                                      ? Constant.GREEN_PRIMARY
                                      : Colors.transparent,
                                ),
                                child: fullTank
                                    ? Icon(Icons.check,
                                        size: Constant.CONTAINER_SIZE_18,
                                        color: Constant.WHITE_PRIMARY)
                                    : null,
                              ),
                              SizedBox(width: Constant.CONTAINER_SIZE_12),
                              Expanded(
                                child: Text(
                                  "Full Tank",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            SizedBox(height: Constant.SIZE_10),
            if ((isJar || (!isJar && !fullTank)))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Amount*",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14)),
                  SizedBox(height: Constant.SIZE_05),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_12,
                              horizontal: Constant.SIZE_08),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(Constant.SIZE_06),
                            border: Border.all(color: Colors.grey),
                            color: Constant.WHITE_SECONDARY,
                          ),
                          child: Text(
                            fuelPrice == 0.0 || amount == null
                                ? "₹ --"
                                : "₹ ${amount.toStringAsFixed(2)}",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14),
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
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            )),
        SizedBox(height: Constant.SIZE_05),
        GestureDetector(
          onTap: () {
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
                vertical: Constant.CONTAINER_SIZE_14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
              color: Constant.WHITE_PRIMARY,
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
                        Constant.FONT_WEIGHT_500,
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
