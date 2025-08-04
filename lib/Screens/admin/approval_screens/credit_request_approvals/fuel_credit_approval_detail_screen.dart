import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/fuel_vehicle_tile.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/reject_approval_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';

class FuelCreditApprovalDetailScreen extends ConsumerStatefulWidget {
  final int id;
  final String date;
  final int loginUserId;

  const FuelCreditApprovalDetailScreen({
    required this.id,
    required this.date,
    required this.loginUserId,
    super.key,
  });

  @override
  ConsumerState<FuelCreditApprovalDetailScreen> createState() =>
      _FuelCreditApprovalDetailScreenState();
}

class _FuelCreditApprovalDetailScreenState
    extends ConsumerState<FuelCreditApprovalDetailScreen> {
  final _remarkController = TextEditingController();
  final Map<String, TextEditingController> _quantityControllers = {};
  bool _isLoading = false;
  String? _selectedVehicle;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final params = jsonEncode({
      'id': widget.id.toString(),
      'partUrl': "efuel/credit/getcreditdetails?",
      'createdDate': _formatApiDate(widget.date),
      'creditReqType': "FUEL",
    });
    final creditDetailsAsync = ref.watch(getFuelCreditDetailsProvider(params));

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Stack(children: [
        _buildBody(context, width, creditDetailsAsync),
        if (_isLoading) Center(child: ColorLoader3())
      ]),
      bottomNavigationBar: _buildBottomBar(context, creditDetailsAsync),
    );
  }

  _buildAppBar(BuildContext context) {
    return CustomAppBar(
      title: "Credit Approval",
      backgroundColor: Constant.WHITE_SECONDARY,
      leading: IconButton(
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        onPressed: () => NavUtil.onBackPressed(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context, double width,
      AsyncValue<List<ViewFuelCreditPendingApprovalModel>> creditDetailsAsync) {
    return Container(
      width: width,
      color: Constant.WHITE_SECONDARY,
      child: creditDetailsAsync.when(
        data: (data) => data == null
            ? const Center(child: Text("No Data Available"))
            : _buildDetailsContent(context, data),
        loading: () => Center(child: ColorLoader3()),
        error: (err, _) => Center(
            child: Padding(
          padding: EdgeInsets.all(Constant.SIZE_10),
          child: Text(err.toString(),
              textAlign: TextAlign.center,
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16)),
        )),
      ),
    );
  }

  Widget _buildDetailsContent(
      BuildContext context, List<ViewFuelCreditPendingApprovalModel> data) {
    final details = data.first;
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16,
          vertical: Constant.CONTAINER_SIZE_24),
      child: Column(
        children: [
          _buildHeader(context, details),
          SizedBox(height: Constant.SIZE_10),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildVehicleList(context, details),
                  SizedBox(height: Constant.SIZE_10),
                  _buildRemarksSection(context)
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, ViewFuelCreditPendingApprovalModel details) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(details.customerName ?? "",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_24)),
              Text(details.createdBy ?? "",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => NavUtil.navigateToPushScreen(
                  context,
                  TransactionDetailsScreen(
                    idViewOnly: true,
                    customerId: details.customerId ?? 0,
                    customerName: details.customerName ?? "",
                  )),
              child: Text(StringsUtil.VIEW_DETAILS,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14)),
            ),
            Text(Utils.toSlashDateFormat(details.createdDate ?? ""),
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_16)),
          ],
        ),
      ],
    );
  }

  Widget _buildVehicleList(
      BuildContext context, ViewFuelCreditPendingApprovalModel details) {
    final vehicles = details.vehicleDetails ?? [];
    return ListView.builder(
      key: Key(_selectedVehicle.toString()),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final request = vehicles[index];
        final controller = _quantityControllers.putIfAbsent(
            request.creditId.toString(), () => TextEditingController());

        return FuelVehicleTile(
          request: request,
          controller: controller,
          selected: _selectedVehicle == request.vehicleNumber,
          onExpansionChanged: (expanded) {
            setState(() =>
                _selectedVehicle = expanded ? request.vehicleNumber : null);
          },
        );
      },
    );
  }

  Widget _buildRemarksSection(BuildContext context) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_12),
            child: Text(StringsUtil.REMARKS_TEXT,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_20)),
          ),
          Padding(
            padding: EdgeInsets.all(Constant.SIZE_08),
            child: CommonTextFieldWidget(
              header: "",
              placeholder: StringsUtil.ENTER_TEXT,
              errorText: null,
              controller: _remarkController,
              maxLines: Constant.MAX_LINE_3,
              maxLength: 500,
              isTransparent: true,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context,
      AsyncValue<List<ViewFuelCreditPendingApprovalModel>> creditDetailsAsync) {
    return Container(
      color: Constant.WHITE_PRIMARY,
      height: Constant.CONTAINER_SIZE_80,
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: Row(
        children: [
          Expanded(child: _buildRejectButton(context, creditDetailsAsync)),
          SizedBox(width: Constant.SIZE_10),
          Expanded(child: _buildApproveButton(context, creditDetailsAsync)),
        ],
      ),
    );
  }

  Widget _buildRejectButton(BuildContext context,
      AsyncValue<List<ViewFuelCreditPendingApprovalModel>> creditDetailsAsync) {
    return OutlinedButton(
      onPressed: () => creditDetailsAsync.when(
        data: (data) {
          if (data.first.vehicleDetails == null) return;
          final requestData = data.first.vehicleDetails!
              .map((e) => {'creditId': e.creditId})
              .toList();
          _showRejectionBottomSheet(context, widget.id, requestData);
        },
        loading: () {},
        error: (_, __) {},
      ),
      style: AppStyles.errorOutlineButtonStyle(),
      child: Text(StringsUtil.REJECT,
          style: AppStyles.customTextStyle(
              context, Constant.RED_PRIMARY, FontWeight.w500, 16)),
    );
  }

  Widget _buildApproveButton(BuildContext context,
      AsyncValue<List<ViewFuelCreditPendingApprovalModel>> creditDetailsAsync) {
    return ElevatedButton(
      style: AppStyles.alertBoxButtonStyle(),
      onPressed: () async {
        final data = creditDetailsAsync.valueOrNull;
        if (data == null || data.first.vehicleDetails == null) return;

        for (final request in data.first.vehicleDetails!) {
          if (request.price == 0.0) continue;

          final value =
              _quantityControllers[request.creditId.toString()]?.text ?? '';
          final quantity = int.tryParse(value);

          if (quantity == null || quantity <= 0) {
            Utils.showToasts("Please enter a valid liters for all items.",
                context, ToastGravity.CENTER);
            return;
          }
        }

        Utils.showCustomDialogueBox(
          context: context,
          title: "Confirm Approval?",
          message:
              "Are you sure you want to approve this? This action cannot be undone.",
          onConfirm: () async {
            setState(() => _isLoading = true);

            creditDetailsAsync.when(
              data: (data) async {
                if (data == null || data.first.vehicleDetails == null) return;

                final requestData = data.first.vehicleDetails!
                    .map((req) => {
                          'creditId': req.creditId,
                          'vehicleId': req.vehicleId,
                          'approveLitres': int.tryParse(
                                  _quantityControllers[req.creditId.toString()]
                                          ?.text ??
                                      '0') ??
                              0,
                        })
                    .toList();

                final params = {
                  'jsonData': requestData,
                  'url':
                      "${NetworkUrl.creditApproveUrl}?customerId=${widget.id}&approve=true&approverId=${widget.loginUserId}",
                };

                final response =
                    await ref.read(approveCreditRequestProvider(params).future);

                final message = response.message?.isNotEmpty == true
                    ? response.message
                    : response.error;

                if (message != null && message.isNotEmpty) {
                  NavUtil.onBackPressed(context);
                  ref.invalidate(getCreditAndSalaryApprovalListProvider);
                  ref.invalidate(getApprovedRequestProvider);
                  ref.invalidate(getShiftLitProvider);

                  Utils.showToasts(message, context, ToastGravity.CENTER);
                }

                if (mounted) setState(() => _isLoading = false);
              },
              loading: () {},
              error: (_, __) {},
            );
          },
        );
      },
      child: Text(StringsUtil.APPROVED_TEXT,
          style: AppStyles.customTextStyle(context, Constant.WHITE_PRIMARY,
              FontWeight.w500, Constant.CONTAINER_SIZE_16)),
    );
  }

  String _formatApiDate(String date) {
    try {
      final parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
      return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
    } catch (_) {
      return date;
    }
  }

  void _showRejectionBottomSheet(
      BuildContext context, int id, List<Map<String, dynamic>> requestData) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Constant.CONTAINER_SIZE_16)),
      ),
      builder: (_) =>
          RejectedApprovalBottomSheet(id: id, requestData: requestData),
    );
  }
} 


