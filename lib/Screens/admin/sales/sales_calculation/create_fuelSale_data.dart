import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateFuelsaleData extends ConsumerStatefulWidget {
  @override
  FuelSalescalculationDetailsState createState() =>
      FuelSalescalculationDetailsState();
}

class FuelSalescalculationDetailsState
    extends ConsumerState<CreateFuelsaleData> with TickerProviderStateMixin {
  late TabController _subTabController;
  final List<String> subTabs = [];
  bool isDataLoaded = false;
  bool isNozzle = false;

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  Widget _buildSalesVolume(AsyncValue<dynamic> dispensingUnitListDetails) {
    final selectedImage = ref.watch(selectedImageProvider);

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
                  padding: EdgeInsets.all(16.0),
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

              return Column(
                children: [
                  // Image Capture Section (only shown if data is not empty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      color: Constant.WHITE_PRIMARY,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: AppStyles.listCardContainerDecoration(context),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text("Image",
                                  style: AppStyles.customTextStyle(context,
                                      Constant.BLACK_PRIMARY, FontWeight.w600, 20)),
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
                                    Expanded(
                                      child: Text(
                                        selectedImage.path.split('/').last,
                                        style: AppStyles.customTextStyle(
                                          context,
                                          Constant.BLACK_PRIMARY,
                                          Constant.FONT_WEIGHT_400,
                                          14,
                                        ),
                                      ),
                                    ),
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
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Sales Volume Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Card(
                      color: Constant.WHITE_PRIMARY,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text("Sales Volume",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_600,
                                        Constant.CONTAINER_SIZE_20)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...data.map<Widget>((item) {
                              return Column(
                                children: [
                                  _buildNozzleSection(
                                    nozzle: item.nozzleNumber?.toString() ?? "",
                                    opening: item.closingReading?.toString() ?? "",
                                    dispensingUnit: item.dispensingUnitId.toString() ?? "",
                                    pricePerLiter: double.tryParse(item.perLiterPrice) ?? 0.0,
                                  ),
                                  const SizedBox(height: 20),
                                  Divider()
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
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
  }) {
    final openingController = TextEditingController(text: opening);
    final closingController = TextEditingController();
    final volumeController = TextEditingController();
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
            _buildTextField("Dispensing Unit SNo*", controller: TextEditingController(text: dispensingUnit), readOnly: true),
            Row(
              children: [
                Expanded(child: _buildTextField("Nozzle*", controller: TextEditingController(text: nozzle))),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField("Opening Nozzle Reading", controller: openingController, readOnly: true)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    "Closing Nozzle Reading*",
                    controller: closingController,
                    onChanged: (value) {
                      setState(() {
                        calculateVolumeAndAmount(value);
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildTextField("Calculated sales Volume", controller: volumeController, readOnly: true)),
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
            const SizedBox(height: 12),
            _buildTextField("Sales Amount", controller: amountController, readOnly: true),
          ],
        );
      },
    );
  }

  Widget _buildTextField(
    String label, {
    TextEditingController? controller,
    bool readOnly = false,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: Constant.SIZE_05),
        Text(label, style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: readOnly ? '' : 'Enter number',
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
          ),
        ),
      ],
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
          _subTabController = TabController(length: subTabs.length, vsync: this);
          isDataLoaded = true;
        }

        return Scaffold(
          body:
           subTabs.isEmpty
              ? const Center(child: Text("No dispensing units found."))
              : Column(
                  children: [
                    // Tab Bar
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          TabBar(
                            controller: _subTabController,
                            tabAlignment: TabAlignment.start,
                            isScrollable: true,
                            indicatorColor: Constant.GREEN_PRIMARY,
                            dividerHeight: 0,
                            indicatorWeight: 2.5,
                            labelPadding: const EdgeInsets.symmetric(horizontal: 10),
                            tabs: List.generate(subTabs.length, (index) {
                              final isSelected = _subTabController.index == index;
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
                    const SizedBox(height: 10),

                    // Tab View
                    Expanded(
                      child: TabBarView(
                        controller: _subTabController,
                        children: List.generate(subTabs.length, (index) {
                          final selectedDispenseUnit = subTabs[index];
                          final now = DateTime.now();
final formattedDate = getFormattedDate(now);
print(formattedDate); // Output: e.g., "14-05-2025"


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
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Continue",
                  style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                      Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
                ),
              ),
            ),
          ),
        );
      },
      loading: () =>  Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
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
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              "Capture/Upload Dispensing Unit Receipt Copy",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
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
      ref
          .read(selectedImageProvider.notifier)
          .setImage(File(croppedImage.path));
    });
  }
}
