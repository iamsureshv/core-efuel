import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:efuelsoft/provider/common_Provider/dropdownnotifier.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RoleDropdown<T> extends ConsumerWidget {
  final List<T> roles;
  final String placeholder;
  final String Function(T) display; // Display the name of the role
  final String Function(T) getId; // Get the ID of the role
  final StateNotifierProvider<SelectedValueNotifier, String?>
      selectedValueProvider;

  const RoleDropdown({
    Key? key,
    required this.roles,
    required this.placeholder,
    required this.display,
    required this.getId,
    required this.selectedValueProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedValue = ref.watch(selectedValueProvider);

    return Stack(
      alignment: Alignment.topLeft,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Constant.SIZE_06),
          child: Container(
            padding: EdgeInsets.zero,
            // decoration: BoxDecoration(
            //   color: Colors.white,
            //   borderRadius: BorderRadius.circular(Constant.SIZE_05),
            //   boxShadow: [
            //     BoxShadow(
            //       color: const Color.fromARGB(255, 100, 100, 100),
            //       blurRadius: Constant.SIZE_04,
            //       offset: Offset(Constant.SIZE_00, Constant.SIZE_02),
            //     ),
            //   ],
            // ),
            height: Constant.CONTAINER_SIZE_50,
            width: 100,
            child: DropdownButtonHideUnderline(
              child: DropdownButton2<String>(
                isExpanded: true,
                hint: Row(
                  children: [
                    Expanded(
                      child: Text(
                        placeholder,
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF333333),
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                items: roles
                    .map((role) => DropdownMenuItem<String>(
                          value: getId(role), // Store the ID
                          child: Text(
                            display(role),
                            style: AppStyles.customTextStyle(
                                context,
                                const Color(0xFF333333),
                                FontWeight.w400,
                                Constant.CONTAINER_SIZE_14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                value: selectedValue,
                onChanged: (String? value) {
                  Utils.printLog("Selected ID $value"); // Log the selected ID
                  ref
                      .read(selectedValueProvider.notifier)
                      .setSelectedValue(value); // Set the selected ID
                },
                buttonStyleData: ButtonStyleData(
                  height: Constant.CONTAINER_SIZE_50,
                  width: 200,
                  // decorartion: BoxDecoration(color: Colors.red),
                  // backgroundColor
                  padding: EdgeInsets.only(
                      // left: Constant.CONTAINER_SIZE_14,
                      right: Constant.CONTAINER_SIZE_30),
                  elevation: Constant.MAX_LINE_2,
                ),
                iconStyleData: IconStyleData(
                  icon: const Icon(
                    Icons.arrow_drop_down_outlined,
                  ),
                  iconSize: Constant.CONTAINER_SIZE_18,
                  iconEnabledColor: Colors.black,
                  iconDisabledColor: Colors.grey,
                ),
                dropdownStyleData: DropdownStyleData(
                  maxHeight: Constant.CONTAINER_SIZE_200,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_14),
                  ),
                  scrollbarTheme: ScrollbarThemeData(
                    radius: Radius.circular(Constant.CONTAINER_SIZE_40),
                    thickness:
                        MaterialStateProperty.all<double>(Constant.SIZE_06),
                    thumbVisibility: MaterialStateProperty.all<bool>(true),
                  ),
                ),
                menuItemStyleData: MenuItemStyleData(
                  height: Constant.CONTAINER_SIZE_40,
                  padding: EdgeInsets.only(
                      left: Constant.CONTAINER_SIZE_14,
                      right: Constant.CONTAINER_SIZE_14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
