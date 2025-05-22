// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:efuelsoft/provider/common_Provider/dropdownnotifier.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class CustomDropdown<T> extends ConsumerWidget {
//   final List<T> roles;
//   final String placeholder;
//   final String Function(T) display;
//   final String Function(T) getId;
//   final StateNotifierProvider<SelectedValueNotifier, String?>
//       selectedValueProvider;
//   final Color? filledColor;

//   const CustomDropdown({
//     Key? key,
//     required this.roles,
//     required this.placeholder,
//     required this.display,
//     required this.getId,
//     required this.selectedValueProvider,
//     this.filledColor,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final selectedValue = ref.watch(selectedValueProvider);

//     return Stack(
//       alignment: Alignment.centerLeft,
//       children: <Widget>[
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_02),
//           child: Container(
//             decoration: BoxDecoration(
//                 color: filledColor ?? Constant.WHITE_PRIMARY,
//                 borderRadius: BorderRadius.circular(Constant.SIZE_05),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color.fromARGB(255, 100, 100, 100),
//                     // blurRadius: Constant.SIZE_04,
//                     // offset: Offset(Constant.SIZE_00, Constant.SIZE_02),
//                   ),
//                 ],
//                 border: Border.all(color: Constant.BLACK_PRIMARY)),
//             height: Constant.CONTAINER_SIZE_50,
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton2<String>(
//                 isExpanded: true,
//                 hint: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         placeholder,
//                         style: TextStyle(fontSize: Constant.CONTAINER_SIZE_16),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   ],
//                 ),
//                 items: roles
//                     .map((role) => DropdownMenuItem<String>(
//                           value: getId(role),
//                           child: Text(
//                             display(role),
//                             style:
//                                 TextStyle(fontSize: Constant.CONTAINER_SIZE_16),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ))
//                     .toList(),
//                 value: selectedValue,
//                 onChanged: (String? value) {
//                   Utils.printLog("Selected ID $value");
//                   ref
//                       .read(selectedValueProvider.notifier)
//                       .setSelectedValue(value);
//                 },
//                 buttonStyleData: ButtonStyleData(
//                   height: Constant.CONTAINER_SIZE_50,
//                   padding: EdgeInsets.only(
//                       left: Constant.CONTAINER_SIZE_14,
//                       right: Constant.CONTAINER_SIZE_14),
//                   elevation: Constant.MAX_LINE_2,
//                 ),
//                 iconStyleData: IconStyleData(
//                   icon: const Icon(
//                     Icons.arrow_drop_down_outlined,
//                   ),
//                   iconSize: Constant.CONTAINER_SIZE_18,
//                   iconEnabledColor: Constant.BLACK_PRIMARY,
//                   iconDisabledColor: Constant.grey,
//                 ),
//                 dropdownStyleData: DropdownStyleData(
//                   maxHeight: Constant.CONTAINER_SIZE_200,
//                   decoration: BoxDecoration(
//                     borderRadius:
//                         BorderRadius.circular(Constant.CONTAINER_SIZE_14),
//                   ),
//                   scrollbarTheme: ScrollbarThemeData(
//                     radius: Radius.circular(Constant.CONTAINER_SIZE_40),
//                     thickness:
//                         MaterialStateProperty.all<double>(Constant.SIZE_06),
//                     thumbVisibility: MaterialStateProperty.all<bool>(true),
//                   ),
//                 ),
//                 menuItemStyleData: MenuItemStyleData(
//                   height: Constant.CONTAINER_SIZE_40,
//                   padding: EdgeInsets.only(
//                       left: Constant.CONTAINER_SIZE_14,
//                       right: Constant.CONTAINER_SIZE_14),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
