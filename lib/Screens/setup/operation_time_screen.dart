import 'package:efuelsoft/common/app_imports.dart';

class OperationalHoursPage extends ConsumerStatefulWidget {
  const OperationalHoursPage({super.key});

  @override
  ConsumerState<OperationalHoursPage> createState() =>
      _OperationalHoursPageState();
}

class _OperationalHoursPageState extends ConsumerState<OperationalHoursPage> {
  final List<TextEditingController> _startControllers =
      List.generate(3, (_) => TextEditingController());
  final List<TextEditingController> _endControllers =
      List.generate(3, (_) => TextEditingController());

  @override
  void dispose() {
    for (final controller in _startControllers) {
      controller.dispose();
    }
    for (final controller in _endControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectTime({
    required int index,
    required bool isStartTime,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (!mounted || picked == null) return;

    ref.read(shiftTimeProvider.notifier).updateTime(index, picked, isStartTime);

    final formatted = picked.format(context);
    if (isStartTime) {
      _startControllers[index].text = formatted;
    } else {
      _endControllers[index].text = formatted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shiftTimes = ref.watch(shiftTimeProvider);

    // Update controllers with existing shift times
    for (int i = 0; i < shiftTimes.length; i++) {
      _startControllers[i].text =
          shiftTimes[i].startTime?.format(context) ?? '';
      _endControllers[i].text = shiftTimes[i].endTime?.format(context) ?? '';
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_08),
      child: Column(
        children: List.generate(
          3,
          (index) => ShiftTimingRow(
            shiftNumber: index + 1,
            startController: _startControllers[index],
            endController: _endControllers[index],
            onStartTimeTap: () => _selectTime(index: index, isStartTime: true),
            onEndTimeTap: () => _selectTime(index: index, isStartTime: false),
          ),
        ),
      ),
    );
  }
}

class ShiftTimingRow extends ConsumerWidget {
  final int shiftNumber;
  final TextEditingController startController;
  final TextEditingController endController;
  final VoidCallback onStartTimeTap;
  final VoidCallback onEndTimeTap;

  const ShiftTimingRow({
    super.key,
    required this.shiftNumber,
    required this.startController,
    required this.endController,
    required this.onStartTimeTap,
    required this.onEndTimeTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What are the operating hours for Shift $shiftNumber?',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          SizedBox(height: Constant.SIZE_08),
          Row(
            children: [
              Expanded(
                child: CommonDateFieldWidget(
                  controller: startController,
                  onTaped: (_) => onStartTimeTap(),
                  isTransparent: true,
                  header: "Time",
                  showHeader: false,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_12),
              Expanded(
                child: CommonDateFieldWidget(
                  controller: endController,
                  onTaped: (_) => onEndTimeTap(),
                  isTransparent: true,
                  header: "Time",
                  showHeader: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
