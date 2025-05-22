import 'dart:convert';
import 'dart:typed_data';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/dispensing_unit_home.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/Screens/admin/dispensing_unit/add_despensing_unit.dart';
import 'package:efuelsoft/model/despensing_unit_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';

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
  List<bool> isExpandedList = [];

  @override
  void initState() {
    super.initState();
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
    final units = ref.watch(getDespensingUnitListProvider(""));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Dispensing Unit",
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            children: [
              Expanded(
                child: units.when(
                  data: ((data) {
                    final dispensingUnit = data.dispensingUnit;

                    if (dispensingUnit == null || dispensingUnit.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Center(
                                child: SvgPicture.asset(
                                    ImageAndSvgUtils.PETROL_PUMP),
                              ),
                              SizedBox(height: Constant.CONTAINER_SIZE_30),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Constant.CONTAINER_SIZE_20),
                                child: Text(
                                  "Please enter the Serial Number of the dispensing unit to proceed.",
                                  textAlign: TextAlign.center,
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_SECONDARY,
                                      FontWeight.w400,
                                      Constant.CONTAINER_SIZE_16),
                                ),
                              ),
                              SizedBox(height: Constant.CONTAINER_SIZE_30),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Constant.CONTAINER_SIZE_20),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      NavUtil.navigateToPushScreen(
                                          context,
                                          DispensingUnitFormScreen(
                                              isEdit: false));
                                    },
                                    style: AppStyles.alertBoxButtonStyle(),
                                    icon: const Icon(
                                      Icons.add,
                                      color: Constant.WHITE_PRIMARY,
                                    ),
                                    label: Text(
                                      "Add Dispensing Unit SNo",
                                      style: AppStyles.customTextStyle(
                                          context,
                                          Constant.WHITE_PRIMARY,
                                          FontWeight.w500,
                                          Constant.CONTAINER_SIZE_16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return StatefulBuilder(
                      builder: (context, setState) {
                        final Set<int> expandedIndices = {};

                        return ListView.builder(
                          itemCount: data.dispensingUnit!.length,
                          itemBuilder: (context, index) {
                            final unit = data.dispensingUnit![index];
                            final imageBytes = decodeBase64Image(
                                unit.dispensingUnitImage ?? "");
                            final List<NozzleResponses> nozzles =
                                unit.nozzleResponses ?? [];
                            final isExpanded = expandedIndices.contains(index);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: AppStyles.listCardContainerDecoration(
                                  context),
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
                                tilePadding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                childrenPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                title: Text(
                                  unit.unitSerialNo ?? "",
                                  style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w500,
                                    Constant.CONTAINER_SIZE_18,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        NavUtil.navigateToPushScreen(
                                          context,
                                          DispensingUnitFormScreen(
                                              isEdit: true,
                                              despensingUnit: unit),
                                        );
                                      },
                                      icon: SvgPicture.asset(
                                          ImageAndSvgUtils.EDIT_SVG),
                                      color: Constant.BLACK_PRIMARY,
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(isExpanded
                                        ? Icons.expand_less
                                        : Icons.expand_more),
                                  ],
                                ),
                                children: [
                                  for (var nozzle in nozzles) ...[
                                    _buildNozzleRow(
                                      "Nozzle ${nozzle.nozzleNumber}",
                                      nozzle.fuelType!,
                                    ),
                                    const Divider(),
                                  ],
                                  const SizedBox(height: 8),
                                  if (imageBytes != null)
                                    GestureDetector(
                                      onTap: () {
                                        showImagePopup(context, imageBytes);
                                      },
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
                  }),
                  loading: () => Center(child: ColorLoader3()),
                  error: (err, stack) => Center(
                    child: Text(
                      "$err",
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.isFirstTime)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                        child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: Constant.SIZE_08),
                        child: ElevatedButton(
                          onPressed: () async {
                            await Utils.showCustomDialogueBox(
                                context: context,
                                title: "Confirm Dispensing Unit Details",
                                message:
                                    "Please confirm that the dispensing unit and fuel type details are accurate before exploring the home page. Do you wish to proceed",
                                onConfirm: () {
                                  NavUtil.navigateToWithReplacement(
                                      context, DashboardScreen());
                                });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff06883E),
                            foregroundColor: Constant.WHITE_PRIMARY,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  Constant.CONTAINER_SIZE_10),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_10,
                            ),
                          ),
                          child: Text(
                            'Explore',
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                        ),
                      ),
                    )),
                  ],
                ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      floatingActionButton: units.maybeWhen(
        data: (data) {
          final dispensingUnit = data.dispensingUnit;
          if (dispensingUnit == null || dispensingUnit.isEmpty) {
            return Container();
          }
          return Padding(
            padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_80),
            child: FloatingActionButton(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              onPressed: () {
                NavUtil.navigateToPushScreen(
                    context, DispensingUnitFormScreen(isEdit: false));
              },
              shape: const CircleBorder(),
              child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }

  /**
   * This method is used to show  profile image , 
   * */

  void showImagePopup(BuildContext context, Uint8List base64Image) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 300,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0, left: 8),
                            child: Text(
                              "",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: base64Image != null
                                  ? Image.memory(
                                      base64Image,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: Icon(
                                              Icons.broken_image,
                                              color: Colors.grey,
                                              size: 50,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Image.asset(
                                      'assets/no_image.jpg',
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Close button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.close, size: 30),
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

  Widget _buildNozzleRow(String nozzle, String fuelType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              nozzle,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w400, Constant.CONTAINER_SIZE_14),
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
              fuelType,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
