import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';

class DipDetailsSection extends ConsumerWidget {
  const DipDetailsSection(
      {super.key,
      required this.data,
      required this.selectedTabName,
      required this.controllers,
      required this.onChanged});

  final List<TankAndStock> data;
  final String selectedTabName;
  final ControllerRegistry controllers;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data.isEmpty) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
              vertical: Constant.CONTAINER_SIZE_15,
              horizontal: Constant.CONTAINER_SIZE_10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Center(
              child: Text(
            'No stock and tank details available',
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_16,
            ),
            textAlign: TextAlign.center,
          )),
        ),
      );
    }

    final dipRows = <Widget>[];
    final stockRows = <Widget>[];

    for (final log in data) {
      final tankNumber = log.tankNumber ?? 0;
      final closingStock = log.currentStock ?? 0.0;

      final dippingController =
          controllers.getIntController(selectedTabName, tankNumber);
      final waterController =
          controllers.getIntController('${selectedTabName}_water', tankNumber);

      final openingCtrl = controllers.getIntController(
          '${selectedTabName}_opening', tankNumber);
      final receiptCtrl = controllers.getIntController(
          '${selectedTabName}_receipt', tankNumber);
      final totalCtrl =
          controllers.getIntController('${selectedTabName}_total', tankNumber);

      // prefill opening stock
      openingCtrl.text = closingStock.toString();

      // attach total calculation listener
      controllers.attachReceiptTotalListener(
          group: '${selectedTabName}_receipt',
          tank: tankNumber,
          onComputeTotal: (receipt, opening) {
            if (receipt != null) {
              totalCtrl.text = (opening + receipt).toStringAsFixed(2);
            } else {
              totalCtrl.text = '';
            }
          });

      dipRows.add(TankRowWidget(
          label: 'Tank $tankNumber',
          leftController: dippingController,
          rightController: waterController,
          onChanged: onChanged));

      stockRows.addAll([
        StockRowWidget(
            label: 'Tank $tankNumber',
            openingController: openingCtrl,
            receiptController: receiptCtrl,
            onReceiptChanged: onChanged),
        Padding(
            padding: EdgeInsets.only(top: Constant.SIZE_08),
            child: CommonTextFieldWidget(
                header: 'Total Stock',
                placeholder: StringsUtil.ENTER_NUMBER,
                errorText: null,
                controller: totalCtrl,
                onChanged: (_) {},
                isDecimalEnable: true,
                isReadOnly: true)),
        SizedBox(height: Constant.SIZE_08),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionCard(title: 'Dip Details', children: dipRows),
      SizedBox(height: Constant.CONTAINER_SIZE_16),
      SectionCard(title: 'Stock Details', children: stockRows),
    ]);
  }
}
