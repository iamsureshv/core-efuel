// import 'package:flutter/material.dart';

// class PreviewScreen extends StatelessWidget {
//   final Map<String, dynamic> reportData;

//   const PreviewScreen({super.key, required this.reportData});

//   @override
//   Widget build(BuildContext context) {
//     final details = reportData['csoReportDetails'] as List<dynamic>;

//     return Scaffold(
//       appBar: AppBar(title: const Text("Preview Report")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Serial No: ${reportData['serialNumber']}"),
//             Text("From Date: ${reportData['fromDate']}"),
//             Text("To Date: ${reportData['toDate']}"),
//             const SizedBox(height: 16),
//             const Text("Fuel Details:",
//                 style: TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: details.length,
//                 itemBuilder: (context, index) {
//                   final fuel = details[index];
//                   return Card(
//                     child: ListTile(
//                       title: Text("Fuel Type: ${fuel['fuelType']}"),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text("Shortage: ${fuel['shortage']}"),
//                           Text("Total: ${fuel['total']}"),
//                           Text("Balance: ${fuel['balance']}"),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/Screens/admin/cso_reports/cso_report_lists.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final bool isEdit;

  const PreviewScreen({Key? key, required this.data, required this.isEdit})
      : super(key: key);

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final List<dynamic> csoReportDetails =
        widget.data['csoReportDetails'] ?? [];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Preview",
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
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        height: double.infinity,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: AppStyles.listCardContainerDecoration(context),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date & S.No',
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildDetailRow(
                              'Date From', widget.data['fromDate'] ?? 'N/A'),
                          const Divider(
                            color: Color(0xFFC6C6C6),
                            thickness: 0.5,
                          ),
                          _buildDetailRow(
                              'Date To', widget.data['toDate'] ?? 'N/A'),
                          const Divider(
                            color: Color(0xFFC6C6C6),
                            thickness: 0.5,
                          ),
                          _buildDetailRow('Serial Number',
                              widget.data['serialNumber'] ?? 'N/A'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "CSO Report Details:",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: csoReportDetails.map((item) {
                        return Container(
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(
                                  'Fuel Type', item['fuelType'] ?? 'N/A'),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow('Opening Stock',
                                  item['openingStock'].toString()),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow(
                                  'Receipt', item['receipt'].toString()),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow(
                                  'Total', item['total'].toString()),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow(
                                  'Sale Stock', item['saleStock'].toString()),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow(
                                  'Balance', item['balance'].toString()),
                              const Divider(
                                  color: Color(0xFFC6C6C6), thickness: 0.5),
                              _buildDetailRow(
                                  'Shortage', item['shortage'].toString()),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )
                ],
              ),
            ),
            if (_isLoading)
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SizedBox(child: Center(child: ColorLoader3())),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_PRIMARY,
        height: Constant.CONTAINER_SIZE_50,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_05),
          child: ElevatedButton(
            onPressed: () async {
              await Utils.showCustomDialogueBox(
                context: context,
                title: 'Confirm Submission?',
                message:
                    'Do you want to submit this data? Make sure all fields are filled accurately before proceeding',
                onConfirm: () async {
                  final networkConnected = await ref
                      .read(networkProvider.notifier)
                      .isNetworkAvailable();

                  if (!networkConnected) {
                    Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                    return;
                  } else {
                    try {
                      final String serialNumber = widget.data['serialNumber'];
                      setState(() {
                        _isLoading = true;
                      });

                      final params = {
                        'jsonData': widget.data,
                        'url': widget.isEdit
                            ? "${NetworkUrl.updateCsoReportsUrl}?serialNo=$serialNumber"
                            : NetworkUrl.createCsoReportsUrl,
                      };
                      Utils.printLog("Json Params $params");

                      final SuccessErrorMessageModel responseData;
                      if (widget.isEdit) {
                        responseData = await ref.read(
                            updateCsoReportRequestProvider(params).future);
                      } else {
                        responseData = await ref.read(
                            createCsoReportRequestProvider(params).future);
                      }

                      if (responseData != null) {
                        String? message =
                            responseData.message?.isNotEmpty == true
                                ? responseData.message
                                : responseData.error;

                        Utils.printLog("Final Message: $message");

                        if (message != null && message.isNotEmpty) {
                          Utils.showToasts(
                              message,
                              // ignore: use_build_context_synchronously
                              context,
                              ToastGravity.CENTER);
                          setState(() {
                            _isLoading = false;
                          });
                          // ref.invalidate(getCreditListProvider);
                          ref.invalidate(getCSOReportsProvider);
                          NavUtil.navigateToWithReplacement(
                              // ignore: use_build_context_synchronously
                              context,
                              const CSOReoprtsList());
                        } else {
                          if (mounted) {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        }
                      }
                    } catch (e) {
                      setState(() {
                        _isLoading = false;
                      });
                      Utils.printLog('Error in Deletion button onPressed: $e');
                    }
                  }
                },
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff06883E),
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
              ),
              padding: EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_12,
              ),
            ),
            child: Text(
              widget.isEdit ? "Update" : "Submit",
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          Text(
            ":",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
