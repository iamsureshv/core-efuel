import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/despensing_unit_list.dart';
import 'package:efuelsoft/model/despensing_unit_list_model.dart';
<<<<<<< Updated upstream
import 'package:efuelsoft/model/success_error_message_model.dart';
=======
>>>>>>> Stashed changes
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
<<<<<<< Updated upstream
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
=======
>>>>>>> Stashed changes
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

class DispensingUnitFormScreen extends ConsumerStatefulWidget {
  DispensingUnitFormScreen(
      {super.key, required this.isEdit, this.despensingUnit});

  final bool isEdit;
  final DispensingUnit? despensingUnit;

  @override
  ConsumerState<DispensingUnitFormScreen> createState() =>
      _DispensingUnitFormScreenState();
}

class _DispensingUnitFormScreenState
    extends ConsumerState<DispensingUnitFormScreen> {
  final TextEditingController serialNumberController = TextEditingController();
<<<<<<< Updated upstream
  final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];
=======
  final List<NozzleInput> nozzleInputs = [NozzleInput()];
>>>>>>> Stashed changes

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

  bool _isLoading = false;

<<<<<<< Updated upstream
  int? unitId = 0;
=======
>>>>>>> Stashed changes
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
<<<<<<< Updated upstream

    if (widget.isEdit && widget.despensingUnit != null) {
      serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
      unitId = widget.despensingUnit!.id;

      final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];

      nozzleInputs.clear();
      for (var nozzle in nozzleList) {
        nozzleInputs.add(
          NozzleInput(
            nozzleNumberController: TextEditingController(
              text: nozzle.nozzleNumber?.toString() ?? '',
            ),
            fuelType: nozzle.fuelType,
            nozzleId: nozzle.nozzleId,
          ),
        );
      }
    }

=======
>>>>>>> Stashed changes
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);
<<<<<<< Updated upstream
    final formState = ref.watch(dispensingUnitFormProvider);
=======
    final nozzleInputsState = ref.watch(dispensingUnitFormProvider);
>>>>>>> Stashed changes

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
<<<<<<< Updated upstream
          onPressed: () {
            ref.invalidate(selectedImageProvider);
            NavUtil.onBackPressed(context);
          },
=======
          onPressed: () => NavUtil.onBackPressed(context),