// import 'package:efuelsoft/Screens/admin/approval_screens/credit_request_approvals/reject_approval_bottom_sheet.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// class FuelCreditApprovalDetailScreen extends ConsumerStatefulWidget {
//   final int id;
//   final String date;
//   final int loginUserId;

//   const FuelCreditApprovalDetailScreen({
//     required this.id,
//     required this.date,
//     required this.loginUserId,
//     super.key,
//   });

//   @override
//   FuelApprovedRequestFuelDetailsState createState() =>
//       FuelApprovedRequestFuelDetailsState();
// }

// class FuelApprovedRequestFuelDetailsState
//     extends ConsumerState<FuelCreditApprovalDetailScreen> {
//   bool formValid = false;
//   // Text controllers for input fields
//   final TextEditingController _remarkController = TextEditingController();
//   Map<String, TextEditingController> quantityControllers = {};
//   Map<String, List<String>> vehicleImages = {};
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//   }

//   String? selectedVehicle;

//   String _formatApiDate(String date) {
//     try {
//       final DateTime parsedDate = DateFormat("dd-MM-yyyy HH:mm").parse(date);
//       return DateFormat("dd-MM-yyyy HH:mm").format(parsedDate);
//     } catch (e) {
//       return date;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     var params = jsonEncode({
//       'id': widget.id.toString(),
//       'partUrl': "efuel/credit/getcreditdetails?",
//       "createdDate": _formatApiDate(widget.date),
//       'creditReqType': "FUEL"
//     });

