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

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    Utils.printLog("Login User ID $userId");
    if (mounted) {
      setState(() => loginUserId = userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'id': widget.id,
      'userId': loginUserId,
      'startDate': widget.startDate ?? '',
      'endDate': widget.endDate ?? '',
    });
    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewShiftListProvider(params));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return const Center(child: Text("No shift data available"));
        }

        final shift = shiftList.first;

        return Container(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              _buildContent(context, shift),
              _buildCloseButton(),
            ],
          ),
        );
      },
      loading: () => SizedBox(
        height: 350,
        child: Center(child: ColorLoader3()),
      ),
      error: (error, _) => SizedBox(
        height: 350,
        child: Center(child: Text("Error: $error")),
      ),
    );
  }

  Widget _buildContent(BuildContext context, dynamic shift) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DragIndicatorWidget(),
        const SizedBox(height: 20),
        _buildHeaderRow("Shift Start", shift.shiftStartSelfie),
        const SizedBox(height: 20),
        _buildShiftRow(context, "Date", formatDate(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Time", formatTime(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Day", shift.shiftStartDay),
        const SizedBox(height: 20),
        _buildHeaderRow("Shift End", shift.shiftEndSelfie),
        const SizedBox(height: 20),
        _buildShiftRow(context, "Date", formatDate(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Time", formatTime(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Day", shift.shiftEndDay),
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
                  context, Colors.black, FontWeight.w600, 20)),
        ),
        if (imageUrl != null && imageUrl.isNotEmpty)
          GestureDetector(
            onTap: () {
              NavUtil.navigateToPushScreen(
                  context, ImagePreviewPage(imageUrls: [imageUrl]));
            },
            child: Text(
              "View Photo",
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
                  context, const Color(0xFF666666), FontWeight.w400, 14)),
        ),
        const Text(":"),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value ?? "-",
              style: AppStyles.customTextStyle(
                  context, Colors.black, FontWeight.w500, 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCloseButton() {
    return Positioned(
      top: -50,
      right: 12,
      child: GestureDetector(
        onTap: () {
          NavUtil.onBackPressed(context);
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 5),
            ],
          ),
          child: const Icon(Icons.close, size: 24, color: Colors.black),
        ),
      ),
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