>>>>>>> Stashed changes
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Dispensing Unit",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
<<<<<<< Updated upstream
          widget.isEdit
              ? IconButton(
                  onPressed: () {
                    Utils.showCustomDialogueBox(
                        context: context,
                        title: "Confirm Deletion?",
                        message:
                            "Are you sure you want to delete this? This action cannot be undone.",
                        onConfirm: () async {
                          Utils.printLog("Delete button clicked");

                          if (mounted) {
                            setState(() {
                              _isLoading = true;
                            });
                          }
                          final params = {
                            'selectedId': unitId,
                          };
                          Utils.printLog("Json Params $params");

                          final responseData = await ref.read(
                              deleteDespensingUnitProvider(params).future);

                          if (responseData != null) {
                            String? message =
                                responseData.message?.isNotEmpty == true
                                    ? responseData.message
                                    : responseData.error;

                            Utils.printLog("Final Message: $message");

                            if (message != null && message.isNotEmpty) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                Utils.showToasts(
                                    message, context, ToastGravity.CENTER);
                                ref.invalidate(getDespensingUnitListProvider);
                              });
                            }

                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                            // ignore: use_build_context_synchronously
                            NavUtil.onBackPressed(context);
                          } else {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        });
                  },
                  icon: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: SvgPicture.asset(
                      ImageAndSvgUtils.TRASH_BIN_SVG,
                      color: Constant.RED_PRIMARY,
                      width: 20,
                      height: 20,
                    ),
                  ),
                )
              : IconButton(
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
        ],
      ),
      body: SafeArea(
        child: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: ListView(
                  padding: const EdgeInsets.all(10),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Dispensing Unit Image",
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w600,
                                Constant.CONTAINER_SIZE_20),
                          ),
                          const SizedBox(height: 16),
                          const DottedBoxCaptureButton(),
                          const SizedBox(height: 10),
                          if (selectedImage != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Constant.WHITE_SECONDARY,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.image,
                                      color: Colors.black54),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      selectedImage.path.split('/').last,
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_400,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    surfaceTintColor: Constant.WHITE_PRIMARY,
                                    offset: const Offset(-27, 25),
                                    onSelected: (value) {
                                      if (value == 'remove') {
                                        ref.invalidate(selectedImageProvider);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      PopupMenuItem<String>(
                                        value: 'remove',
                                        child: Text(
                                          'Remove',
                                          style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14,
                                          ),
                                        ),
                                      ),
                                    ],
                                    icon: const Icon(Icons.more_vert),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Dispensing Unit SNo*",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_14),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: serialNumberController,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(
                            StringsUtil.EMOJI_DENY_REGEX)
                      ],
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                      keyboardType: TextInputType.visiblePassword,
                      onChanged: (value) {
                        ref
                            .read(dispensingUnitFormProvider.notifier)
                            .updateSerialNumber(value);
                      },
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
                        errorText: formState.serialNumberError,
                        errorStyle: const TextStyle(
                          color: Colors.transparent,
                          fontSize: 0,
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
                            color:
                                Color(0xFF007A4D), // Green Border when focused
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
                            width: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < nozzleInputs.length; i++) ...[
                      Stack(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Nozzle number*",
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          FontWeight.w400,
                                          Constant.CONTAINER_SIZE_14),
                                    ),
                                    const SizedBox(height: 5),
                                    TextField(
                                      controller: nozzleInputs[i]
                                          .nozzleNumberController,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.deny(
                                            StringsUtil.EMOJI_DENY_REGEX),
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        FontWeight.w400,
                                        Constant.CONTAINER_SIZE_14,
                                      ),
                                      onChanged: (value) {
                                        ref
                                            .read(dispensingUnitFormProvider
                                                .notifier)
                                            .updateNozzleNumberAt(i, value);
                                      },
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 10),
                                        hintText: "Enter Number",
                                        hintStyle: AppStyles.customTextStyle(
                                          context,
                                          const Color(0xFFC6C6C6),
                                          Constant.FONT_WEIGHT_400,
                                          Constant.CONTAINER_SIZE_14,
                                        ),
                                        errorText: formState
                                                    .nozzleNumberErrors.length >
                                                i
                                            ? formState.nozzleNumberErrors[i]
                                            : null,
                                        errorStyle: const TextStyle(
                                          color: Colors.transparent,
                                          fontSize: 0,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                        // Default Border
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width: 0.3,
                                          ),
                                        ),

                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(
                                                0xFF007A4D), // Green Border when focused
                                            width: 1.5,
                                          ),
                                        ),

                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF666666),
                                            width: 0.2, // Reduced width
                                          ),
                                        ),

                                        // Error Border
                                        errorBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: Colors.red, // Error color
                                            width: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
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
                                        .read(
                                            dispensingUnitFormProvider.notifier)
                                        .updateFuelTypeAt(i, value);
                                  },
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
                      ),
                      const SizedBox(height: 24),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              if (_isLoading) Center(child: ColorLoader3()),
            ],
