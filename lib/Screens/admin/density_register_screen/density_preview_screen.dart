// // density_preview_page.dart

// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';

// class DensityPreviewPage extends StatelessWidget {
//   final Map<String, dynamic> data;

//   const DensityPreviewPage({Key? key, required this.data}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     List<dynamic> morningDensity = data['MorningDensity'] ?? [];

//     return Scaffold(
//       appBar: AppBar(title: Text("Preview Density Register")),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           Text("Morning Density Check", style: Theme.of(context).textTheme.titleMedium),
//           ...morningDensity.map((e) => Card(
//                 child: ListTile(
//                   title: Text("Tank ${e['Tank']}"),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text("Observed Density: ${e['ObservedDensity']}"),
//                       Text("Observed Temp: ${e['ObservedTemp']}"),
//                       Text("Corrected Density: ${e['CorrectedDensity']}"),
//                     ],
//                   ),
//                 ),
//               )),
//           Divider(),

//           Text("Receipt Quantity: ${data['ReceiptQuantity']}"),
//           ...List.generate((data['Chambers'] ?? []).length, (i) {
//             return Text("Chamber ${i + 1}: ${data['Chambers'][i]}");
//           }),
//           Text("15°C Challan Density: ${data['ChallanDensity']}"),

//           Divider(),
//           Text("Pre-Decantation"),
//           Text("Observed Density: ${data['PreDecantation']['ObservedDensity']}"),
//           Text("Observed Temp: ${data['PreDecantation']['ObservedTemp']}"),
//           Text("15°C Density: ${data['PreDecantation']['Density15C']}"),

//           Divider(),
//           Text("Post-Decantation"),
//           Text("Observed Density: ${data['PostDecantation']['ObservedDensity']}"),
//           Text("Observed Temp: ${data['PostDecantation']['ObservedTemp']}"),
//           Text("15°C Density: ${data['PostDecantation']['Density15C']}"),

//           Divider(),
//           Text("Remarks: ${data['Remarks']}"),
//         ],
//       ),
//     );
//   }
// }

// class DensityPreviewPage extends ConsumerWidget {
//   final Map<String, dynamic> data;

//   const DensityPreviewPage({Key? key, required this.data}) : super(key: key);

//   @override
//   Widget build(BuildContext context , WidgetRef ref ) {
//     List<dynamic> morningDensity = data['morningDensity'] ?? [];

//     return Scaffold(
//       appBar: CustomAppBar(title: "Preview ",
//       backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () => NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
// SizedBox(
//   width: double.infinity,
//   child: Card(
//     color: Constant.WHITE_PRIMARY,
//     child: Column(
//       children: [
//    Text("Morning Density Check", style: Theme.of(context).textTheme.titleMedium),
//             ...morningDensity.map((e) {
//               if (e == null) return SizedBox(); // Extra safety
//               return ListTile(
//                 title: Text("Tank"),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text("Observed Density: ${e['observedDensity'] ?? '-'}"),
//                     Text("Observed Temp: ${e['observedTemp'] ?? '-'}"),
//                     Text("Corrected Density: ${e['correctedDensity'] ?? '-'}"),
//                   ],
//                 ),
//               );
//             }),
//       ],
//     ),
//   ),
// ),

//           Divider(),

//           Text("Receipt Quantity: ${data['receiptQuantity'] ?? '-'}"),
//           ...List.generate((data['chambers'] ?? []).length, (i) {
//             return Text("Chamber ${i + 1}: ${data['chambers'][i] ?? '-'}");
//           }),
//           Text("15°C Challan Density: ${data['challanDensity'] ?? '-'}"),

//           Divider(),
//           Text("Pre-Decantation"),
//           Text("Observed Density: ${data['preDecantation']?['observedDensity'] ?? '-'}"),
//           Text("Observed Temp: ${data['preDecantation']?['observedTemp'] ?? '-'}"),
//           Text("15°C Density: ${data['preDecantation']?['densityAt15'] ?? '-'}"),

