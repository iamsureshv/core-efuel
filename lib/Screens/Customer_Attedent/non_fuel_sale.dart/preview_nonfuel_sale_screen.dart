// import 'package:flutter/material.dart';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/model/credit_approval_model.dart';
import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_non_fuel_credit_approval_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PreviewNonFuelSaleScreen extends ConsumerStatefulWidget {
  final NonFuelVehicleListModel vehicleDetails;
  final List<Product> lubricants;
  final double total;
  final isEdit;
  const PreviewNonFuelSaleScreen(
      {Key? key,
      required this.vehicleDetails,
      required this.lubricants,
      required this.total,
      required this.isEdit})
      : super(key: key);

  @override
  _PreviewNonFuelSaleState createState() => _PreviewNonFuelSaleState();
}

class _PreviewNonFuelSaleState extends ConsumerState<PreviewNonFuelSaleScreen> {
  String? selectedVehicle;
  bool _isLoading = false;
  @override
  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEdit;

    final selectedCredit = isEdit
        ? ref.watch(selectedPendingNonFuelCreditProvider)
        : ref.watch(selectedCreditCustomerProvider);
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
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _getSelectedCustomerName(selectedCredit, isEdit),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_24,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppStyles.listCardContainerDecoration(context),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vehicle Details',
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            FontWeight.w600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildDetailRow('Driver Full Name',
                            widget.vehicleDetails.driverFullName ?? 'N/A'),
                        const Divider(
                          color: Color(0xFFC6C6C6),
                          thickness: 0.5,
                        ),
                        _buildDetailRow('Vehicle Number',
                            widget.vehicleDetails.vehicleNumber ?? 'N/A'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.lubricants.length,
                    itemBuilder: (context, index) {
                      final Product lubricant =
                          widget.lubricants[index]; // Explicitly cast

                      return _buildLubricantCard(
                        lubricant.productCategory ?? "",
                        lubricant.productName ?? '',
                        lubricant.productType ?? '',
                        lubricant.uomQuantity.toString() ?? "",
                      );
                    },
                  ),
                ),
              ],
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

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // Floating Action Button
      floatingActionButton: Container(
        margin: const EdgeInsets.all(0),
        color: Constant.WHITE_SECONDARY,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    return Text('Total Amount: ${widget.total.toString()}',
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_500,
                            Constant.CONTAINER_SIZE_16));
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final selectedCreditCustomer =
                      ref.watch(selectedCreditListProvider);
                  await Utils.showCustomDialogueBox(
                    context: context,
                    title: 'Credit Card Request',
                    message:
                        'Are you sure want to sent request to ${_getSelectedCustomerName(selectedCredit, isEdit)}?',

                    // 'Are you sure want to sent request to ${selectedCustomer.createdBy}?',
                    onConfirm: () async {
                      final networkConnected = await ref
                          .read(networkProvider.notifier)
                          .isNetworkAvailable();

                      if (!networkConnected) {
                        Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                        return;
                      } else {
                        try {
                          setState(() {
                            _isLoading = true;
                          });

                          // final params = {
                          //   'jsonData': widget.isEdit
                          //       ? widget.vehicleDetails.toJson()

                          //       : widget.vehicleDetails.toJson(),
                          //   'url': widget.isEdit
                          //       ? "${NetworkUrl.updateNonFuelCreditRequestUrl}?customerId=1"
                          //       : NetworkUrl.addNonFuelCreditRequestUrl,
                          // };

                          final params = {
                            'jsonData': widget.isEdit
                                ? [widget.vehicleDetails.toMapJsons()]
                                : [widget.vehicleDetails.toJson()],
                            'url': widget.isEdit
                                ? "${NetworkUrl.updateNonFuelCreditRequestUrl}?customerId=${selectedCreditCustomer!.customerId}"
                                : NetworkUrl.addNonFuelCreditRequestUrl,
                          };

                          Utils.printLog("Json Params $params");
                          final SuccessErrorMessageModel responseData;
                          if (widget.isEdit) {
                            responseData = await ref.read(
                                updateCreditCustomerRequestProvider(params)
                                    .future);
                          } else {
                            responseData = await ref.read(
                                creditNonFuelCustomerRequestProvider(params)
                                    .future);
                          }

                          // final responseData = await ref.read(
                          //     creditNonFuelCustomerRequestProvider(params)
                          //         .future);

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
                              ref.invalidate(getCreditListProvider);
                              ref.invalidate(getNonFuelCreditDetailsProvider);

                              NavUtil.navigateToWithReplacement(
                                  // ignore: use_build_context_synchronously
                                  context,
                                  const CreditScreen());
                            }

                            // ref.invalidate(getShiftLitProvider);

                            if (mounted) {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                          }
                        } catch (e) {
                          setState(() {
                            _isLoading = false;
                          });
                          Utils.printLog(
                              'Error in Deletion button onPressed: $e');
                        }
                      }
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff06883E),
                  foregroundColor: Constant.WHITE_PRIMARY,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                  ),
                ),
                child: Text(
                  "Send Request",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.WHITE_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Retrieves the selected customer name based on the edit mode.
  String _getSelectedCustomerName(Object? selectedCredit, bool isEdit) {
    if (isEdit) {
      return (selectedCredit as List<ViewNonFuelCreditPendingApprovalModel>?)!
              .first
              ?.customerName ??
          "";
    } else {
      return (selectedCredit as CreditApprovalListModel?)?.customerName ?? "";
    }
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

  Widget _buildLubricantCard(String productCategory, String productName,
      String productType, String quantity) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productCategory,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    productName,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    productType,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$quantity',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}






// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/customappbar.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';

// class NextScreen extends StatefulWidget {
//   final List<Map<String, dynamic>> saleItemsJson;

//   NextScreen({required this.saleItemsJson});

//   @override
//   _NextScreenState createState() => _NextScreenState();
// }

// class _NextScreenState extends State<NextScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: Text("Preview"),
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () {
//             NavUtil.onBackPressed(context);
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 ...widget.saleItemsJson.asMap().entries.map((entry) {
//                   int index = entry.key;
//                   Map<String, dynamic> item = entry.value;
//                   return buildPreviewCard(item, index);
//                 }).toList(),
//                 SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: buildSubmitButton(),
//       ),
//     );
//   }

//   /// 🟢 Builds a Preview Card for Each Sale Item
//   Widget buildPreviewCard(Map<String, dynamic> item, int index) {
//     return Card(
//       color: Constant.WHITE_PRIMARY,
//       margin: EdgeInsets.only(bottom: 16),
//       elevation: 3,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             /// Close Button at Top Right
//             // Align(
//             //   alignment: Alignment.topRight,
//             //   child: GestureDetector(
//             //     onTap: () {
//             //       setState(() {
//             //         widget.saleItemsJson.removeAt(index);
//             //       });
//             //     },
//             //     child: Icon(Icons.close, color: Colors.red),
//             //   ),
//             // ),
//             /// Category & Brand Dropdowns
//             Row(
//               children: [
//                 Expanded(
//                     child: buildDropdown(
//                         "Product Category*", item['selectedCategory'])),
//                 SizedBox(width: 8),
//                 Expanded(child: buildDropdown("Brand*", item['selectedBrand'])),
//               ],
//             ),
//             SizedBox(height: 10),

//             /// Product Type & UOM/Qty
//             Row(
//               children: [
//                 Expanded(
//                     child: buildDropdown(
//                         "Product Type*", item['selectedProductType'])),
//                 SizedBox(width: 8),
//                 Expanded(child: buildTextField("UOM / Qty*", item['uom'])),
//               ],
//             ),
//             SizedBox(height: 10),

//             Row(
//               children: [
//                 Expanded(
//                     child: buildDropdown(
//                         "Payment Type*", item['selectedPaymentType'])),
//                 SizedBox(width: 8),
//                 Expanded(child: buildTotalField()),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   ///  **Dropdown Builder** ()
//   Widget buildDropdown(String label, String? selectedValue) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 5),
//         Container(
//           width: double.infinity,
//           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(10),
//             color: Colors.grey.shade100, // Light background
//           ),
//           child: Text(selectedValue ?? "Please Select",
//               style: TextStyle(color: Colors.black87)),
//         ),
//       ],
//     );
//   }

//   ///  **UOM / Qty Field** (Read-Only)
//   Widget buildTextField(String label, String? value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 5),
//         Container(
//           width: double.infinity,
//           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(10),
//             color: Colors.grey.shade100,
//           ),
//           child: Text(value ?? "Enter Number",
//               style: TextStyle(color: Colors.black87)),
//         ),
//       ],
//     );
//   }

//   ///  **Total Field (Read-Only)**
//   Widget buildTotalField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text("Total*", style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 5),
//         Container(
//           width: double.infinity,
//           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey),
//             borderRadius: BorderRadius.circular(10),
//             color: Colors.grey.shade100,
//           ),
//           child: Text("", style: TextStyle(color: Colors.black87)),
//         ),
//       ],
//     );
//   }

//   /// ✅ **Submit Button**
//   Widget buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           padding: EdgeInsets.symmetric(vertical: 14),
//           backgroundColor: Constant.GREEN_PRIMARY,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//         onPressed: () {
//           // ScaffoldMessenger.of(context).showSnackBar(
//           //     SnackBar(content: Text("Preview Submitted Successfully!")));

//           Utils.showCustomDialogueBox(
//               context: context,
//               title: "Confirm Submission?",
//               message:
//                   "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
//               onConfirm: () {
//                 Utils.showSuccessDialogueBox(
//                     context: context,
//                     title: ImageAndSvgUtils.SUCESS,
//                     message: "The non-fuel item has been issued successfully",
//                     buttonLabel: "nonfuelsale");
//               });
//         },
//         child: Text(
//           "Submit",
//           style: TextStyle(fontSize: 18, color: Colors.white),
//         ),
//       ),
//     );
//   }
// }