=======
          IconButton(
            onPressed: addNozzleInput,
            icon: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: 
        Container(
          color: Constant.WHITE_SECONDARY,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "Dispensing Unit Image",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w600,
                            Constant.CONTAINER_SIZE_20),
                      ),
                      const SizedBox(height: 16),
                      DottedBoxCaptureButton(),
                      const SizedBox(height: 10),
                      if (selectedImage != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Constant.WHITE_SECONDARY,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              // Show only the file name
                              Expanded(
                                child: Text(
                                  selectedImage.path
                                      .split('/')
                                      .last, // Only the file name
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_400,
                                    Constant.CONTAINER_SIZE_14,
                                  ),
                                ),
                              ),
                              // PopupMenuButton
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'remove') {
                                    ref.invalidate(selectedImageProvider);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem<String>(
                                    value: 'remove',
                                    child: Text('Remove'),
                                  ),
                                ],
                                icon: const Icon(Icons.more_vert),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Dispensing Unit SNo*",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: serialNumberController,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(
                        StringsUtil.EMOJI_DENY_REGEX)
                  ],
                  keyboardType: TextInputType.visiblePassword,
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
                const SizedBox(height: 24),
                for (int i = 0; i < nozzleInputs.length; i++) ...[
                  Stack(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Nozzle number*",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_14),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller:
                                      nozzleInputs[i].nozzleNumberController,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.deny(
                                        StringsUtil.EMOJI_DENY_REGEX)
                                  ],
                                  keyboardType: TextInputType.visiblePassword,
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
                                        color: Color(
                                            0xFF007A4D), // Green Border when focused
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
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: buildDropdownField(
                              context,
                              label: "Fuel Type*",
                              selectedValue: nozzleInputs[i].fuelType ?? "",
                              selecedType: "fuel_type",
                              onSelected: (val) {
                                setState(() {
                                  nozzleInputs[i].fuelType = val;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      if (nozzleInputs.length > 1 && i != 0)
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
                  ),
                  const SizedBox(height: 24),
                ],
                const SizedBox(height: 32),
              ],
            ),
>>>>>>> Stashed changes
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_08),
          child: ElevatedButton(
            onPressed: () async {
              final formNotifier =
                  ref.read(dispensingUnitFormProvider.notifier);
<<<<<<< Updated upstream

              final nozzleControllers = nozzleInputs
                  .map((input) => input.nozzleNumberController)
                  .toList();
              final fuelTypes =
                  nozzleInputs.map((input) => input.fuelType).toList();

              final isFormValid = formNotifier.validateForm(
                serialNumber: serialNumberController.text,
                nozzleControllers: nozzleControllers,
                fuelTypes: fuelTypes,
              );

              if (!isFormValid) {
                Utils.showToasts("Please fill all fields properly", context,
                    ToastGravity.CENTER);
                return;
              }

=======
              final isFormValid = formNotifier.validateForm();

              if (!isFormValid) {
                Utils.showToast("Please fill all nozzle fields properly");
                return;
              }
>>>>>>> Stashed changes
              if (selectedImage != null) {
                final selectedImage = ref.watch(selectedImageProvider);

                if (mounted) {
                  setState(() {
                    _isLoading = true;
                  });
                }

                try {
                  final params = {
                    'jsonKeyName': "dispensingUnitInputData",
<<<<<<< Updated upstream
                    'jsonData': widget.isEdit
                        ? getUpdateDespensingUnitJsonData()
                        : getDespensingUnitJsonData(),
                    'filekeyname': "file",
                    "selectedImage": selectedImage,
                    'url': widget.isEdit
                        ? NetworkUrl.updateDespensingUnitUrl
                        : NetworkUrl.addDespensingUnitUrl,
                  };
                  Utils.printLog("Json Params $params");

                  final SuccessErrorMessageModel responseData;
                  if (widget.isEdit) {
                    responseData = await ref
                        .read(updateDespensingUnitProvider(params).future);
                  } else {
                    responseData = await ref
                        .read(addDespensingUnitProvider(params).future);
                  }
=======
                    'jsonData': getDespensingUnitJsonData(),
                    'filekeyname': "files",
                    "selectedImage": selectedImage,
                    'url': NetworkUrl.addDespensingUnitUrl,
                  };
                  Utils.printLog("Json Params $params");

                  final responseData =
                      await ref.read(addDespensingUnitProvider(params).future);

>>>>>>> Stashed changes
                  if (responseData != null) {
                    String? message = responseData.message?.isNotEmpty == true
                        ? responseData.message
                        : responseData.error;

                    Utils.printLog("Final Message: $message");

                    if (message != null && message.isNotEmpty) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        Utils.showToasts(message, context, ToastGravity.CENTER);
<<<<<<< Updated upstream
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                        ref.invalidate(getDespensingUnitListProvider);
                        NavUtil.navigateToWithReplacement(
                            context, const DispensingUnitListScreen());
                      });
                    }
=======
                        NavUtil.navigateToPushScreen(
                            context, const DispensingUnitListScreen());
                      });
                    }

                    if (mounted) {
                      setState(() {
                        _isLoading = false;
                      });
                    }
>>>>>>> Stashed changes
                  }
                } catch (e) {
                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });
                  }
