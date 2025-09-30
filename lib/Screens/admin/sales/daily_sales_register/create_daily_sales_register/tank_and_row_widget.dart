import 'package:efuelsoft/common/app_imports.dart';

class TankRowWidget extends StatelessWidget {
  const TankRowWidget(
      {super.key,
      required this.label,
      required this.leftController,
      required this.rightController,
      this.onChanged});
  final String label;
  final TextEditingController leftController;
  final TextEditingController rightController;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 5),
      Text(label,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      const SizedBox(height: 5),
      Row(children: [
        Expanded(
            child: CommonTextFieldWidget(
                header: 'Dip *',
                placeholder: 'Enter Number',
                errorText: null,
                controller: leftController,
                                isDecimalEnable: true,

                onChanged: (_) => onChanged?.call())),
        const SizedBox(width: 8),
        Expanded(
            child: CommonTextFieldWidget(
                header: 'Water Dip *',
                placeholder: 'Enter Number',
                errorText: null,
                controller: rightController,
                                isDecimalEnable: true,

                onChanged: (_) => onChanged?.call())),
      ])
    ]);
  }
}
