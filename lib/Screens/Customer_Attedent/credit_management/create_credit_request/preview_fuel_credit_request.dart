import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  final List<FuelCreditVehicleListModel> vehicleDetails;
  final bool isEdit;
  final String userName;
  final int customerId;

  const PreviewScreen({
    Key? key,
    required this.vehicleDetails,
    required this.userName,
    required this.customerId,
    required this.isEdit,
  }) : super(key: key);

  @override
  PreviewScreenState createState() => PreviewScreenState();
}

class PreviewScreenState extends ConsumerState<PreviewScreen> {
  String? selectedVehicle;
  bool _isLoading = false;
  String userType = "";

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  Future<void> _getUserProfile() async {
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    if (!mounted) return;
    setState(() => userType = role ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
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
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Stack(
          children: [
            Container(
              color: Constant.WHITE_SECONDARY,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      widget.userName,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        FontWeight.w600,
                        Constant.CONTAINER_SIZE_24,
                      ),
                    ),
                  ),

                  // Vehicle list
                  Expanded(
                    child: widget.vehicleDetails.isEmpty
                        ? Center(
                            child: Text(
                              "No vehicles available",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_SECONDARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                          )
                        : ListView.builder(
                            key: ValueKey(selectedVehicle),
                            itemCount: widget.vehicleDetails.length,
                            itemBuilder: (context, index) {
                              final vehicle = widget.vehicleDetails[index];
                              final vehicleNumber = vehicle.vehicleNumber;
                              final isSelected =
                                  selectedVehicle == vehicleNumber;

                              return Container(
                                margin: const EdgeInsets.all(16.0),
                                decoration: isSelected
                                    ? AppStyles.cardContainerDecoration(context)
                                    : AppStyles.listCardContainerDecoration(
                                        context),
                                child: Theme(
                                  data: Theme.of(context).copyWith(
                                    dividerColor: Colors.transparent,
                                  ),
                                  child: ExpansionTile(
                                    key: ValueKey(vehicleNumber),
                                    initiallyExpanded: isSelected,
                                    onExpansionChanged: (expanded) {
                                      setState(() {
                                        selectedVehicle =
                                            expanded ? vehicleNumber : null;
                                      });
                                    },
                                    title: Text(
                                      "${index + 1}. ${vehicleNumber.trim().isNotEmpty ? vehicleNumber : (vehicle.driverFullName ?? '-')}",
                                      style: AppStyles.customTextStyle(
                                        context,
                                        Constant.BLACK_PRIMARY,
                                        FontWeight.w500,
                                        Constant.CONTAINER_SIZE_18,
                                      ),
                                    ),
                                    trailing: Icon(
                                      isSelected
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: Constant.BLACK_PRIMARY,
                                      size: 28,
                                    ),
                                    children: [
                                      _buildRow("Fuel Type", vehicle.fuelType),
                                      const DividerWidget(),
                                      _buildRow("Fill Type", vehicle.fillType),
                                      const DividerWidget(),
                                      vehicle.fullTank
                                          ? _buildRow("Liters", "Full Tank")
                                          : _buildRow(
                                              "Liters",
                                              vehicle.requestedLiters,
                                            ),
                                      if (vehicle.price != null &&
                                          !vehicle.fullTank) ...[
                                        const DividerWidget(),
                                        _buildRow("Amount", vehicle.price),
                                      ],
                                      SizedBox(
                                          height: Constant.CONTAINER_SIZE_14),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // Loader
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  color: Constant.transparent,
                  child: Center(child: ColorLoader3()),
                ),
              ),
          ],
        ),

        // Bottom button
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _buildContinueButton(),
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_15,
          vertical: Constant.SIZE_08,
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleContinuePressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.GREEN_PRIMARY,
            foregroundColor: Constant.WHITE_PRIMARY,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
            ),
            padding: EdgeInsets.symmetric(
              vertical: Constant.CONTAINER_SIZE_15,
            ),
          ),
          child: Text(
            'Continue',
            style: AppStyles.customTextStyle(
              context,
              Constant.WHITE_PRIMARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleContinuePressed() async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: 'Credit Request',
      message:
          "Are you sure you want to send ${widget.userName} credit request?",
      onConfirm: () async {
        final networkConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {
          if (!mounted) return;
          setState(() => _isLoading = true);

          final params = {
            'jsonData': widget.vehicleDetails
                .map((e) => e.fillType?.toLowerCase() == 'jar'
                    ? (widget.isEdit ? e.toJarJson() : e.toJarMap())
                    : (widget.isEdit ? e.toJson() : e.toMap()))
                .toList(),
            'url': widget.isEdit
                ? "${NetworkUrl.updateFuelCreditRequestUrl}?customerId=${widget.customerId}"
                : NetworkUrl.addCreditRequestUrl,
          };

          final responseData = widget.isEdit
              ? await ref
                  .read(updateCreditCustomerRequestProvider(params).future)
              : await ref.read(creditCustomerRequestProvider(params).future);

          final message = responseData.message?.isNotEmpty == true
              ? responseData.message
              : responseData.error?.isNotEmpty == true
                  ? responseData.error
                  : "Something went wrong.";

          if (!mounted) return;
          Utils.showToasts(
            message!,
            context,
            ToastGravity.CENTER,
          );

          if (responseData.statusCode == 200) {
            ref.invalidate(getCreditListProvider);
            ref.invalidate(getFuelCreditDetailsProvider);

            if (userType != "CUSTOMER_ATTENDANT") {
              NavUtil.navigateToWithReplacement(
                context,
                const AdminCreditListScreen(),
              );
            } else {
              NavUtil.navigateToWithReplacement(
                context,
                const CreditScreen(),
              );
            }
          }
        } catch (e, st) {
          Utils.printLog("Error in credit request: $e\n$st");
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  Widget _buildRow(String label, dynamic value) {
    final displayValue =
        (value == null || value.toString().isEmpty) ? "-" : value.toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                displayValue,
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

// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';

// class PreviewScreen extends ConsumerStatefulWidget {
//   final List<FuelCreditVehicleListModel> vehicleDetails;
//   final bool isEdit;
//   final String userName;
//   final int customerId;

//   const PreviewScreen(
//       {Key? key,
//       required this.vehicleDetails,
//       required this.userName,
//       required this.customerId,
//       required this.isEdit})
//       : super(key: key);

//   @override
//   PreviewScreenState createState() => PreviewScreenState();
// }

// class PreviewScreenState extends ConsumerState<PreviewScreen> {
//   String? selectedVehicle;
//   bool _isLoading = false;
//   String userType = "";
//   @override
//   void initState() {
//     super.initState();
//     _getUserProfile();
//   }

//   Future<void> _getUserProfile() async {
//     final roles =
//         await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

//     setState(() {
//       userType = roles ?? '';
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         NavUtil.onBackPressed(context);
//         return false;
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           surfaceTintColor: Constant.transparent,
//           backgroundColor: Constant.WHITE_SECONDARY,
//           title: Text(
//             "Preview",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//         ),
//         body: Container(
//           color: Constant.WHITE_SECONDARY,
//           child: Stack(
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Text(
//                       widget.userName,
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         FontWeight.w600,
//                         Constant.CONTAINER_SIZE_24,
//                       ),
//                     ),
//                   ),
//                   Expanded(
//                     child: ListView.builder(
//                       key: Key(selectedVehicle.toString()),
//                       itemCount: widget.vehicleDetails.length,
//                       itemBuilder: (context, index) {
//                         FuelCreditVehicleListModel vehicle =
//                             widget.vehicleDetails[index];
//                         String vehicleNumber = vehicle.vehicleNumber;
//                         final selected =
//                             selectedVehicle == vehicle.vehicleNumber;

//                         return Container(
//                           margin: const EdgeInsets.all(16.0),
//                           decoration: selected
//                               ? AppStyles.cardContainerDecoration(context)
//                               : AppStyles.listCardContainerDecoration(context),
//                           child: Theme(
//                             data: Theme.of(context)
//                                 .copyWith(dividerColor: Colors.transparent),
//                             child: ExpansionTile(
//                               key: Key(vehicleNumber),
//                               initiallyExpanded:
//                                   selectedVehicle == vehicleNumber,
//                               title: Text(
//                                 "${index + 1}. ${vehicle.vehicleNumber.trim().isNotEmpty == true ? vehicle.vehicleNumber : vehicle.driverFullName}",
//                                 style: AppStyles.customTextStyle(
//                                     context,
//                                     Constant.BLACK_PRIMARY,
//                                     FontWeight.w500,
//                                     Constant.CONTAINER_SIZE_18),
//                               ),
//                               trailing: Container(
//                                 margin: const EdgeInsets.only(right: 0.0),
//                                 child: Icon(
//                                   selectedVehicle == vehicleNumber
//                                       ? Icons.keyboard_arrow_up
//                                       : Icons.keyboard_arrow_down,
//                                   color: Constant.BLACK_PRIMARY,
//                                   size: 28,
//                                 ),
//                               ),
//                               children: [
//                                 _buildRow("Fuel Type", vehicle.fuelType),
//                                 const Padding(
//                                   padding: EdgeInsets.all(5.0),
//                                   child: DividerWidget(),
//                                 ),
//                                 _buildRow("Fill Type", vehicle.fillType),
//                                 const Padding(
//                                   padding: EdgeInsets.all(5.0),
//                                   child: DividerWidget(),
//                                 ),
//                                 (vehicle.fullTank)
//                                     ? _buildRow("Liters", "Full Tank")
//                                     : _buildRow(
//                                         "Liters", vehicle.requestedLiters),
//                                 const Padding(
//                                   padding: EdgeInsets.all(5.0),
//                                   child: DividerWidget(),
//                                 ),
//                                 if (vehicle.price != null && !vehicle.fullTank)
//                                   _buildRow("Amount", vehicle.price),
//                                 SizedBox(
//                                   height: Constant.CONTAINER_SIZE_14,
//                                 )
//                               ],
//                               onExpansionChanged: (isExpanded) {
//                                 setState(() {
//                                   selectedVehicle =
//                                       isExpanded ? vehicleNumber : null;
//                                 });
//                               },
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//               if (_isLoading)
//                 Padding(
//                   padding: EdgeInsets.only(
//                     bottom: MediaQuery.of(context).viewInsets.bottom,
//                   ),
//                   child: SizedBox(child: Center(child: ColorLoader3())),
//                 ),
//             ],
//           ),
//         ),
//         floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//         // Floating Action Button
//         floatingActionButton: SizedBox(
//           width: double.infinity,
//           child: Padding(
//             padding: EdgeInsets.symmetric(
//                 horizontal: Constant.CONTAINER_SIZE_15,
//                 vertical: Constant.SIZE_08),
//             child: ElevatedButton(
//               onPressed: () async {
//                 await Utils.showCustomDialogueBox(
//                   context: context,
//                   title: 'Credit Request',
//                   message:
//                       "Are you sure you want to send ${widget.userName} credit request?",
//                   onConfirm: () async {
//                     final networkConnected = await ref
//                         .read(networkProvider.notifier)
//                         .isNetworkAvailable();

//                     if (!networkConnected) {
//                       Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
//                       return;
//                     } else {
//                       try {
//                         setState(() {
//                           _isLoading = true;
//                         });

//                         final params = {
//                           'jsonData': widget.isEdit
//                               ? widget.vehicleDetails
//                                   .map((e) => e.fillType?.toLowerCase() == 'jar'
//                                       ? e.toJarJson()
//                                       : e.toJson())
//                                   .toList()
//                               : widget.vehicleDetails
//                                   .map((e) => e.fillType?.toLowerCase() == 'jar'
//                                       ? e.toJarMap()
//                                       : e.toMap())
//                                   .toList(),
//                           'url': widget.isEdit
//                               ? "${NetworkUrl.updateFuelCreditRequestUrl}?customerId=${widget.customerId}"
//                               : NetworkUrl.addCreditRequestUrl,
//                         };
//                         Utils.printLog("Json Params $params");

//                         final SuccessErrorMessageModel responseData;

//                         if (widget.isEdit) {
//                           responseData = await ref.read(
//                               updateCreditCustomerRequestProvider(params)
//                                   .future);
//                         } else {
//                           responseData = await ref.read(
//                               creditCustomerRequestProvider(params).future);
//                         }

//                         final message =
//                             (responseData.message?.isNotEmpty == true)
//                                 ? responseData.message
//                                 : (responseData.error?.isNotEmpty == true)
//                                     ? responseData.error
//                                     : "Something went wrong.";

//                         final statusCode = responseData.statusCode ?? 500;

//                         if (!mounted) return;

//                         Utils.showToasts(
//                           message!,
//                           // ignore: use_build_context_synchronously
//                           context,
//                           ToastGravity.CENTER,
//                         );

//                         setState(() => _isLoading = false);

//                         if (statusCode == 200) {
//                           ref.invalidate(getCreditListProvider);
//                           ref.invalidate(getFuelCreditDetailsProvider);
//                           if (userType != "CUSTOMER_ATTENDANT") {
//                             NavUtil.navigateToWithReplacement(
//                                 // ignore: use_build_context_synchronously
//                                 context,
//                                 const AdminCreditListScreen());
//                           } else {
//                             NavUtil.navigateToWithReplacement(
//                                 // ignore: use_build_context_synchronously
//                                 context,
//                                 const CreditScreen());
//                           }
//                         }
//                       } catch (e) {
//                         setState(() {
//                           _isLoading = false;
//                         });
//                         Utils.printLog(
//                             'Error in Deletion button onPressed: $e');
//                       }
//                     }
//                   },
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Constant.GREEN_PRIMARY,
//                 foregroundColor: Constant.WHITE_PRIMARY,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                 ),
//                 padding: EdgeInsets.symmetric(
//                   vertical: Constant.CONTAINER_SIZE_15,
//                 ),
//               ),
//               child: Text(
//                 'Continue',
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.WHITE_PRIMARY,
//                     FontWeight.w500,
//                     Constant.CONTAINER_SIZE_16),
//               ),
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
//           const Text(":"),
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
