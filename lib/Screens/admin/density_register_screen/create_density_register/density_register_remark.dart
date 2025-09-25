import 'package:efuelsoft/common/app_imports.dart';

class RemarksSection extends StatefulWidget {
  final String fuelType;
  final Map<String, TextEditingController> remark;

  const RemarksSection({
    Key? key,
    required this.fuelType,
    required this.remark,
  }) : super(key: key);

  @override
  State<RemarksSection> createState() => _RemarksSectionState();
}

class _RemarksSectionState extends State<RemarksSection> with CardBuilderMixin {
  @override
  Widget build(BuildContext context) {
    widget.remark.putIfAbsent(widget.fuelType, () => TextEditingController());

    return buildCard(
      StringsUtil.REMARKS_TEXT,
      children: [
        CommonTextFieldWidget(
          placeholder: StringsUtil.ENTER_TEXT,
          controller: widget.remark[widget.fuelType]!,
          isLastField: true,
          maxLength: Constant.CONTAINER_SIZE_500,
          maxLines: Constant.MAX_LINE_5,
        ),
      ],
    );
  }
}
