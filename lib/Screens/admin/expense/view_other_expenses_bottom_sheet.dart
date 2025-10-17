import 'package:efuelsoft/common/app_imports.dart';

class ViewOtherExpensesBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int id;
  final String status;

  const ViewOtherExpensesBottomSheet(
      {super.key,
      required this.header,
      required this.id,
      required this.status});

  @override
  ConsumerState<ViewOtherExpensesBottomSheet> createState() =>
      _ViewOtherExpensesBottomSheetState();
}

class _ViewOtherExpensesBottomSheetState
    extends ConsumerState<ViewOtherExpensesBottomSheet> {
  bool _isLoading = false;
  int petrolPumpId = 0;
  bool _isInitialized = false;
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

  Widget _buildMainContent(BuildContext context, ViewOtherExpanseModel data) {
    return Padding(
      padding: EdgeInsets.fromLTRB(Constant.CONTAINER_SIZE_16, Constant.SIZE_10,
          Constant.CONTAINER_SIZE_16, Constant.SIZE_00),
      child: SingleChildScrollView(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DragIndicatorWidget(),
                SizedBox(height: Constant.CONTAINER_SIZE_16),
                _buildHeader(context, data),
                SizedBox(height: Constant.CONTAINER_SIZE_20),
                _buildInfoRow(
                  context,
                  label: "Title",
                  value: data.title ?? "",
                ),
                const SizedBox(height: 8),
                const DividerWidget(),
                _buildInfoRow(context,
                    label: "Money",
                    value: data.amount.toString(),
                    showIcon: true),
                const SizedBox(height: 8),
                const DividerWidget(),
                const SizedBox(height: 8),
                _buildInfoRow(context,
                    label: "Date",
                    value: Utils.toSlashDateFormat(data.expenseDate ?? "")),
                SizedBox(height: Constant.SIZE_08),
                const DividerWidget(),
                _buildInfoRow(
                  context,
                  label: "Created By",
                  value: data.createdBy ?? "",
                ),
                SizedBox(height: Constant.SIZE_08),
                const DividerWidget(),
                SizedBox(height: Constant.SIZE_08),
                _buildDescriptionSection(context, data.description ?? ""),
                if (data.billImage != null && data.billImage!.isNotEmpty) ...[
                  const DividerWidget(),
                  SizedBox(height: Constant.CONTAINER_SIZE_24),
                  _buildImagePreview(context, data),
                ],
                SizedBox(height: Constant.CONTAINER_SIZE_32),
                if (widget.status != "Approved" || userRole == "ADMIN")
                  _buildEditButton(context, data),
                if (widget.status != "Approved" || userRole == "ADMIN")
                  SizedBox(height: Constant.CONTAINER_SIZE_20),
              ],
            ),
            if (_isLoading)
              Positioned.fill(
                  child: Container(
                      color: Constant.transparent,
                      child: const Center(child: ColorLoader3()))),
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
            (widget.status.toLowerCase() == 'approved')
                ? "Approved Expense Details"
                : "Pending Expense Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        ),
        if ((data.id != null && widget.status != "Approved") ||
            userRole == "ADMIN")
          Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () => _handleDelete(context, data.id),
              child: SvgPicture.asset(
                ImageAndSvgUtils.TRASH_BIN_SVG,
                color: Constant.RED_PRIMARY,
                width: Constant.CONTAINER_SIZE_20,
                height: Constant.CONTAINER_SIZE_20,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context,
      {required String label, required String value, bool showIcon = false}) {
    return Row(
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
                (showIcon) ? SizedBox(width: Constant.SIZE_04) : Container(),
                Text(
                  value.toString(),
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
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Description",
            style: AppStyles.customTextStyle(context, Constant.BLACK_SECONDARY,
                FontWeight.w400, Constant.CONTAINER_SIZE_14)),
        SizedBox(height: Constant.SIZE_10),
        Text(description,
            style: AppStyles.customTextStyle(context, const Color(0xFF000000),
                FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      ],
    );
  }

  Widget _buildImagePreview(BuildContext context, ViewOtherExpanseModel data) {
    if (data.billImage == null) return const SizedBox();

    return GestureDetector(
      onTap: () => NavUtil.navigateToPushScreen(
        context,
        ImagePreviewPage(imageUrls: [data.billImage]),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12, vertical: Constant.SIZE_10),
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_12),
        ),
        child: Row(
          children: [
            SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
              child: Text(
                data.billImage ?? "",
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
              fuelType: '',
              child: AddOtherDGFuellingBottomSheet(
                data: data,
                header: "Edit Expense",
                isEdit: true,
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
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context, int expenseId) async {
    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_DELETION_HEADER,
      message: StringsUtil.CONFIRM_DELETION_MESSAGE,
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
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}
