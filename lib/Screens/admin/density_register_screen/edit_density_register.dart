// import 'dart:io';

// import 'package:dotted_border/dotted_border.dart';
// import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';
// import 'package:efuelsoft/model/density_register_detail_model.dart';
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

// class EditDensityRegisterPage extends ConsumerStatefulWidget {
//   final Data existingData;

//   const EditDensityRegisterPage({Key? key, required this.existingData}) : super(key: key);

//   @override
//   ConsumerState<EditDensityRegisterPage> createState() => _EditDensityRegisterPageState();
// }

// class _EditDensityRegisterPageState extends ConsumerState<EditDensityRegisterPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   final int tankCount = 2;

//   late List<TextEditingController> observedDensityControllers;
//   late List<TextEditingController> observedTempControllers;
//   late List<TextEditingController> correctedDensityControllers;

//   final TextEditingController receiptQuantityController = TextEditingController();
//   late List<TextEditingController> chamberControllers;
//   final TextEditingController challanDensityController = TextEditingController();

//   final TextEditingController preObservedDensityController = TextEditingController();
//   final TextEditingController preObservedTempController = TextEditingController();
//   final TextEditingController preDensityAt15Controller = TextEditingController();

//   final TextEditingController postObservedDensityController = TextEditingController();
//   final TextEditingController postObservedTempController = TextEditingController();
//   final TextEditingController postDensityAt15Controller = TextEditingController();

//   final TextEditingController remarksController = TextEditingController();

//   final List<String> taboption = ['MS', 'XP 95', 'HSD', 'XG'];

//   @override
//   void initState() {
//     super.initState();

//     _tabController = TabController(length: taboption.length, vsync: this);
//     _tabController.index = widget.existingData["selectedTabIndex"]??0;

//     final morningDensity = widget.existingData["morningDensity"] as List ??[];
//     observedDensityControllers = List.generate(tankCount,
//         (i) => TextEditingController(text: morningDensity[i]["observedDensity"])) ??[];
//     observedTempControllers = List.generate(tankCount,
//         (i) => TextEditingController(text: morningDensity[i]["observedTemp"])) ??[];
//     correctedDensityControllers = List.generate(tankCount,
//         (i) => TextEditingController(text: morningDensity[i]["densityAt15degCel"])) ??[];

//     final chambers = widget.existingData["chambers"]??{};
//     receiptQuantityController.text = chambers["receiptQuanitity"]??{};
//     chamberControllers = List.generate(4,
//         (i) => TextEditingController(text: chambers["chamber${i + 1}"]))??[];
//     challanDensityController.text = chambers["density15DegCelPerChalan"]??"";

//     final pre = widget.existingData["preDecantation"]??{};
//     preObservedDensityController.text = pre["observedDensity"]??{};
//     preObservedTempController.text = pre["observedTempreture"]??{};
//     preDensityAt15Controller.text = pre["densityAt15DegCel"]??{};

//     final post = widget.existingData["postDecantation"]??{};
//     postObservedDensityController.text = post["observedDensity"]??"";
//     postObservedTempController.text = post["observedTempreture"]??"";
//     postDensityAt15Controller.text = post["densityAt15DegCel"]??"";

//     remarksController.text = widget.existingData["remarks"]??"";

//     final file = widget.existingData["file"];
//     if (file != null) {
//       ref.read(selectedImageProvider.notifier).setImage(File(file.path));
//     }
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

//   void navigateToNextScreen() {
//     if (validateForm()) {
//       final data = collectFormData();
//       Utils.printLog("Updated Data ::: $data");
//       NavUtil.navigateToPushScreen(context, DensityPreviewPage(data: data));
//     }
//   }

//   Map<String, dynamic> collectFormData() {
//     final selectedImage = ref.watch(selectedImageProvider);

//     return {
//       "file": selectedImage,
//       "selectedTabIndex": _tabController.index,
//       "selectedTab": taboption[_tabController.index],
//       "morningDensity": List.generate(tankCount, (i) => {
//             "tankName": "Tank ${i + 1}",
//             "observedDensity": observedDensityControllers[i].text,
//             "observedTemp": observedTempControllers[i].text,
//             "densityAt15degCel": correctedDensityControllers[i].text,
//           }),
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
//     for (int i = 0; i < tankCount; i++) {
//       if (observedDensityControllers[i].text.isEmpty ||
//           observedTempControllers[i].text.isEmpty ||
//           correctedDensityControllers[i].text.isEmpty) {
//         Utils.showToast("Please fill all Morning Density fields for Tank ${i + 1}");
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

