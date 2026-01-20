// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/fuel_credit_vehicle_list_model.dart';

// class PreviewScreen extends ConsumerStatefulWidget {
//   final List<FuelCreditVehicleListModel> vehicleDetails;
//   final bool isEdit;
//   final String userName;
//   final int customerId;

//   const PreviewScreen({
//     Key? key,
//     required this.vehicleDetails,
//     required this.userName,
//     required this.customerId,
//     required this.isEdit,
//   }) : super(key: key);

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
//     final role =
//         await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
//     if (!mounted) return;
//     setState(() => userType = role ?? "");
//     Utils.printLog("user role == ${userType}");
//   }

//   @override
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
//             Constant.FONT_WEIGHT_600,
//             Constant.CONTAINER_SIZE_20,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios),
//           onPressed: () => NavUtil.onBackPressed(context),
//         ),
//       ),
//       body: Stack(
//         children: [
//           Container(
//             color: Constant.WHITE_SECONDARY,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header
//                 _buildHeaderWidhget(),
//                 // Vehicle list
//                 Expanded(
//                     child: widget.vehicleDetails.isEmpty
//                         ? _buildNoDataFoundWidget()
//                         : _buildVehicleListVidget()),
//               ],
//             ),
//           ),

//           // Loader
//           if (_isLoading)
//             Positioned.fill(
//               child: Container(
//                 color: Constant.transparent,
//                 child: Center(child: ColorLoader3()),
//               ),
//             ),
//         ],
//       ),

//       // Bottom button
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
//       bottomNavigationBar: _buildContinueButton(),
//     );
//   }

//   Widget _buildContinueButton() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Constant.WHITE_SECONDARY,
//         borderRadius: BorderRadius.circular(0),
//         boxShadow: [
//           BoxShadow(
//             color: Constant.BLACK_PRIMARY.withOpacity(0.1),
//             spreadRadius: 3,
//             blurRadius: 8,
//             offset: Offset(0, -4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: (Platform.isIOS)
//             ? EdgeInsets.symmetric(
//                 vertical: Constant.CONTAINER_SIZE_20,
//                 horizontal: Constant.CONTAINER_SIZE_20)
//             : EdgeInsets.all(Constant.SIZE_08),
//         child: ElevatedButton(
//           onPressed: _isLoading ? null : _handleContinuePressed,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Constant.GREEN_PRIMARY,
//             foregroundColor: Constant.WHITE_PRIMARY,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(Constant.SIZE_10),
//             ),
//             padding: EdgeInsets.symmetric(
//               vertical: Constant.CONTAINER_SIZE_15,
//             ),
//           ),
//           child: Text(
//             'Continue',
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.WHITE_PRIMARY,
//               Constant.FONT_WEIGHT_500,
//               Constant.CONTAINER_SIZE_16,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _handleContinuePressed() async {
//     await Utils.showCustomDialogueBox(
//       context: context,
//       title: 'Credit Request',
//       message:
//           "Are you sure you want to send ${widget.userName} credit request?",
//       onConfirm: () async {
//         final networkConnected =
//             await ref.read(networkProvider.notifier).isNetworkAvailable();

//         if (!networkConnected) {
//           Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
//           return;
//         }

//         try {
//           if (!mounted) return;
//           setState(() => _isLoading = true);

//           final params = {
//             'jsonData': widget.vehicleDetails
//                 .map((e) => e.fillType?.toLowerCase() == 'jar'
//                     ? (widget.isEdit ? e.toJarJson() : e.toJarMap())
//                     : (widget.isEdit ? e.toJson() : e.toMap()))
//                 .toList(),
//             'url': widget.isEdit
//                 ? "${NetworkUrl.updateFuelCreditRequestUrl}?customerId=${widget.customerId}"
//                 : NetworkUrl.addCreditRequestUrl,
//           };

//           final responseData = widget.isEdit
//               ? await ref
//                   .read(updateCreditCustomerRequestProvider(params).future)
//               : await ref.read(creditCustomerRequestProvider(params).future);

//           final message = responseData.message?.isNotEmpty == true
//               ? responseData.message
//               : responseData.error?.isNotEmpty == true
//                   ? responseData.error
//                   : "Something went wrong.";

