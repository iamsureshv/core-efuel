// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';
// import 'package:collection/collection.dart';

// class DispensingUnitFormScreen extends ConsumerStatefulWidget {
//   const DispensingUnitFormScreen(
//       {super.key,
//       required this.isEdit,
//       this.despensingUnit,
//       required this.isFirstTime});

//   final bool isEdit;
//   final bool isFirstTime;
//   final DispensingUnit? despensingUnit;

//   @override
//   ConsumerState<DispensingUnitFormScreen> createState() =>
//       _DispensingUnitFormScreenState();
// }

// class _DispensingUnitFormScreenState
//     extends ConsumerState<DispensingUnitFormScreen> {
//   final TextEditingController serialNumberController = TextEditingController();
//   final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];
//   late Map<String, dynamic> _initialData;

//   bool _isLoading = false;
//   int? unitId = 0;
//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   File? receiptImage;
//   String? receiptImageFile;

//   @override
//   void initState() {
//     super.initState();
//     _initializeForm();
//   }

//   Future<void> _initializeForm() async {
//     await _fetchLoginUserDetails();
//     _prepopulateEditData();
//     Future.microtask(() {
//       ref.read(dropdownProvider.notifier).fetchDropdownData(petrolPumpId);
//     });
//   }

//   bool hasUnsavedChanges() {
//     final receiptImage = ref.watch(selectedImageProvider);
//     if (serialNumberController.text.trim().isNotEmpty) {
//       return true;
//     }

//     if (receiptImage != null) {
//       return true;
//     }

//     for (var nozzle in nozzleInputs) {
//       if (nozzle.nozzleNumberController.text.trim().isNotEmpty ||
//           (nozzle.fuelType?.trim().isNotEmpty ?? false) ||
//           nozzle.nozzleId != null) {
//         return true;
//       }
//     }

//     return false;
//   }

//   void onBackPressed(BuildContext context) {
//     if (hasUnsavedChanges()) {
//       Utils.showCustomDialogueBox(
//         context: context,
//         title: StringsUtil.UNDO_HEADER,
//         message: StringsUtil.UNDO_MESSAGE,
//         onConfirm: () {
//           ref.invalidate(selectedImageProvider);
//           NavUtil.onBackPressed(context);
//         },
//       );
//     } else {
//       NavUtil.onBackPressed(context);
//     }
//   }

//   Future<void> _fetchLoginUserDetails() async {
//     loginUserId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     petrolPumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//   }

//   // void _prepopulateEditData() {
//   //   if (widget.isEdit && widget.despensingUnit != null) {
//   //     serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
//   //     unitId = widget.despensingUnit!.id;
//   //     final filename = widget.despensingUnit!.dispensingUnitImageName;

//   //     receiptImageFile = widget.despensingUnit?.dispensingUnitImage ?? "";

//   //     if (receiptImageFile?.isNotEmpty ?? false) {
//   //       Utils.base64ToFile(receiptImageFile!, filename ?? "Receipt.png")
//   //           .then((file) {
//   //         setState(() {
//   //           receiptImage = file;
//   //         });
//   //         ref.read(selectedImageProvider.notifier).setImage(file);
//   //       });
//   //     }
//   //     final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];
//   //     nozzleInputs.clear();

//   //     for (var nozzle in nozzleList) {
//   //       nozzleInputs.add(
//   //         NozzleInput(
//   //           nozzleNumberController: TextEditingController(
//   //               text: nozzle.nozzleNumber?.toString() ?? ''),
//   //           fuelType: nozzle.fuelType,
//   //           nozzleId: nozzle.nozzleId,
//   //         ),
//   //       );
//   //     }

//   //     _initialData = _captureCurrentData();
//   //   }
//   // }


//   void _prepopulateEditData() {
//   if (widget.isEdit && widget.despensingUnit != null) {
//     serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
//     unitId = widget.despensingUnit!.id;
//     final filename = widget.despensingUnit!.dispensingUnitImageName;

//     receiptImageFile = widget.despensingUnit?.dispensingUnitImage ?? "";

