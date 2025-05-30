import 'dart:async';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class BarcodeProductScannerScreen extends ConsumerStatefulWidget {
  BarcodeProductScannerScreen({
    super.key,
  });
  @override
  _BarcodeScanScreenState createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState
    extends ConsumerState<BarcodeProductScannerScreen> {
  final ImagePicker picker = ImagePicker();
  File? _selectedImage;

  Map<String, dynamic> finalData = {
    'date': '',
    'time': '',
    'nozzles': [],
  };

  int nozzleCount = 1; // To track nozzle number

  String scannedText = '';
  List<Map<String, String>> parsedResults = [];

  Future<void> captureAndProcessImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
      await processText(image.path);
    } else {
      Utils.showToast("No image captured.");
    }
  }

  Future<void> processText(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer =
          TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      scannedText = recognizedText.text;
      debugPrint("Scanned Text: $scannedText");

      setState(() {}); // Refresh UI

      final lines = scannedText.split('\n');
      String cumVolume = '';

      // === Extract cumVolume manually (non-regex) ===
      for (int i = 0; i < lines.length - 1; i++) {
        final line = lines[i].toLowerCase().replaceAll(' ', '');
        if (_looksLikeCumVolume(line)) {
          String nextLine = lines[i + 1]
              .replaceAll(RegExp(r'[^\d.]'), '') // Only digits and dot
              .replaceAll(' ', '');
          if (!nextLine.contains('.') && nextLine.length > 3) {
            cumVolume =
                '${nextLine.substring(0, nextLine.length - 3)}.${nextLine.substring(nextLine.length - 3)}';
          } else {
            cumVolume = nextLine;
          }
          break;
        }
      }

      // === First image: extract date & time ===
      if (finalData['date'] == '' && finalData['time'] == '') {
        final dateMatch = RegExp(r'\b(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})\b')
            .firstMatch(scannedText);
        final timeMatch =
            RegExp(r'\b(\d{2}:\d{2}:\d{2})\b').firstMatch(scannedText);

        if (dateMatch != null) {
          finalData['date'] =
              '${dateMatch.group(1)}/${dateMatch.group(2)}/${dateMatch.group(3)}';
        }
        if (timeMatch != null) {
          finalData['time'] = timeMatch.group(1)!;
        }
      }

      // Append nozzle entry
      if (cumVolume.isNotEmpty) {
        finalData['nozzles'].add({
          'noz': nozzleCount,
          'cumVolume': double.tryParse(cumVolume) ?? 0.0,
        });
        nozzleCount++;
      }

      parsedResults = [
        {
          'date': finalData['date'],
          'time': finalData['time'],
          'cumVolume': cumVolume,
        }
      ];

      debugPrint("Final Data: $finalData");

      await textRecognizer.close();
    } catch (e) {
      debugPrint("Error processing image: $e");
      Utils.showToast("Error processing receipt image.");
    }
  }

  // Future<void> processText(String imagePath) async {
  //   try {
  //     final inputImage = InputImage.fromFilePath(imagePath);
  //     final textRecognizer =
  //         TextRecognizer(script: TextRecognitionScript.latin);
  //     final RecognizedText recognizedText =
  //         await textRecognizer.processImage(inputImage);

  //     scannedText = recognizedText.text;
  //     debugPrint("Scanned Text: $scannedText");

  //     setState(() {}); // refresh UI

  //     // Extract date
  //     final dateMatch = RegExp(r'\b(\d{2})\s*/\s*(\d{2})\s*/\s*(\d{4})\b')
  //         .firstMatch(scannedText);
  //     final timeMatch =
  //         RegExp(r'\b(\d{2}:\d{2}:\d{2})\b').firstMatch(scannedText);

  //     // === Extract cumVolume manually (no regex) ===
  //     String cumVolume = '';
  //     final lines = scannedText.split('\n');

  //     for (int i = 0; i < lines.length - 1; i++) {
  //       final line = lines[i].toLowerCase().replaceAll(' ', '');

  //       // Check for a line that "looks like" CumVolume
  //       if (_looksLikeCumVolume(line)) {
  //         String nextLine = lines[i + 1]
  //             .replaceAll(RegExp(r'[^\d.]'), '') // Keep only numbers and dot
  //             .replaceAll(' ', '');

  //         // Add decimal if not present
  //         if (!nextLine.contains('.') && nextLine.length > 3) {
  //           cumVolume =
  //               '${nextLine.substring(0, nextLine.length - 3)}.${nextLine.substring(nextLine.length - 3)}';
  //         } else {
  //           cumVolume = nextLine;
  //         }
  //         break;
  //       }
  //     }

  //     final String extractedDate = dateMatch != null
  //         ? '${dateMatch.group(1)}/${dateMatch.group(2)}/${dateMatch.group(3)}'
  //         : '';

  //     final extractedData = {
  //       'date': extractedDate,
  //       'time': timeMatch?.group(1) ?? '',
  //       'cumVolume': cumVolume,
  //     };

  //     debugPrint("Extracted: $extractedData");
  //     parsedResults = [extractedData];

  //     await textRecognizer.close();
  //   } catch (e) {
  //     debugPrint("Error processing image: $e");
  //     Utils.showToast("Error processing receipt image.");
  //   }
  // }

