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
      SizedBox(height: Constant.SIZE_05),
      Text(label,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500, Constant.CONTAINER_SIZE_16)),
      SizedBox(height: Constant.SIZE_05),
      Row(children: [
        Expanded(
            child: CommonTextFieldWidget(
                header: 'Dip *',
                placeholder: StringsUtil.ENTER_NUMBER,
                errorText: null,
                controller: leftController,
                isDecimalEnable: true,
                onChanged: (_) => onChanged?.call())),
        SizedBox(width: Constant.SIZE_08),
        Expanded(
            child: CommonTextFieldWidget(
                header: 'Water Dip *',
                placeholder: StringsUtil.ENTER_NUMBER,
                errorText: null,
                controller: rightController,
                isDecimalEnable: true,
                onChanged: (_) => onChanged?.call())),
      ])
    ]);
  }
}