//     if (receiptImageFile?.isNotEmpty ?? false) {
//       Utils.base64ToFile(receiptImageFile!, filename ?? "Receipt.png")
//           .then((file) {
//         setState(() {
//           receiptImage = file;
//         });
//         ref.read(selectedImageProvider.notifier).setImage(file);
//       });
//     }

//     final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];

//     // ✅ FIX: Wrap this in setState to trigger rebuild
//     setState(() {
//       nozzleInputs.clear();
//       for (var nozzle in nozzleList) {
//         nozzleInputs.add(
//           NozzleInput(
//             nozzleNumberController: TextEditingController(
//                 text: nozzle.nozzleNumber?.toString() ?? ''),
//             fuelType: nozzle.fuelType,
//             nozzleId: nozzle.nozzleId,
//           ),
//         );
//       }

//       _initialData = _captureCurrentData();
//     });
//   }
// }


//   Map<String, dynamic> _captureCurrentData() {
//     return {
//       'serialNumber': serialNumberController.text.trim(),
//       'receiptImagePath': receiptImage?.path ?? '',
//       'nozzles': nozzleInputs.map((n) => n.toMap(isEdit: true)).toList(),
//     };
//   }

//   Map<String, dynamic> _getChangedFields() {
//     final current = _captureCurrentData();
//     final changes = <String, dynamic>{};

//     // Check serial number
//     if (current['serialNumber'] != _initialData['serialNumber']) {
//       changes['serialNumber'] = {
//         'old': _initialData['serialNumber'],
//         'new': current['serialNumber']
//       };
//     }

//     final List oldNozzles = _initialData['nozzles'];
//     final List newNozzles = current['nozzles'];
//     const deepEq = DeepCollectionEquality();

//     for (int i = 0; i < newNozzles.length; i++) {
//       if (i >= oldNozzles.length ||
//           !deepEq.equals(newNozzles[i], oldNozzles[i])) {
//         changes['nozzle_${i + 1}'] = {
//           'old': i < oldNozzles.length ? oldNozzles[i] : null,
//           'new': newNozzles[i]
//         };
//       }
//     }

//     return changes;
//   }

//   bool _haseditUnsavedChanges() {
//     final changes = _getChangedFields();
//     if (changes.isNotEmpty) {
//       debugPrint("Unsaved changes detected: $changes");
//       return true;
//     }
//     return false;
//   }

//   void _onEditBackPressed(BuildContext context) {
//     if (_haseditUnsavedChanges()) {
//       Utils.showCustomDialogueBox(
//         context: context,
//         title: StringsUtil.UNDO_HEADER,
//         message: StringsUtil.UNDO_MESSAGE,
//         onConfirm: () {
//           Future.delayed(const Duration(milliseconds: 50),
//               () => NavUtil.onBackPressed(context));
//         },
//       );
//     } else {
//       NavUtil.onBackPressed(context);
//     }
//   }

//   void _addNozzleInput() => setState(() => nozzleInputs.add(NozzleInput()));

//   void _removeNozzleInput(int index) =>
//       setState(() => nozzleInputs.removeAt(index));

//   Future<void> _captureReceipt() async {
//     final imagePicker = ImagePicker();
//     Utils.takePicture(context, imagePicker, (croppedImage) {
//       ref
//           .read(selectedImageProvider.notifier)
//           .setImage(File(croppedImage.path));
//     });
//   }

//   Map<String, dynamic> _buildJsonData() {
//     final nozzleData = nozzleInputs
//         .map((input) => input.toMap(isEdit: widget.isEdit))
//         .toList();
//     final data = {
//       "petrolPumpId": petrolPumpId,
//       "dispensingUnitSerialNo": serialNumberController.text,
//       "nozzleInputs": nozzleData
//     };
//     if (widget.isEdit) data["id"] = unitId ?? 0;
//     return data;
//   }

//   void _handleSubmit() async {
//     final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
//     final nozzleControllers =
//         nozzleInputs.map((input) => input.nozzleNumberController).toList();
//     final fuelTypes = nozzleInputs.map((input) => input.fuelType).toList();

