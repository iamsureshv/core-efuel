import 'dart:io';

import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DensityPreviewPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> data;

  const DensityPreviewPage({Key? key, required this.data}) : super(key: key);
  @override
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
    // List<dynamic> morningDensity = widget.data['morningDensity'] ?? [];

    // final file = widget.data['file'];
    // final filePath = (file != null && file is File) ? file.path : null;
    // final fileName = filePath != null ? filePath : 'No file selected';
    // final selectedSubmitionDate = ref.watch(selctedDate);
    // Utils.printLog(fileName);
    // return Scaffold(
    //   appBar: CustomAppBar(
    //     title: "Preview",
    //     backgroundColor: Constant.WHITE_SECONDARY,
    //     leading: IconButton(
    //       onPressed: () => NavUtil.onBackPressed(context),
    //       icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
    //     ),
    //   ),
    //   backgroundColor: Constant.WHITE_SECONDARY,
    //   body: loading == true
    //       ? ColorLoader3()
    //       : ListView(
    //           padding: const EdgeInsets.all(16),
    //           children: [
    //             _buildSelectedTabBarPreview(
    //                 context, widget.data['selectedTab'] ?? ''),
    //             SizedBox(
    //               height: Constant.CONTAINER_SIZE_10,
    //             ),
    //             _buildSectionCard(
    //               context,
    //               title: "Morning Density Check",
    //               child: Column(
    //                 children: List.generate(morningDensity.length, (index) {
    //                   var e = morningDensity[index];
    //                   if (e == null) return const SizedBox();
    //                   return Padding(
    //                     padding: const EdgeInsets.symmetric(vertical: 8),
    //                     child: Column(
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         Text("Tank ${index + 1}",
    //                             style: AppStyles.customTextStyle(
    //                                 context,
    //                                 Constant.BLACK_PRIMARY,
    //                                 Constant.FONT_WEIGHT_500,
    //                                 Constant.CONTAINER_SIZE_16)),
    //                         const SizedBox(height: 4),
    //                         _buildRow("Observed Density", e['observedDensity'],
    //                             context),
    //                         _buildRow("Observed Temperature", e['observedTemp'],
    //                             context),
    //                         _buildRow("Density at 15°C", e['densityAt15degCel'],
    //                             context),
    //                         const Divider(),
    //                       ],
    //                     ),
    //                   );
    //                 }),
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             _buildSectionCard(
    //               context,
    //               title: "Receipt Details",
    //               child: Column(
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   _buildRow("Receipt Quantity",
    //                       widget.data['chambers']['receiptQuanitity'], context),
    //                   const SizedBox(height: 8),
    //                   _buildRow("Chamber 1",
    //                       widget.data['chambers']['chamber1'], context),
    //                   const SizedBox(height: 8),
    //                   _buildRow("Chamber 2",
    //                       widget.data['chambers']['chamber2'], context),
    //                   const SizedBox(height: 8),
    //                   _buildRow("Chamber 3",
    //                       widget.data['chambers']['chamber3'], context),
    //                   const SizedBox(height: 8),
    //                   _buildRow("Chamber 4",
    //                       widget.data['chambers']['chamber4'], context),
    //                   const SizedBox(height: 8),
    //                   _buildRow("15°C Density (Per Challan)",
    //                       widget.data['chambers']['challanDensity'], context),
    //                   const SizedBox(height: 8),
    //                 ],
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             _buildSectionCard(
    //               context,
    //               title: "Pre-Decantation",
    //               child: Column(
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   _buildRow(
    //                       "Observed Density",
    //                       widget.data['preDecantation']?['observedDensity'],
    //                       context),
    //                   _buildRow(
    //                       "Observed Temp",
    //                       widget.data['preDecantation']?['observedTempreture'],
    //                       context),
    //                   _buildRow(
    //                       "Density at 15°C",
    //                       widget.data['preDecantation']?['densityAt15DegCel'],
    //                       context),
    //                 ],
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             _buildSectionCard(
    //               context,
    //               title: "Post-Decantation",
    //               child: Column(
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   _buildRow(
    //                       "Observed Density",
    //                       widget.data['postDecantation']?['observedDensity'],
    //                       context),
    //                   _buildRow(
    //                       "Observed Temp",
    //                       widget.data['postDecantation']?['observedTempreture'],
    //                       context),
    //                   _buildRow(
    //                       "Density at 15°C",
    //                       widget.data['postDecantation']?['densityAt15DegCel'],
    //                       context),
    //                 ],
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             Card(
    //               color: Constant.WHITE_PRIMARY,
    //               child: Padding(
    //                 padding: const EdgeInsets.all(12.0),
    //                 child: Row(
    //                   children: [
    //                     const Icon(Icons.image, color: Colors.black54),
    //                     const SizedBox(width: 10),
    //                     // Show only the file name
    //                     Expanded(
    //                       child: Text(
    //                         fileName.split('/').last, // Only the file name
    //                         style: AppStyles.customTextStyle(
    //                           context,
    //                           Constant.BLACK_PRIMARY,
    //                           Constant.FONT_WEIGHT_400,
    //                           Constant.CONTAINER_SIZE_14,
    //                         ),
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             _buildSectionCard(
    //               context,
    //               title: "Remarks",
    //               child: Text(widget.data['remarks'] ?? '-',
    //                   style: Theme.of(context).textTheme.bodyMedium),
    //             ),
    //             const SizedBox(height: 24),
    //           ],
    //         ),
    //   bottomNavigationBar: Padding(
    //     padding: const EdgeInsets.all(16),
    //     child: ElevatedButton(
    //       style: ElevatedButton.styleFrom(
    //         backgroundColor: Constant.GREEN_PRIMARY,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
    //         ),
    //       ),
    //       onPressed: () async {
    //         int? petrolpumpID;
    //         int? userID;

    //         DateTime now = DateTime.now();
    //         String date = DateFormat('dd/MM/yyyy').format(now);
    //         await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
    //             .then((petrolpumpId) {
    //           Utils.printLog(" petrolpumpId   ::: $petrolpumpId");
    //           setState(() {
    //             petrolpumpID = petrolpumpId;
    //             Utils.printLog(" petrolpumpID   ::: $petrolpumpID");
    //           });
    //         });
    //         await SharedPreferenceUtils.getIntValuesSF("USERID").then((userId) {
    //           Utils.printLog(" userId  ::: $userId");
    //           setState(() {
    //             userID = userId;
    //             Utils.printLog(" userID   ::: $userID");
    //           });
    //         });
    //         Utils.printLog(" petrolp: ${userID}");
    //         final data = {
    //           "densityDetailsRequest": {
    //             "date": selectedSubmitionDate.isNotEmpty
    //                 ? selectedSubmitionDate
    //                 : date,
    //             "userId": userID,
    //             "fuelType": widget.data['selectedTab'],
    //             "remark": widget.data['remarks'] ?? '-',
    //             "petrolpumpId": petrolpumpID
    //           },
    //           "tankerDetailsRequests": widget.data['morningDensity'],
    //           "reciptDetailsReq": widget.data['chambers'],
    //           "predecantationdensityReq": widget.data['preDecantation'],
    //           "postDecantationDensityReq": widget.data['postDecantation']
    //         };
    //         Utils.printLog("data submitr button  :: $data");

    //         final params = {
    //           'jsonKeyName': "data",
    //           'jsonData': [data],
    //           'filekeyname': "multipartFile",
    //           "selectedImage": widget.data['file'],
    //           'url': NetworkUrl.createdensityRegister,
    //         };
    //         Utils.printLog("Json Params $params");
    //         try {
    //           final responseData =
    //               await ref.read(createDensityRegister(params).future);

    //           if (responseData != null) {
    //             String? message = responseData.message?.isNotEmpty == true
    //                 ? responseData.message
    //                 : null;

    //             Utils.printLog("Final Message: $message");

    //             if (message != null && message.isNotEmpty) {
    //               WidgetsBinding.instance.addPostFrameCallback((_) {
    //                 Utils.showToasts(message, context, ToastGravity.CENTER);

    //                 ref.invalidate(getDensityListProvider);
    //                 ref.invalidate(selctedDate);
    //                 NavUtil.navigateToWithReplacement(
    //                     context, RegisteredDensityList());
    //                 // Utils.showToast(message);
    //               });
    //             }
    //           }
    //         } catch (error) {
    //           Utils.printLog("eroor :$error");
    //         }
    //       },
    //       child: Text(
    //         "Submit",
    //         style: AppStyles.customTextStyle(
    //           context,
    //           Constant.WHITE_PRIMARY,
    //           Constant.FONT_WEIGHT_500,
    //           Constant.CONTAINER_SIZE_16,
    //         ),
    //       ),
    //     ),
    //   ),
    // );

    List<Map<String, dynamic>> dataList = widget.data;

    return Scaffold(
      // appBar: CustomAppBar(...),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: loading
          ? ColorLoader3()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dataList.length,
              itemBuilder: (context, index) {
                final item = dataList[index];
                final morningDensity = item['morningDensity'] ?? [];
                final file = item['file'];
                final filePath =
                    (file != null && file is File) ? file.path : null;
                final fileName = filePath != null
                    ? filePath.split('/').last
                    : 'No file selected';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSelectedTabBarPreview(
                        context, item['selectedTab'] ?? ''),
                    const SizedBox(height: 12),
                    Text(
                      'Fuel Type: ${item['selectedTab'] ?? 'Unknown'}',
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16),
                    ),
                    const SizedBox(height: 10),
                    _buildSectionCard(
                      context,
                      title: "Morning Density Check",
                      child: Column(
                        children: List.generate(morningDensity.length, (i) {
                          final tank = morningDensity[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Tank ${i + 1}",
                                    style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        Constant.FONT_WEIGHT_500,
                                        Constant.CONTAINER_SIZE_16)),
                                const SizedBox(height: 4),
                                _buildRow("Observed Density",
                                    tank['observedDensity'], context),
                                _buildRow("Observed Temp", tank['observedTemp'],
                                    context),
                                _buildRow("Density at 15°C",
                                    tank['densityAt15degCel'], context),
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
                              item['chambers']['receiptQuanitity'], context),
                          _buildRow("Chamber 1", item['chambers']['chamber1'],
                              context),
                          _buildRow("Chamber 2", item['chambers']['chamber2'],
                              context),
                          _buildRow("Chamber 3", item['chambers']['chamber3'],
                              context),
                          _buildRow("Chamber 4", item['chambers']['chamber4'],
                              context),
                          _buildRow("15°C Density (Per Challan)",
                              item['chambers']['challanDensity'], context),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Pre-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              item['preDecantation']['observedDensity'],
                              context),
                          _buildRow(
                              "Observed Temp",
                              item['preDecantation']['observedTempreture'],
                              context),
                          _buildRow(
                              "Density at 15°C",
                              item['preDecantation']['densityAt15DegCel'],
                              context),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionCard(
                      context,
                      title: "Post-Decantation",
                      child: Column(
                        children: [
                          _buildRow(
                              "Observed Density",
                              item['postDecantation']['observedDensity'],
                              context),
                          _buildRow(
                              "Observed Temp",
                              item['postDecantation']['observedTempreture'],
                              context),
                          _buildRow(
                              "Density at 15°C",
                              item['postDecantation']['densityAt15DegCel'],
                              context),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (fileName.isNotEmpty)
                      Card(
                        color: Constant.WHITE_PRIMARY,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              const Icon(Icons.image, color: Colors.black54),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  fileName,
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
                    const SizedBox(height: 8),
                    _buildSectionCard(
                      context,
                      title: "Remarks",
                      child: Text(item['remarks'] ?? '-',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                    const Divider(thickness: 2),
                  ],
                );
              },
            ),
      // bottomNavigationBar: _buildSubmitButton(),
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
