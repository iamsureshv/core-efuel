import 'package:efuelsoft/common/app_imports.dart';

class ViewDGFuellingBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int id;

  const ViewDGFuellingBottomSheet({
    super.key,
    required this.header,
    required this.id,
  });

  @override
  ConsumerState<ViewDGFuellingBottomSheet> createState() =>
      _ViewDGFuellingBottomSheetState();
}

class _ViewDGFuellingBottomSheetState
    extends ConsumerState<ViewDGFuellingBottomSheet> {
  final TextEditingController litresController = TextEditingController();
  final TextEditingController baseValueController = TextEditingController();

  bool _isLoading = false;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
                const SizedBox(height: 16),
                _buildFuelDetailsForm(context),
                const SizedBox(height: 24),
                _buildImagePreview(context, data),
                const SizedBox(height: 24),
                _buildEditButton(context, data),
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
        if (data.expenseId != null)
          IconButton(
            onPressed: () => _handleDelete(context, data.expenseId!),
            icon: SvgPicture.asset(
              ImageAndSvgUtils.TRASH_BIN_SVG,
              color: Constant.RED_PRIMARY,
              width: 20,
              height: 20,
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
                    fuelType: 'Ravi',
                    child: AddDGFuellingBottomSheet(
                      header: "Update Expense",
                      isEdit: true,
                      data: data,
                    ),
                  ),
                );
              },
              child: Text(
                'Edit',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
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
