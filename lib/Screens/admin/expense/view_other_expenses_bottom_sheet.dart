import 'package:efuelsoft/common/app_imports.dart';

class ViewOtherExpensesBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int id;

  const ViewOtherExpensesBottomSheet({
    super.key,
    required this.header,
    required this.id,
  });

  @override
  ConsumerState<ViewOtherExpensesBottomSheet> createState() =>
      _ViewOtherExpensesBottomSheetState();
}

class _ViewOtherExpensesBottomSheetState
    extends ConsumerState<ViewOtherExpensesBottomSheet> {
  bool _isLoading = false;
  int petrolPumpId = 0;
  bool _isInitialized = true;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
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
      'partUrl': NetworkUrl.viewOtherExpensesUrl,
    });

    final expenseAsync = ref.watch(viewOtherExpansesListProvider(params));

    return expenseAsync.when(
      data: (data) => _buildMainContent(context, data),
      loading: () =>
          SizedBox(height: 220, child: Center(child: ColorLoader3())),
      error: (e, _) => _buildErrorText(context, e.toString()),
    );
  }

  Widget _buildMainContent(BuildContext context, dynamic data) {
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
                _buildInfoRow(context,
                    label: "Money", value: data.amount.toString()),
                const DividerWidget(),
                _buildInfoRow(context,
                    label: "Date", value: data.expenseDate ?? ""),
                const DividerWidget(),
                const SizedBox(height: 8),
                _buildDescriptionSection(context, data.description ?? ""),
                const DividerWidget(),
                const SizedBox(height: 24),
                _buildImagePreview(context, data),
                const SizedBox(height: 32),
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

  Widget _buildHeader(BuildContext context, dynamic data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            data.title ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        IconButton(
          onPressed: () => _handleDelete(context, data.id),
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

  Widget _buildInfoRow(BuildContext context,
      {required String label, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppStyles.customTextStyle(
                context, const Color(0xFF666666), FontWeight.w400, 14)),
        Text(value,
            style: AppStyles.customTextStyle(
                context, const Color(0xFF000000), FontWeight.w500, 16)),
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Description",
            style: AppStyles.customTextStyle(
                context, const Color(0xFF666666), FontWeight.w400, 14)),
        const SizedBox(height: 10),
        Text(description,
            style: AppStyles.customTextStyle(
                context, const Color(0xFF000000), FontWeight.w500, 16)),
      ],
    );
  }

  Widget _buildImagePreview(BuildContext context, dynamic data) {
    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(
        context,
        ImagePreviewPage(imageUrls: [data.billImage]),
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
                data.billImageBase64 ?? "",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditButton(BuildContext context, dynamic data) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_48,
      width: double.infinity,
      child: OutlinedButton(
        style: AppStyles.outlineButtonStyle(),
        onPressed: () {
          NavUtil.onBackPressed(context);
          showDialog(
            context: context,
            barrierDismissible: false,
            barrierColor: Constant.BLACK_PRIMARY,
            builder: (_) => FuelInputDialog(
              fuelType: 'Ravi',
              child: AddOtherDGFuellingBottomSheet(
                data: data,
                header: "Update Expense",
                isEdit: true,
              ),
            ),
          );
        },
        child: Text(
          'Edit',
          style: AppStyles.customTextStyle(
            context,
            Constant.GREEN_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
      ),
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
            : response.error ?? "Deleted successfully";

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
    return Center(
      child: Text(
        error,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          // FontWeight.w500,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}