//     final creditDetailsAsync = ref.watch(getFuelCreditDetailsProvider(params));
//     final width = MediaQuery.of(context).size.width;
 
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: "Credit Approval",
//         backgroundColor: Constant.WHITE_SECONDARY,
//         leading: IconButton(
//           onPressed: () {
//             NavUtil.onBackPressed(context);
//           },
//           icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
//         ),
//       ),
//       body: Stack(
//         children: [
//           Container(
//             width: width,
//             color: Constant.WHITE_SECONDARY,
//             child: creditDetailsAsync.when(
//               data: (data) {
//                 if (data == null) {
//                   return const Center(child: Text("No Data Available"));
//                 }
//                 return Padding(
//                   padding: EdgeInsets.symmetric(
//                       horizontal: Constant.CONTAINER_SIZE_16,
//                       vertical: Constant.CONTAINER_SIZE_24),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Align(
//                                   alignment: Alignment.centerLeft,
//                                   child: Text(
//                                     data.first.customerName ?? "",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_PRIMARY,
//                                         Constant.FONT_WEIGHT_600,
//                                         Constant.CONTAINER_SIZE_24),
//                                   ),
//                                 ),
//                                 Align(
//                                   alignment: Alignment.centerLeft,
//                                   child: Text(
//                                     data.first.createdBy ?? "",
//                                     style: AppStyles.customTextStyle(
//                                         context,
//                                         Constant.BLACK_SECONDARY,
//                                         Constant.FONT_WEIGHT_500,
//                                         Constant.CONTAINER_SIZE_18),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Column(
//                             children: [
//                               TextButton(
//                                 onPressed: () {
//                                   NavUtil.navigateToPushScreen(
//                                       context,
//                                       TransactionDetailsScreen(
//                                         idViewOnly: true,
//                                         customerId: data.first.customerId ?? 0,
//                                         customerName:
//                                             data.first.customerName ?? "",
//                                       ));
//                                 },
//                                 child: Text(
//                                   StringsUtil.VIEW_DETAILS,
//                                   style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.GREEN_PRIMARY,
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_14),
//                                 ),
//                               ),
//                               Align(
//                                 alignment: Alignment.centerLeft,
//                                 child: Text(
//                                   Utils.toSlashDateFormat(
//                                       data.first.createdDate ?? ""),
//                                   style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_SECONDARY,
//                                       Constant.FONT_WEIGHT_400,
//                                       Constant.CONTAINER_SIZE_16),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       SizedBox(
//                         height: Constant.SIZE_10,
//                       ),
//                       Expanded(
//                         child: SingleChildScrollView(
//                           child: Column(
//                             children: [
//                               ListView.builder(
//                                 key: Key(selectedVehicle.toString()),
//                                 itemCount: data.first.vehicleDetails!.length,
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 shrinkWrap: true,
//                                 itemBuilder: (context, index) {
//                                   var request =
//                                       data.first.vehicleDetails![index];
//                                   quantityControllers.putIfAbsent(
//                                       request.creditId.toString(),
//                                       () => TextEditingController());
//                                   return Container(
//                                     decoration: selectedVehicle !=
//                                             request.vehicleNumber
//                                         ? AppStyles.listCardContainerDecoration(
//                                             context)
//                                         : AppStyles.cardContainerDecoration(
//                                             context),
//                                     margin:
//                                         const EdgeInsets.symmetric(vertical: 8),
//                                     child: Theme(
//                                       data: Theme.of(context).copyWith(
//                                           dividerColor: Constant.transparent),
//                                       child: ExpansionTile(
//                                         key: Key(request.vehicleNumber ?? ""),
//                                         initiallyExpanded: selectedVehicle ==
//                                             request.vehicleNumber,
//                                         onExpansionChanged: (isExpanded) {
//                                           setState(() {
//                                             selectedVehicle = isExpanded
//                                                 ? request.vehicleNumber
//                                                 : null;
//                                           });
//                                         },
//                                         title: Text(
//                                           "${index + 1}. ${request.vehicleNumber!.isNotEmpty ? request.vehicleNumber : request.recipientName}",
//                                           style: AppStyles.customTextStyle(
//                                               context,
//                                               Constant.BLACK_PRIMARY,
//                                               FontWeight.w500,
//                                               Constant.CONTAINER_SIZE_18),
//                                         ),
//                                         children: [
//                                           buildRowsKeyValue(
//                                               "Fuel Type ", request.fuelType),
//                                           const DividerWidget(),
//                                           buildRowsKeyValue(
//                                               "Fill Type ", request.fillType),
//                                           const DividerWidget(),
//                                           buildRowsKeyValue(
//                                             "Request Litres",
//                                             request.price == 0.0
//                                                 ? "Full Tank"
//                                                 : request.requestedLitres
//                                                     .toString(),
//                                           ),
//                                           SizedBox(
//                                             height: Constant.SIZE_05,
//                                           ),
//                                           if (request.price.toString() != "0.0")
//                                             buildRowsKeyValue("Amount ",
//                                                 request.price.toString()),
//                                           SizedBox(
//                                             height: Constant.SIZE_05,
//                                           ),
//                                           if (request.price.toString() != "0.0")
//                                             Padding(
//                                               padding:
//                                                   const EdgeInsets.symmetric(
//                                                       horizontal: 16),
//                                               child: Align(
//                                                 alignment: Alignment.topLeft,
//                                                 child: Text("Approve Liters*",
//                                                     style: AppStyles.customTextStyle(
//                                                         context,
//                                                         Constant
//                                                             .BLACK_SECONDARY,
//                                                         FontWeight.w400,
//                                                         Constant
//                                                             .CONTAINER_SIZE_16)),
//                                               ),
//                                             ),
//                                           if (request.price.toString() != "0.0")
//                                             Padding(
//                                               padding:
//                                                   const EdgeInsets.all(8.0),
//                                               child: TextField(
//                                                 controller: quantityControllers[
//                                                     request.creditId
//                                                         .toString()],
//                                                 inputFormatters: [
//                                                   FilteringTextInputFormatter
//                                                       .digitsOnly,
//                                                   FilteringTextInputFormatter
//                                                       .deny(StringsUtil
//                                                           .EMOJI_DENY_REGEX)
//                                                 ],
//                                                 style:
//                                                     AppStyles.customTextStyle(
//                                                   context,
//                                                   Constant.BLACK_PRIMARY,
//                                                   Constant.FONT_WEIGHT_400,
//                                                   Constant.CONTAINER_SIZE_14,
//                                                 ),
//                                                 keyboardType: TextInputType
//                                                     .visiblePassword,
//                                                 decoration: InputDecoration(
//                                                   contentPadding:
//                                                       EdgeInsets.symmetric(
//                                                           vertical: Constant
//                                                               .CONTAINER_SIZE_10,
//                                                           horizontal: Constant
//                                                               .CONTAINER_SIZE_10),
//                                                   hintText:
//                                                       StringsUtil.ENTER_TEXT,
//                                                   hintStyle:
//                                                       AppStyles.customTextStyle(
//                                                     context,
//                                                     Constant.GREYISH_BLUE,
//                                                     Constant.FONT_WEIGHT_400,
//                                                     Constant.CONTAINER_SIZE_14,
//                                                   ),
//                                                   filled: true,
//                                                   fillColor:
//                                                       Constant.WHITE_SECONDARY,
//                                                   border: OutlineInputBorder(
//                                                     borderRadius: BorderRadius
//                                                         .circular(Constant
//                                                             .CONTAINER_SIZE_10),
//                                                     borderSide:
//                                                         const BorderSide(
//                                                       color: Constant
//                                                           .BLACK_SECONDARY,
//                                                       width: 0.3,
//                                                     ),
//                                                   ),

