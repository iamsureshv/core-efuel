// import 'dart:io';

// import 'package:dotted_border/dotted_border.dart';
// // import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';
// // import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
// import 'package:efuelsoft/provider/selected_image_provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:image_picker/image_picker.dart';

// class CreateDensityRegisterPage extends ConsumerStatefulWidget {
//   @override
//   CreateDensityRegisterState createState() => CreateDensityRegisterState();
// }

// class CreateDensityRegisterState
//     extends ConsumerState<CreateDensityRegisterPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   final int tankCount = 2;

//   // Tank Morning Density
//   late List<TextEditingController> observedDensityControllers;
//   late List<TextEditingController> observedTempControllers;
//   late List<TextEditingController> correctedDensityControllers;

//   // Receipt
//   final TextEditingController receiptQuantityController =
//       TextEditingController();
//   final List<TextEditingController> chamberControllers =
//       List.generate(4, (_) => TextEditingController());
//   final TextEditingController challanDensityController =
//       TextEditingController();

//   // Pre-Decantation
//   final TextEditingController preObservedDensityController =
//       TextEditingController();
//   final TextEditingController preObservedTempController =
//       TextEditingController();
//   final TextEditingController preDensityAt15Controller =
//       TextEditingController();

//   // Post-Decantation
//   final TextEditingController postObservedDensityController =
//       TextEditingController();
//   final TextEditingController postObservedTempController =
//       TextEditingController();
//   final TextEditingController postDensityAt15Controller =
//       TextEditingController();

//   // Remarks
//   final TextEditingController remarksController = TextEditingController();

