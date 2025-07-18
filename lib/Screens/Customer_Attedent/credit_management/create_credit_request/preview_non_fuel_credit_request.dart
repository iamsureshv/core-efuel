import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';

class PreviewNonFuelCreditScreen extends ConsumerStatefulWidget {
  final NonFuelVehicleListModel vehicleDetails;
  final List<NonFuelProduct> lubricants;
  final double total;
  final String userName;
  final int customerId;
  final bool isEdit;

  const PreviewNonFuelCreditScreen({
    Key? key,
    required this.vehicleDetails,
    required this.lubricants,
    required this.total,
    required this.userName,
    required this.customerId,
    required this.isEdit,
  }) : super(key: key);

  @override
  PreviewNonFuelCreditState createState() => PreviewNonFuelCreditState();
}

class PreviewNonFuelCreditState
    extends ConsumerState<PreviewNonFuelCreditScreen> {
  bool _isLoading = false;
  String userType = '';

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  Future<void> _getUserProfile() async {
    userType =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE) ??
            '';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            _buildBody(),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _buildBottomBar(),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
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
    );
  }

  Widget _buildBody() {
    final driverName = widget.vehicleDetails.driverFullName;
    final vehicleNumber = widget.vehicleDetails.vehicleNumber;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(widget.userName),
          _buildVehicleCard(driverName, vehicleNumber),
          const SizedBox(height: 16),
          ListView.builder(
            itemCount: widget.lubricants.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (_, index) {
              final lube = widget.lubricants[index];
              return _buildLubricantCard(
                lube.productCategory,
                lube.productName,
                lube.productType,
                lube.uomQuantity?.toString() ?? '',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_24,
        ),
      ),
    );
  }

  Widget _buildVehicleCard(String driverName, String vehicleNumber) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: AppStyles.listCardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCardTitle('Vehicle Details'),
            const SizedBox(height: 10),
            _buildDetailRow('Driver Full Name', driverName),
            const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
            _buildDetailRow('Vehicle Number', vehicleNumber),
          ],
        ),
      ),
    );
  }

  Widget _buildCardTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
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
          const SizedBox(width: 6),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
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
    );
  }

  Widget _buildLubricantCard(
      String category, String name, String type, String qty) {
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
                    category,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    name,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    type,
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
            Text(
              qty,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: Constant.WHITE_SECONDARY,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Total Amount: ${widget.total}',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _submitCreditRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: Constant.GREEN_PRIMARY,
              foregroundColor: Constant.WHITE_PRIMARY,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
              ),
            ),
            child: Text(
              "Send Request",
              style: AppStyles.customTextStyle(
                context,
                Constant.WHITE_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitCreditRequest() async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: 'Credit Card Request',
      message: 'Are you sure want to sent request to ${widget.userName}?',
      onConfirm: () async {
        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        setState(() => _isLoading = true);

        try {
          final params = {
            'jsonData': widget.isEdit
                ? [widget.vehicleDetails.toMapJsons()]
                : [widget.vehicleDetails.toJson()],
            'url': widget.isEdit
                ? "${NetworkUrl.updateNonFuelCreditRequestUrl}?customerId=${widget.customerId}"
                : NetworkUrl.addNonFuelCreditRequestUrl,
          };

          final response = widget.isEdit
              ? await ref
                  .read(updateCreditCustomerRequestProvider(params).future)
              : await ref
                  .read(creditNonFuelCustomerRequestProvider(params).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error?.isNotEmpty == true
                  ? response.error
                  : "Something went wrong.";

          // ignore: use_build_context_synchronously
          Utils.showToasts(message!, context, ToastGravity.CENTER);

          if (response.statusCode == 200) {
            ref.invalidate(getCreditListProvider);
            ref.invalidate(getNonFuelCreditDetailsProvider);

            final screen = userType == "MANAGER"
                ? const AdminCreditListScreen()
                : const CreditScreen();

            if (mounted) {
              NavUtil.navigateToWithReplacement(context, screen);
            }
          }
        } catch (e) {
          Utils.printLog('Error during request: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }
}



// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';
// // import 'package:fluttertoast/fluttertoast.dart';

// class PreviewNonFuelCreditScreen extends ConsumerStatefulWidget {
//   final NonFuelVehicleListModel vehicleDetails;
//   final List<NonFuelProduct> lubricants;
//   final double total;
//   final String userName;
//   final int customerId;

//   final bool isEdit;
//   const PreviewNonFuelCreditScreen(
//       {Key? key,
//       required this.vehicleDetails,
//       required this.lubricants,
//       required this.total,
//       required this.userName,
//       required this.customerId,
//       required this.isEdit})
//       : super(key: key);

//   @override
//   _PreviewNonFuelCreditState createState() => _PreviewNonFuelCreditState();
// }

// class _PreviewNonFuelCreditState
//     extends ConsumerState<PreviewNonFuelCreditScreen> {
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
//         resizeToAvoidBottomInset: false,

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
//                   Container(
//                     margin: const EdgeInsets.symmetric(horizontal: 16),
//                     decoration: AppStyles.listCardContainerDecoration(context),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Vehicle Details',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.BLACK_PRIMARY,
//                               FontWeight.w600,
//                               Constant.CONTAINER_SIZE_20,
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           _buildDetailRow('Driver Full Name',
//                               widget.vehicleDetails.driverFullName ?? 'N/A'),
//                           const Divider(
//                             color: Color(0xFFC6C6C6),
//                             thickness: 0.5,
//                           ),
//                           _buildDetailRow('Vehicle Number',
//                               widget.vehicleDetails.vehicleNumber ?? 'N/A'),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Expanded(
//                     child: ListView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: widget.lubricants.length,
//                       itemBuilder: (context, index) {
//                         final NonFuelProduct lubricant =
//                             widget.lubricants[index];

//                         return _buildLubricantCard(
//                           lubricant.productCategory ?? "",
//                           lubricant.productName ?? '',
//                           lubricant.productType ?? '',
//                           lubricant.uomQuantity.toString() ?? "",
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
//         floatingActionButton: Container(
//           margin: const EdgeInsets.all(0),
//           color: Constant.WHITE_SECONDARY,
//           child: Padding(
//             padding:
//                 EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Consumer(
//                     builder: (context, ref, child) {
//                       return Text('Total Amount: ${widget.total.toString()}',
//                           style: AppStyles.customTextStyle(
//                               context,
//                               Constant.BLACK_PRIMARY,
//                               Constant.FONT_WEIGHT_500,
//                               Constant.CONTAINER_SIZE_16));
//                     },
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     await Utils.showCustomDialogueBox(
//                       context: context,
//                       title: 'Credit Card Request',
//                       message:
//                           'Are you sure want to sent request to ${widget.userName}?',
//                       onConfirm: () async {
//                         final networkConnected = await ref
//                             .read(networkProvider.notifier)
//                             .isNetworkAvailable();

//                         if (!networkConnected) {
//                           Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
//                           return;
//                         } else {
//                           try {
//                             setState(() {
//                               _isLoading = true;
//                             });

//                             final params = {
//                               'jsonData': widget.isEdit
//                                   ? [widget.vehicleDetails.toMapJsons()]
//                                   : [widget.vehicleDetails.toJson()],
//                               'url': widget.isEdit
//                                   ? "${NetworkUrl.updateNonFuelCreditRequestUrl}?customerId=${widget.customerId}"
//                                   : NetworkUrl.addNonFuelCreditRequestUrl,
//                             };

//                             Utils.printLog("Json Params $params");
//                             final SuccessErrorMessageModel responseData;
//                             if (widget.isEdit) {
//                               responseData = await ref.read(
//                                   updateCreditCustomerRequestProvider(params)
//                                       .future);
//                             } else {
//                               responseData = await ref.read(
//                                   creditNonFuelCustomerRequestProvider(params)
//                                       .future);
//                             }

//                             final message =
//                                 (responseData.message?.isNotEmpty == true)
//                                     ? responseData.message
//                                     : (responseData.error?.isNotEmpty == true)
//                                         ? responseData.error
//                                         : "Something went wrong.";

//                             final statusCode = responseData.statusCode ?? 500;

//                             if (!mounted) return;

//                             Utils.showToasts(
//                               message!,
//                               // ignore: use_build_context_synchronously
//                               context,
//                               ToastGravity.CENTER,
//                             );

//                             setState(() => _isLoading = false);

//                             if (statusCode == 200) {
//                               ref.invalidate(getCreditListProvider);
//                               ref.invalidate(getNonFuelCreditDetailsProvider);
//                               if (userType == "MANAGER") {
//                                 NavUtil.navigateToWithReplacement(
//                                     // ignore: use_build_context_synchronously
//                                     context,
//                                     const AdminCreditListScreen());
//                               } else {
//                                 NavUtil.navigateToWithReplacement(
//                                     // ignore: use_build_context_synchronously
//                                     context,
//                                     const CreditScreen());
//                               }
//                             }
//                           } catch (e) {
//                             setState(() {
//                               _isLoading = false;
//                             });
//                             Utils.printLog(
//                                 'Error in Deletion button onPressed: $e');
//                           }
//                         }
//                       },
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Constant.GREEN_PRIMARY,
//                     foregroundColor: Constant.WHITE_PRIMARY,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(Constant.SIZE_10),
//                     ),
//                   ),
//                   child: Text(
//                     "Send Request",
//                     style: AppStyles.customTextStyle(
//                         context,
//                         Constant.WHITE_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_16),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(
//               title,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//           Text(
//             ":",
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_SECONDARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//           ),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(
//                 value,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLubricantCard(String productCategory, String productName,
//       String productType, String quantity) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: AppStyles.listCardContainerDecoration(context),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     productCategory,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_18,
//                     ),
//                   ),
//                   Text(
//                     productName,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                   ),
//                   Text(
//                     productType,
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w400,
//                       Constant.CONTAINER_SIZE_14,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 quantity,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