//                                                   // Focused Border (When clicked)
//                                                   focusedBorder:
//                                                       OutlineInputBorder(
//                                                     borderRadius: BorderRadius
//                                                         .circular(Constant
//                                                             .CONTAINER_SIZE_10),
//                                                     borderSide:
//                                                         const BorderSide(
//                                                       color: Constant
//                                                           .GREEN_PRIMARY,
//                                                       width: 1.5,
//                                                     ),
//                                                   ),

//                                                   enabledBorder:
//                                                       OutlineInputBorder(
//                                                     borderRadius: BorderRadius
//                                                         .circular(Constant
//                                                             .CONTAINER_SIZE_10),
//                                                     borderSide:
//                                                         const BorderSide(
//                                                       color: Constant
//                                                           .BLACK_SECONDARY,
//                                                       width: 0.2,
//                                                     ),
//                                                   ),

//                                                   // Error Border
//                                                   errorBorder:
//                                                       OutlineInputBorder(
//                                                     borderRadius: BorderRadius
//                                                         .circular(Constant
//                                                             .CONTAINER_SIZE_10),
//                                                     borderSide:
//                                                         const BorderSide(
//                                                       color:
//                                                           Constant.RED_PRIMARY,
//                                                       width: 1.5,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 onChanged: (value) {
//                                                   setState(() {
//                                                     final requested = request
//                                                             .requestedLitres ??
//                                                         0.0;

