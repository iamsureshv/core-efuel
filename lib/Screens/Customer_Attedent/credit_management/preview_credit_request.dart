// import 'package:flutter/material.dart';

import 'package:efuelsoft/Screens/Customer_Attedent/credit_management/credit_list_screen.dart';
import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';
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

class PreviewScreen extends ConsumerStatefulWidget {
  final List<FuelCreditVehicleListModel> vehicleDetails;

  const PreviewScreen({Key? key, required this.vehicleDetails})
      : super(key: key);

  @override
  _PreviewScreenState createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  String? selectedVehicle; // Track expanded vehicle using its unique number
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final selectedCustomer = ref.watch(selectedCreditCustomerProvider);
    Utils.printLog(
        "selectedCustomer : ${selectedCustomer!.createdBy.toString()}");
    return Scaffold(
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
                Expanded(
                  child: ListView.builder(
                    key: Key(selectedVehicle.toString()),
                    itemCount: widget.vehicleDetails.length,
                    itemBuilder: (context, index) {
                      FuelCreditVehicleListModel vehicle =
                          widget.vehicleDetails[index];
                      String vehicleNumber = vehicle.vehicleNumber;

                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration:
                              AppStyles.listCardContainerDecoration(context),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              key: Key(vehicleNumber),
                              initiallyExpanded:
                                  selectedVehicle == vehicleNumber,
                              title: Text(
                                'Vehicle: $vehicleNumber',
                                style: AppStyles.customTextStyle(
                                    context,
                                    Constant.BLACK_PRIMARY,
                                    FontWeight.w500,
                                    Constant.CONTAINER_SIZE_18),
                              ),
                              children: [
                                _buildRow("Fuel Type", vehicle.fuelType),
                                _buildRow("Fill Type", vehicle.fillType),
                                _buildRow("Liters", vehicle.requestedLiters),
                                if (vehicle.amount != null)
                                  _buildRow("Amount", vehicle.amount),
                              ],
                              onExpansionChanged: (isExpanded) {
                                setState(() {
                                  selectedVehicle =
                                      isExpanded ? vehicleNumber : null;
                                });
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Padding(
                //   padding: const EdgeInsets.all(16.0),
                //   child: ElevatedButton(
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: Colors.green,
                //       minimumSize: const Size(double.infinity, 50),
                //     ),
                //     onPressed: () {
                //       // Handle continue action
                //     },
                //     child: const Text("Continue"),
                //   ),
                // ),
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
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_15,
              vertical: Constant.SIZE_08),
          child: ElevatedButton(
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
                    try {
                      final params = {
                        'jsonData': widget.vehicleDetails,
                        'url': NetworkUrl.addCreditRequestUrl,
                      };
                      Utils.printLog("Json Params $params");

                      final responseData = await ref
                          .read(creditCustomerRequestProvider(params).future);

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
                          NavUtil.navigateToWithReplacement(
                              // ignore: use_build_context_synchronously
                              context,
                              const CreditScreen());
                        }

                        ref.invalidate(getShiftLitProvider);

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
                      Utils.printLog('Error in Deletion button onPressed: $e');
                    }
                    // Utils.showToasts("Credit request has been sent successfully", context, ToastGravity.CENTER);
                    // NavUtil.navigateToWithReplacement(context, CreditScreen());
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
                vertical: Constant.CONTAINER_SIZE_15,
              ),
            ),
            child: Text(
              'Continue',
              style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w400,
                    Constant.CONTAINER_SIZE_14)),
          ),
          Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(value.toString(),
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16)),
            ),
          ),
        ],
      ),
    );
  }
}
