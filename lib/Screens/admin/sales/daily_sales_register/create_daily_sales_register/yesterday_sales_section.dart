import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';

class SalesCalculationSection extends ConsumerWidget {
  const SalesCalculationSection(
      {super.key,
      required this.data,
      required this.selectedTabName,
      required this.controllers,
      required this.onChanged});
  final List<YesterdaySale?> data;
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
              horizontal: Constant.SIZE_10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Center(
              child: Text(
            'Sales not found',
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

    final rows = <Widget>[];

    for (final log in data) {
      final tankNumber = log?.tankNumber ?? 0;
      final testingCtrl = controllers.getIntController(
          '${selectedTabName}_testing', tankNumber);
      final yesterdayCtrl = controllers.getIntController(
          '${selectedTabName}_yesterday', tankNumber);
      final todayCtrl =
          controllers.getIntController('${selectedTabName}_today', tankNumber);
      final cumulativeCtrl = controllers.getIntController(
          '${selectedTabName}_cumulative', tankNumber);

      yesterdayCtrl.text = log?.todaysSales?.toString() ?? '';
      todayCtrl.text = log?.todaysSales?.toString() ?? '';
      cumulativeCtrl.text = log?.cumulativeSales?.toString() ?? '';

      rows.addAll([
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: Constant.SIZE_08),
          Text('Tank $tankNumber',
              style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
                  FontWeight.w500, Constant.CONTAINER_SIZE_16)),
          SizedBox(height: Constant.SIZE_08),
          Row(children: [
            Expanded(
                child: CommonTextFieldWidget(
                    header: 'Testing Quantity',
                    placeholder: StringsUtil.ENTER_NUMBER,
                    errorText: null,
                    controller: testingCtrl,
                    isDecimalEnable: true,
                    onChanged: (value) {
                      final input = double.tryParse(value) ?? 0.0;
                      final todaySale = double.tryParse(todayCtrl.text) ?? 0.0;
                      if (input > todaySale) {
                        Utils.showToasts(
                            'Testing Quantity cannot exceed Today\'s Sale',
                            context,
                            ToastGravity.CENTER);
                        testingCtrl.clear();
                      } else {
                        onChanged();
                      }
                    })),
            SizedBox(width: Constant.SIZE_08),
            Expanded(
                child: CommonTextFieldWidget(
                    header: 'Yesterday Sale',
                    placeholder: StringsUtil.ENTER_NUMBER,
                    errorText: null,
                    controller: yesterdayCtrl,
                    onChanged: (_) {},
                    isDecimalEnable: true,
                    isReadOnly: true)),
          ]),
          SizedBox(height: Constant.SIZE_08),
          Row(children: [
            Expanded(
                child: CommonTextFieldWidget(
                    header: 'Today Sale',
                    placeholder: StringsUtil.ENTER_NUMBER,
                    errorText: null,
                    controller: todayCtrl,
                    onChanged: (_) {},
                    isDecimalEnable: true,
                    isReadOnly: true)),
            SizedBox(width: Constant.SIZE_08),
            Expanded(
                child: CommonTextFieldWidget(
                    header: 'Cumulative Sales',
                    placeholder: StringsUtil.ENTER_NUMBER,
                    errorText: null,
                    controller: cumulativeCtrl,
                    isDecimalEnable: true,
                    onChanged: (_) => onChanged(),
                    isReadOnly: true)),
          ]),
          SizedBox(height: Constant.SIZE_08),
        ])
      ]);
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [SectionCard(title: 'Sales Details', children: rows)]);
  }
}
