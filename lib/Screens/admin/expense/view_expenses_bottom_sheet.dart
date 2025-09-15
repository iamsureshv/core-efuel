import 'package:efuelsoft/common/app_imports.dart';

class ViewDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int id;
  final String status;
  final String createdBy;
  final String date;

  const ViewDGFuellingBottomSheet(
      {super.key,
      required this.header,
      required this.id,
      required this.status,
      required this.createdBy,
      required this.date});

  @override
  ConsumerState<ViewDGFuellingBottomSheet> createState() =>
      _ViewDGFuellingBottomSheetState();
}

class _ViewDGFuellingBottomSheetState
    extends ConsumerState<ViewDGFuellingBottomSheet> {
  final TextEditingController litresController = TextEditingController();
  final TextEditingController baseValueController = TextEditingController();

  bool _isLoading = false;
  bool _isInitialized = false;
  int petrolPumpId = 0;
  String userRole = '';
  int roleId = 0;
  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    userRole =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    roleId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERROLEID);

    _isInitialized = true;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'id': widget.id.toString(),
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.viewExpensesUrl,
    });

    final expenseAsync = ref.watch(viewExpansesListProvider(params));

    return expenseAsync.when(
      data: (data) => _buildMainContent(context, data),
      loading: () =>
          SizedBox(height: 220, child: Center(child: ColorLoader3())),
      error: (e, _) => _buildErrorText(context, e.toString()),
    );
  }

  Widget _buildMainContent(BuildContext context, ViewExpensesModel data) {
    litresController.text = data.volume.toString();
    baseValueController.text = data.totalAmount.toString();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                const SizedBox(height: 16),
                _buildHeader(context, data),
                const SizedBox(height: 20),
                widget.status != "Approved"
                    ? _buildFuelDetailsInListForm(context)
                    : _buildFuelDetailsInListForm(context),
                if (data.dgFuelReceiptFile != null) ...[
                  const SizedBox(height: 24),
                  _buildImagePreview(context, data),
                ],
                const SizedBox(height: 24),
                if (widget.status != "Approved" || userRole == "ADMIN")
                  _buildEditButton(context, data),
                if (widget.status != "Approved" || userRole == "ADMIN")
                  const SizedBox(height: 20),
              ],
            ),
            if (_isLoading)
              SizedBox(height: 320, child: Center(child: ColorLoader3())),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ViewExpensesModel data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: Text(
            widget.header,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        if ((data.expenseId != null && widget.status != "Approved") ||
            userRole == "ADMIN")
          Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () => _handleDelete(context, data.expenseId!),
              child: SvgPicture.asset(
                ImageAndSvgUtils.TRASH_BIN_SVG,
                color: Constant.RED_PRIMARY,
                width: 20,
                height: 20,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFuelDetailsForm(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CommonTextFieldWidget(
            header: "Volume*",
            placeholder: "Enter Number",
            controller: litresController,
            onChanged: (value) {},
            isReadOnly: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: CommonTextFieldWidget(
            header: "Total Amount*",
            placeholder: "Enter Number",
            controller: baseValueController,
            onChanged: (value) {},
            isReadOnly: true,
          ),
        ),
      ],
    );
  }

  Widget _buildFuelDetailsInListForm(BuildContext context) {
    return Column(
      children: [
        _buildRow("Date", widget.date??"-"),
        const DividerWidget(),
        _buildRow("Created By", widget.createdBy??"-"),
        const DividerWidget(),
        _buildRow("Volume", litresController.text),
        const DividerWidget(),
        _buildRow("Total Amount", baseValueController.text, showIcon: true),
      ],
    );
  }

  Widget _buildRow(String label, dynamic value, {bool showIcon = false}) {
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
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  (showIcon)
                      ? SvgPicture.asset(
                          ImageAndSvgUtils.RUPEE_SVG,
                          width: Constant.CONTAINER_SIZE_12,
                          height: Constant.CONTAINER_SIZE_12,
                        )
                      : Container(),
                  (showIcon)
                      ? SizedBox(
                          width: Constant.SIZE_04,
                        )
                      : Container(),
                  Text(value.toString(),
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(BuildContext context, ViewExpensesModel data) {
    if (data.dgFuelReceiptFile == null) return const SizedBox();

    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(
        context,
        ImagePreviewPage(imageUrls: [data.dgFuelReceipt]),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.image, color: Colors.black54),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                data.dgFuelReceiptFile ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditButton(BuildContext context, ViewExpensesModel data) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              style: AppStyles.outlineButtonStyle(),
              onPressed: () {
                NavUtil.onBackPressed(context);
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  barrierColor: Colors.black54,
                  builder: (_) => FuelInputDialog(
                    fuelType: '',
                    child: AddDGFuellingBottomSheet(
                      header: "Edit DG fuel",
                      isEdit: true,
                      data: data,
                    ),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.EDIT_SVG,
                    color: Constant.GREEN_PRIMARY,
                    width: Constant.CONTAINER_SIZE_16,
                    height: Constant.CONTAINER_SIZE_16,
                  ),
                  SizedBox(width: Constant.SIZE_05),
                  Text(
                    'Edit',
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleDelete(BuildContext context, int expenseId) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
      onConfirm: () async {
        setState(() => _isLoading = true);

        final params = {
          'roleId': roleId,
          'selectedId': expenseId,
          'partUrl': NetworkUrl.deleteExpensesUrl,
        };

        final response = await ref.read(deleteExpansesProvider(params).future);

        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error ?? "Action completed";

        if (mounted) {
          // ignore: use_build_context_synchronously
          Utils.showToasts(message!, context, ToastGravity.CENTER);
          ref.invalidate(getExpansesListProvider);
          setState(() => _isLoading = false);
          // ignore: use_build_context_synchronously
          NavUtil.onBackPressed(context);
        }
      },
    );
  }

  Widget _buildErrorText(BuildContext context, String error) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Text(
          error,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
    );
  }
}