//     final isFormValid = formNotifier.validateForm(
//       serialNumber: serialNumberController.text,
//       nozzleControllers: nozzleControllers,
//       fuelTypes: fuelTypes,
//     );

//     if (!isFormValid) {
//       Utils.showToasts(
//           "Please fill all fields properly", context, ToastGravity.CENTER);
//       return;
//     }

//     // ✅ Combined Validation: check both conflicts and exact duplicates
//     final Map<String, String> nozzleToFuelMap = {};
//     final Set<String> seenPairs = {};

//     for (final input in nozzleInputs) {
//       final nozzleNum = input.nozzleNumberController.text.trim();
//       final fuel = input.fuelType?.trim() ?? '';
//       final key = '$fuel|$nozzleNum';

//       // Validation 1: Same nozzle used for different fuel types
//       if (nozzleToFuelMap.containsKey(nozzleNum)) {
//         final existingFuel = nozzleToFuelMap[nozzleNum];
//         if (existingFuel != fuel) {
//           Utils.showToasts(
//             "Nozzle number '$nozzleNum' cannot be assigned to both '$existingFuel' and '$fuel'.",
//             context,
//             ToastGravity.CENTER,
//           );
//           return;
//         }
//       } else {
//         nozzleToFuelMap[nozzleNum] = fuel;
//       }

//       // Validation 2: Duplicate nozzle+fuel pair
//       if (seenPairs.contains(key)) {
//         Utils.showToasts(
//           "Duplicate entry found: Nozzle '$nozzleNum' with fuel type '$fuel' is already added.",
//           context,
//           ToastGravity.CENTER,
//         );
//         return;
//       }
//       seenPairs.add(key);
//     }

//     final selectedImage = ref.watch(selectedImageProvider);
//     if (selectedImage == null) {
//       Utils.showToasts("Please upload the dispensing unit image", context,
//           ToastGravity.CENTER);
//       return;
//     }

//     Utils.showCustomDialogueBox(
//       context: context,
//       title: widget.isEdit
//           ? "Update Dispensing Unit"
//           : "Confirm Dispensing Unit Details",
//       message: widget.isEdit
//           ? "You are about to update the details of this dispensing unit. This action may affect ongoing transactions or linked records. Are you sure you want to proceed?"
//           : " Are you sure you want add this ${serialNumberController.text} dispensing unit ? Make sure all fields are filled accurately before proceeding.",
//       onConfirm: () async {
//         setState(() => _isLoading = true);

//         try {
//           final params = {
//             'jsonKeyName': "dispensingUnitInputData",
//             'jsonData': _buildJsonData(),
//             'filekeyname': "file",
//             "selectedImage": selectedImage,
//             'url': widget.isEdit
//                 ? NetworkUrl.updateDespensingUnitUrl
//                 : NetworkUrl.addDespensingUnitUrl,
//           };

//           final response = widget.isEdit
//               ? await ref.read(updateDespensingUnitProvider(params).future)
//               : await ref.read(addDespensingUnitProvider(params).future);

//           if (response != null) {
//             final message = response.message?.isNotEmpty == true
//                 ? response.message
//                 : response.error;
//             if (message?.isNotEmpty == true) {
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 Utils.showToasts(message!, context, ToastGravity.CENTER);
//                 ref.invalidate(getDespensingUnitListProvider);
//                 NavUtil.navigateToWithReplacement(context,
//                     DispensingUnitListScreen(isFirstTime: widget.isFirstTime));
//               });
//             }
//           }
//         } finally {
//           if (mounted) setState(() => _isLoading = false);
//         }
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final selectedImage = ref.watch(selectedImageProvider);
//     final formState = ref.watch(dispensingUnitFormProvider);

