import 'dart:convert';

import 'package:efuelsoft/Screens/admin/daily_compalince/add_complains_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class ViewComplianceScreen extends ConsumerStatefulWidget {
  const ViewComplianceScreen({super.key, required this.date});
  final String date;

  @override
  ConsumerState<ViewComplianceScreen> createState() =>
      _ViewComplianceScreenState();
}

class _ViewComplianceScreenState extends ConsumerState<ViewComplianceScreen> {
  @override
  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'date': widget.date,
      'petrolPumpId':"2",
      'partUrl': NetworkUrl.viewComplainesUrl,
    });

    Utils.printLog("Params : $params");

    final complainesData = ref.watch(viewComplainesProvider(params));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Compliance Photos",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            NavUtil.onBackPressed(context);
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
            onPressed: () {
              complainesData.whenOrNull(data: (data) {
                if (data?.complianceList != null) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    barrierColor: Colors.black54,
                    builder: (context) => FuelInputDialog(
                      fuelType: 'Ravi',
                      child: AddComplainsBottomSheet(
                          header: "Edit Toilet Maintenance Record",
                          data: data.complianceList,
                          isEdit: true),
                    ),
                  );
                }
              });
            },
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: complainesData.when(
          data: (data) {
            final compliance = data.complianceList;

            if (compliance == null) {
              return const Center(child: Text("No compliance data available"));
            }

            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: ListView(
                children: [
                  Text(
                    compliance.date ?? "No Date",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if ((compliance.dailySalesReport?.isNotEmpty ?? false))
                    buildSection(
                        'Daily Sales Report',
                        compliance.dailySalesReport!.first.fileName ??
                            'No file',
                        compliance.dailySalesReport!.first.image ?? ""),
                  const SizedBox(height: 16),
                  if ((compliance.densityRegister?.isNotEmpty ?? false))
                    buildSection(
                        'Density Register',
                        compliance.densityRegister!.first.fileName ?? 'No file',
                        compliance.densityRegister!.first.image ?? ""),
                  const SizedBox(height: 16),
                  if (compliance.toiletMaintannce != null)
                    buildSection(
                        'Toilet Maintenance Record',
                        compliance.toiletMaintannce!.fileName ?? 'No file',
                        compliance.toiletMaintannce!.image ?? ""),
                ],
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (error, stackTrace) => Center(
            child: Text(
              "Error loading data",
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
    );
  }

  Widget buildSection(String title, String imageName, String filePath) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                context,
                ImagePreviewPage(
                  imageUrls: [filePath],
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.image, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      imageName,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w400,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
