import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/get_editable_competator_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_expanse_model.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class UpdateCompitatorAnalysisBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  UpdateCompitatorAnalysisBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<UpdateCompitatorAnalysisBottomSheet> createState() =>
      _UpdateCompitatorAnalysisBottomSheetState();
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

class _UpdateCompitatorAnalysisBottomSheetState
    extends ConsumerState<UpdateCompitatorAnalysisBottomSheet> {
  int certificateId = 0;
  bool _isLoading = false;

  String selectedTabName = "MS";
  int selectedTabIndex = 0;

  final TextEditingController compitatorNameController =
      TextEditingController();
  final List<NozzleInput> nozzleInputs = [NozzleInput()];

  String? fuelType;
  void addNozzleInput() {
    setState(() {
      nozzleInputs.add(NozzleInput());
    });
  }

  void removeNozzleInput(int index) {
    setState(() {
      nozzleInputs.removeAt(index);
    });
  }

  int? unitId = 0;

  @override
  void initState() {
    super.initState();
  }

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  String? selectedMonth;
  String? selectedPrimary;

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(dispensingUnitFormProvider);

    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    final competitorList =
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams));
    return Stack(
      children: [
        competitorList.when(
          data: (data) {
            final list = data.competitorList ?? [];
            return Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 10,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.header,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownCard(
                            context,
                            title: "Competitor Name*",
                            items: list,
                            selectedValue: selectedPrimary,
                            onItemSelected: (val) =>
                                setState(() => selectedPrimary = val),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildDropdownCard(
                            context,
                            title: "Month",
                            items: months,
                            selectedValue: selectedMonth,
                            onItemSelected: (val) =>
                                setState(() => selectedMonth = val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildNozzleInputs(context, formState),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff06883E),
                                foregroundColor: Constant.WHITE_PRIMARY,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      Constant.CONTAINER_SIZE_10),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: Constant.CONTAINER_SIZE_12,
                                ),
                              ),
                              onPressed: () {
                                FocusScope.of(context).unfocus();

                                final formNotifier = ref
                                    .read(dispensingUnitFormProvider.notifier);

                                final nozzleControllers = nozzleInputs
                                    .map(
                                        (input) => input.nozzleNumberController)
                                    .toList();
                                final fuelTypes = nozzleInputs
                                    .map((input) => input.fuelType)
                                    .toList();

                                final isFormValid = formNotifier.validateForm(
                                  serialNumber: selectedPrimary ?? "",
                                  nozzleControllers: nozzleControllers,
                                  fuelTypes: fuelTypes,
                                );

                                if (!isFormValid) {
                                  Utils.showToasts(
                                      "Please fill all fields properly",
                                      context,
                                      ToastGravity.CENTER);
                                  return;
                                }

                                Utils.showCustomDialogueBox(
                                    context: context,
                                    title: "Confirm Update?",
                                    message:
                                        "Do you want to update this data? Make sure all fields are filled accurately before proceeding",
                                    onConfirm: () async {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = true;
                                        });
                                      }

                                      List<Map<String, dynamic>> nozzleData =
                                          nozzleInputs
                                              .map((input) => input.toMap(
                                                  isEdit: widget.isEdit))
                                              .toList();

                                      try {
                                        final params = {
                                          'jsonData': nozzleData,
                                          'url': NetworkUrl.updateCompitatorUrl,
                                        };

                                        final responseData = await ref.read(
                                            updateCompetatorProvider(params)
                                                .future);

                                        if (responseData != null) {
                                          String? message = responseData
                                                      .message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error;

                                          Utils.printLog(
                                              "Final Message: $message");

                                          if (message != null &&
                                              message.isNotEmpty) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                              Utils.showToasts(message, context,
                                                  ToastGravity.CENTER);

                                              if (mounted) {
                                                setState(() {
                                                  _isLoading = false;
                                                });
                                              }
                                              ref.invalidate(
                                                  getprimaryCompitatorProvider);
                                              NavUtil.onBackPressed(context);
                                            });
                                          }
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      }
                                    });
                              },
                              child: Text(
                                'Update',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.WHITE_PRIMARY,
                                  FontWeight.w500,
                                  Constant.CONTAINER_SIZE_16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (e, s) => Center(
              child: Text(
            "Failed to load competitors",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          )),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
        Positioned(
          top: 16,
          right: 0,
          child: IconButton(
            onPressed: addNozzleInput,
            icon: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SvgPicture.asset(
                ImageAndSvgUtils.ADD_PLUS,
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _lastLoadedKey = '';

  Widget _buildNozzleInputs(
      BuildContext context, DispensingUnitFormState formState) {
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getEditCompitatorUrl,
      'competitorName': selectedPrimary,
      'monthYear': '$selectedMonth-2025'
    });

    final fuelTypesList = (selectedPrimary != null && selectedMonth != null)
        ? ref.watch(getEditCompitatorProvider(primaryCompetitorParams))
        : null;
    if (fuelTypesList == null) {
      return SizedBox(
        height: 100,
        child: Center(
          child: Text(
            "Please select a competitor and month",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
      );
    }
    return fuelTypesList.when(
      data: (data) {
        final List<CompetitorFuelPurchase> competitorData =
            data.competitorFuelPurchase ?? [];

        String currentKey = '$selectedPrimary-$selectedMonth';
        if (_lastLoadedKey != currentKey) {
          _lastLoadedKey = currentKey;
          nozzleInputs.clear();
          for (var comp in competitorData) {
            final input = NozzleInput()
              ..fuelType = comp.fuel
              ..nozzleId = comp.id
              ..nozzleNumberController.text =
                  comp.totalPurchaseVolume?.toString() ?? '';
            nozzleInputs.add(input);
          }
        }

        return Column(
          children: List.generate(nozzleInputs.length, (i) {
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
                          setState(() {
                            nozzleInputs[i].fuelType = value;
                          });
                          ref
                              .read(dispensingUnitFormProvider.notifier)
                              .updateFuelTypeAt(i, value);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Total Purchase Volume*",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14),
                          ),
                          const SizedBox(height: 5),
                          TextField(
                            controller: nozzleInputs[i].nozzleNumberController,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(
                                  StringsUtil.EMOJI_DENY_REGEX),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                            onChanged: (value) {
                              ref
                                  .read(dispensingUnitFormProvider.notifier)
                                  .updateNozzleNumberAt(i, value);
                            },
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              hintText: "Enter Number",
                              hintStyle: AppStyles.customTextStyle(
                                context,
                                const Color(0xFFC6C6C6),
                                Constant.FONT_WEIGHT_400,
                                Constant.CONTAINER_SIZE_14,
                              ),
                              errorText: formState.nozzleNumberErrors.length > i
                                  ? formState.nozzleNumberErrors[i]
                                  : null,
                              errorStyle: const TextStyle(
                                color: Colors.transparent,
                                fontSize: 0,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF666666),
                                  width: 0.3,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF007A4D),
                                  width: 1.5,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFF666666),
                                  width: 0.2,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.red,
                                  width: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (nozzleInputs.length > 2 && i != 0 && i != 1)
                  Positioned(
                    top: -17,
                    right: -10,
                    child: IconButton(
                      onPressed: () => removeNozzleInput(i),
                      icon: const Icon(Icons.close,
                          color: Constant.BLACK_PRIMARY),
                    ),
                  ),
              ],
            );
          }),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (e, s) => Center(
        child: Text(
          "Failed to load competitors",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownCard(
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
        _buildSelectionField(
          context: context,
          title: title,
          items: items,
          selectedValue: selectedValue,
          selectedFilter: selectedValue != null,
          onItemSelected: onItemSelected,
        ),
      ],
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
    return GestureDetector(
      onTap: () => showSelectionBottomSheet(
        context: context,
        title: title,
        items: items,
        selectedFilter: selectedFilter,
        selectedValue: selectedValue,
        onItemSelected: onItemSelected,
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
              child: Text(
                selectedValue ?? "Please Select",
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
                onSelected: onSelected,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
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

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool enabled = true,
    bool autoCaptialTrue = true,
    maxLine = 1,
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
        SizedBox(
          child: TextField(
            controller: controller,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
            maxLines: maxLine,
            maxLength: maxLine <= 1 ? null : 1000,
            textCapitalization: TextCapitalization.characters,
            enabled: enabled,
            inputFormatters: [
              FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
            ],
            keyboardType: TextInputType.name,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
}
