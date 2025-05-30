import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateFuelsaleData extends ConsumerStatefulWidget {
  const CreateFuelsaleData({super.key});

  @override
  FuelSalescalculationDetailsState createState() =>
      FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState extends ConsumerState<CreateFuelsaleData>
    with TickerProviderStateMixin {
  late TabController _subTabController;
  final List<String> subTabs = [];
  bool isDataLoaded = false;
  bool isNozzle = false;
  List<File> receiptImages = [];
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  final ImagePicker picker = ImagePicker();

  Map<String, dynamic> finalData = {
    'date': '',
    'time': '',
    'nozzles': [],
  };

  int nozzleCount = 1;

  String scannedText = '';
  List<Map<String, String>> parsedResults = [];

  Future<void> captureReceipt() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        // _selectedImage = File(image.path);
        receiptImages.add(File(image.path));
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

      setState(() {});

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
      _dateController.text = finalData['date'];
      _timeController.text = finalData['time'];

      debugPrint("Final Data: $finalData");

      await textRecognizer.close();
    } catch (e) {
      debugPrint("Error processing image: $e");
      Utils.showToast("Error processing receipt image.");
    }
  }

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

  Widget _buildSalesVolume(AsyncValue<dynamic> dispensingUnitListDetails) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Sales Volume Section
          dispensingUnitListDetails.when(
            data: (response) {
              final data = response.data ?? [];

              if (data.isEmpty) {
                setState(() {
                  isNozzle = false;
                });
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      "No nozzle data available.",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                  ),
                );
              }

              if (data.isNotEmpty) {
                setState(() {
                  isNozzle = true;
                });
              }

              return Container(
                color: Constant.WHITE_SECONDARY,
                child: Column(
                  children: [
                    // Image Capture Section (only shown if data is not empty)
                    Container(
                      margin: const EdgeInsets.all(12.0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Image",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w600,
                                    20)),
                          ),
                          const SizedBox(height: 16),
                          DottedBoxCaptureButton(
                            onPressed: captureReceipt,
                            title:
                                'Capture/Upload Dispensing Unit Receipt Copy',
                            buttonText: 'Choose',
                          ),
                          const SizedBox(height: 10),
                          if (receiptImages.isNotEmpty)
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: receiptImages.length,
                              itemBuilder: (context, index) {
                                final imageFile = receiptImages[index];
                                return GestureDetector(
                                  onTap: () async {
                                    if (imageFile != null) {
                                      NavUtil.navigateToPushScreen(
                                        context,
                                        ImagePreviewPage(
                                          imageUrls: [imageFile],
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('Image not available')),
                                      );
                                    }
                                  },
                                  child: Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Constant.WHITE_SECONDARY,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8.0),
                                          child: Icon(Icons.image,
                                              color: Colors.black54),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            imageFile.path.split('/').last,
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
                                            setState(() {
                                              receiptImages.removeAt(index);
                                              // If you want to also remove from finalData['nozzles'], you can do:
                                              // if (finalData['nozzles']
                                              //         .isNotEmpty &&
                                              //     index <
                                              //         finalData['nozzles']
                                              //             .length) {
                                              //   finalData['nozzles']
                                              //       .removeAt(index);
                                              //   nozzleCount =
                                              //       finalData['nozzles']
                                              //               .length +
                                              //           1;
                                              // }
                                            });
                                          },
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),

                    Container(
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      margin: const EdgeInsets.all(12.0),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: CommonTextFieldWidget(
                                header: "Date*",
                                placeholder: "OCR",
                                errorText: null,
                                controller: _dateController,
                                onChanged: (value) => {},
                                isNumberEnable: true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CommonTextFieldWidget(
                                header: "Time",
                                placeholder: "OCR",
                                errorText: null,
                                controller: _timeController,
                                onChanged: (value) => {},
                                isNumberEnable: true,
                                isReadOnly: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Sales Volume Section
                    Container(
                      decoration:
                          AppStyles.listCardContainerDecoration(context),
                      margin: const EdgeInsets.all(12.0),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text("Sales Volume",
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_600,
                                      Constant.CONTAINER_SIZE_20)),
                            ),
                            const SizedBox(height: 10),
                            ...List.generate(data.length, (index) {
                              final item = data[index];
                              final cumVolume =
                                  (finalData['nozzles'].length > index)
                                      ? finalData['nozzles'][index]['cumVolume']
                                          .toString()
                                      : '';
                              return Column(
                                children: [
                                  _buildNozzleSection(
                                    nozzle: item.nozzleNumber?.toString() ?? "",
                                    opening:
                                        item.closingReading?.toString() ?? "",
                                    dispensingUnit:
                                        item.dispensingUnitId.toString() ?? "",
                                    pricePerLiter:
                                        double.tryParse(item.perLiterPrice) ??
                                            0.0,
                                    cumulativeVolume: cumVolume, // pass here
                                  ),
                                  const SizedBox(height: 20),
                                  if (index < data.length - 1) const Divider(),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => Center(child: ColorLoader3()),
            error: (err, _) => Text('Error loading nozzle data: $err'),
          ),
        ],
      ),
    );
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  Widget _buildNozzleSection({
    required String nozzle,
    required String opening,
    required String dispensingUnit,
    required double pricePerLiter,
    required String cumulativeVolume, // new parameter
  }) {
    final openingController = TextEditingController(text: opening);
    final closingController = TextEditingController();
    final volumeController = TextEditingController();
    // final cumulativeController = TextEditingController();
    final cumulativeController = TextEditingController(text: cumulativeVolume);

    final amountController = TextEditingController();

    bool isError = false;

    void calculateVolumeAndAmount(String closingValue) {
      final open = double.tryParse(openingController.text) ?? 0;
      final close = double.tryParse(closingValue) ?? 0;

      if (close < open) {
        isError = true;
        volumeController.text = '';
        amountController.text = '';
      } else {
        isError = false;
        final volume = close - open;
        volumeController.text = volume.toStringAsFixed(2);
        final amount = volume * pricePerLiter;
        amountController.text = amount.toStringAsFixed(2);
      }
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CommonTextFieldWidget(
              header: "Dispensing Unit SNo*",
              placeholder: "Enter Number",
              errorText: null,
              controller: TextEditingController(text: dispensingUnit),
              onChanged: (value) => {},
              isNumberEnable: true,
              isReadOnly: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Nozzle*",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: TextEditingController(text: nozzle),
                    onChanged: (value) => {},
                    isNumberEnable: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Opening Nozzle Reading",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: openingController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
                    isReadOnly: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Closing Nozzle Reading*",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: closingController,
                    onChanged: (value) => {
                      setState(
                        () {
                          calculateVolumeAndAmount(value);
                        },
                      ),
                    },
                    isNumberEnable: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Calculated sales Volume",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: volumeController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
                    isReadOnly: true,
                  ),
                ),
              ],
            ),
            if (isError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "Closing reading must be greater than opening reading",
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Sales Amount",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: amountController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
                    isReadOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Cumulative Volume",
                    placeholder: "Enter Number",
                    errorText: null,
                    controller: cumulativeController,
                    onChanged: (value) => {},
                    isNumberEnable: true,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl': "efuel/salesCalculation/dispensing-units?petrolPumpId=2",
    });

    final dispensingUnitList = ref.watch(getdispensingUnitList(tabParams));

    return dispensingUnitList.when(
      data: (response) {
        if (!isDataLoaded && response.data != null) {
          subTabs.addAll(response.data!);
          _subTabController =
              TabController(length: subTabs.length, vsync: this);
          isDataLoaded = true;
        }

        return Scaffold(
          body: subTabs.isEmpty
              ? Center(
                  child: Text(
                  "No dispensing units found.",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ))
              : Container(
                  color: Constant.WHITE_SECONDARY,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tab Bar
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          dragStartBehavior: DragStartBehavior.start,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TabBar(
                                controller: _subTabController,
                                tabAlignment: TabAlignment.start,
                                isScrollable: true,
                                indicatorColor: Constant.GREEN_PRIMARY,
                                dividerHeight: 0,
                                indicatorWeight: 2.5,
                                labelPadding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                tabs: List.generate(subTabs.length, (index) {
                                  final isSelected =
                                      _subTabController.index == index;
                                  return Tab(
                                    child: Text(
                                      subTabs[index],
                                      style: AppStyles.customTextStyle(
                                        context,
                                        isSelected
                                            ? Constant.GREEN_PRIMARY
                                            : Constant.BLACK_SECONDARY,
                                        Constant.FONT_WEIGHT_500,
                                        14,
                                      ),
                                    ),
                                  );
                                }),
                                onTap: (index) {
                                  setState(() {
                                    _subTabController.index = index;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: Constant.SIZE_05),

                      // Tab View
                      Expanded(
                        child: TabBarView(
                          controller: _subTabController,
                          children: List.generate(subTabs.length, (index) {
                            final selectedDispenseUnit = subTabs[index];
                            final now = DateTime.now();
                            final formattedDate = getFormattedDate(now);
                            print(formattedDate);

                            final params = jsonEncode({
                              'partUrl':
                                  "efuel/salesCalculation/listOfNozzles?petrolpumpId=2&dispensingUnit=$selectedDispenseUnit&date=$formattedDate",
                            });

                            final dispensingUnitListDetails =
                                ref.watch(getdispensingUnitDetail(params));
                            return _buildSalesVolume(dispensingUnitListDetails);
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(
        child: Text(
          "$err",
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
}
