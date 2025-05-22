// import 'dart:async';
// import 'dart:io';

// import 'package:dotted_border/dotted_border.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// import 'package:image_picker/image_picker.dart';

// class BarcodeProductScannerScreen extends ConsumerStatefulWidget {
//   BarcodeProductScannerScreen({
//     super.key,
//   });
//   @override
//   _BarcodeScanScreenState createState() => _BarcodeScanScreenState();
// }

// class _BarcodeScanScreenState extends ConsumerState<BarcodeProductScannerScreen> {
//   final ImagePicker picker = ImagePicker();
//   File? _selectedImage;

//   String scannedText = '';
//   List<Map<String, String>> parsedResults = [];

//   Future<void> captureAndProcessImage() async {
//     final XFile? image = await picker.pickImage(source: ImageSource.camera);

//     if (image != null) {
//       setState(() {
//         _selectedImage = File(image.path);
//       });
//       await processText(image.path);
//     } else {
//       Utils.showToast("No image captured.");
//     }
//   }

//   Future<void> processText(String imagePath) async {
//     try {
//       final inputImage = InputImage.fromFilePath(imagePath);
//       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
//       final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

//       // ✅ Assign directly to class-level variable
//       scannedText = recognizedText.text;
//       debugPrint("Scanned Text: $scannedText");

//       setState(() {}); // Update UI to show scannedText

//       // (Optional) You may keep the parsing logic if needed later
//       final nozzleBlocks = scannedText.split(RegExp(r"Nozzle\s+No\d"));
//       final matches = RegExp(r"Nozzle\s+No(\d)").allMatches(scannedText);
//       final nozzleNumbers = matches.map((m) => m.group(1)!).toList();

//       parsedResults.clear();

//       for (int i = 1; i < nozzleBlocks.length; i++) {
//         final block = nozzleBlocks[i];
//         final nozzleNumber = nozzleNumbers[i - 1];

//         final shift1Sale = RegExp(r'Shif1Sale[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';
//         final shift1Vol = RegExp(r'Shif1Vol[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';
//         final cumVol = RegExp(r'CumVolume[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';
//         final cumSale = RegExp(r'CumSale[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';

//         parsedResults.add({
//           'Nozzle': nozzleNumber,
//           'Shift1Sale': shift1Sale,
//           'Shift1Vol': shift1Vol,
//           'CumVolume': cumVol,
//           'CumSale': cumSale,
//         });
//       }