//                                                     final approved =
//                                                         double.tryParse(
//                                                                 value.trim()) ??
//                                                             0;
//                                                     if (approved > requested) {
//                                                       Utils.showToasts(
//                                                         "Approved Litres must be less than Requested Litres",
//                                                         context,
//                                                         ToastGravity.CENTER,
//                                                       );
//                                                       quantityControllers[
//                                                               request.creditId
//                                                                   .toString()]!
//                                                           .clear();
//                                                     }
//                                                   });
//                                                 },
//                                               ),
//                                             ),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                               SizedBox(
//                                 height: Constant.SIZE_10,
//                               ),
//                               Container(
//                                 decoration:
//                                     AppStyles.cardContainerDecoration(context),
//                                 child: Column(
//                                   children: [
//                                     Align(
//                                       alignment: Alignment.centerLeft,
//                                       child: Padding(
//                                         padding: EdgeInsets.all(
//                                             Constant.CONTAINER_SIZE_12),
//                                         child: Text(
//                                           StringsUtil.REMARKS_TEXT,
//                                           style: AppStyles.customTextStyle(
//                                               context,
//                                               Constant.BLACK_PRIMARY,
//                                               Constant.FONT_WEIGHT_600,
//                                               Constant.CONTAINER_SIZE_20),
//                                         ),
//                                       ),
//                                     ),
//                                     Padding(
//                                       padding: EdgeInsets.all(Constant.SIZE_08),
//                                       child: CommonTextFieldWidget(
//                                         header: "",
//                                         placeholder: StringsUtil.ENTER_TEXT,
//                                         errorText: null,
//                                         controller: _remarkController,
//                                         maxLines: Constant.MAX_LINE_3,
//                                         maxLength: 500,
//                                         isTransparent: true,
//                                       ),
//                                     ),
//                                     SizedBox(height: Constant.SIZE_10)
//                                   ],
//                                 ),
//                               )
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//               loading: () => Center(child: ColorLoader3()),
//               error: (err, stack) => Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(Constant.SIZE_10),
//                   child: Text(
//                     err.toString(),
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           if (_isLoading) SizedBox(child: Center(child: ColorLoader3())),
//         ],
//       ),
//       bottomNavigationBar: Container(
//         margin: const EdgeInsets.all(0),
//         color: Constant.WHITE_PRIMARY,
//         height: Constant.CONTAINER_SIZE_80,
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
//           child: Row(
//             children: [
//               Expanded(
//                 child: OutlinedButton(
//                   onPressed: () {
//                     FocusScope.of(context).unfocus();
//                     creditDetailsAsync.when(
//                       data: (data) async {
//                         if (data == null || data.first.vehicleDetails == null) {
//                           return;
//                         }

//                         // Creating requestData from vehicleDetails
//                         List<Map<String, dynamic>> requestData =
//                             data.first.vehicleDetails!.map((request) {
//                           return {
//                             "creditId": request.creditId,
//                           };
//                         }).toList();

