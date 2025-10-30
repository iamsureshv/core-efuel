import 'package:efuelsoft/common/app_imports.dart';

class StockRowWidget extends StatelessWidget {
  const StockRowWidget(
      {super.key,
      required this.label,
      required this.openingController,
      required this.receiptController,
      required this.onReceiptChanged});
  final String label;
  final TextEditingController openingController;
  final TextEditingController receiptController;
  final VoidCallback onReceiptChanged;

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
                header: 'Opening Stock',
                placeholder: StringsUtil.ENTER_NUMBER,
                errorText: null,
                controller: openingController,
                onChanged: (_) {},
                isDecimalEnable: true,
                isReadOnly: true)),
        SizedBox(width: Constant.SIZE_08),
        Expanded(
            child: CommonTextFieldWidget(
          header: 'Receipt*',
          placeholder: StringsUtil.ENTER_NUMBER,
          errorText: null,
          controller: receiptController,
          isDecimalEnable: true,
          onChanged: (_) => onReceiptChanged(),
        )),
      ])
    ]);
  }
}
