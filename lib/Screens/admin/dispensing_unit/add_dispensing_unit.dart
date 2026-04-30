// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

// class AddDispensingUnit extends ConsumerStatefulWidget {
//   const AddDispensingUnit(
//       {super.key,
//       required this.isEdit,
//       this.despensingUnit,
//       required this.isFirstTime});

//   final bool isEdit;
//   final bool isFirstTime;
//   final DispensingUnit? despensingUnit;

//   @override
//   ConsumerState<AddDispensingUnit> createState() => _AddDispensingUnit();
// }

// class _AddDispensingUnit extends ConsumerState<AddDispensingUnit> {
//   final TextEditingController serialNumberController = TextEditingController();
//   final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];
//   late Map<String, dynamic> _initialData;
//   List<String> tankNumbers = [];
//   String? selectedMonth;
//   bool _isLoading = false;
//   int? unitId = 0;
//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   File? receiptImage;
//   String? receiptImageFile;
//   Map<String, String> tankNumberToFuelType = {}; // New map
//   String? editdefaultimage;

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
//           (nozzle.fuelTypeController.text?.trim().isNotEmpty ?? false) ||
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

//   void _prepopulateEditData() {
//     if (widget.isEdit && widget.despensingUnit != null) {
//       serialNumberController.text = widget.despensingUnit!.unitSerialNo ?? '';
//       unitId = widget.despensingUnit!.id;
//       final filename = widget.despensingUnit!.dispensingUnitImageName;
//       Utils.printLog("filename :::::: $filename");
//       setState(() {});
//       editdefaultimage = filename ?? "";
//       Utils.printLog("editdefaultimage :::::: $editdefaultimage");

//       final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];

//       setState(() {
//         nozzleInputs.clear();
//         for (var nozzle in nozzleList) {
//           nozzleInputs.add(
//             NozzleInput(
//               nozzleNumberController: TextEditingController(
//                   text: nozzle.nozzleNumber?.toString() ?? ''),
//               fuelTypeController:
//                   TextEditingController(text: nozzle.fuelType ?? ''),
//               nozzleId: nozzle.nozzleId,
//               tankNumber: nozzle.tankNumber.toString(),
//             ),
//           );
//         }

//         _initialData = _captureCurrentData();
//       });
//     }
//   }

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
//     FocusScope.of(context).requestFocus(FocusNode());

//     final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
//     final nozzleControllers =
//         nozzleInputs.map((input) => input.nozzleNumberController).toList();
//     final fuelTypes =
//         nozzleInputs.map((input) => input.fuelTypeController.text).toList();
//     final tankNumbers =
//         nozzleInputs.map((input) => input.tankNumber?.trim()).toList();

//     final isFormValid = formNotifier.validateForm(
//         serialNumber: serialNumberController.text,
//         nozzleControllers: nozzleControllers,
//         fuelTypes: fuelTypes,
//         tankNumbers: tankNumbers);

//     if (!isFormValid) {
//       Utils.showToasts(
//           "Please fill all fields properly", context, ToastGravity.CENTER);
//       return;
//     }

//     final Map<String, String> nozzleToFuelMap = {};
//     final Set<String> seenPairs = {};

//     for (final input in nozzleInputs) {
//       final nozzleNum = input.nozzleNumberController.text.trim();
//       final fuel = input.fuelTypeController.text?.trim() ?? '';
//       final key = '$fuel|$nozzleNum';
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
//     if (widget.isEdit != true && selectedImage == null) {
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
//           : "Are you sure you want add this ${serialNumberController.text} dispensing unit ? Make sure all fields are filled accurately before proceeding.",
//       onConfirm: () async {
//         setState(() => _isLoading = true);

//         Utils.printLog("Selected Image from provider $selectedImage");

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

//           Utils.printLog(" params :; $params");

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
//     final params = {"partUrl": "${NetworkUrl.tankDetails}$petrolPumpId"};
//     final tankdetailsList =
//         ref.watch(getTankDetailsProvider(jsonEncode(params)));

//     if (tankdetailsList is AsyncData) {
//       final data = tankdetailsList.value;
//       if (data != null && data.tankList != null) {
//         tankNumbers =
//             data.tankList!.map((tank) => tank.tankNumber.toString()).toList();

