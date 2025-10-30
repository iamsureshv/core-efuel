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
    final creditDetailsAsync =
        ref.watch(getApprovalFuelCreditDetailsProvider(params));

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Stack(children: [
        _buildBody(context, width, creditDetailsAsync),
        if (_isLoading) const Center(child: ColorLoader3())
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
        loading: () => const Center(child: ColorLoader3()),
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
            GestureDetector(
              onTap: () => NavUtil.navigateToPushScreen(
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
            const SizedBox(height: 5),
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
          final quantity = double.tryParse(value);

          if (quantity == null || quantity <= 0.0) {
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
                  // ignore: use_build_context_synchronously
                  NavUtil.onBackPressed(context);
                  ref.invalidate(getCreditAndSalaryApprovalListProvider);
                  ref.invalidate(getApprovedRequestProvider);
                  ref.invalidate(getShiftLitProvider);

                  // ignore: use_build_context_synchronously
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
      child: Text(StringsUtil.APPROVE_TEXT,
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
      builder: (_) => RejectedApprovalBottomSheet(
          id: id, requestData: requestData, remarks: _remarkController.text),
    );
  }
}
