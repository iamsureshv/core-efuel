import 'package:efuelsoft/common/app_imports.dart';

class AttendanceSection extends StatefulWidget {
  final WidgetRef ref;
  final int loginUserId;
  final int petrolPumpId;

  const AttendanceSection({
    super.key,
    required this.ref,
    required this.loginUserId,
    required this.petrolPumpId,
  });

  @override
  State<AttendanceSection> createState() => _AttendanceSectionState();
}

class _AttendanceSectionState extends State<AttendanceSection> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  List<DateTime> presentDays = [], leaveDays = [], approvedLeaveDays = [];

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'userId': widget.loginUserId,
      'year': DateTime.now().year.toString(),
      'month': DateFormat.MMMM().format(DateTime.now()),
      'partUrl': NetworkUrl.dboardAttendanceUrl,
    });

    final attendanceDetailsAsync =
        widget.ref.watch(dashboardAttendanceProvider(params));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
            padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_20),
            child: Text("Attendance",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_600,
                  Constant.CONTAINER_SIZE_24,
                ))),
        Container(
          margin: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          padding: EdgeInsets.all(Constant.SIZE_10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: attendanceDetailsAsync.when(
            data: (attendanceData) {
              return _buildCalendar();
            },
            loading: () => const Center(child: ColorLoader3()),
            error: (err, _) => Text("Error: $err"),
          ),
        )
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      focusedDay: _focusedDay,
      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2030, 12, 31),
      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
      onDaySelected: (selected, focused) {
        setState(() {
          _selectedDay = selected;
          _focusedDay = focused;
        });
      },
    );
  }
}
