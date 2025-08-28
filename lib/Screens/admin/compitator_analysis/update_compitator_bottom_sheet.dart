import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

class UpdateCompetitorAnalysisBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const UpdateCompetitorAnalysisBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<UpdateCompetitorAnalysisBottomSheet> createState() =>
      _UpdateCompetitorAnalysisBottomSheetState();
}

class NozzleInput {
  TextEditingController nozzleNumberController;
  String? fuelType;
  int? nozzleId;

  NozzleInput({
    TextEditingController? nozzleNumberController,
    this.fuelType,
    this.nozzleId,
  }) : nozzleNumberController =
            nozzleNumberController ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) {
    final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());
    return {
      'id': nozzleId,
      'totalPurchaseVolume': parsedNozzleNumber ?? 0,
      'fuel': fuelType ?? '',
    };
  }
}

class _UpdateCompetitorAnalysisBottomSheetState
    extends ConsumerState<UpdateCompetitorAnalysisBottomSheet> {
  final List<NozzleInput> nozzleInputs = [NozzleInput()];
  final TextEditingController compitatorNameController =
      TextEditingController();
  bool _isLoading = false;
  int petrolPumpId = 0;
  String? selectedMonth;
  String? selectedPrimary;
  String _lastLoadedKey = '';

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    if (mounted) setState(() {});
  }

  void _addNozzleInput() => setState(() => nozzleInputs.add(NozzleInput()));

  void _removeNozzleInput(int index) =>
      setState(() => nozzleInputs.removeAt(index));

  void _handleSubmit(BuildContext context, WidgetRef ref,
      DispensingUnitFormState formState) async {
    FocusScope.of(context).requestFocus(FocusNode());
    final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
    final isFormValid = formNotifier.validateForm(
      serialNumber: selectedPrimary ?? '',
      nozzleControllers:
          nozzleInputs.map((e) => e.nozzleNumberController).toList(),
      fuelTypes: nozzleInputs.map((e) => e.fuelType).toList(),
    );

    if (!isFormValid) {
      Utils.showToasts(
          "Please fill all fields properly", context, ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Update?",
      message:
          "Do you want to update this data? Ensure all fields are filled accurately before proceeding",
      onConfirm: () async {
        if (mounted) setState(() => _isLoading = true);
        try {
          final response = await ref.read(updateCompetatorProvider({
            'jsonData': nozzleInputs
                .map((e) => e.toMap(isEdit: widget.isEdit))
                .toList(),
            'url': NetworkUrl.updateCompitatorUrl,
          }).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error;
          if (message?.isNotEmpty == true) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Utils.showToasts(message!, context, ToastGravity.CENTER);
              if (mounted) setState(() => _isLoading = false);
              ref.invalidate(getprimaryCompitatorProvider);
              NavUtil.onBackPressed(context);
            });
          }
        } catch (e) {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(dispensingUnitFormProvider);
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    return Stack(
      children: [
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams)).when(
              data: (data) =>
                  _buildForm(context, data.competitorList ?? [], formState),
              loading: () => Center(child: ColorLoader3()),
              error: (_, __) => _buildError(context),
            ),
        if (_isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black38,
              child: Center(child: ColorLoader3()),
            ),
          ),
        Positioned(
          top: 16,
          right: 0,
          child: IconButton(
            onPressed: _addNozzleInput,
            icon: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS,
                  width: 20, height: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, List<String> competitorList,
      DispensingUnitFormState formState) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DragIndicatorWidget(),
            const SizedBox(height: 16),
            Text(widget.header,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildDropdown(
                        context,
                        "Competitor Name*",
                        competitorList,
                        selectedPrimary,
                        (val) => setState(() => selectedPrimary = val))),
                const SizedBox(width: 10),
                Expanded(
                    child: _buildDropdown(
                        context,
                        "Month",
                        ListUtil.monthList,
                        selectedMonth,
                        (val) => setState(() => selectedMonth = val))),
              ],
            ),
            const SizedBox(height: 10),
            _buildNozzleInputs(context, formState),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Constant.SIZE_10)),
                padding:
                    EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_12),
              ),
              onPressed: () => _handleSubmit(context, ref, formState),
              child: Center(
                child: Text('Update',
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(BuildContext context, String title, List<String> items,
      String? selected, Function(String) onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedFilter: selected != null,
            selectedValue: selected,
            onItemSelected: onSelected,
          ),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(selected ?? "Please Select",
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14)),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNozzleInputs(
      BuildContext context, DispensingUnitFormState formState) {
    if (selectedPrimary == null || selectedMonth == null) {
      return _buildInfoText(context, "Please select a competitor and month");
    }

    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.getEditCompitatorUrl,
      'competitorName': selectedPrimary,
      'monthYear': '$selectedMonth-2025',
    });

    return ref.watch(getEditCompitatorProvider(params)).when(
          data: (data) {
            final list = data.competitorFuelPurchase ?? [];
            final currentKey = '$selectedPrimary-$selectedMonth';
            if (_lastLoadedKey != currentKey) {
              _lastLoadedKey = currentKey;
              nozzleInputs.clear();
              nozzleInputs.addAll(list.map((e) => NozzleInput(
                    fuelType: e.fuel,
                    nozzleId: e.id,
                    nozzleNumberController: TextEditingController(
                        text: e.totalPurchaseVolume?.toString() ?? ''),
                  )));
            }

            return Column(
              children: List.generate(nozzleInputs.length,
                  (i) => _buildNozzleRow(context, formState, i)),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (_, __) =>
              _buildInfoText(context, "Failed to load competitors"),
        );
  }

  Widget _buildNozzleRow(
      BuildContext context, DispensingUnitFormState formState, int i) {
    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: buildDropdownField(
                context,
                label: "Fuel Type*",
                selectedValue: nozzleInputs[i].fuelType ?? "",
                selecedType: "fuel_type",
                errorText: formState.fuelTypeErrors.length > i
                    ? formState.fuelTypeErrors[i]
                    : null,
                onSelected: (value) {
                  setState(() => nozzleInputs[i].fuelType = value);
                  ref
                      .read(dispensingUnitFormProvider.notifier)
                      .updateFuelTypeAt(i, value);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CommonTextFieldWidget(
                header: "Total Purchase Volume*",
                placeholder: "Enter Number",
                controller: nozzleInputs[i].nozzleNumberController,
                errorText: formState.nozzleNumberErrors.length > i
                    ? formState.nozzleNumberErrors[i]
                    : null,
                onChanged: (value) => ref
                    .read(dispensingUnitFormProvider.notifier)
                    .updateNozzleNumberAt(i, value),
                isNumberEnable: true,
              ),
            ),
          ],
        ),
        if (nozzleInputs.length > 2 && i > 1)
          Positioned(
            top: -17,
            right: -10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Constant.BLACK_PRIMARY),
              onPressed: () => _removeNozzleInput(i),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoText(BuildContext context, String text) {
    return SizedBox(
      height: 100,
      child: Center(
        child: Text(
          text,
          style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
              FontWeight.w500, Constant.CONTAINER_SIZE_20),
        ),
      ),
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
            // showModalBottomSheet(
            //   backgroundColor: Constant.WHITE_PRIMARY,
            //   context: context,
            //   isScrollControlled: false,
            //   shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.vertical(
            //           top: Radius.circular(Constant.CONTAINER_SIZE_16))),
            //   builder: (context) => CommonDropdownBottomSheet(
            //     selectedType: selecedType,
            //     title: label,
            //     initialSelectedValue: selectedValue,
            //     onSelected: onSelected,
            //   ),
            // );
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: errorText != null ? Colors.red : Constant.BLACK_SECONDARY,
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

  Widget _buildError(BuildContext context) =>
      _buildInfoText(context, "Failed to load competitors");
}
