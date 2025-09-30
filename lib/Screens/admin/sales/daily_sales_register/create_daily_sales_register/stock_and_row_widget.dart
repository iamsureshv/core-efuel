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
      const SizedBox(height: 5),
      Text(label,
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w500, Constant.CONTAINER_SIZE_16)),
      const SizedBox(height: 5),
      Row(children: [
        Expanded(
            child: CommonTextFieldWidget(
                header: 'Opening Stock',
                placeholder: 'Enter Number',
                errorText: null,
                controller: openingController,
                onChanged: (_) {},
                                isDecimalEnable: true,

                isReadOnly: true)),
        const SizedBox(width: 8),
        Expanded(
            child: CommonTextFieldWidget(
          header: 'Receipt *',
          placeholder: 'Enter Number',
          errorText: null,
          controller: receiptController,
                          isDecimalEnable: true,

          onChanged: (_) => onReceiptChanged(),
        )),
      ])
    ]);
  }
}
