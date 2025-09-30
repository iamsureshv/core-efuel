import 'package:efuelsoft/common/app_imports.dart' hide MeterReading;
import 'package:efuelsoft/model/sales_calculation_model/get_daily_sales_register_model.dart';

class MeterReadingSection extends ConsumerWidget {
  const MeterReadingSection(
      {super.key, required this.data, required this.controllers});
  final List<MeterReading> data;
  final ControllerRegistry controllers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data == null || data.isEmpty) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
              vertical: Constant.CONTAINER_SIZE_15,
              horizontal: Constant.CONTAINER_SIZE_10),
          decoration: AppStyles.cardContainerDecoration(context),
          child: Center(
              child: Text(
            'No Meter Reading Available',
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

    final sections = <Widget>[];

    for (int unitIndex = 0; unitIndex < data.length; unitIndex++) {
      final unit = data[unitIndex];
      final serialNo = unit.unitSerialNo ?? '';
      final dispenserController =
          controllers.getStrController('dispenser', serialNo);
      dispenserController.text = serialNo;

      sections.add(Padding(
        padding: EdgeInsets.only(top: Constant.SIZE_08),
        child: CommonTextFieldWidget(
          header: 'Dispensing Unit SNo*',
          placeholder: '',
          errorText: null,
          controller: dispenserController,
          onChanged: (_) {},
          isDecimalEnable: true,
          isReadOnly: true,
        ),
      ));

      final nozzles = unit.nozzles ?? [];
      for (int i = 0; i < nozzles.length; i += 2) {
        final nozzle1 = nozzles[i];
        final nozzle2 = (i + 1 < nozzles.length) ? nozzles[i + 1] : null;

        final nozzle1Ctrl = controllers.getStrController(
          'nozzle',
          '$serialNo-$i-${nozzle1.nozzleNumber ?? i}',
        );
        nozzle1Ctrl.text = nozzle1.closingNozzle?.toString() ?? '';

        final nozzle2Ctrl = nozzle2 != null
            ? controllers.getStrController(
                'nozzle',
                '$serialNo-${i + 1}-${nozzle2.nozzleNumber ?? (i + 1)}',
              )
            : TextEditingController();

        if (nozzle2 != null) {
          nozzle2Ctrl.text = nozzle2.closingNozzle?.toString() ?? '';
        }

        sections.add(Row(
          children: [
            Expanded(
              child: CommonTextFieldWidget(
                header: 'Nozzle ${nozzle1.nozzleNumber}',
                placeholder: 'Enter Number',
                errorText: null,
                controller: nozzle1Ctrl,
                onChanged: (_) {},
                isDecimalEnable: true,
                isReadOnly: true,
              ),
            ),
            SizedBox(width: Constant.SIZE_08),
            Expanded(
              child: nozzle2 != null
                  ? CommonTextFieldWidget(
                      header: 'Nozzle ${nozzle2.nozzleNumber}',
                      placeholder: 'Enter Number',
                      errorText: null,
                      controller: nozzle2Ctrl,
                      onChanged: (_) {},
                      isReadOnly: true,
                      isDecimalEnable: true,
                    )
                  : Container(),
            ),
          ],
        ));
      }

      // ✅ Add divider only if not last unit
      if (unitIndex < data.length - 1) {
        sections.add(const DividerWidget());
      }
    }

    return SectionCard(title: 'Meter Readings', children: sections);
  }
}
