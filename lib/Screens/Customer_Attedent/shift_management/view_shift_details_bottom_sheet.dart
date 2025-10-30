import 'package:efuelsoft/common/app_imports.dart';

class ViewShiftBottomSheet extends ConsumerStatefulWidget {
  const ViewShiftBottomSheet({
    super.key,
    required this.id,
    required this.startDate,
    required this.endDate,
  });

  final int id;
  final String? startDate;
  final String? endDate;

  @override
  ConsumerState<ViewShiftBottomSheet> createState() =>
      _ViewShiftBottomSheetState();
}

class _ViewShiftBottomSheetState extends ConsumerState<ViewShiftBottomSheet> {
  int loginUserId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    _isInitialized = true;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      'userId': loginUserId,
      'startDate': widget.startDate ?? '',
      'endDate': widget.endDate ?? '',
    });
    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewShiftListProvider(params));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return const Center(child: Text(StringsUtil.NO_DATA_AVAILABLE));
        }

        final shift = shiftList.first;

        return Container(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
          child: _buildContent(context, shift),
        );
      },
      loading: () => SizedBox(
        height: Constant.CONTAINER_SIZE_350,
        child: const Center(child: ColorLoader3()),
      ),
      error: (error, _) => SizedBox(
        height: Constant.CONTAINER_SIZE_350,
        child: Center(child: Text("$error")),
      ),
    );
  }

  Widget _buildContent(BuildContext context, dynamic shift) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DragIndicatorWidget(),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildHeaderRow(StringsUtil.SHIFT_START_LABEL, shift.shiftStartSelfie),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildShiftRow(
            context, StringsUtil.DATE, formatDate(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(
            context, StringsUtil.TIME, formatTime(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(
            context, StringsUtil.DAY, Utils.toCamelCase(shift.shiftStartDay)),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildHeaderRow(StringsUtil.SHIFT_END_LABEL, shift.shiftEndSelfie),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildShiftRow(
            context, StringsUtil.DATE, formatDate(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(
            context, StringsUtil.TIME, formatTime(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(
            context, StringsUtil.DAY, Utils.toCamelCase(shift.shiftEndDay)),
      ],
    );
  }

  Widget _buildHeaderRow(String title, String? imageUrl) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              )),
        ),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                  context, ImagePreviewPage(imageUrls: [imageUrl]));
            },
            child: Text(
              StringsUtil.VIEW_PHOTO_LABEL,
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildShiftRow(BuildContext context, String label, String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14)),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value ?? "-",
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
    );
  }

  // Formatters
  String formatDate(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return "-";
    try {
      return DateFormat("dd/MM/yyyy")
          .format(DateFormat("dd-MM-yyyy HH:mm").parse(dateTimeStr));
    } catch (_) {
      return "-";
    }
  }

  String formatTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return "-";
    try {
      return DateFormat("hh:mm a")
          .format(DateFormat("dd-MM-yyyy HH:mm").parse(dateTimeStr));
    } catch (_) {
      return "-";
    }
  }
}
