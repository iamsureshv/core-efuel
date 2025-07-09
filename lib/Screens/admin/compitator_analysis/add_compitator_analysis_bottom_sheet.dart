import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

class AddCompitatorAnalysisBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;

  const AddCompitatorAnalysisBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
  });

  @override
  ConsumerState<AddCompitatorAnalysisBottomSheet> createState() =>
      _AddCompitatorAnalysisBottomSheetState();
}

class NozzleInput {
  TextEditingController nozzleNumberController;
  String? fuelType;
  int? nozzleId;

  NozzleInput(
      {TextEditingController? nozzleNumberController,
      this.fuelType,
      this.nozzleId})
      : nozzleNumberController =
            nozzleNumberController ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) => {
        'totalPurchaseVolume':
            int.tryParse(nozzleNumberController.text.trim()) ?? 0,
        'fuel': fuelType ?? '',
      };
}

class _AddCompitatorAnalysisBottomSheetState
    extends ConsumerState<AddCompitatorAnalysisBottomSheet> {
  final TextEditingController compitatorNameController =
      TextEditingController();
  final List<NozzleInput> nozzleInputs = [NozzleInput()];

  bool _isLoading = false;
  String? selectedMonth;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  void _addNozzleInput() => setState(() => nozzleInputs.add(NozzleInput()));

  void _removeNozzleInput(int index) =>
      setState(() => nozzleInputs.removeAt(index));

  Map<String, dynamic> _getJsonData() => {
        "petrolPumpId": petrolPumpId,
        "competitorName": compitatorNameController.text,
        'month': selectedMonth,
        "fuelPurchaseVolumeInputs":
            nozzleInputs.map((e) => e.toMap(isEdit: widget.isEdit)).toList(),
      };

  Future<void> _submitForm(BuildContext context, WidgetRef ref) async {
    final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
    final isValid = formNotifier.validateForm(
      serialNumber: compitatorNameController.text,
      nozzleControllers:
          nozzleInputs.map((e) => e.nozzleNumberController).toList(),
      fuelTypes: nozzleInputs.map((e) => e.fuelType).toList(),
    );

    if (!isValid) {
      Utils.showToasts(
          "Please fill all fields properly", context, ToastGravity.CENTER);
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
            'jsonData': _getJsonData(),
            'url': NetworkUrl.addCompitatorUrl,
          };

          final response = await ref.read(createPostApiProvider(params).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error;
          if (message != null && message.isNotEmpty) {
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getprimaryCompitatorProvider);
            NavUtil.onBackPressed(context);
          }
        } catch (_) {
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(dispensingUnitFormProvider);

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.CONTAINER_SIZE_10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                Row(
                  children: [
                    Expanded(
                      child: CommonTextFieldWidget(
                        header: "Competitor Name*",
                        placeholder: "Enter Text",
                        controller: compitatorNameController,
                        errorText: formState.serialNumberError,
                        onChanged: (val) => ref
                            .read(dispensingUnitFormProvider.notifier)
                            .updateSerialNumber(val),
                      ),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: _buildDropdown(
                        context,
                        title: "Month",
                        items: ListUtil.monthList,
                        selectedValue: selectedMonth,
                        onItemSelected: (val) =>
                            setState(() => selectedMonth = val),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_10),
                ...nozzleInputs.asMap().entries.map(
                    (entry) => _buildNozzleRow(context, entry.key, formState)),
                SizedBox(height: Constant.CONTAINER_SIZE_24),
                ElevatedButton(
                  onPressed: () => _submitForm(context, ref),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size.fromHeight(Constant.CONTAINER_SIZE_48),
                    backgroundColor: Constant.GREEN_PRIMARY,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                    ),
                  ),
                  child: Text(
                    'Submit',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: Constant.CONTAINER_SIZE_320,
            child: Center(child: ColorLoader3()),
          ),
        Positioned(
          top: Constant.CONTAINER_SIZE_16,
          right: 0,
          child: IconButton(
            onPressed: _addNozzleInput,
            icon: Padding(
              padding: EdgeInsets.only(right: Constant.CONTAINER_SIZE_16),
              child: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS,
                  width: Constant.CONTAINER_SIZE_20,
                  height: Constant.CONTAINER_SIZE_20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String title,
    required List<String> items,
    required String? selectedValue,
    required Function(String) onItemSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedValue: selectedValue,
            selectedFilter: selectedValue != null,
            onItemSelected: onItemSelected,
          ),
          child: Container(
            height: Constant.CONTAINER_SIZE_48,
            padding:
                EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue ?? "Select Month",
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNozzleRow(
      BuildContext context, int index, DispensingUnitFormState formState) {
    final input = nozzleInputs[index];

    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: buildDropdownField(
                context,
                label: "Fuel Type*",
                selectedValue: input.fuelType ?? "",
                selecedType: "fuel_type",
                errorText: formState.fuelTypeErrors.length > index
                    ? formState.fuelTypeErrors[index]
                    : null,
                onSelected: (val) {
                  setState(() => input.fuelType = val);
                  ref
                      .read(dispensingUnitFormProvider.notifier)
                      .updateFuelTypeAt(index, val);
                },
              ),
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Total Purchase Volume*",
                placeholder: "Enter Number",
                controller: input.nozzleNumberController,
                errorText: formState.nozzleNumberErrors.length > index
                    ? formState.nozzleNumberErrors[index]
                    : null,
                onChanged: (val) => ref
                    .read(dispensingUnitFormProvider.notifier)
                    .updateNozzleNumberAt(index, val),
                isNumberEnable: true,
              ),
            ),
          ],
        ),
        if (nozzleInputs.length > 2 && index >= 2)
          Positioned(
            top: -17,
            right: -10,
            child: IconButton(
              onPressed: () => _removeNozzleInput(index),
              icon: const Icon(Icons.close, color: Constant.BLACK_PRIMARY),
            ),
          ),
      ],
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required String? errorText,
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
          },
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.CONTAINER_SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              border: Border.all(
                color: errorText != null ? Colors.red : const Color(0xFF666666),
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
