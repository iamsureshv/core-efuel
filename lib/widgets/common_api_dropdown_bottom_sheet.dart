import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/custom_radio_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CommonDropdownBottomSheet extends ConsumerStatefulWidget {
  final String selectedType;
  final String title;
  final Function(String) onSelected;

  const CommonDropdownBottomSheet({
    Key? key,
    required this.selectedType,
    required this.title,
    required this.onSelected,
  }) : super(key: key);

  @override
  _CommonDropdownBottomSheetState createState() =>
      _CommonDropdownBottomSheetState();
}

class _CommonDropdownBottomSheetState
    extends ConsumerState<CommonDropdownBottomSheet> {
  String? tempSelectedValue;
  late TextEditingController _searchWord;

  @override
  void initState() {
    super.initState();
    tempSelectedValue = widget.selectedType;
    _searchWord = TextEditingController();
  }

  @override
  void dispose() {
    _searchWord.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final dropdownData = ref.watch(dropdownProvider);
    Utils.printLog("$dropdownData");
    List<String> dropdownItems =
        Utils.getDropdownItems(widget.selectedType, dropdownData);
    Utils.printLog("$dropdownItems");

    final filteredData = dropdownItems
        .where((item) => item.toLowerCase().contains(searchQuery))
        .toList();
    double contentHeight = (filteredData.length * 50) + 140;
    double maxHeight = 400;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_16)),
          color: Constant.WHITE_PRIMARY,
        ),
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        height: widget.title == "Product Name*"
            ? maxHeight
            : contentHeight > maxHeight
                ? maxHeight
                : contentHeight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w700,
                Constant.CONTAINER_SIZE_22,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            if (widget.title == "Product Name*")
              TextField(
                inputFormatters: [
                  FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
                ],
                keyboardType: TextInputType.visiblePassword,
                controller: _searchWord,
                onChanged: (value) {
                  ref.watch(searchQueryProvider.notifier).state = value;
                },
                decoration: InputDecoration(
                  prefixIcon: IconButton(
                    icon: SvgPicture.asset(
                      ImageAndSvgUtils.SEARCH_SVG,
                      color: const Color(0xFF666666),
                    ),
                    onPressed: () {},
                  ),
                  suffixIcon: (_searchWord.text.isNotEmpty)
                      ? IconButton(
                          icon: SvgPicture.asset(
                            ImageAndSvgUtils.CLOSE_SVG,
                            color: const Color(0xFF666666),
                          ),
                          onPressed: () {
                            _searchWord.clear();
                            ref.invalidate(searchQueryProvider);
                          },
                        )
                      : const SizedBox(),

                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10,
                  ),
                  hintText: "Search by Product Name",
                  hintStyle: AppStyles.customTextStyle(
                    context,
                    const Color(0xFFC6C6C6),
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                  filled: true,
                  fillColor: Constant.WHITE_PRIMARY,
                  // Default Border
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF666666),
                      width: 0.3,
                    ),
                  ),

                  // Focused Border (When clicked)
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF007A4D),
                      width: 1.5,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF666666),
                      width: 0.2,
                    ),
                  ),
                ),
              ),
            if (widget.title == "Product Name*")
              SizedBox(height: Constant.SIZE_08),
            Expanded(
              child: filteredData.isEmpty
                  ? Center(
                      child: Text(
                        'No data found with the search key ${_searchWord.text}',
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredData.length,
                      itemBuilder: (context, index) {
                        final item = filteredData[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              tempSelectedValue = item;
                            });
                          },
                          child: ListTile(
                            title: Text(
                              item,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_16,
                              ),
                            ),
                            leading: CustomRadioButton(
                              value: item,
                              groupValue: tempSelectedValue!,
                              onChanged: (value) {
                                setState(() {
                                  tempSelectedValue = value!;
                                });
                              },
                              borderWidth: 1.5,
                              size: 24.0,
                              selectedColor: Constant.GREEN_PRIMARY,
                              unselectedColor: Constant.BLACK_PRIMARY,
                            ),
                            dense: true,
                          ),
                        );
                      },
                    ),

              // : ListView.builder(
              //     itemCount: filteredData.length,
              //     itemBuilder: (context, index) {
              //       final item = filteredData[index];
              //       return ListTile(
              //         title: Text(
              //           item,
              //           style: AppStyles.customTextStyle(
              //             context,
              //             Constant.BLACK_PRIMARY,
              //             FontWeight.w400,
              //             Constant.CONTAINER_SIZE_16,
              //           ),
              //         ),
              //         leading: CustomRadioButton(
              //           value: item,
              //           groupValue: tempSelectedValue!,
              //           onChanged: (value) {
              //             setState(() {
              //               tempSelectedValue = value!;
              //             });
              //           },
              //           borderWidth: 1.5,
              //           size: 24.0,
              //           selectedColor: Constant.GREEN_PRIMARY,
              //           unselectedColor: Constant.BLACK_PRIMARY,
              //         ),
              //         dense: true,
              //       );
              //     },
              //   ),

              // : ListView.builder(
              //     itemCount: filteredData.length,
              //     itemBuilder: (context, index) {
              //       final item = filteredData[index];
              //       return ListTile(
              //         title: Text(
              //           item,
              //           style: AppStyles.customTextStyle(
              //             context,
              //             Constant.BLACK_PRIMARY,
              //             FontWeight.w400,
              //             Constant.CONTAINER_SIZE_16,
              //           ),
              //         ),
              //         leading: Transform.scale(
              //           scale: 1.3,
              //           child: Radio<String>(
              //             value: item,
              //             groupValue: tempSelectedValue,
              //             onChanged: (value) {
              //               setState(() {
              //                 tempSelectedValue = value;
              //               });
              //             },
              //             fillColor:
              //                 MaterialStateProperty.resolveWith<Color>(
              //               (Set<MaterialState> states) {
              //                 if (states.contains(MaterialState.selected)) {
              //                   return Constant.GREEN_PRIMARY;
              //                 }
              //                 return Constant.BLACK_PRIMARY;
              //               },
              //             ),
              //           ),
              //         ),
              //         dense: true,
              //       );
              //     },
              //   ),

              // : ListView.builder(
              //     itemCount: filteredData.length,
              //     itemBuilder: (context, index) {
              //       final item = filteredData[index];
              //       return RadioListTile<String>(
              //         title: Text(
              //           item,
              //           style: AppStyles.customTextStyle(
              //               context,
              //               Constant.BLACK_PRIMARY,
              //               FontWeight.w400,
              //               Constant.CONTAINER_SIZE_16),
              //         ),
              //         dense: true,
              //         activeColor: Constant.GREEN_PRIMARY,
              //         value: item,
              //         groupValue: tempSelectedValue,
              //         onChanged: (value) {
              //           setState(() {
              //             tempSelectedValue = value;
              //           });
              //         },
              //       );
              //     },
              //   ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: tempSelectedValue != null
                    ? () {
                        widget.onSelected(tempSelectedValue!);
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
    );
  }
}