//                         showRejectionBottomSheet(
//                             context, widget.id, requestData);
//                       },
//                       loading: () =>
//                            Center(child: ColorLoader3()),
//                       error: (err, stack) => Center(child: Text("$err")),
//                     );
//                   },
//                   style: AppStyles.errorOutlineButtonStyle(),
//                   child: Text(
//                     StringsUtil.REJECT,
//                     style: AppStyles.customTextStyle(
//                         context, Constant.RED_PRIMARY, FontWeight.w500, 16),
//                   ),
//                 ),
//               ),
//               SizedBox(width: Constant.SIZE_10),
//               Expanded(
//                 child: ElevatedButton(
//                   style: AppStyles.alertBoxButtonStyle(),
//                   onPressed: () async {
//                     FocusScope.of(context).unfocus();

//                     final data = creditDetailsAsync.valueOrNull;
//                     if (data == null || data.first.vehicleDetails == null) {
//                       return;
//                     }

//                     for (final request in data.first.vehicleDetails!) {
//                       // Skip validation if price is 0.0
//                       if (request.price == 0.0) continue;

//                       final text =
//                           quantityControllers[request.creditId.toString()]
//                                   ?.text ??
//                               '';
//                       final quantity = int.tryParse(text);

//                       if (quantity == null || quantity <= 0) {
//                         Utils.showToasts(
//                           "Please enter a valid liters for all items.",
//                           context,
//                           ToastGravity.CENTER,
//                         );
//                         return;
//                       }
//                     }

//                     // ✅ All quantities valid, show confirmation dialog
//                     Utils.showCustomDialogueBox(
//                       context: context,
//                       title: "Confirm Approval?",
//                       message:
//                           "Are you sure you want to approve this? This action cannot be undone.",
//                       onConfirm: () {
//                         setState(() {
//                           _isLoading = true;
//                         });

//                         creditDetailsAsync.when(
//                           data: (data) async {
//                             if (data == null ||
//                                 data.first.vehicleDetails == null) return;

//                             List<Map<String, dynamic>> requestData =
//                                 data.first.vehicleDetails!.map((request) {
//                               return {
//                                 "creditId": request.creditId,
//                                 "vehicleId": request.vehicleId,
//                                 "approveLitres": int.tryParse(
//                                         quantityControllers[
//                                                     request.creditId.toString()]
//                                                 ?.text ??
//                                             '0') ??
//                                     0,
//                               };
//                             }).toList();

//                             final params = {
//                               'jsonData': requestData,
//                               'url':
//                                   "${NetworkUrl.creditApproveUrl}?customerId=${widget.id}&approve=true&approverId${widget.loginUserId}",
//                             };

//                             Utils.printLog("Json Params: $params");

//                             final responseData = await ref.read(
//                                 approveCreditRequestProvider(params).future);

//                             if (responseData != null) {
//                               String? message =
//                                   responseData.message?.isNotEmpty == true
//                                       ? responseData.message
//                                       : responseData.error;

//                               Utils.printLog("Final Message: $message");

//                               if (message != null && message.isNotEmpty) {
//                                 setState(() {
//                                   _isLoading = false;
//                                 });

//                                 // ignore: use_build_context_synchronously
//                                 NavUtil.onBackPressed(context);
//                                 ref.invalidate(
//                                     getCreditAndSalaryApprovalListProvider);
//                                 ref.invalidate(getApprovedRequestProvider);

//                                 Utils.showToasts(
//                                     message,
//                                     // ignore: use_build_context_synchronously
//                                     context,
//                                     ToastGravity.CENTER);
//                               }

//                               ref.invalidate(getShiftLitProvider);

//                               if (mounted) {
//                                 setState(() {
//                                   _isLoading = false;
//                                 });
//                               }
//                             }
//                           },
//                           loading: () => Center(child: ColorLoader3()),
//                           error: (err, stack) => Center(child: Text("$err")),
//                         );
//                       },
//                     );
//                   },
//                   child: Text(
//                     StringsUtil.APPROVED_TEXT,
//                     style: AppStyles.customTextStyle(
//                         context,
//                         Constant.WHITE_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_16),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   showRejectionBottomSheet(BuildContext context, int id, requestData) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//             top: Radius.circular(Constant.CONTAINER_SIZE_16)),
//       ),
//       builder: (context) {
//         return RejectedApprovalBottomSheet(id: id, requestData: requestData);
//       },
//     );
//   }

//   Widget buildRowsKeyValue(String label, dynamic value) {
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
