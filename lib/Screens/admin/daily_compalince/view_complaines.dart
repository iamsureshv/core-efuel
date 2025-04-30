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
              showImagePopup(context, filePath);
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

/**
   * This method is used to show  profile image , 
   * */
void showImagePopup(BuildContext context, var profile) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: Constant.CONATAINER_SIZE_400,
              color: Constant.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(
                              left: Constant.CONTAINER_SIZE_20,
                              top: Constant.CONTAINER_SIZE_40,
                              bottom: Constant.CONTAINER_SIZE_20,
                              right: Constant.CONTAINER_SIZE_20),
                          child: Container(
                            height: double.infinity,
                            width: double.infinity,
                            child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(Constant.SIZE_10),
                                child: (profile != null && profile.isNotEmpty)
                                    ? Image.memory(
                                        base64Decode(profile),
                                        fit: BoxFit.cover,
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
                                        ImageAndSvgUtils.NO_IMAGE_JPG,
                                        fit: BoxFit.cover,
                                      )),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: Constant.SIZE_07,
              right: Constant.SIZE_05,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      );
    },
  );
}
//   Widget build(BuildContext context) {
//     var params = jsonEncode(
//         {'date': widget.date, 'partUrl': NetworkUrl.viewComplainesUrl});
//     Utils.printLog("Params : $params");
//     final complainesData = ref.watch(viewComplainesProvider(params));

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: const Icon(Icons.arrow_back, color: Colors.black),
//         title: const Text(
//           'Compliance Photos',
//           style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
//         ),
//         actions: [
//           GestureDetector(
//             onTap: () {
//               complainesData.whenOrNull(data: (data) {
//                 if (data != null) {
//                   showDialog(
//                     context: context,
//                     barrierDismissible: false,
//                     barrierColor: Colors.black54,
//                     builder: (context) => FuelInputDialog(
//                       fuelType: 'Ravi',
//                       child: AddComplainsBottomSheet(
//                           header: 'filename', isEdit: true),
//                     ),
//                   );
//                 }
//               });
//             },
//             child: const Padding(
//               padding: EdgeInsets.only(right: 16),
//               child: Icon(Icons.edit, color: Color(0xFF0B9444)),
//             ),
//           )
//         ],
//       ),
//       body: complainesData.when(
//         data: (data) {
//           return Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: ListView(
//               children: [
//                 Text(
//                   data.complianceList!.date ?? "",
//                   style: const TextStyle(
//                       fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 20),
//                 buildSection('Daily Sales Report',
//                     data.complianceList!.dailySalesReport!.first.fileName!),
//                 const SizedBox(height: 16),
//                 buildSection('Density Register',
//                     data.complianceList!.densityRegister!.first.fileName!),
//                 const SizedBox(height: 16),
//                 buildSection('Toilet Maintenance Record',
//                     data.complianceList!.toiletMaintannce!.fileName!),
//               ],
//             ),
//           );
//         },
//         loading: () => Center(child: ColorLoader3()),
//         error: (error, stackTrace) => Center(
//           child: Text(
//             "Error loading data",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildSection(String title, String imageName) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF1F1F1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.image, size: 24),
//                 const SizedBox(width: 8),
//                 Text(
//                   imageName,
//                   style: const TextStyle(fontSize: 14),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