// import 'package:efuelsoft/provider/dropdown_notfier.dart';
// import 'package:efuelsoft/provider/provider.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/image_svg_utility.dart';
// import 'package:efuelsoft/utility/nav_util.dart';
// import 'package:efuelsoft/utility/strings_utility.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:efuelsoft/widgets/search_bar_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_svg/svg.dart';

// Future<void> showCommonDropdownBottomSheet({
//   required WidgetRef ref,
//   required BuildContext context,
//   required String selectedType,
//   required String title,
//   required Function(String) onSelected,
// }) {
//   String? tempSelectedValue = selectedType;
//   final TextEditingController _searchWord = TextEditingController();

//   final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

//   return showModalBottomSheet(
//     backgroundColor: Constant.WHITE_PRIMARY,
//     context: context,
//     isScrollControlled: false,
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(
//           top: Radius.circular(Constant.CONTAINER_SIZE_16)),
//     ),
//     builder: (context) {
//       final dropdownData = ref.watch(dropdownProvider);
//       List<String> dropdownItems =
//           Utils.getDropdownItems(selectedType, dropdownData);

//       Utils.printLog("Selected Dropdown Items $dropdownItems");

//       final filteredData = dropdownItems.where((item) {
//         return (item.toLowerCase().contains(searchQuery.toLowerCase()));
//       }).toList();

//       return StatefulBuilder(
//         builder: (context, setState) {
//           double contentHeight = (filteredData.length * 50) + 140;
//           double maxHeight = 400;
//           return Stack(
//             clipBehavior: Clip.none,
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(Constant.CONTAINER_SIZE_16)),
//                   color: Constant.WHITE_PRIMARY,
//                 ),
//                 height: contentHeight > maxHeight ? maxHeight : contentHeight,
//                 child: Padding(
//                   padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//                   child: Column(
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               title,
//                               style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.BLACK_PRIMARY,
//                                 FontWeight.w700,
//                                 Constant.CONTAINER_SIZE_22,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: Constant.CONTAINER_SIZE_12),
//                       if (title == "Product Name*")
//                         TextField(
//                           inputFormatters: [
//                             FilteringTextInputFormatter.deny(
//                                 StringsUtil.EMOJI_DENY_REGEX)
//                           ],
//                           keyboardType: TextInputType.visiblePassword,
//                           controller: _searchWord,
//                           onChanged: (value) {
//                             ref.watch(searchQueryProvider.notifier).state =
//                                 value;
//                           },
//                           decoration: InputDecoration(
//                             prefixIcon: IconButton(
//                               icon: SvgPicture.asset(
//                                 ImageAndSvgUtils.SEARCH_SVG,
//                                 color: const Color(0xFF666666),
//                               ),
//                               onPressed: () {},
//                             ),
//                             suffixIcon: (_searchWord.text.isNotEmpty)
//                                 ? IconButton(
//                                     icon: SvgPicture.asset(
//                                       ImageAndSvgUtils.CLOSE_SVG,
//                                       color: const Color(0xFF666666),
//                                     ),
//                                     onPressed: () {
//                                       _searchWord.clear();
//                                       ref.invalidate(searchQueryProvider);
//                                     },
//                                   )
//                                 : const SizedBox(),