//           Divider(),
//           Text("Post-Decantation"),
//           Text("Observed Density: ${data['postDecantation']?['observedDensity'] ?? '-'}"),
//           Text("Observed Temp: ${data['postDecantation']?['observedTemp'] ?? '-'}"),
//           Text("15°C Density: ${data['postDecantation']?['densityAt15'] ?? '-'}"),

//           Divider(),
//           Text("Remarks: ${data['remarks'] ?? '-'}"),
//         ],
//       ),
//     );
//   }
// }

// class DensityPreviewPage extends ConsumerWidget {
//   final Map<String, dynamic> data;

//   const DensityPreviewPage({Key? key, required this.data}) : super(key: key);

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     List<dynamic> morningDensity = data['morningDensity'] ?? [];

//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Preview",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () => NavUtil.onBackPressed(context),
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           _buildSectionCard(
//             context,
//             title: "Morning Density Check",
//             child: Column(
//               children: List.generate(morningDensity.length, (index) {
//                 var e = morningDensity[index];
//                 if (e == null) return const SizedBox();
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text("Tank ${index + 1}", style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
//                       const SizedBox(height: 4),
//                       _buildRow("Observed Density", e['observedDensity'], context),
//                       _buildRow("Observed Temperature", e['observedTemp'], context),
//                       _buildRow("Density at 15°C", e['correctedDensity'], context),
//                       const Divider(),
//                     ],
//                   ),
//                 );
//               }),
//             ),
//           ),

//           const SizedBox(height: 16),
//           _buildSectionCard(
//             context,
//             title: "Receipt Details",
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildRow("Receipt Quantity", data['receiptQuantity'], context),
//                 const SizedBox(height: 8),
//                 Text("Tank truck receipt density at 15°C", style: Theme.of(context).textTheme.bodyMedium),
//                 ...List.generate((data['chambers'] ?? []).length, (i) {
//                   return _buildRow("Chamber ${i + 1}", data['chambers'][i], context);
//                 }),
//                 const SizedBox(height: 8),
//                 _buildRow("Challan Density at 15°C", data['challanDensity'], context),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),
//           _buildSectionCard(
//             context,
//             title: "Pre-Decantation",
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildRow("Observed Density", data['preDecantation']?['observedDensity'], context),
//                 _buildRow("Observed Temp", data['preDecantation']?['observedTemp'], context),
//                 _buildRow("Density at 15°C", data['preDecantation']?['densityAt15'], context),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),
//           _buildSectionCard(
//             context,
//             title: "Post-Decantation",
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildRow("Observed Density", data['postDecantation']?['observedDensity'], context),
//                 _buildRow("Observed Temp", data['postDecantation']?['observedTemp'], context),
//                 _buildRow("Density at 15°C", data['postDecantation']?['densityAt15'], context),
//               ],
//             ),
//           ),

//           const SizedBox(height: 16),
//           _buildSectionCard(
//             context,
//             title: "Remarks",
//             child: Text(data['remarks'] ?? '-', style: Theme.of(context).textTheme.bodyMedium),
//           ),

//           const SizedBox(height: 24),
//           // ElevatedButton(
//           //   onPressed: () {
//           //     // Submit logic
//           //   },
//           //   style: ElevatedButton.styleFrom(
//           //     backgroundColor: Colors.green,
//           //     minimumSize: const Size.fromHeight(48),
//           //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           //   ),
//           //   child: const Text("Submit", style: TextStyle(color: Colors.white)),
//           // ),
//         ],
//       ),
//       bottomNavigationBar:  Padding(
//               padding: const EdgeInsets.all(16),
//               child: ElevatedButton(
//                style: ElevatedButton.styleFrom(
//                             backgroundColor: Constant.GREEN_PRIMARY,

//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.CONTAINER_SIZE_10),
//                             ),
//                           ),
//                 onPressed: (){},
//                 child: Text("Submit" , style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),),
//               ),
//             ) ,
//     );
//   }

//   Widget _buildRow(String label, dynamic value , BuildContext context) {
//     return Padding(
//       padding:  EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           Expanded(flex: 3, child: Text(label , style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_14),)),
//            Text(" : " ,  textAlign: TextAlign.right),
//           Expanded(flex: 3, child: Text(value?.toString() ?? "-" , textAlign: TextAlign.right, style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),)),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionCard(BuildContext context, {required String title, required Widget child}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Constant.WHITE_PRIMARY,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
//           const SizedBox(height: 8),
//           child,
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/density_register_screen/density_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;

  const DensityPreviewPage({Key? key, required this.data}) : super(key: key);
  DensityPreviewState createState() => DensityPreviewState();
}

class DensityPreviewState extends ConsumerState<DensityPreviewPage> {
  bool loading = false;
  Widget _buildSelectedTabBarPreview(BuildContext context, String selectedTab) {
    final List<String> tabOptions = ['MS', 'XP 95', 'HSD', 'XG'];

    return Container(
      color: Constant.WHITE_SECONDARY,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: tabOptions.map((section) {
            final bool isSelected = section == selectedTab;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                height: Constant.CONTAINER_SIZE_40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Constant.BLACK_SECONDARY
                      : Colors.transparent,
                  border: Border.all(width: 1, color: Constant.BLACK_SECONDARY),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      section,
                      style: AppStyles.customTextStyle(
                        context,
                        isSelected ? Colors.white : Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> morningDensity = widget.data['morningDensity'] ?? [];
    //  int? petrolpumpId =
    //          SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID");
    //  Utils.printLog(" petrolpumpId : petrolpumpId");
    // Utils.printLog(data['file']);

    final file = widget.data['file'];
    final filePath = (file != null && file is File) ? file.path : null;
    final fileName = filePath != null ? filePath : 'No file selected';
    final selectedSubmitionDate = ref.watch(selctedDate);
    Utils.printLog(fileName);
    return Scaffold(
      appBar: CustomAppBar(
        title: "Preview",
        backgroundColor: Constant.WHITE_SECONDARY,
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
      ),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: loading == true
          ? ColorLoader3()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSelectedTabBarPreview(
                    context, widget.data['selectedTab'] ?? ''),
                SizedBox(
                  height: Constant.CONTAINER_SIZE_10,
                ),
                _buildSectionCard(
                  context,
                  title: "Morning Density Check",
                  child: Column(
                    children: List.generate(morningDensity.length, (index) {
                      var e = morningDensity[index];
                      if (e == null) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Tank ${index + 1}",
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    Constant.FONT_WEIGHT_500,
                                    Constant.CONTAINER_SIZE_16)),
                            const SizedBox(height: 4),
                            _buildRow("Observed Density", e['observedDensity'],
                                context),
                            _buildRow("Observed Temperature", e['observedTemp'],
                                context),
                            _buildRow("Density at 15°C", e['densityAt15degCel'],
                                context),
                            const Divider(),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  context,
                  title: "Receipt Details",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow("Receipt Quantity",
                          widget.data['chambers']['receiptQuanitity'], context),
                      const SizedBox(height: 8),
                      _buildRow("Chamber 1",
                          widget.data['chambers']['chamber1'], context),
                      const SizedBox(height: 8),
                      _buildRow("Chamber 2",
                          widget.data['chambers']['chamber2'], context),
                      const SizedBox(height: 8),
                      _buildRow("Chamber 3",
                          widget.data['chambers']['chamber3'], context),
                      const SizedBox(height: 8),
                      _buildRow("Chamber 4",
                          widget.data['chambers']['chamber4'], context),
                      const SizedBox(height: 8),
                      _buildRow("15°C Density (Per Challan)",
                          widget.data['chambers']['challanDensity'], context),
                      const SizedBox(height: 8),
                      // Text("Tank truck receipt density at 15°C",
                      //     style: Theme.of(context).textTheme.bodyMedium),
                      // ...List.generate((widget.data['chambers'] ?? []).length, (i) {
                      //   return _buildRow(
                      //       "Chamber ${i + 1}", widget.data['chambers'][i], context);
                      // }),
                      // const SizedBox(height: 8),
                      // _buildRow("Challan Density at 15°C",
                      //     widget.data['challanDensity'], context),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  context,
                  title: "Pre-Decantation",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow(
                          "Observed Density",
                          widget.data['preDecantation']?['observedDensity'],
                          context),
                      _buildRow(
                          "Observed Temp",
                          widget.data['preDecantation']?['observedTempreture'],
                          context),
                      _buildRow(
                          "Density at 15°C",
                          widget.data['preDecantation']?['densityAt15DegCel'],
                          context),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  context,
                  title: "Post-Decantation",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow(
                          "Observed Density",
                          widget.data['postDecantation']?['observedDensity'],
                          context),
                      _buildRow(
                          "Observed Temp",
                          widget.data['postDecantation']?['observedTempreture'],
                          context),
                      _buildRow(
                          "Density at 15°C",
                          widget.data['postDecantation']?['densityAt15DegCel'],
                          context),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Constant.WHITE_PRIMARY,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.image, color: Colors.black54),
                        const SizedBox(width: 10),
                        // Show only the file name
                        Expanded(
                          child: Text(
                            fileName.split('/').last, // Only the file name
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              Constant.FONT_WEIGHT_400,
                              Constant.CONTAINER_SIZE_14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  context,
                  title: "Remarks",
                  child: Text(widget.data['remarks'] ?? '-',
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                const SizedBox(height: 24),
              ],
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
            ),
          ),
          onPressed: () async {
            int? petrolpumpID;
            int? userID;

            DateTime now = DateTime.now();
            String date = DateFormat('dd/MM/yyyy').format(now);
            await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
                .then((petrolpumpId) {
              Utils.printLog(" petrolpumpId   ::: $petrolpumpId");
              setState(() {
                petrolpumpID = petrolpumpId;
                Utils.printLog(" petrolpumpID   ::: $petrolpumpID");
              });
            });
            await SharedPreferenceUtils.getIntValuesSF("USERID").then((userId) {
              Utils.printLog(" userId   ::: $userId");
              setState(() {
                userID = userId;
                Utils.printLog(" userID   ::: $userID");
              });
            });
            Utils.printLog(" petrolp: ${userID}");
            final data = {
              "densityDetailsRequest": {
                "date": selectedSubmitionDate.isNotEmpty
                    ? selectedSubmitionDate
                    : date,
                "userId": userID,
                "fuelType": widget.data['selectedTab'],
                "remark": widget.data['remarks'] ?? '-',
                "petrolpumpId": petrolpumpID
              },
              "tankerDetailsRequests": widget.data['morningDensity'],
              "reciptDetailsreq": widget.data['chambers'],
              "predecantationdensityReq": widget.data['preDecantation'],
              "postDecantationDensityReq": widget.data['postDecantation']
            };
            Utils.printLog("data submitr button  :: $data");

            final params = {
              'jsonKeyName': "data",
              'jsonData': data,
              'filekeyname': "multipartFile",
              "selectedImage": widget.data['file'],
              'url': NetworkUrl.createdensityRegister,
            };
            Utils.printLog("Json Params $params");
            try {
              final responseData =
                  await ref.read(createDensityRegister(params).future);

              if (responseData != null) {
                String? message = responseData.message?.isNotEmpty == true
                    ? responseData.message
                    : null;

                Utils.printLog("Final Message: $message");

                if (message != null && message.isNotEmpty) {
                  var params = jsonEncode({
                    'partUrl':
                        "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
                  });

                  // final nonFuelSaleDetails = ref.watch(getDensityListProvider(params));

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Utils.showToasts(message, context, ToastGravity.CENTER);

                    ref.invalidate(getDensityListProvider(params));
                    ref.invalidate(selctedDate);
                    NavUtil.navigateToWithReplacement(
                        context, RegisteredDensityList());
                    // Utils.showToast(message);
                  });
                }
              }
            } catch (error) {
              Utils.printLog("eroor :$error");
            }
          },
          child: Text(
            "Submit",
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

  Widget _buildRow(String label, dynamic value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14),
            ),
          ),
          const Text(" : "),
          Expanded(
            flex: 3,
            child: Text(
              value?.toString() ?? "-",
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context,
      {required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
