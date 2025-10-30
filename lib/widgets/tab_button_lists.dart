import 'package:efuelsoft/common/app_imports.dart';

class FuelTabButtons extends StatelessWidget {
  final List<String> fuelTabs;
  final int selectedTabIndex;
  final Function(int) onTabSelected;

  const FuelTabButtons({
    Key? key,
    required this.fuelTabs,
    required this.selectedTabIndex,
    required this.onTabSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(fuelTabs.length, (index) {
        final fuelType = fuelTabs[index];
        final isSelected = selectedTabIndex == index;

        return GestureDetector(
          onTap: () {
            if (index <= selectedTabIndex) {
              onTabSelected(index);
            } else {
              Utils.showToasts(
                  StringsUtil.PLEASE_COMPLETE_CURRENT_TAB_BEFORE_MOVING,
                  context,
                  ToastGravity.CENTER);
            }
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: Constant.SIZE_04),
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_16,
              vertical: Constant.SIZE_08,
            ),
            decoration: BoxDecoration(
                color:
                    isSelected ? Constant.BLACK_PRIMARY : Constant.transparent,
                borderRadius: BorderRadius.circular(Constant.SIZE_10),
                border: Border.all(
                  color: Constant.GREYISH_BLUE,
                  width: Constant.SIZE_005,
                )),
            child: Text(
              fuelType,
              style: AppStyles.customTextStyle(
                context,
                isSelected ? Constant.WHITE_PRIMARY : Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
        );
      }),
    );
  }
}