<<<<<<< Updated upstream
                }
              } else {
                Utils.showToasts(
                    "please take selfie", context, ToastGravity.CENTER);
=======

                  Utils.printLog('Error in Deletion button onPressed: $e');
                }
              } else {
                Utils.showToast("please take selfie");
>>>>>>> Stashed changes
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
<<<<<<< Updated upstream
                vertical: Constant.CONTAINER_SIZE_10,
=======
                vertical: Constant.CONTAINER_SIZE_15,
>>>>>>> Stashed changes
              ),
            ),
            child: Text(
              widget.isEdit ? 'Update' : 'Submit',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
<<<<<<< Updated upstream
      required String? errorText,
=======
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                color: errorText != null ? Colors.red : const Color(0xFF666666),
=======
                color: const Color(0xFF666666),
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
  Map<String, dynamic> getUpdateDespensingUnitJsonData() {
    Utils.printLog("Updating dispensing unit");

    final nozzleList =
        nozzleInputs.map((nozzle) => nozzle.toMap(isEdit: true)).toList();

    final data = {
      "id": unitId,
=======
  Map<String, dynamic> getDespensingUnitJsonData() {
    final nozzleList = nozzleInputs.map((nozzle) => nozzle.toMap()).toList();
    final data = {
>>>>>>> Stashed changes
      "petrolPumpId": 2,
      "dispensingUnitSerialNo": serialNumberController.text,
      "nozzleInputs": nozzleList
    };
    return data;
  }
<<<<<<< Updated upstream

  Map<String, dynamic> getDespensingUnitJsonData() {
    Utils.printLog("Adding dispensing unit");

    List<Map<String, dynamic>> nozzleData = nozzleInputs
        .map((input) => input.toMap(isEdit: widget.isEdit))
        .toList();

    final data = {
      "petrolPumpId": 2,
      "dispensingUnitSerialNo": serialNumberController.text,
      "nozzleInputs": nozzleData
    };
    return data;
  }
=======
>>>>>>> Stashed changes
}

class NozzleInput {
  TextEditingController nozzleNumberController;
  String? fuelType;
<<<<<<< Updated upstream
  int? nozzleId;
=======
>>>>>>> Stashed changes

  NozzleInput({
    TextEditingController? nozzleNumberController,
    this.fuelType,
<<<<<<< Updated upstream
    this.nozzleId,
  }) : nozzleNumberController =
            nozzleNumberController ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) {
    final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());

    return {
      if (isEdit && nozzleId != null) 'nozzleId': nozzleId,
      'nozzleNumber': parsedNozzleNumber ?? 0,
=======
  }) : nozzleNumberController =
            nozzleNumberController ?? TextEditingController();

  Map<String, dynamic> toMap() {
    return {
      'nozzleNumber': nozzleNumberController.text,
>>>>>>> Stashed changes
      'fuelType': fuelType ?? '',
    };
  }
}

class DottedBoxCaptureButton extends ConsumerStatefulWidget {
  const DottedBoxCaptureButton({super.key});

  @override
  ConsumerState<DottedBoxCaptureButton> createState() =>
      _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState
    extends ConsumerState<DottedBoxCaptureButton> {
  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: const Radius.circular(12),
      child: Container(
<<<<<<< Updated upstream
        padding: const EdgeInsets.all(10),
=======
        padding: const EdgeInsets.all(16),
>>>>>>> Stashed changes
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "Kindly upload a clear image of the dispensing unit.\nMake sure the photo size is below 1MB before uploading.",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
<<<<<<< Updated upstream
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  takePicture(
                    context,
                  );
                },
                icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                label: Text(
                  "Capture",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
=======
            OutlinedButton.icon(
              onPressed: () {
                takePicture(
                  context,
                );
              },
              icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
              label: Text(
                "Capture",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.GREEN_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14),
              ),
              style: AppStyles.outlineButtonStyle(),
>>>>>>> Stashed changes
            )
          ],
        ),
      ),
    );
  }

  void takePicture(
    BuildContext context,
  ) {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
<<<<<<< Updated upstream
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
=======
      // setState(() {
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
      // });
>>>>>>> Stashed changes
    });
  }
}
