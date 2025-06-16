import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';

Future<void> showSelectionBottomSheet({
  required BuildContext context,
  required String title,
  required List<String> items,
  required String? selectedValue,
  required Function(String) onItemSelected,
  required selectedFilter,
}) {
  String? tempSelectedValue = selectedValue;

  return showModalBottomSheet(
    backgroundColor: Constant.WHITE_PRIMARY,
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_16)),
    ),
    isScrollControlled: true,
    builder: (context) {
      int currentYear = DateTime.now().year;
      int selectedYearIndex = 1; // Move outside StatefulBuilder

      return StatefulBuilder(
        builder: (context, setState) {
          List<int> yearOptions = [
            currentYear - 1,
            currentYear,
            currentYear + 1
          ];

          double contentHeight = (items.length * 50) + 140;
          double maxHeight = 400;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: contentHeight > maxHeight ? maxHeight : contentHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16)),
                  color: Constant.WHITE_PRIMARY,
                ),
                // height: (title == "Status")
                //     ? Constant.CONTAINER_SIZE_330
                //     : Constant.CONATAINER_SIZE_400,
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w700,
                                Constant.CONTAINER_SIZE_22,
                              ),
                            ),
                          ),

                          //Year selection needed here

                          // GestureDetector(
                          //   onVerticalDragEnd: (details) {
                          //     if (details.primaryVelocity != null) {
                          //       if (details.primaryVelocity! > 0 &&
                          //           selectedYearIndex > 0) {
                          //         setState(
                          //             () => selectedYearIndex--); // Swipe down
                          //       } else if (details.primaryVelocity! < 0 &&
                          //           selectedYearIndex < 2) {
                          //         setState(
                          //             () => selectedYearIndex++); // Swipe up
                          //       }
                          //     }
                          //   },
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 12, vertical: 6),
                          //     // decoration: BoxDecoration(
                          //     //   border: Border.all(color: Colors.grey),
                          //     //   borderRadius: BorderRadius.circular(8),
                          //     // ),
                          //     child: Text(
                          //       "${yearOptions[selectedYearIndex]}",
                          //       style: AppStyles.customTextStyle(
                          //         context,
                          //         Constant.BLACK_PRIMARY,
                          //         FontWeight.w600,
                          //         Constant.CONTAINER_SIZE_18,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(height: Constant.CONTAINER_SIZE_12),

                      // Scrollable content
                      Expanded(
                        child: Scrollbar(
                          thumbVisibility: true,
                          thickness: Constant.SIZE_04,
                          radius: Radius.circular(Constant.SIZE_08),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: items.length,
                                  itemBuilder: (context, index) {
                                    final item = items[index];
                                    return RadioListTile<String>(
                                      title: Text(
                                        item,
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_16),
                                      ),
                                      value: item,
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      activeColor: Constant.GREEN_PRIMARY,
                                      groupValue: tempSelectedValue,
                                      onChanged: (value) {
                                        setState(() {
                                          tempSelectedValue = value;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Constant.CONTAINER_SIZE_12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: tempSelectedValue != null
                              ? () {
                                  onItemSelected(tempSelectedValue!);
                                  NavUtil.onBackPressed(context);
                                }
                              : null,
                          style: AppStyles.alertBoxButtonStyle(),
                          child: Text(
                            StringsUtil.CONTINUE_LABEL,
                            style: AppStyles.customTextStyle(
                                context,
                                Constant.WHITE_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: -Constant.CONTAINER_SIZE_50,
                right: Constant.CONTAINER_SIZE_12,
                child: GestureDetector(
                  onTap: () {
                    NavUtil.onBackPressed(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(Constant.SIZE_08),
                    decoration: BoxDecoration(
                      color: Constant.WHITE_PRIMARY,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: Constant.SIZE_05,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.close,
                      size: Constant.CONTAINER_SIZE_24,
                      color: Constant.BLACK_PRIMARY,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
