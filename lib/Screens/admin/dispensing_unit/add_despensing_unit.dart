import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

class DispensingUnitFormScreen extends ConsumerStatefulWidget {
  const DispensingUnitFormScreen(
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
  final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];

  bool _isLoading = false;
  int? unitId = 0;
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  Future<void> _initializeForm() async {
    await _fetchLoginUserDetails();
    _prepopulateEditData();
    Future.microtask(() {
      ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
    });
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
  }

  void _prepopulateEditData() {
    if (widget.isEdit && widget.despensingUnit != null) {
      serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
      unitId = widget.despensingUnit!.id;

      final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];
      nozzleInputs.clear();

      for (var nozzle in nozzleList) {
        nozzleInputs.add(
          NozzleInput(
            nozzleNumberController: TextEditingController(
                text: nozzle.nozzleNumber?.toString() ?? ''),
            fuelType: nozzle.fuelType,
            nozzleId: nozzle.nozzleId,
          ),
        );
      }
    }
  }

  void _addNozzleInput() => setState(() => nozzleInputs.add(NozzleInput()));

  void _removeNozzleInput(int index) =>
      setState(() => nozzleInputs.removeAt(index));

  Future<void> _captureReceipt() async {
    final imagePicker = ImagePicker();
    Utils.takePicture(context, imagePicker, (croppedImage) {
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
    });
  }

  Map<String, dynamic> _buildJsonData() {
    final nozzleData = nozzleInputs
        .map((input) => input.toMap(isEdit: widget.isEdit))
        .toList();
    final data = {
      "petrolPumpId": petrolPumpId,
      "dispensingUnitSerialNo": serialNumberController.text,
      "nozzleInputs": nozzleData
    };
    if (widget.isEdit) data["id"] = unitId ?? 0;
    return data;
  }

  void _handleSubmit() async {
    final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
    final nozzleControllers =
        nozzleInputs.map((input) => input.nozzleNumberController).toList();
    final fuelTypes = nozzleInputs.map((input) => input.fuelType).toList();

    final isFormValid = formNotifier.validateForm(
      serialNumber: serialNumberController.text,
      nozzleControllers: nozzleControllers,
      fuelTypes: fuelTypes,
    );

    if (!isFormValid) {
      Utils.showToasts(
          "Please fill all fields properly", context, ToastGravity.CENTER);
      return;
    }

    final selectedImage = ref.watch(selectedImageProvider);
    if (selectedImage == null) {
      Utils.showToasts("Please upload the dispensing unit image", context,
          ToastGravity.CENTER);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final params = {
        'jsonKeyName': "dispensingUnitInputData",
        'jsonData': _buildJsonData(),
        'filekeyname': "file",
        "selectedImage": selectedImage,
        'url': widget.isEdit
            ? NetworkUrl.updateDespensingUnitUrl
            : NetworkUrl.addDespensingUnitUrl,
      };

      final response = widget.isEdit
          ? await ref.read(updateDespensingUnitProvider(params).future)
          : await ref.read(addDespensingUnitProvider(params).future);

      if (response != null) {
        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error;
        if (message?.isNotEmpty == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Utils.showToasts(message!, context, ToastGravity.CENTER);
            ref.invalidate(getDespensingUnitListProvider);
            NavUtil.navigateToWithReplacement(
                context, const DispensingUnitListScreen(isFirstTime: true));
          });
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);
    final formState = ref.watch(dispensingUnitFormProvider);

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: CustomAppBar(
        title: "Dispensing Unit",
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () {
            ref.invalidate(selectedImageProvider);
            NavUtil.onBackPressed(context);
          },
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          widget.isEdit
              ? IconButton(
                  icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG,
                      color: Constant.RED_PRIMARY, width: 20),
                  onPressed: _handleDelete,
                )
              : IconButton(
                  icon: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS, width: 20),
                  onPressed: _addNozzleInput,
                ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(10),
              children: [
                _buildImageSection(context, selectedImage),
                const SizedBox(height: 24),
                CommonTextFieldWidget(
                  header: "Dispensing Unit SNo*",
                  placeholder: "Enter Number",
                  controller: serialNumberController,
                  onChanged: (value) => ref
                      .read(dispensingUnitFormProvider.notifier)
                      .updateSerialNumber(value),
                  errorText: formState.serialNumberError,
                  isNumberEnable: true,
                  isTransparent: true,
                ),
                const SizedBox(height: 16),
                ..._buildNozzleFields(context, formState),
              ],
            ),
            if (_isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding:
                  EdgeInsets.symmetric(vertical: Constant.CONTAINER_SIZE_10),
            ),
            child: Text(widget.isEdit ? 'Update' : 'Submit'),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, File? selectedImage) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Dispensing Unit Image",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w600, Constant.CONTAINER_SIZE_20)),
          const SizedBox(height: 16),
          DottedBoxCaptureButton(
            onPressed: _captureReceipt,
            title: 'Upload a clear image below 1MB.',
            buttonText: 'Choose',
          ),
          const SizedBox(height: 10),
          if (selectedImage != null)
            Row(
              children: [
                const Icon(Icons.image, color: Colors.black54),
                const SizedBox(width: 10),
                Expanded(child: Text(selectedImage.path.split('/').last)),
                Utils.buildPopupMenu(
                    context: context,
                    onRemove: () => ref.invalidate(selectedImageProvider)),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _buildNozzleFields(
      BuildContext context, DispensingUnitFormState formState) {
    List<Widget> widgets = [];
    for (int i = 0; i < nozzleInputs.length; i++) {
      widgets.add(
        Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Nozzle number*",
                    placeholder: "Enter Number",
                    controller: nozzleInputs[i].nozzleNumberController,
                    onChanged: (value) => ref
                        .read(dispensingUnitFormProvider.notifier)
                        .updateNozzleNumberAt(i, value),
                    errorText: formState.nozzleNumberErrors.length > i
                        ? formState.nozzleNumberErrors[i]
                        : null,
                    isTransparent: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: buildDropdownField(
                    context,
                    label: "Fuel Type*",
                    selectedValue: nozzleInputs[i].fuelType ?? '',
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
              ],
            ),
            if (nozzleInputs.length > 2 && i >= 2)
              Positioned(
                top: -10,
                right: -10,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Constant.BLACK_PRIMARY),
                  onPressed: () => _removeNozzleInput(i),
                ),
              ),
          ],
        ),
      );
      widgets.add(const SizedBox(height: 24));
    }
    return widgets;
  }

  void _handleDelete() {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message: "Are you sure you want to delete this unit?",
      onConfirm: () async {
        if (!mounted) return;
        setState(() => _isLoading = true);

        final params = {'selectedId': unitId};
        final response =
            await ref.read(deleteDespensingUnitProvider(params).future);

        if (!mounted) return; // Ensure context is still valid

        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error;

        if (message?.isNotEmpty == true) {
          Utils.showToasts(message!, context, ToastGravity.CENTER);
          ref.invalidate(getDespensingUnitListProvider);
          setState(() => _isLoading = false);
          NavUtil.onBackPressed(context);
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: errorText != null ? Colors.red : const Color(0xFF666666),
              width: errorText != null ? 1.5 : 0.3,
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

  Map<String, dynamic> toMap({bool isEdit = false}) {
    final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());
    return {
      if (isEdit && nozzleId != null) 'nozzleId': nozzleId,
      'nozzleNumber': parsedNozzleNumber ?? 0,
      'fuelType': fuelType ?? '',
    };
  }
}


// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

// class DispensingUnitFormScreen extends ConsumerStatefulWidget {
//   const DispensingUnitFormScreen(
//       {super.key, required this.isEdit, this.despensingUnit});

//   final bool isEdit;
//   final DispensingUnit? despensingUnit;

//   @override
//   ConsumerState<DispensingUnitFormScreen> createState() =>
//       _DispensingUnitFormScreenState();
// }

// class _DispensingUnitFormScreenState
//     extends ConsumerState<DispensingUnitFormScreen> {
//   final TextEditingController serialNumberController = TextEditingController();
//   final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];

//   String? fuelType;
//   void addNozzleInput() {
//     setState(() {
//       nozzleInputs.add(NozzleInput());
//     });
//   }

//   void removeNozzleInput(int index) {
//     setState(() {
//       nozzleInputs.removeAt(index);
//     });
//   }

//   bool _isLoading = false;

//   int? unitId = 0;

//   int loginUserId = 0;
//   int petrolPumpId = 0;

//   fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     Utils.printLog("Login User ID $userId");
//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//     });
//   }

//   @override
//   void initState() {
//     super.initState();

//     fetchLoginUserDetails();

//     if (widget.isEdit && widget.despensingUnit != null) {
//       serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
//       unitId = widget.despensingUnit!.id;

//       final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];

//       nozzleInputs.clear();
//       for (var nozzle in nozzleList) {
//         nozzleInputs.add(
//           NozzleInput(
//             nozzleNumberController: TextEditingController(
//               text: nozzle.nozzleNumber?.toString() ?? '',
//             ),
//             fuelType: nozzle.fuelType,
//             nozzleId: nozzle.nozzleId,
//           ),
//         );
//       }
//     }

//     Future.microtask(() {
//       ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
//     });
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final selectedImage = ref.watch(selectedImageProvider);
//     final formState = ref.watch(dispensingUnitFormProvider);

//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CustomAppBar(
//         leading: IconButton(
//           onPressed: () {
//             ref.invalidate(selectedImageProvider);
//             NavUtil.onBackPressed(context);
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//         title: "Dispensing Unit",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         actions: [
//           widget.isEdit
//               ? IconButton(
//                   onPressed: () {
//                     Utils.showCustomDialogueBox(
//                         context: context,
//                         title: "Confirm Deletion?",
//                         message:
//                             "Are you sure you want to delete this? This action cannot be undone.",
//                         onConfirm: () async {
//                           Utils.printLog("Delete button clicked");

//                           if (mounted) {
//                             setState(() {
//                               _isLoading = true;
//                             });
//                           }
//                           final params = {
//                             'selectedId': unitId,
//                           };
//                           Utils.printLog("Json Params $params");

//                           final responseData = await ref.read(
//                               deleteDespensingUnitProvider(params).future);

//                           if (responseData != null) {
//                             String? message =
//                                 responseData.message?.isNotEmpty == true
//                                     ? responseData.message
//                                     : responseData.error;

//                             Utils.printLog("Final Message: $message");

//                             if (message != null && message.isNotEmpty) {
//                               WidgetsBinding.instance.addPostFrameCallback((_) {
//                                 Utils.showToasts(
//                                     message, context, ToastGravity.CENTER);
//                                 ref.invalidate(getDespensingUnitListProvider);
//                               });
//                             }

//                             if (mounted) {
//                               setState(() {
//                                 _isLoading = false;
//                               });
//                             }
//                             // ignore: use_build_context_synchronously
//                             NavUtil.onBackPressed(context);
//                           } else {
//                             setState(() {
//                               _isLoading = false;
//                             });
//                           }
//                         });
//                   },
//                   icon: Padding(
//                     padding: const EdgeInsets.only(right: 16),
//                     child: SvgPicture.asset(
//                       ImageAndSvgUtils.TRASH_BIN_SVG,
//                       color: Constant.RED_PRIMARY,
//                       width: 20,
//                       height: 20,
//                     ),
//                   ),
//                 )
//               : IconButton(
//                   onPressed: addNozzleInput,
//                   icon: Padding(
//                     padding: const EdgeInsets.only(right: 16),
//                     child: SvgPicture.asset(
//                       ImageAndSvgUtils.ADD_PLUS,
//                       width: 20,
//                       height: 20,
//                     ),
//                   ),
//                 ),
//         ],
//       ),
//       body: SafeArea(
//         child: Container(
//           color: Constant.WHITE_SECONDARY,
//           child: Stack(
//             children: [
//               Padding(
//                 padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(context).viewInsets.bottom,
//                 ),
//                 child: ListView(
//                   padding: const EdgeInsets.all(10),
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(14),
//                       decoration:
//                           AppStyles.listCardContainerDecoration(context),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Dispensing Unit Image",
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_PRIMARY,
//                                 FontWeight.w600,
//                                 Constant.CONTAINER_SIZE_20),
//                           ),
//                           const SizedBox(height: 16),
//                           DottedBoxCaptureButton(
//                             onPressed: _captureReceipt,
//                             title:
//                                 'Kindly upload a clear image of the dispensing unit.\nMake sure the photo size is below 1MB before uploading.',
//                             buttonText: 'Choose',
//                           ),
//                           const SizedBox(height: 10),
//                           if (selectedImage != null)
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 12, vertical: 10),
//                               decoration: BoxDecoration(
//                                 color: Constant.WHITE_SECONDARY,
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Row(
//                                 children: [
//                                   const Icon(Icons.image,
//                                       color: Colors.black54),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       selectedImage.path.split('/').last,
//                                       style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_400,
//                                         Constant.CONTAINER_SIZE_14,
//                                       ),
//                                     ),
//                                   ),
//                                   Utils.buildPopupMenu(
//                                     context: context,
//                                     onRemove: () {
//                                       ref.invalidate(selectedImageProvider);
//                                     },
//                                   ),
//                                 ],
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     CommonTextFieldWidget(
//                       header: "Dispensing Unit SNo*",
//                       placeholder: "Enter Number",
//                       errorText: formState.serialNumberError,
//                       controller: serialNumberController,
//                       onChanged: (value) => {
//                         ref
//                             .read(dispensingUnitFormProvider.notifier)
//                             .updateSerialNumber(value),
//                       },
//                       isNumberEnable: true,
//                     ),
//                     const SizedBox(height: 16),
//                     for (int i = 0; i < nozzleInputs.length; i++) ...[
//                       Stack(
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   header: "Nozzle number*",
//                                   placeholder: "Enter Name",
//                                   errorText:
//                                       formState.nozzleNumberErrors.length > i
//                                           ? formState.nozzleNumberErrors[i]
//                                           : null,
//                                   controller:
//                                       nozzleInputs[i].nozzleNumberController,
//                                   onChanged: (value) => {
//                                     ref
//                                         .read(
//                                             dispensingUnitFormProvider.notifier)
//                                         .updateNozzleNumberAt(i, value),
//                                   },
//                                   isNumberEnable: false,
//                                 ),
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: buildDropdownField(
//                                   context,
//                                   label: "Fuel Type*",
//                                   selectedValue: nozzleInputs[i].fuelType ?? "",
//                                   selecedType: "fuel_type",
//                                   errorText: formState.fuelTypeErrors.length > i
//                                       ? formState.fuelTypeErrors[i]
//                                       : null,
//                                   onSelected: (value) {
//                                     setState(() {
//                                       nozzleInputs[i].fuelType = value;
//                                     });
//                                     ref
//                                         .read(
//                                             dispensingUnitFormProvider.notifier)
//                                         .updateFuelTypeAt(i, value);
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (nozzleInputs.length > 2 && i != 0 && i != 1)
//                             Positioned(
//                               top: -17,
//                               right: -10,
//                               child: IconButton(
//                                 onPressed: () => removeNozzleInput(i),
//                                 icon: const Icon(Icons.close,
//                                     color: Constant.BLACK_PRIMARY),
//                               ),
//                             ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                     ],
//                     const SizedBox(height: 32),
//                   ],
//                 ),
//               ),
//               if (_isLoading) Center(child: ColorLoader3()),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//       floatingActionButton: SizedBox(
//         width: double.infinity,
//         child: Padding(
//           padding: EdgeInsets.symmetric(
//               horizontal: Constant.CONTAINER_SIZE_15,
//               vertical: Constant.SIZE_08),
//           child: ElevatedButton(
//             onPressed: () async {
//               final formNotifier =
//                   ref.read(dispensingUnitFormProvider.notifier);

//               final nozzleControllers = nozzleInputs
//                   .map((input) => input.nozzleNumberController)
//                   .toList();
//               final fuelTypes =
//                   nozzleInputs.map((input) => input.fuelType).toList();

//               final isFormValid = formNotifier.validateForm(
//                 serialNumber: serialNumberController.text,
//                 nozzleControllers: nozzleControllers,
//                 fuelTypes: fuelTypes,
//               );

//               if (!isFormValid) {
//                 Utils.showToasts("Please fill all fields properly", context,
//                     ToastGravity.CENTER);
//                 return;
//               }

//               if (selectedImage != null) {
//                 final selectedImage = ref.watch(selectedImageProvider);

//                 if (mounted) {
//                   setState(() {
//                     _isLoading = true;
//                   });
//                 }

//                 try {
//                   final params = {
//                     'jsonKeyName': "dispensingUnitInputData",
//                     'jsonData': widget.isEdit
//                         ? getUpdateDespensingUnitJsonData()
//                         : getDespensingUnitJsonData(),
//                     'filekeyname': "file",
//                     "selectedImage": selectedImage,
//                     'url': widget.isEdit
//                         ? NetworkUrl.updateDespensingUnitUrl
//                         : NetworkUrl.addDespensingUnitUrl,
//                   };
//                   Utils.printLog("Json Params $params");

//                   final SuccessErrorMessageModel responseData;
//                   if (widget.isEdit) {
//                     responseData = await ref
//                         .read(updateDespensingUnitProvider(params).future);
//                   } else {
//                     responseData = await ref
//                         .read(addDespensingUnitProvider(params).future);
//                   }
//                   if (responseData != null) {
//                     String? message = responseData.message?.isNotEmpty == true
//                         ? responseData.message
//                         : responseData.error;

//                     Utils.printLog("Final Message: $message");

//                     if (message != null && message.isNotEmpty) {
//                       WidgetsBinding.instance.addPostFrameCallback((_) {
//                         Utils.showToasts(message, context, ToastGravity.CENTER);
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                           });
//                         }
//                         ref.invalidate(getDespensingUnitListProvider);
//                         NavUtil.navigateToWithReplacement(context,
//                             const DispensingUnitListScreen(isFirstTime: true));
//                       });
//                     }
//                   }
//                 } catch (e) {
//                   if (mounted) {
//                     setState(() {
//                       _isLoading = false;
//                     });
//                   }
//                 }
//               } else {
//                 Utils.showToasts(
//                     "please take recepit", context, ToastGravity.CENTER);
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xff06883E),
//               foregroundColor: Constant.WHITE_PRIMARY,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//               ),
//               padding: EdgeInsets.symmetric(
//                 vertical: Constant.CONTAINER_SIZE_10,
//               ),
//             ),
//             child: Text(
//               widget.isEdit ? 'Update' : 'Submit',
//               style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                   FontWeight.w500, Constant.CONTAINER_SIZE_16),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _captureReceipt() async {
//     final imagePicker = ImagePicker();
//     Utils.takePicture(context, imagePicker, (croppedImage) {
//       ref
//           .read(selectedImageProvider.notifier)
//           .setImage(File(croppedImage.path));
//     });
//   }