//           if (!mounted) return;
//           Utils.showToasts(
//             message!,
//             context,
//             ToastGravity.CENTER,
//           );

//           if (responseData.statusCode == 200) {
//             ref.invalidate(getCreditListProvider);
//             ref.invalidate(getFuelCreditDetailsProvider);

//             if (userType != "CUSTOMER_ATTENDANT") {
//               NavUtil.navigateToWithReplacement(
//                 context,
//                 const AdminCreditListScreen(),
//               );
//             } else {
//               NavUtil.navigateToWithReplacement(
//                 context,
//                 const CreditScreen(),
//               );
//             }
//           }
//         } catch (e, st) {
//           Utils.printLog("Error in credit request: $e\n$st");
//         } finally {
//           if (mounted) setState(() => _isLoading = false);
//         }
//       },
//     );
//   }

//   Widget _buildVehicleListVidget() {
//     return ListView.builder(
//       key: ValueKey(selectedVehicle),
//       itemCount: widget.vehicleDetails.length,
//       itemBuilder: (context, index) {
//         final vehicle = widget.vehicleDetails[index];
//         final vehicleNumber = vehicle.vehicleNumber;
//         final isSelected = selectedVehicle == vehicleNumber;

//         return Container(
//           margin: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//           decoration: isSelected
//               ? AppStyles.cardContainerDecoration(context)
//               : AppStyles.listCardContainerDecoration(context),
//           child: Theme(
//             data: Theme.of(context).copyWith(
//               dividerColor: Colors.transparent,
//             ),
//             child: ExpansionTile(
//               showTrailingIcon: false,
//               tilePadding: EdgeInsets.all(Constant.SIZE_00),
//               key: ValueKey(vehicleNumber),
//               initiallyExpanded: isSelected,
//               onExpansionChanged: (expanded) {
//                 setState(() {
//                   selectedVehicle = expanded ? vehicleNumber : null;
//                 });
//               },
//               title: Padding(
//                 padding: const EdgeInsets.only(right: 8.0, left: 12),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         "${index + 1}. ${vehicleNumber.trim().isNotEmpty ? vehicleNumber : (vehicle.driverFullName ?? '-')}",
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_500,
//                           Constant.CONTAINER_SIZE_18,
//                         ),
//                       ),
//                     ),
//                     Icon(
//                       isSelected
//                           ? Icons.keyboard_arrow_up
//                           : Icons.keyboard_arrow_down,
//                       color: Constant.BLACK_PRIMARY,
//                       size: Constant.CONTAINER_SIZE_28,
//                     ),
//                   ],
//                 ),
//               ),
//               children: [
//                 _buildRow("Fuel Type", vehicle.fuelType),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 8.0),
//                   child: DividerWidget(),
//                 ),
//                 _buildRow("Fill Type", vehicle.fillType),
//                 const Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 8.0),
//                   child: DividerWidget(),
//                 ),
//                 vehicle.fullTank
//                     ? _buildRow("Liters", "Full Tank")
//                     : _buildRow(
//                         "Liters",
//                         vehicle.requestedLiters,
//                       ),
//                 if (vehicle.price != null && !vehicle.fullTank) ...[
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 8.0),
//                     child: DividerWidget(),
//                   ),
//                   _buildRow("Amount", vehicle.price),
//                 ],
//                 SizedBox(height: Constant.CONTAINER_SIZE_14),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildHeaderWidhget() {
//     return Padding(
//       padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//       child: Text(
//         widget.userName,
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_PRIMARY,
//           Constant.FONT_WEIGHT_600,
//           Constant.CONTAINER_SIZE_24,
//         ),
//       ),
//     );
//   }

//   Widget _buildNoDataFoundWidget() {
//     return Center(
//       child: Text(
//         "No vehicles available",
//         style: AppStyles.customTextStyle(
//           context,
//           Constant.BLACK_SECONDARY,
//           Constant.FONT_WEIGHT_500,
//           Constant.CONTAINER_SIZE_16,
//         ),
//       ),
//     );
//   }

//   Widget _buildRow(String label, dynamic value) {
//     final displayValue =
//         (value == null || value.toString().isEmpty) ? "-" : value.toString();

