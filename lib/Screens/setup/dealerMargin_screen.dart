import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/initialsetup_Provider/dealerMargin_provider.dart';
import 'package:efuelsoft/utility/constant.dart';

class DealerMarginScreen extends ConsumerStatefulWidget {
  @override
  DealerMarginState createState() => DealerMarginState();
}

class DealerMarginState extends ConsumerState<DealerMarginScreen> {
  late final TextEditingController msController;
  late final TextEditingController xp95Controller;
  late final TextEditingController hsdController;
  late final TextEditingController xgController;
  late final TextEditingController cngController;
  late final TextEditingController lpgController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(dealerMarginProvider);

    msController = TextEditingController(text: state.ms);
    xp95Controller = TextEditingController(text: state.xp95);
    hsdController = TextEditingController(text: state.hsd);
    xgController = TextEditingController(text: state.xg);
    cngController = TextEditingController(text: state.cng);
    lpgController = TextEditingController(text: state.lpg);

    msController.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('MS', msController.text);
    });
    xp95Controller.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('XP 95', xp95Controller.text);
    });
    hsdController.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('HSD', hsdController.text);
    });
    xgController.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('XG', xgController.text);
    });
    cngController.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('CNG', cngController.text);
    });
    lpgController.addListener(() {
      ref.read(dealerMarginProvider.notifier).update('LPG', lpgController.text);
    });
  }

  @override
  void dispose() {
    msController.dispose();
    xp95Controller.dispose();
    hsdController.dispose();
    xgController.dispose();
    cngController.dispose();
    lpgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dealerMarginProvider);

    // Sync updated state back into the controllers if it has changed
    if (msController.text != state.ms) msController.text = state.ms;
    if (xp95Controller.text != state.xp95) xp95Controller.text = state.xp95;
    if (hsdController.text != state.hsd) hsdController.text = state.hsd;
    if (xgController.text != state.xg) xgController.text = state.xg;
    if (cngController.text != state.cng) cngController.text = state.cng;
    if (lpgController.text != state.lpg) lpgController.text = state.lpg;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              _buildNumberField(label: 'MS', controller: msController),
              SizedBox(width: 12),
              _buildNumberField(label: 'XP 95', controller: xp95Controller),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              _buildNumberField(label: 'HSD', controller: hsdController),
              SizedBox(width: 12),
              _buildNumberField(label: 'XG', controller: xgController),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              _buildNumberField(label: 'CNG', controller: cngController),
              SizedBox(width: 12),
              _buildNumberField(label: 'LPG', controller: lpgController),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField({required String label, required TextEditingController controller}) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: 'Enter Number',
          border: OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Constant.BLACK_SECONDARY, width: 1.0),
          ),
        ),
      ),
    );
  }
}
