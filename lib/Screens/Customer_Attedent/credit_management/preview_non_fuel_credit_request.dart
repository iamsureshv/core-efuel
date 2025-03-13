// import 'package:flutter/material.dart';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class PreviewNonFuelCreditScreen extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> vehicleDetails;

  const PreviewNonFuelCreditScreen({Key? key, required this.vehicleDetails})
      : super(key: key);

  @override
  _PreviewNonFuelCreditState createState() => _PreviewNonFuelCreditState();
}

class _PreviewNonFuelCreditState
    extends ConsumerState<PreviewNonFuelCreditScreen> {
  String? selectedVehicle; // Track expanded vehicle using its unique number
  bool _isLoading = false;
  @override
  @override
  Widget build(BuildContext context) {
    final selectedCustomer = ref.watch(selectedCreditCustomerProvider);
    Utils.printLog(
        "selectedCustomer : ${selectedCustomer!.createdBy.toString()}");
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                selectedCustomer!.customerName.toString(),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_24,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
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
                    SizedBox(height: 10),
                    _buildDetailRow('Driver Full Name', 'Lorem Ipsum'),
                    const Divider(
                      color: Color(0xFFC6C6C6),
                      thickness: 0.5,
                    ),
                    _buildDetailRow('Vehicle Number', 'TN-24-BA1232'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            _buildLubricantCard('Motul', '7100 4T Synthetic Oil', 2),
            _buildLubricantCard(
                'Castrol', 'Magnetic 5W-30 Oil Full Synthetic', 2),
            Spacer(),
            // _buildBottomBar(),
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // Floating Action Button
      floatingActionButton: Container(
        margin: EdgeInsets.all(0),
        color: Constant.WHITE_SECONDARY,
        // shape: RoundedRectangleBorder(
        //   borderRadius: BorderRadius.circular(Constant.SIZE_00),
        // ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Consumer(
                  builder: (context, ref, child) {
                    // final totalPrice = ref.watch(totalPriceProvider);
                    return Text('Total Amount: 40000',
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
                  await Utils.showCustomDialogueBox(
                    context: context,
                    title: 'Credit Card Request',
                    message:
                        'Are you sure want to sent request to ${selectedCustomer.createdBy}?',
                    onConfirm: () async {
                      final networkConnected = await ref
                          .read(networkProvider.notifier)
                          .isNetworkAvailable();

                      if (!networkConnected) {
                        Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                        return;
                      } else {
                        // try {
                        //   final params = {
                        //     'jsonData': widget.vehicleDetails,
                        //     'url': NetworkUrl.addCreditRequestUrl,
                        //   };
                        //   Utils.printLog("Json Params $params");

                        //   final responseData = await ref
                        //       .read(creditCustomerRequestProvider(params).future);

                        //   if (responseData != null) {
                        //     String? message =
                        //         responseData.message?.isNotEmpty == true
                        //             ? responseData.message
                        //             : responseData.error;

                        //     Utils.printLog("Final Message: $message");

                        //     if (message != null && message.isNotEmpty) {
                        //       WidgetsBinding.instance.addPostFrameCallback((_) {
                        //         Utils.showToast(message);
                        //       });
                        //     }

                        //     ref.invalidate(getShiftLitProvider);

                        //     if (mounted) {
                        //       setState(() {
                        //         _isLoading = false;
                        //       });
                        //     }

                        //     // ignore: use_build_context_synchronously
                        //     NavUtil.onBackPressed(context);
                        //   }
                        // } catch (e) {
                        //   setState(() {
                        //     _isLoading = false;
                        //   });
                        //   Utils.printLog('Error in Deletion button onPressed: $e');
                        // }
                        Utils.showToasts(
                            "Credit request has been sent successfully",
                            context,
                            ToastGravity.CENTER);
                        NavUtil.navigateToWithReplacement(
                            context, CreditScreen());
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

  Widget _buildLubricantCard(String brand, String description, int quantity) {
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
                    'Lubricant',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    brand,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    description,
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

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'Total Amount : ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '₹ 2,000',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {},
            child: Text('Send Request'),
          ),
        ],
      ),
    );
  }
}
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         surfaceTintColor: Constant.transparent,
//         backgroundColor: Constant.WHITE_SECONDARY,
//         title: Text(
//           "Preview",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w600,
//             Constant.CONTAINER_SIZE_20,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Container(
//         color: Constant.WHITE_SECONDARY,
//         child: Stack(
//           children: [
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: EdgeInsets.all(16.0),
//                   child: Text(
//                     "Kiran Kumar",
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w600,
//                       Constant.CONTAINER_SIZE_24,
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   child: ListView.builder(
//                     key: Key(selectedVehicle.toString()),
//                     itemCount: widget.vehicleDetails.length,
//                     itemBuilder: (context, index) {
//                       Map<String, dynamic> vehicle =
//                           widget.vehicleDetails[index];
//                       String vehicleNumber = vehicle['vehicleNumber'];

//                       return Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Container(
//                           decoration:
//                               AppStyles.listCardContainerDecoration(context),
//                           child: Theme(
//                             data: Theme.of(context)
//                                 .copyWith(dividerColor: Colors.transparent),
//                             child: ExpansionTile(
//                               key: Key(vehicleNumber),
//                               initiallyExpanded:
//                                   selectedVehicle == vehicleNumber,
//                               title: Text(
//                                 'Vehicle: $vehicleNumber',
//                                 style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     FontWeight.w500,
//                                     Constant.CONTAINER_SIZE_18),
//                               ),
//                               children: [
//                                 _buildRow("Fuel Type", vehicle['fuelType']),
//                                 _buildRow("Fill Type", vehicle['fillType']),
//                                 _buildRow("Liters", vehicle['requestedLiters']),
//                                 if (vehicle.containsKey('amount'))
//                                   _buildRow("Amount", vehicle['amount']),
//                               ],
//                               onExpansionChanged: (isExpanded) {
//                                 setState(() {
//                                   selectedVehicle =
//                                       isExpanded ? vehicleNumber : null;
//                                 });
//                               },
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//                 // Padding(
//                 //   padding: const EdgeInsets.all(16.0),
//                 //   child: ElevatedButton(
//                 //     style: ElevatedButton.styleFrom(
//                 //       backgroundColor: Colors.green,
//                 //       minimumSize: const Size(double.infinity, 50),
//                 //     ),
//                 //     onPressed: () {
//                 //       // Handle continue action
//                 //     },
//                 //     child: const Text("Continue"),
//                 //   ),
//                 // ),
//               ],
//             ),
//             if (_isLoading)
//               Padding(
//                 padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(context).viewInsets.bottom,
//                 ),
//                 child: SizedBox(child: Center(child: ColorLoader3())),
//               ),
//           ],
//         ),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//       // Floating Action Button
//       floatingActionButton: SizedBox(
//         width: double.infinity,
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_15),
//           child: ElevatedButton(
//             onPressed: () async {
//               await Utils.showCustomDialogueBox(
//                 context: context,
//                 title: 'Credit Card Request',
//                 message:
//                     'Are you sure want to sent request to Nkitha Build Tech?',
//                 onConfirm: () async {
//                   final networkConnected = await ref
//                       .read(networkProvider.notifier)
//                       .isNetworkAvailable();

//                   if (!networkConnected) {
//                     Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
//                     return;
//                   } else {
//                     try {
//                       final params = {
//                         'jsonData': widget.vehicleDetails,
//                         'url': NetworkUrl.addCreditRequestUrl,
//                       };
//                       Utils.printLog("Json Params $params");

//                       final responseData = await ref
//                           .read(creditCustomerRequestProvider(params).future);

//                       if (responseData != null) {
//                         String? message =
//                             responseData.message?.isNotEmpty == true
//                                 ? responseData.message
//                                 : responseData.error;

//                         Utils.printLog("Final Message: $message");

//                         if (message != null && message.isNotEmpty) {
//                           WidgetsBinding.instance.addPostFrameCallback((_) {
//                             Utils.showToast(message);
//                           });
//                         }

//                         ref.invalidate(getShiftLitProvider);

//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                           });
//                         }

//                         // ignore: use_build_context_synchronously
//                         NavUtil.onBackPressed(context);
//                       }
//                     } catch (e) {
//                       setState(() {
//                         _isLoading = false;
//                       });
//                       Utils.printLog('Error in Deletion button onPressed: $e');
//                     }
//                   }
//                 },
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xff06883E),
//               foregroundColor: Constant.WHITE_PRIMARY,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
//               ),
//               padding: EdgeInsets.symmetric(
//                 vertical: Constant.CONTAINER_SIZE_15,
//               ),
//             ),
//             child: Text(
//               'Continue',
//               style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
//                   FontWeight.w500, Constant.CONTAINER_SIZE_16),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRow(String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(label,
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     FontWeight.w400,
//                     Constant.CONTAINER_SIZE_14)),
//           ),
//           Text(":"),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(value.toString(),
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