//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       resizeToAvoidBottomInset: false,
//       appBar: CustomAppBar(
//         isCenter:widget.isFirstTime==true? true:false,
//         title: widget.isEdit ? "Edit Dispensing Unit" : "Dispensing Unit",
//         leading: widget.isFirstTime != true ? IconButton(
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//           onPressed: () {
//             if (!widget.isEdit) {
//               onBackPressed(context);
//             } else {
//               _onEditBackPressed(context);
//             }
//           },
//         ):null,
//         backgroundColor: Constant.WHITE_SECONDARY,
//         actions: [
//           widget.isEdit
//               ? IconButton(
//                   icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG,
//                       color: Constant.RED_PRIMARY, width: 20),
//                   onPressed: _handleDelete,
//                 )
//               : IconButton(
//                   icon: SvgPicture.asset(ImageAndSvgUtils.ADD_PLUS, width: 20),
//                   onPressed: _addNozzleInput,
//                 ),
//         ],
//       ),
//       body: Container(
//         padding:
//             EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//         child: Stack(
//           children: [
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 return SingleChildScrollView(
//                   padding: const EdgeInsets.all(10),
//                   child: ConstrainedBox(
//                     constraints:
//                         BoxConstraints(minHeight: constraints.maxHeight),
//                     child: IntrinsicHeight(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildImageSection(context, selectedImage),
//                           const SizedBox(height: 24),
//                           CommonTextFieldWidget(
//                             header: "Dispensing Unit SNo*",
//                             placeholder: "Enter Number",
//                             controller: serialNumberController,
//                             onChanged: (value) => ref
//                                 .read(dispensingUnitFormProvider.notifier)
//                                 .updateSerialNumber(value),
//                             errorText: formState.serialNumberError,
//                             isTransparent: true,
//                           ),
//                           const SizedBox(height: 16),
//                           ..._buildNozzleFields(context, formState),
//                           const SizedBox(height: 30),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//             if (_isLoading) Center(child: ColorLoader3())
//           ],
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//       floatingActionButton: SizedBox(
//         width: double.infinity,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           child: ElevatedButton(
//             onPressed: _handleSubmit,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Constant.GREEN_PRIMARY,
//               foregroundColor: Constant.WHITE_PRIMARY,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(Constant.SIZE_10),
//               ),
//               padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
//             ),
//             child: Text(
//               widget.isEdit ? 'Update' : 'Submit',
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.WHITE_PRIMARY,
//                 Constant.FONT_WEIGHT_500,
//                 Constant.CONTAINER_SIZE_16,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildImageSection(BuildContext context, File? selectedImage) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text("Dispensing Unit Image",
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   FontWeight.w600, Constant.CONTAINER_SIZE_20)),
//           const SizedBox(height: 16),
//           DottedBoxCaptureButton(
//             onPressed: _captureReceipt,
//             title: 'Kindly upload a clear image of the dispensing unit. Make sure the photo size is below 1MB before uploading.',
//             buttonText: 'Choose',
//           ),
//           const SizedBox(height: 10),
//           if (selectedImage != null)
//             GestureDetector(
//               onTap: () {
//                 NavUtil.navigateToPushScreen(
//                   context,
//                   ImagePreviewPage(imageUrls: [selectedImage]),
//                 );
//               },
//               child: Container(
//                 padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
//                 decoration: BoxDecoration(
//                   color: Constant.WHITE_SECONDARY,
//                   borderRadius:
//                       BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//                 ),
//                 child: Row(
//                   children: [
//                     SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
//                     SizedBox(width: Constant.SIZE_10),
//                     Expanded(
//                       child: Text(
//                         selectedImage.path.split('/').last,
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       ),
//                     ),
//                     Utils.buildPopupMenu(
//                       context: context,
//                       onRemove: () {
//                         setState(() => selectedImage = null);
//                         ref.invalidate(selectedImageProvider);
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   List<Widget> _buildNozzleFields(
//       BuildContext context, DispensingUnitFormState formState) {
//     List<Widget> widgets = [];
//     for (int i = 0; i < nozzleInputs.length; i++) {
//       widgets.add(
//         Stack(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Nozzle number*",
//                     placeholder: "Enter Number",
//                     controller: nozzleInputs[i].nozzleNumberController,
//                     onChanged: (value) => ref
//                         .read(dispensingUnitFormProvider.notifier)
//                         .updateNozzleNumberAt(i, value),
//                     errorText: formState.nozzleNumberErrors.length > i
//                         ? formState.nozzleNumberErrors[i]
//                         : null,
//                     isTransparent: true,
//                     isNumberEnable: true,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: buildDropdownField(
//                     context,
//                     label: "Fuel Type*",
//                     selectedValue: nozzleInputs[i].fuelType ?? '',
//                     selecedType: "fuel_type",
//                     errorText: formState.fuelTypeErrors.length > i
//                         ? formState.fuelTypeErrors[i]
//                         : null,
//                     onSelected: (value) {
//                       setState(() => nozzleInputs[i].fuelType = value);
//                       ref
//                           .read(dispensingUnitFormProvider.notifier)
//                           .updateFuelTypeAt(i, value);
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             if (nozzleInputs.length > 2 && i >= 2)
//               Positioned(
//                 top: -10,
//                 right: -10,
//                 child: IconButton(
//                   icon: const Icon(Icons.close, color: Constant.BLACK_PRIMARY),
//                   onPressed: () => _removeNozzleInput(i),
//                 ),
//               ),
//           ],
//         ),
//       );
//       widgets.add(const SizedBox(height: 24));
//     }
//     return widgets;
//   }

//   void _handleDelete() {
//     Utils.showCustomDialogueBox(
//       context: context,
//       title: "Delete Dispensing Unit",
//       message:
//           "You are about to permanently delete this dispensing unit. This action cannot be undone and may affect transaction history and fuel tracking. Are you sure you want to proceed?",
//       isRemove: true,
//       onConfirm: () async {
//         if (!mounted) return;
//         setState(() => _isLoading = true);

//         final params = {
//           'selectedId': unitId,
//           'partUrl': NetworkUrl.deleteDespensingUnitUrl
//         };
//         final response =
//             await ref.read(deleteDespensingUnitProvider(params).future);

//         if (!mounted) return; // Ensure context is still valid

//         final message = response.message?.isNotEmpty == true
//             ? response.message
//             : response.error;

//         if (message?.isNotEmpty == true) {
//           Utils.showToasts(message!, context, ToastGravity.CENTER);
//           ref.invalidate(getDespensingUnitListProvider);
//           setState(() => _isLoading = false);
//           NavUtil.onBackPressed(context);
//         } else {
//           setState(() => _isLoading = false);
//         }
//       },
//     );
//   }
// }

// Widget buildDropdownField(BuildContext context,
//     {required String label,
//     required String selectedValue,
//     required String selecedType,
//     required String? errorText,
//     required Function(String) onSelected}) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         label,
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           FontWeight.w400,
//           Constant.CONTAINER_SIZE_14,
//         ),
//       ),
//       const SizedBox(height: 5),
//       GestureDetector(
//         onTap: () {
//           Utils.showAnimatedBottomDialog(
//             context: context,
//             header: "",
//             child: CommonDropdownBottomSheet(
//               selectedType: selecedType,
//               title: label,
//               initialSelectedValue: selectedValue,
//               onSelected: onSelected,
//             ),
//           );
//         },
//         child: Container(
//           padding: EdgeInsets.symmetric(
//               horizontal: Constant.CONTAINER_SIZE_12,
//               vertical: Constant.CONTAINER_SIZE_14),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(
//               color: errorText != null ? Colors.red : Constant.BLACK_SECONDARY,
//               width: errorText != null ? 1.5 : 0.3,
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 selectedValue.isEmpty ? "Please Select" : selectedValue,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//               SizedBox(
//                 height: Constant.SIZE_10,
//                 width: Constant.SIZE_10,
//                 child: SvgPicture.asset(
//                   ImageAndSvgUtils.ARROW_DOWN_SVG,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     ],
//   );
// }

// class NozzleInput {
//   TextEditingController nozzleNumberController;
//   String? fuelType;
//   int? nozzleId;

//   NozzleInput(
//       {TextEditingController? nozzleNumberController,
//       this.fuelType,
//       this.nozzleId})
//       : nozzleNumberController =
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
