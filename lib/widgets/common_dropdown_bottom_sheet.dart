import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showCommonDropdownBottomSheet({
  required WidgetRef ref,
  required BuildContext context,
  required String selectedType,
  required String title,
  required Function(String) onSelected,
}) {
  String? tempSelectedValue = selectedType;

  return showModalBottomSheet(
    backgroundColor: Constant.WHITE_PRIMARY,
    context: context,
    isScrollControlled: false,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
          top: Radius.circular(Constant.CONTAINER_SIZE_16)),
    ),
    builder: (context) {
      final dropdownData = ref.watch(dropdownProvider);

      List<String> dropdownItems = [];
      if (dropdownData != null) {
        switch (selectedType) {
          case 'fill_type':
            dropdownItems = dropdownData.fillType;
            break;
          case 'fuel_type':
            dropdownItems = dropdownData.fuelType;
            break;
          case 'status':
            dropdownItems = dropdownData.status;
            break;
        }
      }
      return StatefulBuilder(
        builder: (context, setState) {
          double contentHeight = (dropdownItems.length * 50) + 140;
          double maxHeight = 400; // Set max height limit
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Constant.CONTAINER_SIZE_16)),
                  color: Constant.WHITE_PRIMARY,
                ),
                height: contentHeight > maxHeight ? maxHeight : contentHeight,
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
                                  itemCount: dropdownItems.length,
                                  itemBuilder: (context, index) {
                                    final item = dropdownItems[index];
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
                                  onSelected(tempSelectedValue!);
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
