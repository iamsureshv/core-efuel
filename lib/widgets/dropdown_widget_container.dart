import 'package:efuelsoft/common/app_imports.dart';

class DropdownCardWidget extends StatelessWidget {
  final String title;
  final List<String> items;
  final String? selectedValue;
  final String? errorText;
  final Function(String) onItemSelected;

  const DropdownCardWidget({
    Key? key,
    required this.title,
    required this.items,
    required this.selectedValue,
    this.errorText,
    required this.onItemSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        SizedBox(height: Constant.SIZE_05),
        GestureDetector(
          onTap: () => showSelectionBottomSheet(
            context: context,
            title: title,
            items: items,
            selectedFilter: selectedValue != null,
            selectedValue: selectedValue,
            onItemSelected: onItemSelected,
          ),
          child: Container(
            height: Constant.CONTAINER_SIZE_48,
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
            ),
            decoration: BoxDecoration(
              color: Constant.WHITE_PRIMARY,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color:
                    errorText != null ? Colors.red : Constant.BLACK_SECONDARY,
                width: errorText != null ? 1 : 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue ?? "Please Select",
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ),
                SizedBox(
                  height: Constant.CONTAINER_SIZE_14,
                  width: Constant.CONTAINER_SIZE_14,
                  child: SvgPicture.asset(ImageAndSvgUtils.ARROW_DOWN_SVG),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