//       await textRecognizer.close();
//     } catch (e) {
//       debugPrint(" Error processing image: $e");
//       Utils.showToast("Error processing receipt image.");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async => false,
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: AppBar(
//           title: const Text('Scanner', style: TextStyle(color: Colors.black)),
//           centerTitle: true,
//           backgroundColor: Colors.white,
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios, color: Constant.BLACK_SECONDARY),
//             onPressed: () {
//               // Handle back navigation
//             },
//           ),
//         ),
//         backgroundColor: Constant.WHITE_SECONDARY,
//         body: Stack(
//           children: [
//             Container(
//               color: Constant.WHITE_PRIMARY,
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     SizedBox(height: Constant.CONTAINER_SIZE_20),
//                     GestureDetector(
//                       onTap: () {
//                         // Optional extra tap behavior
//                       },
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                         child: DottedBorder(
//                           color: Constant.GREEN_PRIMARY,
//                           strokeWidth: 1,
//                           dashPattern: [Constant.SIZE_05, Constant.SIZE_05],
//                           borderType: BorderType.RRect,
//                           radius: Radius.circular(12),
//                           child: Container(
//                             width: double.infinity,
//                             height: 200,
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.qr_code_scanner, size: 50, color: Colors.grey),
//                                 SizedBox(height: 8),
//                                 TextButton(
//                                   onPressed: captureAndProcessImage,
//                                   style: TextButton.styleFrom(
//                                     backgroundColor: Colors.grey.shade200,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(20.0),
//                                     ),
//                                   ),
//                                   child: Text("Tap to Scan Receipt", style: TextStyle(color: Colors.green)),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: Constant.CONTAINER_SIZE_60),
//                     Container(
//                       width: double.infinity,
//                       child: Column(
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.all(16.0),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Center(
//                                   child: Text(
//                                     "Scan Receipt Details",
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_20,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 // ✅ Show scanned text if available
//                                 if (scannedText.isNotEmpty)
//                                   Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Text(
//                                       scannedText,
//                                       style: const TextStyle(fontSize: 16, color: Colors.black),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// // class _BarcodeScanScreenState
// //     extends ConsumerState<BarcodeProductScannerScreen> {
// //   final ImagePicker picker = ImagePicker();
// //   File? _selectedImage;

// //   Future<void> captureAndProcessImage() async {
// //     final XFile? image = await picker.pickImage(source: ImageSource.camera);

// //     if (image != null) {
// //       setState(() {
// //         _selectedImage = File(image.path);
// //       });
// //       await processText(image.path);
// //     } else {
// //       Utils.showToast("No image captured.");
// //     }
// //   }


// //   @override
// //   Widget build(BuildContext context) {
// //     return WillPopScope(
// //       onWillPop: () async {
// //         return false;
// //       },
// //       child: Scaffold(
// //         resizeToAvoidBottomInset: false,
// //         appBar: AppBar(
// //           title: const Text('Scanner', style: TextStyle(color: Colors.black)),
// //           centerTitle: true,
// //           backgroundColor: Colors.white,
// //           elevation: 0,
// //           automaticallyImplyLeading: false,
// //           leading: IconButton(
// //             icon: Icon(
// //               Icons.arrow_back_ios,
// //               color: Constant.BLACK_SECONDARY,
// //             ),
// //             onPressed: () {
// //             },
// //           ),
// //         ),
// //         backgroundColor: Constant.WHITE_SECONDARY,
// //         body: Stack(
// //           children: [
// //             Container(
// //               color: Constant.WHITE_PRIMARY,
// //               child: SingleChildScrollView(
// //                 child: Column(
// //                   children: [
// //                     SizedBox(
// //                       height: Constant.CONTAINER_SIZE_20,
// //                     ),
// //                     GestureDetector(
// //                       onTap: () {
// //                         // scanBarcode logic
// //                       },
// //                       child: Padding(
// //                         padding: const EdgeInsets.symmetric(horizontal: 16.0),
// //                         child: DottedBorder(
// //                           color: Constant.GREEN_PRIMARY,
// //                           strokeWidth: 1,
// //                           dashPattern: [Constant.SIZE_05, Constant.SIZE_05],
// //                           borderType: BorderType.RRect,
// //                           radius: Radius.circular(12),
// //                           child: Container(
// //                             width: double.infinity,
// //                             height: 200,
// //                             child: Column(
// //                               mainAxisAlignment: MainAxisAlignment.center,
// //                               children: [
// //                                 Icon(Icons.qr_code_scanner,
// //                                     size: 50, color: Colors.grey),
// //                                 SizedBox(height: 8),
// //                                 TextButton(
// //                                   onPressed: captureAndProcessImage,
// //                                   style: TextButton.styleFrom(
// //                                     backgroundColor: Colors.grey.shade200,
// //                                     shape: RoundedRectangleBorder(
// //                                         borderRadius:
// //                                             BorderRadius.circular(20.0)),
// //                                   ),
// //                                   child: Text("Tap to Scan Receipt",
// //                                       style: TextStyle(color: Colors.green)),
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(height: Constant.CONTAINER_SIZE_60),
// //                     Container(
// //                       width: double.infinity,
                     
// //                       child: Column(
// //                         children: [
// //                           Padding(
// //                             padding: const EdgeInsets.all(16.0),
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 // Header Title
// //                                 Center(
// //                                   child: Text(
// //                                     "Scan Receipt Details",
// //                                     style: AppStyles.customTextStyle(
// //                                       context,
// //                                       Constant.BLACK_PRIMARY,
// //                                       Constant.FONT_WEIGHT_500,
// //                                       Constant.CONTAINER_SIZE_20,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 const SizedBox(height: 20),
                               

// //                                 if (scannedText.isNotEmpty)
// //                                   Padding(
// //                                     padding: const EdgeInsets.all(16.0),
// //                                     child: Text(
// //                                       scannedText,
// //                                       style: const TextStyle(
// //                                           fontSize: 16, color: Colors.black),
// //                                     ),
// //                                   ),
// //                               ],
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   String scannedText = '';
// //   List<Map<String, String>> parsedResults = [];

// //   Future<void> processText(String imagePath) async {
// //     try {
// //       final inputImage = InputImage.fromFilePath(imagePath);
// //       final textRecognizer =
// //           TextRecognizer(script: TextRecognitionScript.latin);
// //       final RecognizedText recognizedText =
// //           await textRecognizer.processImage(inputImage);
// //       String scannedText = recognizedText.text;

// //       final String result = recognizedText.text;
// //       scannedText = result;
// //       debugPrint("Scanned Text: $scannedText");
// //       setState(() {});
 
// //       final nozzleBlocks = scannedText.split(RegExp(r"Nozzle\s+No\d"));

// //       final matches = RegExp(r"Nozzle\s+No(\d)").allMatches(scannedText);
// //       final nozzleNumbers = matches.map((m) => m.group(1)!).toList();

// //       parsedResults.clear(); // Clear before storing new results

// //       for (int i = 1; i < nozzleBlocks.length; i++) {
// //         final block = nozzleBlocks[i];
// //         final nozzleNumber = nozzleNumbers[i - 1];

// //         final shift1Sale =
// //             RegExp(r'Shif1Sale[:\s]+([\d.]+)').firstMatch(block)?.group(1) ??
// //                 '';
// //         final shift1Vol =
// //             RegExp(r'Shif1Vol[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';
// //         final cumVol =
// //             RegExp(r'CumVolume[:\s]+([\d.]+)').firstMatch(block)?.group(1) ??
// //                 '';
// //         final cumSale =
// //             RegExp(r'CumSale[:\s]+([\d.]+)').firstMatch(block)?.group(1) ?? '';

// //         parsedResults.add({
// //           'Nozzle': nozzleNumber,
// //           'Shift1Sale': shift1Sale,
// //           'Shift1Vol': shift1Vol,
// //           'CumVolume': cumVol,
// //           'CumSale': cumSale,
// //         });
// //       }

// //       setState(() {}); // Refresh UI
// //       await textRecognizer.close();
// //     } catch (e) {
// //       debugPrint("❌ Error processing image: $e");
// //       Utils.showToast("Error processing receipt image.");
// //     }
// //   } 
// // }
