import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/view_fuel_credit_pending_model.dart';

class CreditPendingApprovedFuel extends ConsumerStatefulWidget {
  final String name;
  final String date;
  final String company;
  final int id;
  final int creditId;

  const CreditPendingApprovedFuel({
    required this.id,
    required this.creditId,
    required this.name,
    required this.date,
    required this.company,
    super.key,
  });

  @override
  CreditPendingApprovedFuelState createState() =>
      CreditPendingApprovedFuelState();
}

class CreditPendingApprovedFuelState
    extends ConsumerState<CreditPendingApprovedFuel> {
  bool _isLoading = false;
  String? _selectedVehicle;

  /// Returns encoded API parameters for fetching credit details.
  String get _creditParams => jsonEncode({
        'id': widget.id.toString(),
        'creditId': '',
        'createdDate': widget.date,
        'partUrl': "efuel/credit/getcreditdetails?",
        'creditReqType': "FUEL",
      });

  /// Handles delete confirmation and API call.
  Future<void> _handleDelete(
    BuildContext context,
    AsyncValue<List<ViewFuelCreditPendingApprovalModel>?> creditDetails,
  ) async {
    creditDetails.whenOrNull(
      data: (data) async {
        if (data == null || data.isEmpty) {
          return Utils.showToasts(
              "No credits available for delete", context, ToastGravity.CENTER);
        }

        await Utils.showCustomDialogueBox(
          context: context,
          title: StringsUtil.CONFIRM_DELETION_HEADER,
          message: StringsUtil.CONFIRM_DELETION_MESSAGE,
          onConfirm: () async {
            final details = data.firstOrNull;
            if (details == null || details.vehicleDetails == null) return;

            final requestData = details.vehicleDetails!
                .where((e) => e.creditId != null)
                .map((e) => {"creditId": e.creditId})
                .toList();

            if (requestData.isEmpty) {
              Utils.showToasts("No valid vehicle details to delete", context,
                  ToastGravity.CENTER);
              return;
            }

            setState(() => _isLoading = true);
            try {
              final params = {
                'selectedId': widget.id,
                'requestData': requestData
              };
              final response =
                  await ref.read(deletePendingApprovalProvider(params).future);

              final message = response.message?.isNotEmpty == true
                  ? response.message
                  : response.error;

              if (message != null && message.isNotEmpty) {
                // ignore: use_build_context_synchronously
                Utils.showToasts(message, context, ToastGravity.CENTER);
                ref.invalidate(getCreditListProvider);
              }

              if (mounted) {
                setState(() => _isLoading = false);
                // ignore: use_build_context_synchronously
                NavUtil.onBackPressed(context);
              }
            } catch (e) {
              Utils.printLog('Error deleting credit: $e');
              if (mounted) setState(() => _isLoading = false);
            }
          },
        );
      },
    );
  }

  /// Builds a single key-value display row.
  Widget _buildRow(BuildContext context, String label, dynamic value,
      {bool isIcon = false}) {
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
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isIcon)
                    SvgPicture.asset(
                      ImageAndSvgUtils.RUPEE_SVG,
                      width: Constant.CONTAINER_SIZE_12,
                      height: Constant.CONTAINER_SIZE_12,
                    ),
                  SizedBox(width: Constant.SIZE_04),
                  Flexible(
                    child: Text(
                      value?.toString() ?? "-",
                      textAlign: TextAlign.right,
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds vehicle expansion tiles list
  Widget _buildVehicleList(
      List<PendingVehicleDetails> vehicles, BuildContext context) {
    if (vehicles.isEmpty) {
      return const Center(child: Text("No Vehicle Details"));
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: vehicles.length,
      itemBuilder: (context, index) {
        final item = vehicles[index];
        final vehicleTitle = item.vehicleNumber?.trim().isNotEmpty == true
            ? item.vehicleNumber
            : item.recipientName;
        final isExpanded = _selectedVehicle == item.vehicleNumber ||
            _selectedVehicle == "$index";

        return Container(
          margin: EdgeInsets.only(top: Constant.SIZE_05),
          decoration: isExpanded
              ? AppStyles.cardContainerDecoration(context)
              : AppStyles.listCardContainerDecoration(context),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Constant.transparent,
            ),
            child: ExpansionTile(
              key: Key(item.vehicleNumber ?? index.toString()),
              initiallyExpanded: isExpanded,
              onExpansionChanged: (expanded) {
                setState(() => _selectedVehicle =
                    expanded ? item.vehicleNumber ?? "$index" : null);
              },
              title: Text(
                "${index + 1}. $vehicleTitle",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
              children: [
                _buildRow(
                  context,
                  item.driverName?.trim().isNotEmpty == true
                      ? StringsUtil.DRIVER_NAME_LABEL
                      : StringsUtil.RECIPIENT_NAME_LABEL,
                  item.driverName?.trim().isNotEmpty == true
                      ? item.driverName
                      : item.recipientName,
                ),
                const DividerWidget(),
                _buildRow(context, StringsUtil.FUEL_TYPE_LABEL, item.fuelType),
                const DividerWidget(),
                _buildRow(context, StringsUtil.FILL_TYPE_LABEL, item.fillType),
                const DividerWidget(),
                _buildRow(
                  context,
                  StringsUtil.LITRES_LABEL,
                  item.price == 0.0
                      ? StringsUtil.FULL_TANK_LABEL
                      : item.requestedLitres,
                ),
                const DividerWidget(),
                _buildRow(context, StringsUtil.AMOUNT_LABEL, item.price,
                    isIcon: true),
                SizedBox(height: Constant.SIZE_10)
              ],
            ),
          ),
        );
      },
    );
  }

  /// Handles Edit button click
  void _handleEdit(
    BuildContext context,
    AsyncValue<List<ViewFuelCreditPendingApprovalModel>?> creditDetails,
  ) {
    creditDetails.whenOrNull(
      data: (data) {
        if (data == null || data.isEmpty) {
          return Utils.showToasts(
              "No credits available for update", context, ToastGravity.CENTER);
        }

        ref.read(selectedPendingCreditProvider.notifier).state = data;
        NavUtil.navigateToPushScreen(
          context,
          FuelCreditRequestScreen(
            isEdit: true,
            customerID: widget.id,
            customerName: widget.name,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final creditDetails =
        ref.watch(getApprovalFuelCreditDetailsProvider(_creditParams));

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          StringsUtil.CREDIT_PENDING_APPROVAL_LABEL,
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
        actions: [
          IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
            onPressed: () => _handleDelete(context, creditDetails),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            creditDetails.when(
              data: (data) {
                if (data == null || data.isEmpty) {
                  return Center(
                      child: Text(
                    StringsUtil.NO_DATA_AVAILABLE,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_20,
                    ),
                  ));
                }
                final details = data.first;
                return Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details.customerName ?? "",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_24,
                        ),
                      ),
                      SizedBox(height: Constant.SIZE_04),
                      Text(
                        details.createdBy ?? "",
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                      SizedBox(height: Constant.SIZE_04),
                      Text(
                        Utils.toSlashDateFormat(details.createdDate ?? ""),
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                      SizedBox(height: Constant.SIZE_10),
                      Expanded(
                        child: _buildVehicleList(
                          details.vehicleDetails ?? [],
                          context,
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: ColorLoader3()),
              error: (err, stack) => Center(child: Text("$err")),
            ),
            if (_isLoading) const Center(child: ColorLoader3()),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, creditDetails),
    );
  }

  /// Builds bottom navigation bar with Edit button.
  Widget _buildBottomBar(
    BuildContext context,
    AsyncValue<List<ViewFuelCreditPendingApprovalModel>?> creditDetails,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        boxShadow: [
          BoxShadow(
            color: Constant.BLACK_PRIMARY.withOpacity(0.1),
            spreadRadius: Constant.SIZE_03,
            blurRadius: Constant.SIZE_08,
            offset: Offset(Constant.SIZE_00, -Constant.SIZE_04),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
        child: ElevatedButton(
          style: AppStyles.outlineButtonStyle(),
          onPressed: () => _handleEdit(context, creditDetails),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(ImageAndSvgUtils.EDIT_SVG),
              SizedBox(width: Constant.SIZE_05),
              Text(
                StringsUtil.EDIT_KEY,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