//   Map<String, dynamic> getUpdateDespensingUnitJsonData() {
//     Utils.printLog("Updating dispensing unit");

//     final nozzleList =
//         nozzleInputs.map((nozzle) => nozzle.toMap(isEdit: true)).toList();

//     final data = {
//       "id": unitId,
//       "petrolPumpId": petrolPumpId,
//       "dispensingUnitSerialNo": serialNumberController.text,
//       "nozzleInputs": nozzleList
//     };
//     return data;
//   }

//   Map<String, dynamic> getDespensingUnitJsonData() {
//     Utils.printLog("Adding dispensing unit");

//     List<Map<String, dynamic>> nozzleData = nozzleInputs
//         .map((input) => input.toMap(isEdit: widget.isEdit))
//         .toList();

//     final data = {
//       "petrolPumpId": petrolPumpId,
//       "dispensingUnitSerialNo": serialNumberController.text,
//       "nozzleInputs": nozzleData
//     };
//     return data;
//   }
// }

// class NozzleInput {
//   TextEditingController nozzleNumberController;
//   String? fuelType;
//   int? nozzleId;

//   NozzleInput({
//     TextEditingController? nozzleNumberController,
//     this.fuelType,
//     this.nozzleId,
//   }) : nozzleNumberController =
//             nozzleNumberController ?? TextEditingController();

//   Map<String, dynamic> toMap({bool isEdit = false}) {
//     final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());

//     return {
//       if (isEdit && nozzleId != null) 'nozzleId': nozzleId,
//       'nozzleNumber': parsedNozzleNumber ?? 0,
//       'fuelType': fuelType ?? '',
//     };
//   }
// }