//     return true;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final selectedImage = ref.watch(selectedImageProvider);
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Edit Density Register",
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
//            Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10),
//                   decoration: AppStyles.listCardContainerDecoration(context),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Image",
//                         style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             FontWeight.w600,
//                             Constant.CONTAINER_SIZE_20),
//                       ),
//                       const SizedBox(height: 16),
//                       DottedBoxCaptureButton(),
//                       const SizedBox(height: 10),
//                       if (selectedImage != null)
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 10),
//                           decoration: BoxDecoration(
//                             color: Constant.WHITE_SECONDARY,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.image, color: Colors.black54),
//                               const SizedBox(width: 10),
//                               // Show only the file name
//                               Expanded(
//                                 child: Text(
//                                   selectedImage.path
//                                       .split('/')
//                                       .last, // Only the file name
//                                   style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     Constant.FONT_WEIGHT_400,
//                                     Constant.CONTAINER_SIZE_14,
//                                   ),
//                                 ),
//                               ),
//                               // PopupMenuButton
//                               PopupMenuButton<String>(
//                                 onSelected: (value) {
//                                   if (value == 'remove') {
//                                     ref.invalidate(selectedImageProvider);
//                                   }
//                                 },
//                                 itemBuilder: (context) => [
//                                   const PopupMenuItem<String>(
//                                     value: 'remove',
//                                     child: Text('Remove'),
//                                   ),
//                                 ],
//                                 icon: const Icon(Icons.more_vert),
//                               ),
//                             ],
//                           ),
//                         ),
//                       const SizedBox(height: 14),
//                     ],
//                   ),
//                 ),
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
//             "Update",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.WHITE_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Reuse tabBar, section builders, and UI widgets from your create page

//   // Add your _buildTabBar(), _buildMorningDensitySection(), etc... from the original page here.
//   // I can include them again if you want the full file completed inline.


  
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
//              dividerHeight: 0,
//                           tabAlignment: TabAlignment.start,
                     
//                           isScrollable: true,
//                           indicator: BoxDecoration(
//                             color: Constant.BLACK_SECONDARY,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           indicatorSize: TabBarIndicatorSize.tab,
//                           indicatorPadding: EdgeInsetsDirectional.zero,
//                           labelPadding: EdgeInsets.symmetric(horizontal: 3),
//                           unselectedLabelColor: Constant.BLACK_SECONDARY,
//                           labelColor: Colors.white,
//                           padding: EdgeInsets.zero,
//               // unselectedLabelColor: Constant.BLACK_SECONDARY,
//               tabs: taboption.map((section) {
//                 return SizedBox(
//                   height: Constant.CONTAINER_SIZE_40,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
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
//                       context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(context, observedDensityControllers[index], "Observed Density"),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _buildCustomTextField(context, observedTempControllers[index], "Observed Temp"),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(context, correctedDensityControllers[index], "Corrected Density"),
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
//         _buildCustomTextField(context, receiptQuantityController, "Receipt Quantity"),
//         const SizedBox(height: 10),
//         Text("Tank truck receipt density at 15 °C",
//             style: AppStyles.customTextStyle(
//                 context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, chamberControllers[0], "Chamber 1")),
//                 SizedBox(width: Constant.SIZE_05,),
//             Expanded(child: _buildCustomTextField(context, chamberControllers[1], "Chamber 2")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, chamberControllers[2], "Chamber 3")),
//                    SizedBox(width: Constant.SIZE_05,),
//             Expanded(child: _buildCustomTextField(context, chamberControllers[3], "Chamber 4")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, challanDensityController, "15 °C Density (Per Challan)")),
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
//           Expanded(child: _buildCustomTextField(context, preObservedDensityController, "Observed Density")),
//           SizedBox(width: Constant.SIZE_10,),
//           Expanded(child: _buildCustomTextField(context, preObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, preDensityAt15Controller, "Density at 15 °C")),
//           Expanded(child: Container()),
//         ],
//       ),
//     ]);
//   }

