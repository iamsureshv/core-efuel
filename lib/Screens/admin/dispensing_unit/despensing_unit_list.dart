// import 'package:efuelsoft/Screens/admin/dispensing_unit/add_dispensing_unit.dart';
// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

// class DispensingUnitListScreen extends ConsumerStatefulWidget {
//   const DispensingUnitListScreen({Key? key, required this.isFirstTime})
//       : super(key: key);
//   final bool isFirstTime;

//   @override
//   ConsumerState<DispensingUnitListScreen> createState() =>
//       _DispensingUnitListScreenState();
// }

// class _DispensingUnitListScreenState
//     extends ConsumerState<DispensingUnitListScreen> {
//   int petrolPumpId = 0;
//   String userRole = "";
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   Future<void> fetchLoginUserDetails() async {
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     final roles =
//         await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
//     setState(() {
//       petrolPumpId = pumpId;
//       userRole = roles;
//       _isInitialized = true;
//     });
//   }

//   Uint8List? decodeBase64Image(String base64String) {
//     try {
//       return base64Decode(base64String);
//     } catch (_) {
//       return null;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return const Center(child: ColorLoader3());
//     }
//     final params = jsonEncode({
//       'petrolPumpId': petrolPumpId,
//       'partUrl': "efuel/user/getalldispensingunit",
//     });

//     final units = ref.watch(getDespensingUnitListProvider(params));

//     return WillPopScope(
//       onWillPop: () async {
//         widget.isFirstTime
//             ? NavUtil.navigateToPushScreen(context, const InitialSetupScreen())
//             : NavUtil.navigateToPushScreen(context, const DrawerScreen());
//         return false;
//       },
//       child: RefreshIndicator(
//         color: Constant.GREEN_PRIMARY,
//         onRefresh: () async {
//           ref.invalidate(getDespensingUnitListProvider);
//         },
//         child: Scaffold(
//           resizeToAvoidBottomInset: false,
//           appBar: CustomAppBar(
//             leading: widget.isFirstTime != true
//                 ? IconButton(
//                     onPressed: () => widget.isFirstTime
//                         ? NavUtil.navigateToPushScreen(
//                             context, const InitialSetupScreen())
//                         : NavUtil.navigateToPushScreen(
//                             context, const DrawerScreen()),
//                     icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//                   )
//                 : null,
//             actions: const [
//               IconButton(
//                 icon: SizedBox.shrink(),
//                 onPressed: null,
//               ),
//             ],
//             title: "Dispensing Unit",
//             isCenter: widget.isFirstTime == true ? true : false,
//             backgroundColor: Constant.WHITE_SECONDARY,
//           ),
//           body: Container(
//             color: Constant.WHITE_SECONDARY,
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//               child: units.when(
//                 data: (data) {
//                   final dispensingUnit = data.dispensingUnit ?? [];

//                   return Column(
//                     children: [
//                       Expanded(
//                         child: dispensingUnit.isEmpty
//                             ? _buildEmptyState(context)
//                             : _buildUnitList(context, dispensingUnit),
//                       ),
//                       if (widget.isFirstTime && dispensingUnit.isNotEmpty)
//                         _buildExploreButton(context),
//                     ],
//                   );
//                 },
//                 loading: () => const Center(child: ColorLoader3()),
//                 error: (err, _) => Center(
//                   child: Text(
//                     "$err",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
//           floatingActionButton: userRole == "ADMIN"
//               ? units.maybeWhen(
//                   data: (data) {
//                     final dispensingUnit = data.dispensingUnit;
//                     if (dispensingUnit == null || dispensingUnit.isEmpty) {
//                       return null;
//                     }
//                     return Padding(
//                       padding:
//                           EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_80),
//                       child: FloatingActionButton(
//                         backgroundColor: Constant.GREEN_PRIMARY,
//                         foregroundColor: Constant.WHITE_PRIMARY,
//                         onPressed: () {
//                           ref.invalidate(dispensingUnitFormProvider);
//                           ref.invalidate(selectedImageProvider);

//                           NavUtil.navigateToPushScreen(
//                               context,
//                               AddDispensingUnit(
//                                   isEdit: false,
//                                   isFirstTime: widget.isFirstTime));
//                         },
//                         shape: const CircleBorder(),
//                         child:
//                             Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
//                       ),
//                     );
//                   },
//                   orElse: () => null,
//                 )
//               : const SizedBox.shrink(),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SvgPicture.asset(ImageAndSvgUtils.PETROL_PUMP),
//             const SizedBox(height: 30),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Text(
//                 "Please enter the Serial Number of the dispensing unit to proceed.",
//                 textAlign: TextAlign.center,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_SECONDARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 30),
//             if (userRole == "ADMIN")
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     onPressed: () {
//                       ref.invalidate(selectedImageProvider);

//                       ref.invalidate(dispensingUnitFormProvider);

//                       NavUtil.navigateToPushScreen(
//                           context,
//                           AddDispensingUnit(
//                               isEdit: false, isFirstTime: widget.isFirstTime));
//                     },
//                     style: AppStyles.alertBoxButtonStyle(),
//                     icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
//                     label: Text(
//                       "Add Dispensing Unit SNo",
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.WHITE_PRIMARY,
//                         Constant.FONT_WEIGHT_500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildUnitList(BuildContext context, List<DispensingUnit> units) {
//     final Set<int> expandedIndices = {};

//     return StatefulBuilder(
//       builder: (context, setState) {
//         return ListView.builder(
//           itemCount: units.length,
//           itemBuilder: (context, index) {
//             final unit = units[index];
//             final List<NozzleResponses> nozzles = unit.nozzleResponses ?? [];
//             final isExpanded = expandedIndices.contains(index);

//             return Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               decoration: AppStyles.listCardContainerDecoration(context),
//               child: ExpansionTile(
//                 key: Key(index.toString()),
//                 initiallyExpanded: isExpanded,
//                 onExpansionChanged: (bool expanded) {
//                   setState(() {
//                     if (expanded) {
//                       expandedIndices.add(index);
//                     } else {
//                       expandedIndices.remove(index);
//                     }
//                   });
//                 },
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 tilePadding: const EdgeInsets.symmetric(horizontal: 16),
//                 childrenPadding:
//                     const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                 title: Text(
//                   unit.unitSerialNo ?? "",
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     Constant.FONT_WEIGHT_500,
//                     Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//                 trailing: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     if (userRole == "ADMIN")
//                       IconButton(
//                         onPressed: () {
//                           ref.invalidate(selectedImageProvider);
//                           ref.invalidate(dispensingUnitFormProvider);

//                           NavUtil.navigateToPushScreen(
//                             context,
//                             AddDispensingUnit(
//                                 isEdit: true,
//                                 despensingUnit: unit,
//                                 isFirstTime: widget.isFirstTime),
//                           );
//                         },
//                         icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
//                       ),
//                     const SizedBox(width: 8),
//                     Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
//                   ],
//                 ),
//                 children: [
//                   for (var i = 0; i < nozzles.length; i++) ...[
//                     _buildTankAndNozzleRow(
//                       tankNo: nozzles[i].nozzleNumber?.toString() ?? '',
//                       nozzleNumber: nozzles[i].nozzleNumber?.toString() ?? '',
//                       fuelType: nozzles[i].fuelType ?? '',
//                       closingVolume: nozzles[i].closingReading ?? 0,
//                     ),
//                     if (i != nozzles.length - 1) const DividerWidget(),
//                   ],
//                   const SizedBox(height: 20),
//                   if (unit.dispensingUnitImageName != null)
//                     GestureDetector(
//                       onTap: () => NavUtil.navigateToPushScreen(
//                         context,
//                         ImagePreviewPage(
//                           imageUrls: [unit.dispensingUnitImageName],
//                         ),
//                       ),
//                       child: Text(
//                         "View Photo",
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.GREEN_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildExploreButton(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: Padding(
//             padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
//             child: ElevatedButton(
//               onPressed: () async {
//                 await Utils.showCustomDialogueBox(
//                   context: context,
//                   title: "Confirm Dispensing Unit Details",
//                   message:
//                       "Please confirm that the dispensing unit and fuel type details are accurate before exploring the home page. Do you wish to proceed",
//                   onConfirm: () {
//                     NavUtil.navigateToWithReplacement(
//                         context, const DashboardScreen());
//                   },
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Constant.GREEN_PRIMARY,
//                 foregroundColor: Constant.WHITE_PRIMARY,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                 ),
//                 padding: EdgeInsets.symmetric(
//                   vertical: Constant.SIZE_10,
//                 ),
//               ),
//               child: Text(
//                 'Explore',
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.WHITE_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTankAndNozzleRow({
//     required String tankNo,
//     required String nozzleNumber,
//     required String fuelType,
//     required num closingVolume
//   }) {
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               flex: 4,
//               child: Text(
//                 "Tank No",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ),
//             const Expanded(
//               flex: 1,
//               child: Text(
//                 ":",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Text(
//                 tankNo,
//                 textAlign: TextAlign.right,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Row(
//           children: [
//             Expanded(
//               flex: 4,
//               child: Text(
//                 "Nozzle Number",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ),
//             const Expanded(
//               flex: 1,
//               child: Text(
//                 ":",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Text(
//                " $nozzleNumber",
//                 textAlign: TextAlign.right,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//  const SizedBox(height: 4),
//  Row(
//           children: [
//             Expanded(
//               flex: 4,
//               child: Text(
//                 "Fuel Type",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ),
//             const Expanded(
//               flex: 1,
//               child: Text(
//                 ":",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Text(
//                " $fuelType",
//                 textAlign: TextAlign.right,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//  const SizedBox(height: 4),
//         Row(
//           children: [
//             Expanded(
//               flex: 4,
//               child: Text(
//                 "Closing Reading",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ),
//             const Expanded(
//               flex: 1,
//               child: Text(
//                 ":",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//             Expanded(
//               flex: 4,
//               child: Text(
//                 "$closingVolume",
//                 textAlign: TextAlign.right,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }



import 'package:efuelsoft/Screens/admin/dispensing_unit/add_dispensing_unit.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';

class DispensingUnitListScreen extends ConsumerStatefulWidget {
  const DispensingUnitListScreen({Key? key, required this.isFirstTime})
      : super(key: key);
  final bool isFirstTime;

  @override
  ConsumerState<DispensingUnitListScreen> createState() =>
      _DispensingUnitListScreenState();
}

class _DispensingUnitListScreenState
    extends ConsumerState<DispensingUnitListScreen> {
  int petrolPumpId = 0;
  String userRole = "";
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    setState(() {
      petrolPumpId = pumpId;
      userRole = roles;
      _isInitialized = true;
    });
  }

  Uint8List? decodeBase64Image(String base64String) {
    try {
      return base64Decode(base64String);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': "efuel/user/getalldispensingunit",
    });

    final units = ref.watch(getDespensingUnitListProvider(params));

    return WillPopScope(
      onWillPop: () async {
        widget.isFirstTime
            ? NavUtil.navigateToPushScreen(context, const InitialSetupScreen())
            : NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getDespensingUnitListProvider);
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: CustomAppBar(
            leading: widget.isFirstTime != true
                ? IconButton(
                    onPressed: () => widget.isFirstTime
                        ? NavUtil.navigateToPushScreen(
                            context, const InitialSetupScreen())
                        : NavUtil.navigateToPushScreen(
                            context, const DrawerScreen()),
                    icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
                  )
                : null,
            actions: const [
              IconButton(
                icon: SizedBox.shrink(),
                onPressed: null,
              ),
            ],
            title: "Dispensing Unit",
            isCenter: widget.isFirstTime == true ? true : false,
            backgroundColor: Constant.WHITE_SECONDARY,
          ),
          body: Container(
            color: Constant.WHITE_SECONDARY,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: units.when(
                data: (data) {
                  final dispensingUnit = data.dispensingUnit ?? [];

                  return Column(
                    children: [
                      Expanded(
                        child: dispensingUnit.isEmpty
                            ? _buildEmptyState(context)
                            : _buildUnitList(context, dispensingUnit),
                      ),
                      if (widget.isFirstTime && dispensingUnit.isNotEmpty)
                        _buildExploreButton(context),
                    ],
                  );
                },
                loading: () => const Center(child: ColorLoader3()),
                error: (err, _) => Center(
                  child: Text(
                    "$err",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          floatingActionButton: userRole == "ADMIN"
              ? units.maybeWhen(
                  data: (data) {
                    final dispensingUnit = data.dispensingUnit;
                    if (dispensingUnit == null || dispensingUnit.isEmpty) {
                      return null;
                    }
                    return Padding(
                      padding:
                          EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_80),
                      child: FloatingActionButton(
                        backgroundColor: Constant.GREEN_PRIMARY,
                        foregroundColor: Constant.WHITE_PRIMARY,
                        onPressed: () {
                          ref.invalidate(dispensingUnitFormProvider);
                          ref.invalidate(selectedImageProvider);

                          NavUtil.navigateToPushScreen(
                              context,
                              AddDispensingUnit(
                                  isEdit: false,
                                  isFirstTime: widget.isFirstTime));
                        },
                        shape: const CircleBorder(),
                        child:
                            Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
                      ),
                    );
                  },
                  orElse: () => null,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ImageAndSvgUtils.PETROL_PUMP),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Please enter the Serial Number of the dispensing unit to proceed.",
                textAlign: TextAlign.center,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
            const SizedBox(height: 30),
            if (userRole == "ADMIN")
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.invalidate(selectedImageProvider);
                      ref.invalidate(dispensingUnitFormProvider);

                      NavUtil.navigateToPushScreen(
                          context,
                          AddDispensingUnit(
                              isEdit: false, isFirstTime: widget.isFirstTime));
                    },
                    style: AppStyles.alertBoxButtonStyle(),
                    icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
                    label: Text(
                      "Add Dispensing Unit SNo",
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
          ],
        ),
      ),
    );
  }

  Widget _buildUnitList(BuildContext context, List<DispensingUnit> units) {
    final Set<int> expandedIndices = {};

    return StatefulBuilder(
      builder: (context, setState) {
        return ListView.builder(
          itemCount: units.length,
          itemBuilder: (context, index) {
            final unit = units[index];
            final List<NozzleResponses> nozzles = unit.nozzleResponses ?? [];
            final isExpanded = expandedIndices.contains(index);

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: ExpansionTile(
                key: Key(index.toString()),
                initiallyExpanded: isExpanded,
                onExpansionChanged: (bool expanded) {
                  setState(() {
                    if (expanded) {
                      expandedIndices.add(index);
                    } else {
                      expandedIndices.remove(index);
                    }
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                title: Text(
                  unit.unitSerialNo ?? "",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (userRole == "ADMIN")
                      IconButton(
                        onPressed: () {
                          ref.invalidate(selectedImageProvider);
                          ref.invalidate(dispensingUnitFormProvider);

                          NavUtil.navigateToPushScreen(
                            context,
                            AddDispensingUnit(
                                isEdit: true,
                                despensingUnit: unit,
                                isFirstTime: widget.isFirstTime),
                          );
                        },
                        icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
                      ),
                    const SizedBox(width: 8),
                    Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
                children: [
                  for (var i = 0; i < nozzles.length; i++) ...[
                    _buildTankAndNozzleRow(
                      tankNo: nozzles[i].nozzleNumber?.toString() ?? '',
                      nozzleNumber: nozzles[i].nozzleNumber?.toString() ?? '',
                      fuelType: nozzles[i].fuelType ?? '',
                      closingVolume: nozzles[i].closingReading ?? 0.0, // ✅
                    ),
                    if (i != nozzles.length - 1) const DividerWidget(),
                  ],
                  const SizedBox(height: 20),
                  if (unit.dispensingUnitImageName != null)
                    GestureDetector(
                      onTap: () => NavUtil.navigateToPushScreen(
                        context,
                        ImagePreviewPage(
                          imageUrls: [unit.dispensingUnitImageName],
                        ),
                      ),
                      child: Text(
                        "View Photo",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.GREEN_PRIMARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildExploreButton(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
            child: ElevatedButton(
              onPressed: () async {
                await Utils.showCustomDialogueBox(
                  context: context,
                  title: "Confirm Dispensing Unit Details",
                  message:
                      "Please confirm that the dispensing unit and fuel type details are accurate before exploring the home page. Do you wish to proceed",
                  onConfirm: () {
                    NavUtil.navigateToWithReplacement(
                        context, const DashboardScreen());
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Constant.SIZE_10,
                ),
              ),
              child: Text(
                'Explore',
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
      ],
    );
  }

  Widget _buildTankAndNozzleRow({
    required String tankNo,
    required String nozzleNumber,
    required String fuelType,
    required double closingVolume, // ✅ changed from num to double
  }) {
    // ✅ shows "5" for whole numbers, "5.5" for decimals
    final String closingVolumeText = closingVolume % 1 == 0
        ? closingVolume.toInt().toString()
        : closingVolume.toString();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                "Tank No",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Expanded(
              flex: 1,
              child: Text(
                ":",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                tankNo,
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                "Nozzle Number",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Expanded(
              flex: 1,
              child: Text(
                ":",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                " $nozzleNumber",
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                "Fuel Type",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Expanded(
              flex: 1,
              child: Text(
                ":",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                " $fuelType",
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                "Closing Reading",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
            const Expanded(
              flex: 1,
              child: Text(
                ":",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                closingVolumeText, // ✅ properly formatted decimal/whole number
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
