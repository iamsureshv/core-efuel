// ─────────────────────────────────────────────────────────────────────────────
// FILE 1: closing_balance_screen.dart
// ─────────────────────────────────────────────────────────────────────────────

import 'package:efuelsoft/common/app_imports.dart';

// Provider to hold the closing balance value
final closingBalanceProvider = StateProvider<String>((ref) => '');

class ClosingBalanceScreen extends ConsumerStatefulWidget {
  const ClosingBalanceScreen({super.key});

  @override
  ConsumerState<ClosingBalanceScreen> createState() =>
      _ClosingBalanceScreenState();
}

class _ClosingBalanceScreenState extends ConsumerState<ClosingBalanceScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Pre-fill with any previously entered value
    final saved = ref.read(closingBalanceProvider);
    _controller = TextEditingController(text: saved);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description text
          Padding(
            padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_12),
            child: Text(
              'Please enter the total closing balance from the previous day. '
              'This will be carried forward as the opening balance.',
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),

          // Single number input
          CommonTextFieldWidget(
            header: 'Closing Balance',
            placeholder: 'Enter Number',
            controller: _controller,
            isDecimal: true,
            isTransparent: true,
            onChanged: (value) {
              ref.read(closingBalanceProvider.notifier).state = value;
            },
          ),

          SizedBox(height: Constant.CONTAINER_SIZE_10),
        ],
      ),
    );
  }
}