//   final List<String> taboption = ['MS', 'XP 95', 'HSD', 'XG'];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: taboption.length, vsync: this);
//     observedDensityControllers =
//         List.generate(tankCount, (_) => TextEditingController());
//     observedTempControllers =
//         List.generate(tankCount, (_) => TextEditingController());
//     correctedDensityControllers =
//         List.generate(tankCount, (_) => TextEditingController());
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     for (var c in [
//       ...observedDensityControllers,
//       ...observedTempControllers,
//       ...correctedDensityControllers,
//       receiptQuantityController,
//       ...chamberControllers,
//       challanDensityController,
//       preObservedDensityController,
//       preObservedTempController,
//       preDensityAt15Controller,
//       postObservedDensityController,
//       postObservedTempController,
//       postDensityAt15Controller,
//       remarksController,
//     ]) {
//       c.dispose();
//     }
//     super.dispose();
//   }

//   Map<String, dynamic> collectFormData() {
//     final selectedImage = ref.watch(selectedImageProvider);

//     return {
//       "file": selectedImage,
//       "selectedTabIndex": _tabController.index,
//       "selectedTab": taboption[_tabController.index],
//       "morningDensity": List.generate(
//           tankCount,
//           (i) => {
//                 "tankName": "Tank ${i + 1}",
//                 "observedDensity": observedDensityControllers[i].text,
//                 "observedTemp": observedTempControllers[i].text,
//                 "densityAt15degCel": correctedDensityControllers[i].text,
//               }),
//       // "receiptQuantity": receiptQuantityController.text,
//       "chambers": {
//         "receiptQuanitity": receiptQuantityController.text,
//         "chamber1": chamberControllers[0].text,
//         "chamber2": chamberControllers[1].text,
//         "chamber3": chamberControllers[2].text,
//         "chamber4": chamberControllers[3].text,
//         "density15DegCelPerChalan": challanDensityController.text,
//       },

//       "preDecantation": {
//         "observedDensity": preObservedDensityController.text,
//         "observedTempreture": preObservedTempController.text,
//         "densityAt15DegCel": preDensityAt15Controller.text,
//       },
//       "postDecantation": {
//         "observedDensity": postObservedDensityController.text,
//         "observedTempreture": postObservedTempController.text,
//         "densityAt15DegCel": postDensityAt15Controller.text,
//       },
//       "remarks": remarksController.text,
//     };
//   }

//   bool validateForm() {
//     bool isValid = true;

//     for (int i = 0; i < tankCount; i++) {
//       if (observedDensityControllers[i].text.isEmpty ||
//           observedTempControllers[i].text.isEmpty ||
//           correctedDensityControllers[i].text.isEmpty) {
//         Utils.showToast(
//             "Please fill all Morning Density fields for Tank ${i + 1}");
//         return false;
//       }
//     }

//     if (receiptQuantityController.text.isEmpty ||
//         challanDensityController.text.isEmpty ||
//         chamberControllers.any((controller) => controller.text.isEmpty)) {
//       Utils.showToast("Please complete all Receipt Details");
//       return false;
//     }

//     if (preObservedDensityController.text.isEmpty ||
//         preObservedTempController.text.isEmpty ||
//         preDensityAt15Controller.text.isEmpty) {
//       Utils.showToast("Please fill all Pre-Decantation fields");
//       return false;
//     }

//     if (postObservedDensityController.text.isEmpty ||
//         postObservedTempController.text.isEmpty ||
//         postDensityAt15Controller.text.isEmpty) {
//       Utils.showToast("Please fill all Post-Decantation fields");
//       return false;
//     }

//     final selectedImage = ref.read(selectedImageProvider);
//     if (selectedImage == null) {
//       Utils.showToast("Please upload the density register image");
//       return false;
//     }

//     return isValid;
//   }

//   void navigateToNextScreen() {
//     if (validateForm()) {
//       final data = collectFormData();
//       Utils.printLog("data ::: $data");
//       // NavUtil.navigateToPushScreen(context, DensityPreviewPage(data: data));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final selectedImage = ref.watch(selectedImageProvider);
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Create Density Register",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () => NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             _buildTabBar(),
//             _buildMorningDensitySection(),
//             _buildReceiptSection(),
//             _buildPreDecantationSection(),
//             _buildPostDecantationSection(),
//             _buildRemarksSection(),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10),
//               decoration: AppStyles.listCardContainerDecoration(context),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Image",
//                     style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         FontWeight.w600,
//                         Constant.CONTAINER_SIZE_20),
//                   ),
//                   const SizedBox(height: 16),
//                   DottedBoxCaptureButton(),
//                   const SizedBox(height: 10),
//                   if (selectedImage != null)
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 12, vertical: 10),
//                       decoration: BoxDecoration(
//                         color: Constant.WHITE_SECONDARY,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.image, color: Colors.black54),
//                           const SizedBox(width: 10),
//                           // Show only the file name
//                           Expanded(
//                             child: Text(
//                               selectedImage.path
//                                   .split('/')
//                                   .last, // Only the file name
//                               style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_PRIMARY,
//                                 Constant.FONT_WEIGHT_400,
//                                 Constant.CONTAINER_SIZE_14,
//                               ),
//                             ),
//                           ),

//                           Utils.buildPopupMenu(
//                             context: context,
//                             onRemove: () {
//                               ref.invalidate(selectedImageProvider);
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   const SizedBox(height: 14),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(16),
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Constant.GREEN_PRIMARY,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//             ),
//           ),
//           onPressed: navigateToNextScreen,
//           child: Text(
//             "Continue",
//             style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                 Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTabBar() {
//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 8.0),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             TabBar(
//               controller: _tabController,
//               dividerHeight: 0,
//               tabAlignment: TabAlignment.start,

//               isScrollable: true,
//               indicator: BoxDecoration(
//                 color: Constant.BLACK_SECONDARY,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               indicatorSize: TabBarIndicatorSize.tab,
//               indicatorPadding: EdgeInsetsDirectional.zero,
//               labelPadding: EdgeInsets.symmetric(horizontal: 3),
//               unselectedLabelColor: Constant.BLACK_SECONDARY,
//               labelColor: Colors.white,
//               padding: EdgeInsets.zero,
//               // unselectedLabelColor: Constant.BLACK_SECONDARY,
//               tabs: taboption.map((section) {
//                 return SizedBox(
//                   height: Constant.CONTAINER_SIZE_40,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border:
//                           Border.all(width: 1, color: Constant.BLACK_SECONDARY),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                       child: Tab(text: section),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMorningDensitySection() {
//     return _buildCard(
//       "Morning Density Check",
//       children: List.generate(tankCount, (index) {
//         return Padding(
//           padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('Tank ${index + 1}',
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_16)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(context,
//                         observedDensityControllers[index], "Observed Density"),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _buildCustomTextField(context,
//                         observedTempControllers[index], "Observed Temp"),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(
//                         context,
//                         correctedDensityControllers[index],
//                         "Corrected Density"),
//                   ),
//                   Expanded(child: Container()),
//                 ],
//               ),
//             ],
//           ),
//         );
//       }),
//     );
//   }

//   Widget _buildReceiptSection() {
//     return _buildCard(
//       "Receipt Details",
//       children: [
//         _buildCustomTextField(
//             context, receiptQuantityController, "Receipt Quantity"),
//         const SizedBox(height: 10),
//         Text("Tank truck receipt density at 15 °C",
//             style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//         Row(
//           children: [
//             Expanded(
//                 child: _buildCustomTextField(
//                     context, chamberControllers[0], "Chamber 1")),
//             SizedBox(
//               width: Constant.SIZE_05,
//             ),
//             Expanded(
//                 child: _buildCustomTextField(
//                     context, chamberControllers[1], "Chamber 2")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(
//                 child: _buildCustomTextField(
//                     context, chamberControllers[2], "Chamber 3")),
//             SizedBox(
//               width: Constant.SIZE_05,
//             ),
//             Expanded(
//                 child: _buildCustomTextField(
//                     context, chamberControllers[3], "Chamber 4")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(
//                 child: _buildCustomTextField(context, challanDensityController,
//                     "15 °C Density (Per Challan)")),
//             Expanded(child: Container()),
//           ],
//         )
//       ],
//     );
//   }

//   Widget _buildPreDecantationSection() {
//     return _buildCard("Pre-Decantation Density Check", children: [
//       Row(
//         children: [
//           Expanded(
//               child: _buildCustomTextField(
//                   context, preObservedDensityController, "Observed Density")),
//           SizedBox(
//             width: Constant.SIZE_10,
//           ),
//           Expanded(
//               child: _buildCustomTextField(
//                   context, preObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(
//               child: _buildCustomTextField(
//                   context, preDensityAt15Controller, "Density at 15 °C")),
//           Expanded(child: Container()),
//         ],
//       ),
//     ]);
//   }

//   Widget _buildPostDecantationSection() {
//     return _buildCard("Post-Decantation Density Check", children: [
//       Text(
//         "Density at 150C after decantation and dispensing 50 Ltrs",
//         style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
//             Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
//       ),
//       SizedBox(
//         height: Constant.SIZE_08,
//       ),
//       Row(
//         children: [
//           Expanded(
//               child: _buildCustomTextField(
//                   context, postObservedDensityController, "Observed Density")),
//           SizedBox(
//             width: Constant.SIZE_10,
//           ),
//           Expanded(
//               child: _buildCustomTextField(
//                   context, postObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(
//               child: _buildCustomTextField(
//                   context, postDensityAt15Controller, "Density at 15 °C")),
//           Expanded(child: Container()),
//         ],
//       ),
//     ]);
//   }

//   Widget _buildRemarksSection() {
//     return _buildCard("Remarks", children: [
//       TextField(
//         controller: remarksController,
//         textInputAction: TextInputAction.done,
//         maxLines: Constant.MAX_LINE_3,
//         maxLength: 500,
//         decoration: InputDecoration(
//           hintText: StringsUtil.ENTER_TEXT,
//           hintStyle: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_SECONDARY,
//               Constant.FONT_WEIGHT_400,
//               Constant.CONTAINER_SIZE_14),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//       ),
//     ]);
//   }

//   Widget _buildCard(String title, {required List<Widget> children}) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Card(
//         color: Constant.WHITE_PRIMARY,
//         child: Padding(
//           padding: const EdgeInsets.all(12.0),
//           child:
//               Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Padding(
//               padding: const EdgeInsets.only(bottom: 8.0),
//               child: Text(title,
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_600,
//                       Constant.CONTAINER_SIZE_20)),
//             ),
//             ...children,
//           ]),
//         ),
//       ),
//     );
//   }

//   Widget _buildCustomTextField(
//       BuildContext context, TextEditingController controller, String hintText) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           height: Constant.SIZE_05,
//         ),
//         Text(
//           hintText,
//           style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),
//         ),
//         SizedBox(
//           height: Constant.SIZE_05,
//         ),
//         TextField(
//           controller: controller,
//           inputFormatters: [
//             FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
//           ],
//           keyboardType: TextInputType.number,
//           decoration: InputDecoration(
//             contentPadding:
//                 const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//             hintText: "Enter Number",
//             hintStyle: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class DottedBoxCaptureButton extends ConsumerStatefulWidget {
//   const DottedBoxCaptureButton({super.key});

//   @override
//   ConsumerState<DottedBoxCaptureButton> createState() =>
//       _DottedBoxCaptureButtonState();
// }

// class _DottedBoxCaptureButtonState
//     extends ConsumerState<DottedBoxCaptureButton> {
//   @override
//   Widget build(BuildContext context) {
//     return DottedBorder(
//       color: Colors.grey,
//       strokeWidth: 1,
//       dashPattern: [6, 3],
//       borderType: BorderType.RRect,
//       radius: const Radius.circular(12),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         width: double.infinity,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Column(
//           children: [
//             Text(
//               "Capture and upload physical density register report",
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   FontWeight.w500, Constant.CONTAINER_SIZE_14),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 12),
//             OutlinedButton.icon(
//               onPressed: () {
//                 takePicture(
//                   context,
//                 );
//               },
//               icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
//               label: Text(
//                 "Capture",
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.GREEN_PRIMARY,
//                     Constant.FONT_WEIGHT_500,
//                     Constant.CONTAINER_SIZE_14),
//               ),
//               style: AppStyles.outlineButtonStyle(),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   void takePicture(
//     BuildContext context,
//   ) {
//     final imagePicker = ImagePicker();
//     Utils.takePicture(context, imagePicker, (croppedImage) {
//       // setState(() {
//       ref
//           .read(selectedImageProvider.notifier)
//           .setImage(File(croppedImage.path));
//       // });
//     });
//   }
// }