//     return Padding(
//       padding: EdgeInsets.symmetric(
//         vertical: Constant.SIZE_04,
//         horizontal: Constant.CONTAINER_SIZE_16,
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(
//               label,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//           const Text(":"),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(
//                 displayValue,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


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
    Utils.printLog("user role == ${userType}");
  }

  // -------------------------
  // FORMAT TO 2 DECIMAL PLACES
  // -------------------------
  String formatToTwoDecimal(dynamic value) {
    if (value == null) return "-";
    final parsed = double.tryParse(value.toString());
    if (parsed == null) return value.toString();
    return parsed.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Preview",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => NavUtil.onBackPressed(context),
        ),
      ),
      body: Stack(
        children: [
          Container(
            color: Constant.WHITE_SECONDARY,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderWidhget(),
                Expanded(
                  child: widget.vehicleDetails.isEmpty
                      ? _buildNoDataFoundWidget()
                      : _buildVehicleListVidget(),
                ),
              ],
            ),
          ),

          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Constant.transparent,
                child: Center(child: ColorLoader3()),
              ),
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildContinueButton(),
    );
  }

  Widget _buildContinueButton() {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        boxShadow: [
          BoxShadow(
            color: Constant.BLACK_PRIMARY.withOpacity(0.1),
            spreadRadius: 3,
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: Platform.isIOS
            ? EdgeInsets.symmetric(
                vertical: Constant.CONTAINER_SIZE_20,
                horizontal: Constant.CONTAINER_SIZE_20)
            : EdgeInsets.all(Constant.SIZE_08),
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
              Constant.FONT_WEIGHT_500,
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

  Widget _buildVehicleListVidget() {
    return ListView.builder(
      key: ValueKey(selectedVehicle),
      itemCount: widget.vehicleDetails.length,
      itemBuilder: (context, index) {
        final vehicle = widget.vehicleDetails[index];
        final vehicleNumber = vehicle.vehicleNumber;
        final isSelected = selectedVehicle == vehicleNumber;

        return Container(
          margin: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          decoration: isSelected
              ? AppStyles.cardContainerDecoration(context)
              : AppStyles.listCardContainerDecoration(context),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              showTrailingIcon: false,
              tilePadding: EdgeInsets.zero,
              key: ValueKey(vehicleNumber),
              initiallyExpanded: isSelected,
              onExpansionChanged: (expanded) {
                setState(() {
                  selectedVehicle = expanded ? vehicleNumber : null;
                });
              },
              title: Padding(
                padding: const EdgeInsets.only(right: 8.0, left: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "${index + 1}. ${vehicleNumber.trim().isNotEmpty ? vehicleNumber : (vehicle.driverFullName ?? '-')}",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_18,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Constant.BLACK_PRIMARY,
                      size: Constant.CONTAINER_SIZE_28,
                    ),
                  ],
                ),
              ),
              children: [
                _buildRow("Fuel Type", vehicle.fuelType),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: DividerWidget(),
                ),
                _buildRow("Fill Type", vehicle.fillType),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: DividerWidget(),
                ),

                // Liters — Apply 2 decimals if numeric
                vehicle.fullTank
                    ? _buildRow("Liters", "Full Tank")
                    : _buildRow("Liters", formatToTwoDecimal(vehicle.requestedLiters)),

                if (vehicle.price != null && !vehicle.fullTank) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: DividerWidget(),
                  ),

                  // Amount — Apply 2 decimals
                  _buildRow("Amount", formatToTwoDecimal(vehicle.price)),
                ],
                SizedBox(height: Constant.CONTAINER_SIZE_14),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderWidhget() {
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Text(
        widget.userName,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600,
          Constant.CONTAINER_SIZE_24,
        ),
      ),
    );
  }

  Widget _buildNoDataFoundWidget() {
    return Center(
      child: Text(
        "No vehicles available",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildRow(String label, dynamic value) {
    final displayValue =
        (value == null || value.toString().isEmpty) ? "-" : value.toString();

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Constant.SIZE_04,
        horizontal: Constant.CONTAINER_SIZE_16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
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
                  Constant.FONT_WEIGHT_500,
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
