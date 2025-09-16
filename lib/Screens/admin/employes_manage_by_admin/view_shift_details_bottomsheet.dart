import 'package:efuelsoft/common/app_imports.dart';

class Viewemployeebottomsheet extends ConsumerStatefulWidget {
  const Viewemployeebottomsheet({
    super.key,
    required this.id,
    required this.startDate,
    required this.starttime,
    required this.endDate,
  });

  final int id;
  final String? startDate;
  final String? endDate;
  final String? starttime;

  @override
  ConsumerState<Viewemployeebottomsheet> createState() =>
      _ViewShiftBottomSheetState();
}

class _ViewShiftBottomSheetState
    extends ConsumerState<Viewemployeebottomsheet> {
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
      return Center(child: ColorLoader3());
    }
    String time = "";
    // Parse the original date string
    DateTime parsedDate =
        DateFormat("dd/MM/yyyy").parse(widget.startDate ?? "");

    // Format it into the desired output format
    String formattedDate = DateFormat("dd-MM-yyyy").format(parsedDate);
    if (widget.starttime != null) {
      time = widget.starttime!
          .toLowerCase()
          .replaceAll(RegExp(r'\s?(am|pm)'), '')
          .trim();
    }

    final params = jsonEncode({
      "semiurl":
          "efuel/shift/present?userId=${widget.id ?? 0}&startDate=${formattedDate ?? ""} ${time}"
    });
    Utils.printLog("Params : $params");

    final shiftListAsync = ref.watch(viewEmployeeAttedanceDetails(params));

    return shiftListAsync.when(
      data: (shiftList) {
        if (shiftList.isEmpty) {
          return Container(
              height: 350,
              child: const Center(child: Text("No shift data available")));
        }

        final shift = shiftList.first;

        return Container(
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_20),
          child: _buildContent(context, shift),
        );
      },
      loading: () => SizedBox(
        height: Constant.CONTAINER_SIZE_350,
        child: Center(child: ColorLoader3()),
      ),
      error: (error, _) => SizedBox(
        height: Constant.CONTAINER_SIZE_350,
        child: Center(child: Text("Error: $error")),
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    return Positioned(
      top: -Constant.CONTAINER_SIZE_50,
      right: Constant.CONTAINER_SIZE_12,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: EdgeInsets.all(Constant.SIZE_08),
          decoration: BoxDecoration(
            color: Constant.WHITE_PRIMARY,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Constant.BLACK_PRIMARY,
                blurRadius: Constant.SIZE_05,
              ),
            ],
          ),
          child: Icon(
            Icons.close,
            size: Constant.CONTAINER_SIZE_24,
            color: Constant.BLACK_PRIMARY,
          ),
        ),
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
        _buildHeaderRow("Shift Start", shift.shiftStartSelfie),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildShiftRow(context, "Date", formatDate(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Time", formatTime(shift.shiftStartTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Day", Utils.toCamelCase(shift.shiftStartDay)),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildHeaderRow("Shift End", shift.shiftEndSelfie),
        SizedBox(height: Constant.CONTAINER_SIZE_20),
        _buildShiftRow(context, "Date", formatDate(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Time", formatTime(shift.shiftEndTime)),
        const DividerWidget(),
        _buildShiftRow(context, "Day", Utils.toCamelCase(shift.shiftEndDay)),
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