//         tankNumberToFuelType = {
//           for (var tank in data.tankList!)
//             tank.tankNumber.toString(): tank.fuelType ?? ''
//         };
//       }
//     }

//     Utils.printLog("tankDetails ::: $tankdetailsList");

//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       resizeToAvoidBottomInset: false,
//       appBar: CustomAppBar(
//         isCenter: widget.isFirstTime == true ? true : false,
//         title: widget.isEdit ? "Edit Dispensing Unit" : "Dispensing Unit",
//         leading: widget.isFirstTime != true
//             ? IconButton(
//                 icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//                 onPressed: () {
//                   if (!widget.isEdit) {
//                     onBackPressed(context);
//                   } else {
//                     _onEditBackPressed(context);
//                   }
//                 },
//               )
//             : null,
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
//                           Card(
//                             elevation: 0,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             color: Constant.WHITE_PRIMARY,
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(
//                                   vertical: 8.0, horizontal: 16),
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.start,
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const SizedBox(height: 10),
//                                   Text(
//                                     "Dispensing Unit Details",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_600,
//                                         Constant.CONTAINER_SIZE_20),
//                                   ),
//                                   SizedBox(
//                                     height: Constant.CONTAINER_SIZE_20,
//                                   ),
//                                   CommonTextFieldWidget(
//                                     header: "Dispensing Unit SNo*",
//                                     placeholder: "Enter Number",
//                                     controller: serialNumberController,
//                                     onChanged: (value) => ref
//                                         .read(
//                                             dispensingUnitFormProvider.notifier)
//                                         .updateSerialNumber(value),
//                                     errorText: formState.serialNumberError,
//                                     isTransparent: true,
//                                   ),
//                                   const SizedBox(height: 16),
//                                   ..._buildNozzleFields(context, formState),
//                                   const SizedBox(height: 30),
//                                 ],
//                               ),
//                             ),
//                           )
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
//       // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//       // floatingActionButton: SizedBox(
//       //   width: double.infinity,
//       //   child: Padding(
//       //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       //     child: ElevatedButton(
//       //       onPressed: _handleSubmit,
//       //       style: ElevatedButton.styleFrom(
//       //         backgroundColor: Constant.GREEN_PRIMARY,
//       //         foregroundColor: Constant.WHITE_PRIMARY,
//       //         shape: RoundedRectangleBorder(
//       //           borderRadius: BorderRadius.circular(Constant.SIZE_10),
//       //         ),
//       //         padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
//       //       ),
//       //       child: Text(
//       //         widget.isEdit ? 'Update' : 'Submit',
//       //         style: AppStyles.customTextStyle(
//       //           context,
//       //           Constant.WHITE_PRIMARY,
//       //           Constant.FONT_WEIGHT_500,
//       //           Constant.CONTAINER_SIZE_16,
//       //         ),
//       //       ),
//       //     ),
//       //   ),
//       // ),
//       bottomNavigationBar: SizedBox(
//         height: 48,
//         width: double.infinity,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
//     Utils.printLog("editdefaultimage build image :::: $editdefaultimage");
//     Utils.printLog(
//         "selectedImage build image :::: ${selectedImage?.path ?? ""}");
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
//             title:
//                 'Kindly upload a clear image of the dispensing unit. Make sure the photo size is below 1MB before uploading.',
//             buttonText: 'Choose',
//           ),
//           const SizedBox(height: 10),
//           (selectedImage != null)
//               ? GestureDetector(
//                   onTap: () {
//                     Utils.printLog(
//                         "selectedImage :::: ${selectedImage?.path ?? ""}");
//                     NavUtil.navigateToPushScreen(
//                       context,
//                       ImagePreviewPage(imageUrls: [selectedImage?.path ?? ""]),
//                     );
//                   },
//                   child: Container(
//                     padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
//                     decoration: BoxDecoration(
//                       color: Constant.WHITE_SECONDARY,
//                       borderRadius:
//                           BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//                     ),
//                     child: Row(
//                       children: [
//                         SvgPicture.asset(
//                             ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
//                         SizedBox(width: Constant.SIZE_10),
//                         Expanded(
//                           child: Text(
//                             // (selectedImage == null || selectedImage.path.isEmpty)
//                             //           ? (editdefaultimage ?? "")
//                             //           :
//                             selectedImage.path.split('/').last,

//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.BLACK_PRIMARY,
//                               Constant.FONT_WEIGHT_400,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                           ),
//                         ),
//                         Utils.buildPopupMenu(
//                           context: context,
//                           onRemove: () {
//                             setState(() => selectedImage = null);
//                             ref.invalidate(selectedImageProvider);
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               : editdefaultimage != null
//                   ? GestureDetector(
//                       onTap: () {
//                         Utils.printLog(
//                             "selectedImage :::: ${selectedImage?.path ?? ""}");
//                         NavUtil.navigateToPushScreen(
//                           context,
//                           ImagePreviewPage(imageUrls: [editdefaultimage ?? ""]),
//                         );
//                       },
//                       child: Container(
//                         padding:
//                             EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
//                         decoration: BoxDecoration(
//                           color: Constant.WHITE_SECONDARY,
//                           borderRadius:
//                               BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//                         ),
//                         child: Row(
//                           children: [
//                             SvgPicture.asset(
//                                 ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
//                             SizedBox(width: Constant.SIZE_10),
//                             Expanded(
//                               child: Text(
//                                 // (selectedImage == null || selectedImage.path.isEmpty)
//                                 //           ? (editdefaultimage ?? "")
//                                 //           :
//                                 editdefaultimage ?? "",

//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.BLACK_PRIMARY,
//                                   Constant.FONT_WEIGHT_400,
//                                   Constant.CONTAINER_SIZE_14,
//                                 ),
//                               ),
//                             ),
//                             Utils.buildPopupMenu(
//                               context: context,
//                               onRemove: () {
//                                 setState(() => editdefaultimage = null);
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                   : Container(),
//         ],
//       ),
//     );
//   }

//   List<Widget> _buildNozzleFields(
//     BuildContext context,
//     DispensingUnitFormState formState,
//   ) {
//     List<Widget> widgets = [];

//     for (int i = 0; i < nozzleInputs.length; i++) {
//       final tankError = formState.tankNumberErrors.length > i
//           ? formState.tankNumberErrors[i]
//           : null;
//       widgets.add(
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Stack(
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildSelectionField(
//                         context: context,
//                         title: "Tank No",
//                         errorText: tankError,
//                         items: tankNumbers,
//                         selectedValue: nozzleInputs[i].tankNumber,
//                         selectedFilter: nozzleInputs[i].tankNumber != null,
//                         onItemSelected: (value) {
//                           // if (nozzleInputs.any((n) =>
//                           //     n != nozzleInputs[i] && n.tankNumber == value)) {
//                           //   Utils.showToasts(
//                           //     "Tank $value is already assigned to another nozzle.",
//                           //     context,
//                           //     ToastGravity.CENTER,
//                           //   );
//                           //   return;
//                           // }
                                            
//                           setState(() {
//                             nozzleInputs[i].tankNumber = value;
                                            
//                             final autoFuel = tankNumberToFuelType[value] ?? '';
//                             nozzleInputs[i].fuelTypeController.text = autoFuel;
                                            
//                             ref
//                                 .read(dispensingUnitFormProvider.notifier)
//                                 .updateFuelTypeAt(i, autoFuel);
//                           });
//                         },
//                       ),
//                     ),
//                     SizedBox( width: Constant.SIZE_05,),
//                     Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Nozzle number*",
//                     placeholder: "Enter Number",
//                     controller: nozzleInputs[i].nozzleNumberController,
//                     onChanged: (value) {
//                       ref
//                           .read(dispensingUnitFormProvider.notifier)
//                           .updateNozzleNumberAt(i, value);
//                     },
//                     errorText: formState.nozzleNumberErrors.length > i
//                         ? formState.nozzleNumberErrors[i]
//                         : null,
//                     isTransparent: true,
//                     isNumberEnable: true,
//                   ),
//                 ),
//                   ],
//                 ),
//                 if (nozzleInputs.length > 2 && i >= 2)
//                   Positioned(
//                     top: -16,
//                     right: -6,
//                     child: IconButton(
//                       icon: const Icon(Icons.close, color: Colors.red),
//                       onPressed: () => _removeNozzleInput(i),
//                     ),
//                   ),
//               ],
//             ),
//             Row(
//               children: [
//                 // Expanded(
//                 //   child: CommonTextFieldWidget(
//                 //     header: "Nozzle number*",
//                 //     placeholder: "Enter Number",
//                 //     controller: nozzleInputs[i].nozzleNumberController,
//                 //     onChanged: (value) {
//                 //       ref
//                 //           .read(dispensingUnitFormProvider.notifier)
//                 //           .updateNozzleNumberAt(i, value);
//                 //     },
//                 //     errorText: formState.nozzleNumberErrors.length > i
//                 //         ? formState.nozzleNumberErrors[i]
//                 //         : null,
//                 //     isTransparent: true,
//                 //     isNumberEnable: true,
//                 //   ),
//                 // ),
//                 // const SizedBox(width: 10),
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Fuel Type*",
//                     placeholder: "Fuel Type",
//                     isReadOnly: true,
//                     controller: nozzleInputs[i].fuelTypeController,
//                     errorText: formState.fuelTypeErrors.length > i
//                         ? formState.fuelTypeErrors[i]
//                         : null,
//                     isTransparent: true,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             if (i < nozzleInputs.length - 1) const DividerWidget(),
//             const SizedBox(height: 16),
//           ],
//         ),
//       );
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

// Widget _buildSelectionField({
//   required BuildContext context,
//   required String title,
//   required List<String> items,
//   String? errorText,
//   required String? selectedValue,
//   required bool? selectedFilter,
//   required Function(String) onItemSelected,
// }) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Text(
//         "$title",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           FontWeight.w400,
//           Constant.CONTAINER_SIZE_14,
//         ),
//       ),
//       SizedBox(
//         height: Constant.SIZE_05,
//       ),
//       GestureDetector(
//         onTap: () {
//           showSelectionBottomSheet(
//             context: context,
//             title: title,
//             items: items,
//             selectedFilter: selectedFilter,
//             selectedValue: selectedValue,
//             onItemSelected: onItemSelected,
//           );
//         },
//         child: Container(
//           padding: EdgeInsets.symmetric(
//             horizontal: Constant.CONTAINER_SIZE_12,
//             vertical: Constant.SIZE_10,
//           ),
//           height: 48,
//           // decoration: BoxDecoration(
//           //   borderRadius: BorderRadius.circular(Constant.SIZE_08),
//           //   border: Border.all(
//           //     color: Constant.BLACK_SECONDARY,
//           //     width: 0.3,
//           //   ),
//           // ),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(Constant.SIZE_08),
//             border: Border.all(
//               color: errorText != null
//                   ? Constant.RED_PRIMARY
//                   : Constant.BLACK_SECONDARY,
//               width: 0.8,
//             ),
//           ),

//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Text(
//                   selectedValue ?? "Please Select",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     Constant.FONT_WEIGHT_400,
//                     Constant.CONTAINER_SIZE_14,
//                   ),
//                   textAlign: TextAlign.left,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () {
//                   showSelectionBottomSheet(
//                     context: context,
//                     title: title,
//                     items: items,
//                     selectedFilter: selectedFilter,
//                     selectedValue: selectedValue,
//                     onItemSelected: onItemSelected,
//                   );
//                 },
//                 child: SizedBox(
//                   height: Constant.SIZE_10,
//                   width: Constant.SIZE_10,
//                   child: SvgPicture.asset(
//                     ImageAndSvgUtils.ARROW_DOWN_SVG,
//                   ),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     ],
//   );
// }

// class NozzleInput {
//   TextEditingController nozzleNumberController;
//   TextEditingController fuelTypeController;
//   String? tankNumber;
//   int? nozzleId;

//   NozzleInput({
//     TextEditingController? nozzleNumberController,
//     TextEditingController? fuelTypeController,
//     this.tankNumber,
//     this.nozzleId,
//   })  : nozzleNumberController =
//             nozzleNumberController ?? TextEditingController(),
//         fuelTypeController = fuelTypeController ?? TextEditingController();

//   Map<String, dynamic> toMap({bool isEdit = false}) {
//     final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());
//     return {
//       if (isEdit && nozzleId != null) 'nozzleId': nozzleId,
//       'nozzleNumber': parsedNozzleNumber ?? 0,
//       'fuelType': fuelTypeController.text.trim(),
//       'tankNumber': tankNumber ?? '',
//     };
//   }
// }


import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_notifier.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

class AddDispensingUnit extends ConsumerStatefulWidget {
  const AddDispensingUnit(
      {super.key,
      required this.isEdit,
      this.despensingUnit,
      required this.isFirstTime});

  final bool isEdit;
  final bool isFirstTime;
  final DispensingUnit? despensingUnit;

  @override
  ConsumerState<AddDispensingUnit> createState() => _AddDispensingUnit();
}

class _AddDispensingUnit extends ConsumerState<AddDispensingUnit> {
  final TextEditingController serialNumberController = TextEditingController();
  final List<NozzleInput> nozzleInputs = [NozzleInput(), NozzleInput()];
  late Map<String, dynamic> _initialData;
  List<String> tankNumbers = [];
  String? selectedMonth;
  bool _isLoading = false;
  int? unitId = 0;
  int loginUserId = 0;
  int petrolPumpId = 0;
  File? receiptImage;
  String? receiptImageFile;
  Map<String, String> tankNumberToFuelType = {}; // New map
  String? editdefaultimage;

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

  bool hasUnsavedChanges() {
    final receiptImage = ref.watch(selectedImageProvider);
    if (serialNumberController.text.trim().isNotEmpty) {
      return true;
    }
    if (receiptImage != null) {
      return true;
    }
    for (var nozzle in nozzleInputs) {
      if (nozzle.nozzleNumberController.text.trim().isNotEmpty ||
          (nozzle.fuelTypeController.text?.trim().isNotEmpty ?? false) ||
          nozzle.nozzleId != null) {
        return true;
      }
    }
    return false;
  }

  void onBackPressed(BuildContext context) {
    if (hasUnsavedChanges()) {
      Utils.showCustomDialogueBox(
        context: context,
        title: StringsUtil.UNDO_HEADER,
        message: StringsUtil.UNDO_MESSAGE,
        onConfirm: () {
          ref.invalidate(selectedImageProvider);
          NavUtil.onBackPressed(context);
        },
      );
    } else {
      NavUtil.onBackPressed(context);
    }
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
      final filename = widget.despensingUnit!.dispensingUnitImageName;
      Utils.printLog("filename :::::: $filename");
      setState(() {});
      editdefaultimage = filename ?? "";
      Utils.printLog("editdefaultimage :::::: $editdefaultimage");

      final nozzleList = widget.despensingUnit!.nozzleResponses ?? [];

      setState(() {
        nozzleInputs.clear();
        for (var nozzle in nozzleList) {
          nozzleInputs.add(
            NozzleInput(
              nozzleNumberController: TextEditingController(
                  text: nozzle.nozzleNumber?.toString() ?? ''),
              fuelTypeController:
                  TextEditingController(text: nozzle.fuelType ?? ''),
              closingNozzleReadingController: TextEditingController(
                  text: nozzle.closingReading?.toString() ?? ''),
              nozzleId: nozzle.nozzleId,
              tankNumber: nozzle.tankNumber.toString(),
            ),
          );
        }

        _initialData = _captureCurrentData();
      });
    }
  }

  Map<String, dynamic> _captureCurrentData() {
    return {
      'serialNumber': serialNumberController.text.trim(),
      'receiptImagePath': receiptImage?.path ?? '',
      'nozzles': nozzleInputs.map((n) => n.toMap(isEdit: true)).toList(),
    };
  }

  Map<String, dynamic> _getChangedFields() {
    final current = _captureCurrentData();
    final changes = <String, dynamic>{};

    // Check serial number
    if (current['serialNumber'] != _initialData['serialNumber']) {
      changes['serialNumber'] = {
        'old': _initialData['serialNumber'],
        'new': current['serialNumber']
      };
    }

    final List oldNozzles = _initialData['nozzles'];
    final List newNozzles = current['nozzles'];
    const deepEq = DeepCollectionEquality();

    for (int i = 0; i < newNozzles.length; i++) {
      if (i >= oldNozzles.length ||
          !deepEq.equals(newNozzles[i], oldNozzles[i])) {
        changes['nozzle_${i + 1}'] = {
          'old': i < oldNozzles.length ? oldNozzles[i] : null,
          'new': newNozzles[i]
        };
      }
    }

    return changes;
  }

  bool _haseditUnsavedChanges() {
    final changes = _getChangedFields();
    if (changes.isNotEmpty) {
      debugPrint("Unsaved changes detected: $changes");
      return true;
    }
    return false;
  }

  void _onEditBackPressed(BuildContext context) {
    if (_haseditUnsavedChanges()) {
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
    FocusScope.of(context).requestFocus(FocusNode());

    final formNotifier = ref.read(dispensingUnitFormProvider.notifier);
    final nozzleControllers =
        nozzleInputs.map((input) => input.nozzleNumberController).toList();
    final fuelTypes =
        nozzleInputs.map((input) => input.fuelTypeController.text).toList();
    final tankNumbers = nozzleInputs.map((input) => input.tankNumber?.trim()).toList();

 final closingreadingss = nozzleInputs.map((input) => input.closingNozzleReadingController.text.trim()).toList();


    final isFormValid = formNotifier.validateForm(
        serialNumber: serialNumberController.text,
        nozzleControllers: nozzleControllers,
        fuelTypes: fuelTypes,
        tankNumbers: tankNumbers,
         closingReadings:closingreadingss

        );

    if (!isFormValid) {
      Utils.showToasts(
          "Please fill all fields properly", context, ToastGravity.CENTER);
      return;
    }

    final Map<String, String> nozzleToFuelMap = {};
    final Set<String> seenPairs = {};

    for (final input in nozzleInputs) {
      final nozzleNum = input.nozzleNumberController.text.trim();
      final fuel = input.fuelTypeController.text?.trim() ?? '';
      final key = '$fuel|$nozzleNum';
      if (nozzleToFuelMap.containsKey(nozzleNum)) {
        final existingFuel = nozzleToFuelMap[nozzleNum];
        if (existingFuel != fuel) {
          Utils.showToasts(
            "Nozzle number '$nozzleNum' cannot be assigned to both '$existingFuel' and '$fuel'.",
            context,
            ToastGravity.CENTER,
          );
          return;
        }
      } else {
        nozzleToFuelMap[nozzleNum] = fuel;
      }
      if (seenPairs.contains(key)) {
        Utils.showToasts(
          "Duplicate entry found: Nozzle '$nozzleNum' with fuel type '$fuel' is already added.",
          context,
          ToastGravity.CENTER,
        );
        return;
      }
      seenPairs.add(key);
    }

    final selectedImage = ref.watch(selectedImageProvider);
    if (widget.isEdit != true && selectedImage == null) {
      Utils.showToasts("Please upload the dispensing unit image", context,
          ToastGravity.CENTER);
      return;
    }

    Utils.showCustomDialogueBox(
      context: context,
      title: widget.isEdit
          ? "Update Dispensing Unit"
          : "Confirm Dispensing Unit Details",
      message: widget.isEdit
          ? "You are about to update the details of this dispensing unit. This action may affect ongoing transactions or linked records. Are you sure you want to proceed?"
          : "Are you sure you want add this ${serialNumberController.text} dispensing unit ? Make sure all fields are filled accurately before proceeding.",
      onConfirm: () async {
        setState(() => _isLoading = true);

        Utils.printLog("Selected Image from provider $selectedImage");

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

          Utils.printLog(" params :; $params");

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
                NavUtil.navigateToWithReplacement(context,
                    DispensingUnitListScreen(isFirstTime: widget.isFirstTime));
              });
            }
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);
    final formState = ref.watch(dispensingUnitFormProvider);
    final params = {"partUrl": "${NetworkUrl.tankDetails}$petrolPumpId"};
    final tankdetailsList =
        ref.watch(getTankDetailsProvider(jsonEncode(params)));

    if (tankdetailsList is AsyncData) {
      final data = tankdetailsList.value;
      if (data != null && data.tankList != null) {
        tankNumbers =
            data.tankList!.map((tank) => tank.tankNumber.toString()).toList();

        tankNumberToFuelType = {
          for (var tank in data.tankList!)
            tank.tankNumber.toString(): tank.fuelType ?? ''
        };
      }
    }

    Utils.printLog("tankDetails ::: $tankdetailsList");

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        isCenter: widget.isFirstTime == true ? true : false,
        title: widget.isEdit ? "Edit Dispensing Unit" : "Dispensing Unit",
        leading: widget.isFirstTime != true
            ? IconButton(
                icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
                onPressed: () {
                  if (!widget.isEdit) {
                    onBackPressed(context);
                  } else {
                    _onEditBackPressed(context);
                  }
                },
              )
            : null,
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
      body: Container(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(10),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildImageSection(context, selectedImage),
                          const SizedBox(height: 24),
                          Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            color: Constant.WHITE_PRIMARY,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 10),
                                  Text(
                                    "Dispensing Unit Details",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20),
                                  ),
                                  SizedBox(
                                    height: Constant.CONTAINER_SIZE_20,
                                  ),
                                  CommonTextFieldWidget(
                                    header: "Dispensing Unit SNo*",
                                    placeholder: "Enter Number",
                                    controller: serialNumberController,
                                    onChanged: (value) => ref
                                        .read(
                                            dispensingUnitFormProvider.notifier)
                                        .updateSerialNumber(value),
                                    errorText: formState.serialNumberError,
                                    isTransparent: true,
                                  ),
                                  const SizedBox(height: 16),
                                  ..._buildNozzleFields(context, formState),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            if (_isLoading) Center(child: ColorLoader3())
          ],
        ),
      ),
      bottomNavigationBar: SizedBox(
        height: 48,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: ElevatedButton(
            onPressed: _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
              padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
            ),
            child: Text(
              widget.isEdit ? 'Update' : 'Submit',
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, File? selectedImage) {
    Utils.printLog("editdefaultimage build image :::: $editdefaultimage");
    Utils.printLog(
        "selectedImage build image :::: ${selectedImage?.path ?? ""}");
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
            title:
                'Kindly upload a clear image of the dispensing unit. Make sure the photo size is below 1MB before uploading.',
            buttonText: 'Choose',
          ),
          const SizedBox(height: 10),
          (selectedImage != null)
              ? GestureDetector(
                  onTap: () {
                    Utils.printLog(
                        "selectedImage :::: ${selectedImage?.path ?? ""}");
                    NavUtil.navigateToPushScreen(
                      context,
                      ImagePreviewPage(imageUrls: [selectedImage?.path ?? ""]),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                    decoration: BoxDecoration(
                      color: Constant.WHITE_SECONDARY,
                      borderRadius:
                          BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                            ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                        SizedBox(width: Constant.SIZE_10),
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
                        Utils.buildPopupMenu(
                          context: context,
                          onRemove: () {
                            setState(() => selectedImage = null);
                            ref.invalidate(selectedImageProvider);
                          },
                        ),
                      ],
                    ),
                  ),
                )
              : editdefaultimage != null
                  ? GestureDetector(
                      onTap: () {
                        Utils.printLog(
                            "selectedImage :::: ${selectedImage?.path ?? ""}");
                        NavUtil.navigateToPushScreen(
                          context,
                          ImagePreviewPage(imageUrls: [editdefaultimage ?? ""]),
                        );
                      },
                      child: Container(
                        padding:
                            EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                        decoration: BoxDecoration(
                          color: Constant.WHITE_SECONDARY,
                          borderRadius:
                              BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                                ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                            SizedBox(width: Constant.SIZE_10),
                            Expanded(
                              child: Text(
                                editdefaultimage ?? "",
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            ),
                            Utils.buildPopupMenu(
                              context: context,
                              onRemove: () {
                                setState(() => editdefaultimage = null);
                              },
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container(),
        ],
      ),
    );
  }

  List<Widget> _buildNozzleFields(
    BuildContext context,
    DispensingUnitFormState formState,
  ) {
    List<Widget> widgets = [];

    for (int i = 0; i < nozzleInputs.length; i++) {
      final tankError = formState.tankNumberErrors.length > i
          ? formState.tankNumberErrors[i]
          : null;
      widgets.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildSelectionField(
                        context: context,
                        title: "Tank No",
                        errorText: tankError,
                        items: tankNumbers,
                        selectedValue: nozzleInputs[i].tankNumber,
                        selectedFilter: nozzleInputs[i].tankNumber != null,
                        onItemSelected: (value) {
                          setState(() {
                            nozzleInputs[i].tankNumber = value;

                            final autoFuel =
                                tankNumberToFuelType[value] ?? '';
                            nozzleInputs[i].fuelTypeController.text = autoFuel;

                            ref
                                .read(dispensingUnitFormProvider.notifier)
                                .updateFuelTypeAt(i, autoFuel);
                          });
                        },
                      ),
                    ),
                    SizedBox(width: Constant.SIZE_05),
                    Expanded(
                      child: CommonTextFieldWidget(
                        header: "Nozzle number*",
                        placeholder: "Enter Number",
                        controller: nozzleInputs[i].nozzleNumberController,
                        onChanged: (value) {
                          ref
                              .read(dispensingUnitFormProvider.notifier)
                              .updateNozzleNumberAt(i, value);
                        },
                        errorText: formState.nozzleNumberErrors.length > i
                            ? formState.nozzleNumberErrors[i]
                            : null,
                        isTransparent: true,
                        isNumberEnable: true,
                      ),
                    ),
                  ],
                ),
                if (nozzleInputs.length > 2 && i >= 2)
                  Positioned(
                    top: -16,
                    right: -6,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () => _removeNozzleInput(i),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Fuel Type*",
                    placeholder: "Fuel Type",
                    isReadOnly: true,
                    controller: nozzleInputs[i].fuelTypeController,
                    errorText: formState.fuelTypeErrors.length > i
                        ? formState.fuelTypeErrors[i]
                        : null,
                    isTransparent: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Closing Nozzle Reading",
                    placeholder: "Enter Number",
                    controller:
                        nozzleInputs[i].closingNozzleReadingController,
                    isTransparent: true,
                    // isNumberEnable: true,
                    isDecimal: true,
                    // suffixIcon: const Icon(Icons.info_outline, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (i < nozzleInputs.length - 1) const DividerWidget(),
            const SizedBox(height: 16),
          ],
        ),
      );
    }

    return widgets;
  }

  void _handleDelete() {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Delete Dispensing Unit",
      message:
          "You are about to permanently delete this dispensing unit. This action cannot be undone and may affect transaction history and fuel tracking. Are you sure you want to proceed?",
      isRemove: true,
      onConfirm: () async {
        if (!mounted) return;
        setState(() => _isLoading = true);

        final params = {
          'selectedId': unitId,
          'partUrl': NetworkUrl.deleteDespensingUnitUrl
        };
        final response =
            await ref.read(deleteDespensingUnitProvider(params).future);

        if (!mounted) return;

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

Widget _buildSelectionField({
  required BuildContext context,
  required String title,
  required List<String> items,
  String? errorText,
  required String? selectedValue,
  required bool? selectedFilter,
  required Function(String) onItemSelected,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "$title",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w400,
          Constant.CONTAINER_SIZE_14,
        ),
      ),
      SizedBox(
        height: Constant.SIZE_05,
      ),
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
          padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.SIZE_10,
          ),
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Constant.SIZE_08),
            border: Border.all(
              color: errorText != null
                  ? Constant.RED_PRIMARY
                  : Constant.BLACK_SECONDARY,
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? "Please Select",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  textAlign: TextAlign.left,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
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
                child: SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    ],
  );
}

class NozzleInput {
  TextEditingController nozzleNumberController;
  TextEditingController fuelTypeController;
  TextEditingController closingNozzleReadingController;
  String? tankNumber;
  int? nozzleId;

  NozzleInput({
    TextEditingController? nozzleNumberController,
    TextEditingController? fuelTypeController,
    TextEditingController? closingNozzleReadingController,
    this.tankNumber,
    this.nozzleId,
  })  : nozzleNumberController =
            nozzleNumberController ?? TextEditingController(),
        fuelTypeController = fuelTypeController ?? TextEditingController(),
        closingNozzleReadingController =
            closingNozzleReadingController ?? TextEditingController();

  Map<String, dynamic> toMap({bool isEdit = false}) {
    final parsedNozzleNumber = int.tryParse(nozzleNumberController.text.trim());
    return {
      if (isEdit && nozzleId != null) 'nozzleId': nozzleId,
      'nozzleNumber': parsedNozzleNumber ?? 0,
      'fuelType': fuelTypeController.text.trim(),
      'tankNumber': tankNumber ?? '',
    'closingReading': closingNozzleReadingController.text.trim(),
    };
  }
}