// === Helper to detect CumVolume-like lines ===
  bool _looksLikeCumVolume(String text) {
    const target = 'cumvolume';
    int mismatches = 0;

    // If too short or too long, ignore
    if (text.length < 6 || text.length > 12) return false;

    for (int i = 0; i < target.length && i < text.length; i++) {
      if (text[i] != target[i]) mismatches++;
    }

    // Allow up to 3 character mismatches
    return mismatches <= 3;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: const Text('Scanner', style: TextStyle(color: Colors.black)),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios,
                color: Constant.BLACK_SECONDARY),
            onPressed: () {
              // Handle back navigation
            },
          ),
        ),
        backgroundColor: Constant.WHITE_SECONDARY,
        body: Stack(
          children: [
            Container(
              color: Constant.WHITE_PRIMARY,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: Constant.CONTAINER_SIZE_20),
                    GestureDetector(
                      onTap: () {
                        // Optional extra tap behavior
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: DottedBorder(
                          color: Constant.GREEN_PRIMARY,
                          strokeWidth: 1,
                          dashPattern: [Constant.SIZE_05, Constant.SIZE_05],
                          borderType: BorderType.RRect,
                          radius: Radius.circular(12),
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.qr_code_scanner,
                                    size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                TextButton(
                                  onPressed: captureAndProcessImage,
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.grey.shade200,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20.0),
                                    ),
                                  ),
                                  child: Text("Tap to Scan Receipt",
                                      style: TextStyle(color: Colors.green)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: Constant.CONTAINER_SIZE_60),
                    Container(
                      width: double.infinity,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Text(
                                    "Scan Receipt Details",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // ✅ Show scanned text if available

                                // if (parsedResults.isNotEmpty)
                                //   Padding(
                                //     padding: const EdgeInsets.all(8.0),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children:
                                //           parsedResults[0].entries.map((entry) {
                                //         return Text(
                                //             '${entry.key}: ${entry.value}',
                                //             style:
                                //                 const TextStyle(fontSize: 16));
                                //       }).toList(),
                                //     ),
                                //   ),

                                if (finalData['date'] != '' ||
                                    finalData['nozzles'].isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Date: ${finalData['date']}',
                                            style: TextStyle(fontSize: 16)),
                                        Text('Time: ${finalData['time']}',
                                            style: TextStyle(fontSize: 16)),
                                        SizedBox(height: 10),
                                        Text('Nozzle Readings:',
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold)),
                                        ...List.generate(
                                            finalData['nozzles'].length,
                                            (index) {
                                          final nozzle =
                                              finalData['nozzles'][index];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0),
                                            child: Text(
                                              'Nozzle ${nozzle['noz']}: ${nozzle['cumVolume']}',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