//   Widget _buildPostDecantationSection() {
//     return _buildCard("Post-Decantation Density Check", children: [
//       Text("Density at 150C after decantation and dispensing 50 Ltrs" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
//       SizedBox(height: Constant.SIZE_08,),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, postObservedDensityController, "Observed Density")),
//              SizedBox(width: Constant.SIZE_10,),
//           Expanded(child: _buildCustomTextField(context, postObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, postDensityAt15Controller, "Density at 15 °C")),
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
//           hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400,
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
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Padding(
//               padding: const EdgeInsets.only(bottom: 8.0),
//               child: Text(title,
//                   style: AppStyles.customTextStyle(
//                       context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
//             ),
//             ...children,
//           ]),
//         ),
//       ),
//     );
//   }

//   Widget _buildCustomTextField(BuildContext context, TextEditingController controller, String hintText) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//             SizedBox(height: Constant.SIZE_05,),
//         Text(hintText , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
//         SizedBox(height: Constant.SIZE_05,),
//         TextField(
//           controller: controller,
//           inputFormatters: [FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)],
//           keyboardType: TextInputType.number,
//           decoration: InputDecoration(
//             contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//             hintText: "Enter Number",
//             hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14) ,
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


// import 'dart:io';
// import 'package:dotted_border/dotted_border.dart';
// import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';

// import 'package:efuelsoft/model/density_register_detail_model.dart';
// import 'package:efuelsoft/provider/selected_image_provider.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';

// class EditDensityRegisterPage extends ConsumerStatefulWidget {
//   final Data existingData;
//   String? Date;
//   String? createdBy;

//    EditDensityRegisterPage({Key? key, required this.existingData , required this.Date ,required this.createdBy}) : super(key: key);

//   @override
//   ConsumerState<EditDensityRegisterPage> createState() => _EditDensityRegisterPageState();
// }

// class _EditDensityRegisterPageState extends ConsumerState<EditDensityRegisterPage>
//     with SingleTickerProviderStateMixin {
//   final int tankCount = 2;

//   late TabController _tabController;

//   late List<TextEditingController> observedDensityControllers;
//   late List<TextEditingController> observedTempControllers;
//   late List<TextEditingController> correctedDensityControllers;

//   final TextEditingController receiptQuantityController = TextEditingController();
//   late List<TextEditingController> chamberControllers;
//   final TextEditingController challanDensityController = TextEditingController();

//   final TextEditingController preObservedDensityController = TextEditingController();
//   final TextEditingController preObservedTempController = TextEditingController();
//   final TextEditingController preDensityAt15Controller = TextEditingController();

//   final TextEditingController postObservedDensityController = TextEditingController();
//   final TextEditingController postObservedTempController = TextEditingController();
//   final TextEditingController postDensityAt15Controller = TextEditingController();

//   final TextEditingController remarksController = TextEditingController();

//   final List<String> taboption = ['MS', 'XP 95', 'HSD', 'XG'];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: taboption.length, vsync: this);

//     observedDensityControllers = List.generate(
//       tankCount,
//       (index) => TextEditingController(
//         text: widget.existingData.tankerDetails?[index].observedDensity ?? '',
//       ),
//     );

//     observedTempControllers = List.generate(
//       tankCount,
//       (index) => TextEditingController(
//         text: widget.existingData.tankerDetails?[index].observedTemp ?? '',
//       ),
//     );

//     correctedDensityControllers = List.generate(
//       tankCount,
//       (index) => TextEditingController(
//         text: widget.existingData.tankerDetails?[index].densityAt15DegCel ?? '',
//       ),
//     );

//     receiptQuantityController.text = widget.existingData.receiptDetails?.receiptQuantity ?? '';

//     chamberControllers = [
//       TextEditingController(text: widget.existingData.receiptDetails?.chamber1 ?? ''),
//       TextEditingController(text: widget.existingData.receiptDetails?.chamber2 ?? ''),
//       TextEditingController(text: widget.existingData.receiptDetails?.chamber3 ?? ''),
//       TextEditingController(text: widget.existingData.receiptDetails?.chamber4 ?? ''),
//     ];

//     challanDensityController.text = widget.existingData.receiptDetails?.density15DegCelPerChalan ?? '';

//     preObservedDensityController.text = widget.existingData.preDecantation?.observedDensity ?? '';
//     preObservedTempController.text = widget.existingData.preDecantation?.observedTempreture ?? '';
//     preDensityAt15Controller.text = widget.existingData.preDecantation?.densityAt15DegCel ?? '';

//     postObservedDensityController.text = widget.existingData.postDecantation?.observedDensity ?? '';
//     postObservedTempController.text = widget.existingData.postDecantation?.observedTempreture ?? '';
//     postDensityAt15Controller.text = widget.existingData.postDecantation?.densityAt15DegCel ?? '';

//     remarksController.text = widget.existingData.remark ?? '';

//     if (widget.existingData.image != null && widget.existingData.image is String) {
//       ref.read(selectedImageProvider.notifier).setImage(File(widget.existingData.image));
//     }
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     for (var controller in [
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
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   void navigateToPreview() {
//     if (!validateForm()) return;

//     final updatedData = Data(
//       fuelType: taboption[_tabController.index],
//       tankerDetails: List.generate(tankCount, (i) => TankerDetails(
//         tankName: 'Tank ${i + 1}',
//         observedDensity: observedDensityControllers[i].text,
//         observedTemp: observedTempControllers[i].text,
//         densityAt15DegCel: correctedDensityControllers[i].text,
//       )),
//       receiptDetails: ReceiptDetails(
//         receiptQuantity: receiptQuantityController.text,
//         chamber1: chamberControllers[0].text,
//         chamber2: chamberControllers[1].text,
//         chamber3: chamberControllers[2].text,
//         chamber4: chamberControllers[3].text,
//         density15DegCelPerChalan: challanDensityController.text,
//       ),
//       preDecantation: PreDecantation(
//         observedDensity: preObservedDensityController.text,
//         observedTempreture: preObservedTempController.text,
//         densityAt15DegCel: preDensityAt15Controller.text,
//       ),
//       postDecantation: PostDecantation(
//         observedDensity: postObservedDensityController.text,
//         observedTempreture: postObservedTempController.text,
//         densityAt15DegCel: postDensityAt15Controller.text,
//       ),
//       remark: remarksController.text,
//       image: ref.read(selectedImageProvider)?.path,
//     );

//     // NavUtil.navigateToPushScreen(
//     //   context,
//     //   DensityPreviewPage(data: updatedData),
//     // );
//   }

//   bool validateForm() {
//     for (int i = 0; i < tankCount; i++) {
//       if (observedDensityControllers[i].text.isEmpty ||
//           observedTempControllers[i].text.isEmpty ||
//           correctedDensityControllers[i].text.isEmpty) {
//         Utils.showToast("Fill all Morning Density fields for Tank ${i + 1}");
//         return false;
//       }
//     }

//     if (receiptQuantityController.text.isEmpty ||
//         challanDensityController.text.isEmpty ||
//         chamberControllers.any((c) => c.text.isEmpty)) {
//       Utils.showToast("Fill all Receipt Details");
//       return false;
//     }

//     if (preObservedDensityController.text.isEmpty ||
//         preObservedTempController.text.isEmpty ||
//         preDensityAt15Controller.text.isEmpty) {
//       Utils.showToast("Fill all Pre-Decantation fields");
//       return false;
//     }

//     if (postObservedDensityController.text.isEmpty ||
//         postObservedTempController.text.isEmpty ||
//         postDensityAt15Controller.text.isEmpty) {
//       Utils.showToast("Fill all Post-Decantation fields");
//       return false;
//     }

//     if (ref.read(selectedImageProvider) == null) {
//       Utils.showToast("Please upload the image");
//       return false;
//     }

//     return true;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final selectedImage = ref.watch(selectedImageProvider);

//     return Scaffold(
   
//        appBar: CustomAppBar(
//         title: "Edit Density Registe",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () => NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(8),
//         child: Column(
//           children: [
//             SizedBox(height: Constant.SIZE_05),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     widget.Date ?? "",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_600,
//                       Constant.CONTAINER_SIZE_24,
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: Text(
//                     widget.createdBy ?? "",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_SECONDARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: Constant.CONTAINER_SIZE_10),
//             _buildTabBar(),
//             _buildMorningDensitySection(),
//             _buildReceiptSection(),
//             _buildPreDecantationSection(),
//             _buildPostDecantationSection(),
//             _buildRemarksSection(),
//             const SizedBox(height: 16),
//             _buildImageUpload(selectedImage),
//           ],
//         ),
//       ),
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(16),
//         child: ElevatedButton(
//           onPressed: navigateToPreview,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Constant.GREEN_PRIMARY,
//             padding: const EdgeInsets.all(16),
      
//            shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.SIZE_08),
//                             ),
//           ),
//           child:  Text("Update" , style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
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
//              dividerHeight: 0,
//                           tabAlignment: TabAlignment.start,
                     
//                           isScrollable: true,
//                           indicator: BoxDecoration(
//                             color: Constant.BLACK_SECONDARY,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           indicatorSize: TabBarIndicatorSize.tab,
//                           indicatorPadding: EdgeInsetsDirectional.zero,
//                           labelPadding: EdgeInsets.symmetric(horizontal: 3),
//                           unselectedLabelColor: Constant.BLACK_SECONDARY,
//                           labelColor: Colors.white,
//                           padding: EdgeInsets.zero,
//               // unselectedLabelColor: Constant.BLACK_SECONDARY,
//               tabs: taboption.map((section) {
//                 return SizedBox(
//                   height: Constant.CONTAINER_SIZE_40,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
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
//                       context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(context, observedDensityControllers[index], "Observed Density"),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _buildCustomTextField(context, observedTempControllers[index], "Observed Temp"),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildCustomTextField(context, correctedDensityControllers[index], "Corrected Density"),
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
//         _buildCustomTextField(context, receiptQuantityController, "Receipt Quantity"),
//         const SizedBox(height: 10),
//         Text("Tank truck receipt density at 15 °C",
//             style: AppStyles.customTextStyle(
//                 context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, chamberControllers[0], "Chamber 1")),
//                 SizedBox(width: Constant.SIZE_05,),
//             Expanded(child: _buildCustomTextField(context, chamberControllers[1], "Chamber 2")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, chamberControllers[2], "Chamber 3")),
//                    SizedBox(width: Constant.SIZE_05,),
//             Expanded(child: _buildCustomTextField(context, chamberControllers[3], "Chamber 4")),
//           ],
//         ),
//         Row(
//           children: [
//             Expanded(child: _buildCustomTextField(context, challanDensityController, "15 °C Density (Per Challan)")),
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
//           Expanded(child: _buildCustomTextField(context, preObservedDensityController, "Observed Density")),
//           SizedBox(width: Constant.SIZE_10,),
//           Expanded(child: _buildCustomTextField(context, preObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, preDensityAt15Controller, "Density at 15 °C")),
//           Expanded(child: Container()),
//         ],
//       ),
//     ]);
//   }

//   Widget _buildPostDecantationSection() {
//     return _buildCard("Post-Decantation Density Check", children: [
//       Text("Density at 150C after decantation and dispensing 50 Ltrs" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
//       SizedBox(height: Constant.SIZE_08,),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, postObservedDensityController, "Observed Density")),
//              SizedBox(width: Constant.SIZE_10,),
//           Expanded(child: _buildCustomTextField(context, postObservedTempController, "Observed Temperature")),
//         ],
//       ),
//       Row(
//         children: [
//           Expanded(child: _buildCustomTextField(context, postDensityAt15Controller, "Density at 15 °C")),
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
//           hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400,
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
//           child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Padding(
//               padding: const EdgeInsets.only(bottom: 8.0),
//               child: Text(title,
//                   style: AppStyles.customTextStyle(
//                       context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
//             ),
//             ...children,
//           ]),
//         ),
//       ),
//     );
//   }

//   Widget _buildCustomTextField(BuildContext context, TextEditingController controller, String hintText) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//             SizedBox(height: Constant.SIZE_05,),
//         Text(hintText , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
//         SizedBox(height: Constant.SIZE_05,),
//         TextField(
//           controller: controller,
//           inputFormatters: [FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)],
//           keyboardType: TextInputType.number,
//           decoration: InputDecoration(
//             contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
//             hintText: "Enter Number",
//             hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14) ,
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildImageUpload(File? selectedImage) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text("Upload Image"),
//         const SizedBox(height: 8),
//         DottedBoxCaptureButton(),
//         if (selectedImage != null)
//           Padding(
//             padding: const EdgeInsets.only(top: 8.0),
//             child: Row(
//               children: [
//                 const Icon(Icons.image),
//                 const SizedBox(width: 8),
//                 Expanded(child: Text(selectedImage.path.split('/').last)),
//                 IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: () {
//                     ref.invalidate(selectedImageProvider);
//                   },
//                 )
//               ],
//             ),
//           )
//       ],
//     );
//   }
// }



import 'dart:convert';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/create_density_register.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

import 'package:efuelsoft/model/density_register_detail_model.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:efuelsoft/Screens/admin/density_register_screen/density_preview_screen.dart';
import 'package:intl/intl.dart';

class EditDensityRegisterPage extends ConsumerStatefulWidget {
  final Data existingData;
  String? Date;
  String? createdBy;
  String? selctedTab ;

  EditDensityRegisterPage({Key? key, required this.existingData, required this.Date, required this.createdBy ,required this.selctedTab}) : super(key: key);

  @override
  ConsumerState<EditDensityRegisterPage> createState() => _EditDensityRegisterPageState();
}

class _EditDensityRegisterPageState extends ConsumerState<EditDensityRegisterPage> with SingleTickerProviderStateMixin {
  final int tankCount = 2;
bool isloading =false;
  late TabController _tabController;

  late List<TextEditingController> observedDensityControllers;
  late List<TextEditingController> observedTempControllers;
  late List<TextEditingController> correctedDensityControllers;

  final TextEditingController receiptQuantityController = TextEditingController();
  late List<TextEditingController> chamberControllers;
  final TextEditingController challanDensityController = TextEditingController();

  final TextEditingController preObservedDensityController = TextEditingController();
  final TextEditingController preObservedTempController = TextEditingController();
  final TextEditingController preDensityAt15Controller = TextEditingController();

  final TextEditingController postObservedDensityController = TextEditingController();
  final TextEditingController postObservedTempController = TextEditingController();
  final TextEditingController postDensityAt15Controller = TextEditingController();

  final TextEditingController remarksController = TextEditingController();

  final List<String> taboption = ['MS', 'XP 95', 'HSD', 'XG'];
File ?selectedimg;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: taboption.length, vsync: this, initialIndex: 0);

    observedDensityControllers = List.generate(
      tankCount,
      (index) => TextEditingController(
        text: widget.existingData.tankerDetails?[index].observedDensity ?? '',
      ),
    );

    observedTempControllers = List.generate(
      tankCount,
      (index) => TextEditingController(
        text: widget.existingData.tankerDetails?[index].observedTemp ?? '',
      ),
    );

    correctedDensityControllers = List.generate(
      tankCount,
      (index) => TextEditingController(
        text: widget.existingData.tankerDetails?[index].densityAt15DegCel ?? '',
      ),
    );

    receiptQuantityController.text = widget.existingData.receiptDetails?.receiptQuantity ?? '';

    chamberControllers = [
      TextEditingController(text: widget.existingData.receiptDetails?.chamber1 ?? ''),
      TextEditingController(text: widget.existingData.receiptDetails?.chamber2 ?? ''),
      TextEditingController(text: widget.existingData.receiptDetails?.chamber3 ?? ''),
      TextEditingController(text: widget.existingData.receiptDetails?.chamber4 ?? ''),
    ];

    challanDensityController.text = widget.existingData.receiptDetails?.density15DegCelPerChalan ?? '';

    preObservedDensityController.text = widget.existingData.preDecantation?.observedDensity ?? '';
    preObservedTempController.text = widget.existingData.preDecantation?.observedTempreture ?? '';
    preDensityAt15Controller.text = widget.existingData.preDecantation?.densityAt15DegCel ?? '';

    postObservedDensityController.text = widget.existingData.postDecantation?.observedDensity ?? '';
    postObservedTempController.text = widget.existingData.postDecantation?.observedTempreture ?? '';
    postDensityAt15Controller.text = widget.existingData.postDecantation?.densityAt15DegCel ?? '';

    remarksController.text = widget.existingData.remark ?? '';

    // if (widget.existingData.image != null && widget.existingData.image is String) {
    //   ref.read(selectedImageProvider.notifier).setImage(File(widget.existingData.image));
    // }
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var controller in [
      ...observedDensityControllers,
      ...observedTempControllers,
      ...correctedDensityControllers,
      receiptQuantityController,
      ...chamberControllers,
      challanDensityController,
      preObservedDensityController,
      preObservedTempController,
      preDensityAt15Controller,
      postObservedDensityController,
      postObservedTempController,
      postDensityAt15Controller,
      remarksController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void navigateToPreview() async{
   
    if (!validateForm()) return;
  int? petrolpumpID;
            int? userID;

          
            await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
                .then((petrolpumpId) {
              Utils.printLog(" petrolpumpId   ::: $petrolpumpId");
              setState(() {
                petrolpumpID = petrolpumpId;
                Utils.printLog(" petrolpumpID   ::: $petrolpumpID");
              });
            });
            // Assuming `tankCount` is the number of tanks you have
final tankerDetailsRequests = List.generate(tankCount, (index) {
  return {
    "tankName": widget.existingData.tankerDetails?[index].tankName ?? 'Tank ${index + 1}', // Use a default name if it's not available
    "observedDensity": observedDensityControllers[index].text, // Get the observed density from the controller
    "observedTemp": observedTempControllers[index].text, // Get the observed temperature from the controller
    "densityAt15degCel": correctedDensityControllers[index].text, // Get the corrected density from the controller
  };
});

    final updatedData ={
  "densityDetailsRequest": {
    "date": widget.Date,
"id":widget.existingData.id,
"userId":widget.existingData.userId,
    "fuelType": widget.existingData.fuelType,
    "remark": remarksController.text,
    "petrolpumpId": petrolpumpID
  },
  "tankerDetailsRequests": tankerDetailsRequests,

  "reciptDetailsreq":
   {
    "receiptQuanitity": receiptQuantityController.text,
    "chamber1": chamberControllers[0].text,
    "chamber2": chamberControllers[1].text,
    "chamber3": chamberControllers[2].text,
    "chamber4":chamberControllers[3].text,
    "density15DegCelPerChalan":challanDensityController.text
  },
  "predecantationdensityReq": {
    "observedDensity":preObservedDensityController.text,
    "observedTempreture": preObservedTempController.text,
    "densityAt15DegCel": preDensityAt15Controller.text
  },
  "postDecantationDensityReq": {
    "observedDensity": postDensityAt15Controller.text,
    "observedTempreture": postObservedTempController.text,
    "densityAt15DegCel": postDensityAt15Controller.text
  }
};
    
     final selectedImage = ref.watch(selectedImageProvider);
Utils.printLog("selectedimg  ::: $selectedImage");
  setState(() {
      isloading=true;
    });
       final params = {
                                    'jsonKeyName': "data",
                                    'jsonData':updatedData,
                                    'filekeyname': "multipartFile",
                                    "selectedImage":selectedImage,
                                    'url': NetworkUrl.editDensiity,
                                  };
                                  Utils.printLog("Json Params $params");
try{
                                  final responseData = await ref.read(
                                      createDensityRegister(params).future);

                                  if (responseData != null) {
                                    String? message =
                                        responseData.message?.isNotEmpty == true
                                            ? responseData.message
                                            : null;

                                    Utils.printLog("Final Message: $message");
 setState(() {
      isloading=false;
    });
                                    if (message != null && message.isNotEmpty) {

                                       var params = jsonEncode({
      'partUrl':
          "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
    });

    // final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));

                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        Utils.showToasts(message, context,
                                            ToastGravity.CENTER);

                                            ref.invalidate(getDensityListProvider(params));
NavUtil.navigateToWithReplacement(context, RegisteredDensityList());
                                        // Utils.showToast(message);
                                      });
                                    }
                                   


                                  }
 setState(() {
      isloading=false;
    });
}catch(error){
   setState(() {
      isloading=false;
    });
  Utils.printLog("eroor :$error");
}
  }

  bool validateForm() {
    for (int i = 0; i < tankCount; i++) {
      if (observedDensityControllers[i].text.isEmpty ||
          observedTempControllers[i].text.isEmpty ||
          correctedDensityControllers[i].text.isEmpty) {
        Utils.showToast("Fill all Morning Density fields for Tank ${i + 1}");
        return false;
      }
    }

    if (receiptQuantityController.text.isEmpty ||
        challanDensityController.text.isEmpty ||
        chamberControllers.any((c) => c.text.isEmpty)) {
      Utils.showToast("Fill all Receipt Details");
      return false;
    }

    if (preObservedDensityController.text.isEmpty ||
        preObservedTempController.text.isEmpty ||
        preDensityAt15Controller.text.isEmpty) {
      Utils.showToast("Fill all Pre-Decantation fields");
      return false;
    }

    if (postObservedDensityController.text.isEmpty ||
        postObservedTempController.text.isEmpty ||
        postDensityAt15Controller.text.isEmpty) {
      Utils.showToast("Fill all Post-Decantation fields");
      return false;
    }

    if (ref.read(selectedImageProvider) == null) {
      Utils.showToast("Please upload the image");
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final selectedImage = ref.watch(selectedImageProvider);
setState(() {
  selectedimg=selectedImage;
});
    return Scaffold(
      appBar: CustomAppBar(
        title: "Edit Density Register",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child:isloading ? Center(child: ColorLoader3()) :Column(
          children: [
            SizedBox(height: Constant.SIZE_05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.Date ?? "",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_24,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.createdBy ?? "",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_18,
                  ),
                ),
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_10),
            _buildTabBar(),
            _buildMorningDensitySection(),
            _buildReceiptSection(),
            _buildPreDecantationSection(),
            _buildPostDecantationSection(),
            _buildRemarksSection(),
            const SizedBox(height: 16),
         Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        "Image",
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
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: navigateToPreview,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_08),
            ),
          ),
          child: Text(
            "Update",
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

  Widget _buildTabBar() {
    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TabBar(
              controller: _tabController,
              dividerHeight: 0,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              indicator: BoxDecoration(
                color: Constant.BLACK_SECONDARY,
                borderRadius: BorderRadius.circular(8),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: EdgeInsetsDirectional.zero,
              labelPadding: EdgeInsets.symmetric(horizontal: 3),
              unselectedLabelColor: Constant.BLACK_SECONDARY,
              labelColor: Colors.white,
              padding: EdgeInsets.zero,
              onTap: (index) {},
              tabs: taboption.map((section) {
                return SizedBox(
                  height: Constant.CONTAINER_SIZE_40,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Tab(text: section),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildTabBar() {
  //   return Container(
  //     color: Constant.WHITE_SECONDARY,
  //     child: Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 8.0),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         children: [
  //           TabBar(
  //             controller: _tabController,
  //            dividerHeight: 0,
  //                         tabAlignment: TabAlignment.start,
                     
  //                         isScrollable: true,
  //                         indicator: BoxDecoration(
  //                           color: Constant.BLACK_SECONDARY,
  //                           borderRadius: BorderRadius.circular(8),
  //                         ),
  //                         indicatorSize: TabBarIndicatorSize.tab,
  //                         indicatorPadding: EdgeInsetsDirectional.zero,
  //                         labelPadding: EdgeInsets.symmetric(horizontal: 3),
  //                         unselectedLabelColor: Constant.BLACK_SECONDARY,
  //                         labelColor: Colors.white,
  //                         padding: EdgeInsets.zero,
  //             // unselectedLabelColor: Constant.BLACK_SECONDARY,
  //             tabs: taboption.map((section) {
  //               return SizedBox(
  //                 height: Constant.CONTAINER_SIZE_40,
  //                 child: Container(
  //                   decoration: BoxDecoration(
  //                     border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   child: Padding(
  //                     padding: const EdgeInsets.symmetric(horizontal: 12.0),
  //                     child: Tab(text: section),
  //                   ),
  //                 ),
  //               );
  //             }).toList(),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildMorningDensitySection() {
    return _buildCard(
      "Morning Density Check",
      children: List.generate(tankCount, (index) {
        return Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tank ${index + 1}',
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(context, observedDensityControllers[index], "Observed Density"),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildCustomTextField(context, observedTempControllers[index], "Observed Temp"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildCustomTextField(context, correctedDensityControllers[index], "Corrected Density"),
                  ),
                  Expanded(child: Container()),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildReceiptSection() {
    return _buildCard(
      "Receipt Details",
      children: [
        _buildCustomTextField(context, receiptQuantityController, "Receipt Quantity"),
        const SizedBox(height: 10),
        Text("Tank truck receipt density at 15 °C",
            style: AppStyles.customTextStyle(
                context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
        Row(
          children: [
            Expanded(child: _buildCustomTextField(context, chamberControllers[0], "Chamber 1")),
                SizedBox(width: Constant.SIZE_05,),
            Expanded(child: _buildCustomTextField(context, chamberControllers[1], "Chamber 2")),
          ],
        ),
        Row(
          children: [
            Expanded(child: _buildCustomTextField(context, chamberControllers[2], "Chamber 3")),
                   SizedBox(width: Constant.SIZE_05,),
            Expanded(child: _buildCustomTextField(context, chamberControllers[3], "Chamber 4")),
          ],
        ),
        Row(
          children: [
            Expanded(child: _buildCustomTextField(context, challanDensityController, "15 °C Density (Per Challan)")),
            Expanded(child: Container()),
          ],
        )
      ],
    );
  }

  Widget _buildPreDecantationSection() {
    return _buildCard("Pre-Decantation Density Check", children: [
      Row(
        children: [
          Expanded(child: _buildCustomTextField(context, preObservedDensityController, "Observed Density")),
          SizedBox(width: Constant.SIZE_10,),
          Expanded(child: _buildCustomTextField(context, preObservedTempController, "Observed Temperature")),
        ],
      ),
      Row(
        children: [
          Expanded(child: _buildCustomTextField(context, preDensityAt15Controller, "Density at 15 °C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildPostDecantationSection() {
    return _buildCard("Post-Decantation Density Check", children: [
      Text("Density at 150C after decantation and dispensing 50 Ltrs" , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
      SizedBox(height: Constant.SIZE_08,),
      Row(
        children: [
          Expanded(child: _buildCustomTextField(context, postObservedDensityController, "Observed Density")),
             SizedBox(width: Constant.SIZE_10,),
          Expanded(child: _buildCustomTextField(context, postObservedTempController, "Observed Temperature")),
        ],
      ),
      Row(
        children: [
          Expanded(child: _buildCustomTextField(context, postDensityAt15Controller, "Density at 15 °C")),
          Expanded(child: Container()),
        ],
      ),
    ]);
  }

  Widget _buildRemarksSection() {
    return _buildCard("Remarks", children: [
      TextField(
        controller: remarksController,
        textInputAction: TextInputAction.done,
        maxLines: Constant.MAX_LINE_3,
        maxLength: 500,
        decoration: InputDecoration(
          hintText: StringsUtil.ENTER_TEXT,
          hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    ]);
  }

  Widget _buildCard(String title, {required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        color: Constant.WHITE_PRIMARY,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(title,
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
            ),
            ...children,
          ]),
        ),
      ),
    );
  }

  Widget _buildCustomTextField(BuildContext context, TextEditingController controller, String hintText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
            SizedBox(height: Constant.SIZE_05,),
        Text(hintText , style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),),
        SizedBox(height: Constant.SIZE_05,),
        TextField(
          controller: controller,
          inputFormatters: [FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)],
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "Enter Number",
            hintStyle: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14) ,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }
}