//                             contentPadding: const EdgeInsets.symmetric(
//                               vertical: 10,
//                             ),
//                             hintText: "Search by Customer Name",
//                             hintStyle: AppStyles.customTextStyle(
//                               context,
//                               const Color(0xFFC6C6C6),
//                               Constant.FONT_WEIGHT_400,
//                               Constant.CONTAINER_SIZE_14,
//                             ),
//                             filled: true,
//                             fillColor: Constant.WHITE_PRIMARY,
//                             // Default Border
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                               borderSide: const BorderSide(
//                                 color: Color(0xFF666666),
//                                 width: 0.3,
//                               ),
//                             ),

//                             // Focused Border (When clicked)
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                               borderSide: const BorderSide(
//                                 color: Color(
//                                     0xFF007A4D), // Green Border when focused
//                                 width: 1.5,
//                               ),
//                             ),

//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(10),
//                               borderSide: const BorderSide(
//                                 color: Color(0xFF666666),
//                                 width: 0.2, // Reduced width
//                               ),
//                             ),
//                           ),
//                         ),
//                       // SearchBarWidget(),
//                       if (title == "Product Name*")
//                         SizedBox(height: Constant.SIZE_08),
//                       Expanded(
//                         child: Scrollbar(
//                           thumbVisibility: true,
//                           thickness: Constant.SIZE_04,
//                           radius: Radius.circular(Constant.SIZE_08),
//                           child: SingleChildScrollView(
//                             child: Column(
//                               children: [
//                                 ListView.builder(
//                                   shrinkWrap: true,
//                                   physics: const NeverScrollableScrollPhysics(),
//                                   itemCount: filteredData.length,
//                                   itemBuilder: (context, index) {
//                                     final item = filteredData[index];
//                                     return RadioListTile<String>(
//                                       title: Text(
//                                         item,
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_PRIMARY,
//                                             Constant.FONT_WEIGHT_400,
//                                             Constant.CONTAINER_SIZE_16),
//                                       ),
//                                       value: item,
//                                       visualDensity: VisualDensity.compact,
//                                       materialTapTargetSize:
//                                           MaterialTapTargetSize.shrinkWrap,
//                                       activeColor: Constant.GREEN_PRIMARY,
//                                       groupValue: tempSelectedValue,
//                                       onChanged: (value) {
//                                         setState(() {
//                                           tempSelectedValue = value;
//                                         });
//                                       },
//                                     );
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: Constant.CONTAINER_SIZE_12),
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           onPressed: tempSelectedValue != null
//                               ? () {
//                                   onSelected(tempSelectedValue!);
//                                   NavUtil.onBackPressed(context);
//                                 }
//                               : null,
//                           style: AppStyles.alertBoxButtonStyle(),
//                           child: Text(
//                             StringsUtil.CONTINUE_LABEL,
//                             style: AppStyles.customTextStyle(
//                                 context,
//                                 Constant.WHITE_PRIMARY,
//                                 FontWeight.w500,
//                                 Constant.CONTAINER_SIZE_16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: -Constant.CONTAINER_SIZE_50,
//                 right: Constant.CONTAINER_SIZE_12,
//                 child: GestureDetector(
//                   onTap: () {
//                     NavUtil.onBackPressed(context);
//                   },
//                   child: Container(
//                     padding: EdgeInsets.all(Constant.SIZE_08),
//                     decoration: BoxDecoration(
//                       color: Constant.WHITE_PRIMARY,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black26,
//                           blurRadius: Constant.SIZE_05,
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       Icons.close,
//                       size: Constant.CONTAINER_SIZE_24,
//                       color: Constant.BLACK_PRIMARY,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       );
//     },
//   );
// }
