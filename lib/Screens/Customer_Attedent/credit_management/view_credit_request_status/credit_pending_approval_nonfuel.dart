import 'package:efuelsoft/common/app_imports.dart';

class CreditPendingApproval extends ConsumerStatefulWidget {
  final int id;
  final int creditId;
  final String name;
  final String date;
  final String company;

  const CreditPendingApproval({
    required this.id,
    required this.creditId,
    required this.name,
    required this.date,
    required this.company,
    super.key,
  });

  @override
  CreditPendingApprovalState createState() => CreditPendingApprovalState();
}

class CreditPendingApprovalState extends ConsumerState<CreditPendingApproval> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    Utils.printLog("Pending Approval → ${widget.name} | ${widget.date}");
  }

  @override
  Widget build(BuildContext context) {
    final params = _buildRequestParams();
    final productDetailsAsync =
        ref.watch(getNonFuelCreditDetailsProvider(params));

    return Scaffold(
      appBar: _buildAppBar(context, productDetailsAsync),
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          _buildBody(context, productDetailsAsync),
          if (_isLoading) const Center(child: ColorLoader3()),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context, productDetailsAsync),
    );
  }

  CustomAppBar _buildAppBar(
      BuildContext context, AsyncValue productDetailsAsync) {
    return CustomAppBar(
      title: StringsUtil.PENDING_CREDIT_DETAILS_LABEL,
      backgroundColor: Constant.WHITE_SECONDARY,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        onPressed: () => NavUtil.onBackPressed(context),
      ),
      actions: [
        IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.TRASH_BIN_SVG),
          onPressed: () => _onDeletePressed(context, productDetailsAsync),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, AsyncValue productDetailsAsync) {
    return productDetailsAsync.when(
      data: (data) {
        if (data == null || data.isEmpty) {
          return const Center(child: Text(StringsUtil.NO_DATA_AVAILABLE));
        }

        final item = data.first;
        final totalAmount = _calculateTotalPrice(item.productDetails ?? []);

        return SingleChildScrollView(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderInfo(context, item),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildTotalAmountCard(context, totalAmount),
              SizedBox(height: Constant.CONTAINER_SIZE_16),
              _buildVehicleDetailsCard(context, item),
              SizedBox(height: Constant.SIZE_08),
              _buildLubricantList(context, item.productDetails ?? []),
            ],
          ),
        );
      },
      loading: () => const Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("$err")),
    );
  }

  Widget _buildBottomBar(BuildContext context, AsyncValue productDetailsAsync) {
    return Container(
      decoration: BoxDecoration(
        color: Constant.WHITE_SECONDARY,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: Constant.SIZE_05,
            offset: Offset(Constant.SIZE_00, -Constant.SIZE_03),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Constant.CONTAINER_SIZE_16, vertical: Constant.SIZE_10),
      child: ElevatedButton(
        onPressed: () => _onEditPressed(context, productDetailsAsync),
        style: ElevatedButton.styleFrom(
          backgroundColor: Constant.transparent,
          shadowColor: Constant.transparent,
          foregroundColor: Constant.transparent,
          padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_32,
              vertical: Constant.CONTAINER_SIZE_12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Constant.SIZE_08),
            side: BorderSide(
                color: Constant.GREEN_PRIMARY, width: Constant.SIZE_01),
          ),
        ),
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
    );
  }

  Widget _buildHeaderInfo(BuildContext context, dynamic item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.name,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_24),
        ),
        Text(
          item.createdBy ?? "",
          style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16),
        ),
        Text(
          Utils.toSlashDateFormat(widget.date),
          style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400, Constant.CONTAINER_SIZE_16),
        ),
      ],
    );
  }

  Widget _buildTotalAmountCard(BuildContext context, double total) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: Constant.GREEN_SECONDARY,
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text("Total Amount:",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16)),
          ),
          Text(total.toStringAsFixed(2),
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_24,
              )),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsCard(BuildContext context, dynamic item) {
    return Container(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(Constant.SIZE_08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Vehicle Details",
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
          SizedBox(height: Constant.SIZE_10),
          _buildDetailRow(context, "Driver Full Name", item.driverName ?? ""),
          const DividerWidget(),
          _buildDetailRow(context, "Vehicle Number", item.vehicleNumber ?? ""),
        ],
      ),
    );
  }

  Widget _buildLubricantList(
      BuildContext context, List<ProductDetails> products) {
    if (products.isEmpty) {
      return Utils.buildErrorMessage(context, StringsUtil.NO_DATA_AVAILABLE);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final item = products[index];
        return Padding(
          padding: EdgeInsets.symmetric(vertical: Constant.SIZE_08),
          child: Container(
            decoration: AppStyles.cardContainerDecoration(context),
            child: ListTile(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.productCategory ?? "",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_18)),
                  Text(item.productName ?? "",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_16)),
                ],
              ),
              subtitle: Text(
                item.productType ?? "",
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14),
              ),
              trailing: Text(
                (item.requestedQuantity ?? 0).toString(),
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(title,
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_SECONDARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14))),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildRequestParams() => jsonEncode({
        'id': widget.id.toString(),
        'creditId': '',
        'name': '',
        'createdDate': widget.date,
        'partUrl': "efuel/credit/getcreditdetails?",
        'creditReqType': "NON_FUEL",
      });

  double _calculateTotalPrice(List<ProductDetails> products) {
    return products.fold(0.0, (sum, p) => sum + (p.price ?? 0));
  }

  Future<void> _onEditPressed(
      BuildContext context, AsyncValue productDetailsAsync) async {
    productDetailsAsync.whenData((data) {
      if (data == null || data.isEmpty) return;
      ref.read(selectedPendingNonFuelCreditProvider.notifier).state = data;

      NavUtil.navigateToPushScreen(
        context,
        NonFuelCreditRequestScreen(
          isEdit: true,
          customerID: widget.id,
          customerName: widget.name,
        ),
      );
    });
  }

  Future<void> _onDeletePressed(
      BuildContext context, AsyncValue productDetailsAsync) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_DELETION_HEADER,
      message: StringsUtil.CONFIRM_DELETION_MESSAGE,
      onConfirm: () async {
        final data = productDetailsAsync.value;
        if (data == null || data.isEmpty) return;

        final details = data.first.productDetails ?? [];
        if (details.isEmpty) return;

        final requestData =
            details.map((e) => {'creditId': e.creditId}).toList();

        setState(() => _isLoading = true);
        try {
          final response = await ref.read(deletePendingApprovalProvider({
            'selectedId': widget.id,
            'requestData': requestData,
          }).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error ?? "Unknown error";

          if (message!.isNotEmpty) {
            // ignore: use_build_context_synchronously
            Utils.showToasts(message, context, ToastGravity.CENTER);
            ref.invalidate(getCreditListProvider);
          }
        } catch (e) {
          Utils.printLog("Error deleting pending approval: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
          // ignore: use_build_context_synchronously
          NavUtil.onBackPressed(context);
        }
      },
    );
  }
}
