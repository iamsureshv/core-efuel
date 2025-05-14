import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_expanse_model.dart';
import 'package:efuelsoft/provider/DealersMarginProvider/dealers_margin_provider.dart';
// import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/PurchaseListProvider/add_purchase_list_provider.dart';
import 'package:efuelsoft/provider/PurchaseProvider/add_purchase_provider.dart';
import 'package:efuelsoft/provider/dropdown_notfier.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class DealerMarginBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  DealerMarginBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<DealerMarginBottomSheet> createState() =>
      _DealerMarginBottomSheetState();
}

class _DealerMarginBottomSheetState
    extends ConsumerState<DealerMarginBottomSheet> {
  final Map<String, TextEditingController> _controllers = {};
  bool _isLoading = false;

  @override
  void dispose() {
    // Dispose all dynamically created controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dropdownData = ref.watch(dropdownProvider);
    // final validationState = ref.watch(dealersMarginProvider);
    final validationState = ref.watch(addExpensesProvider);
    final notifier = ref.read(addExpensesProvider.notifier);

    List<String> fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
        .where((item) => item != "Others")
        .toList();

    // Initialize controllers for each fuel type
    for (var fuelType in fuelTypes) {
      _controllers.putIfAbsent(fuelType, () => TextEditingController());
    }

    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: fuelTypes.map((fuelType) {
                    // final errorText = validationState.fuelTypeErrors[fuelType];
                    String? error = validationState.fuelTypeErrors[fuelType];

                    return SizedBox(
                      width:
                          (MediaQuery.of(context).size.width - 16 * 2 - 12) / 2,
                      child: buildTextField(
                        context,
                        fuelType,
                        "Enter Text",
                        _controllers[fuelType]!,
                        error,
                        onChanged: (value) {
                          notifier.setFuelTypeAmount(fuelType, value);
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff06883E),
                      foregroundColor: Constant.WHITE_PRIMARY,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Constant.CONTAINER_SIZE_12,
                      ),
                    ),

                    onPressed: () {
                      FocusScope.of(context).unfocus();

                      final notifier = ref.read(addExpensesProvider.notifier);
                      final state = ref.read(addExpensesProvider);

                      bool hasError = false;

                      for (var fuelType in fuelTypes) {
                        final value = _controllers[fuelType]!.text;
                        notifier.setFuelTypeAmount(fuelType, value);
                      }

                      // After setting, read updated state
                      final updatedState = ref.read(addExpensesProvider);
                      hasError = updatedState.fuelTypeErrors.isNotEmpty;

                      if (hasError) {
                        // Show error message (optional)
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Please correct the errors before submitting.')),
                        );
                        return;
                      }

                      // If no error, proceed to submit
                      Utils.showCustomDialogueBox(
                        context: context,
                        title: "Confirm Approval?",
                        message:
                            "Are you sure you want to submit the announcement? This action cannot be undone?",
                        onConfirm: () async {
                          // Perform submission logic here
                        },
                      );
                    },

                    // onPressed: () {
                    //   FocusScope.of(context).unfocus();
                    //   Utils.showCustomDialogueBox(
                    //     context: context,
                    //     title: "Confirm Approval?",
                    //     message:
                    //         "Are you sure you want to submit the announcement? This action cannot be undone?",
                    //     onConfirm: () async {
                    //       // Perform submission logic here
                    //     },
                    //   );
                    // },
                    child: Text(
                      'Submit',
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.WHITE_PRIMARY,
                        FontWeight.w500,
                        Constant.CONTAINER_SIZE_16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (_isLoading)
            SizedBox(
              height: 320,
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );

    // return Stack(
    //   children: [
    //     Padding(
    //       padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
    //       child: SingleChildScrollView(
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Center(
    //               child: Container(
    //                 width: 40,
    //                 height: 4,
    //                 decoration: BoxDecoration(
    //                   color: Colors.grey[400],
    //                   borderRadius: BorderRadius.circular(2),
    //                 ),
    //               ),
    //             ),
    //             const SizedBox(height: 16),
    //             Text(
    //               widget.header,
    //               style: AppStyles.customTextStyle(
    //                 context,
    //                 Constant.BLACK_PRIMARY,
    //                 FontWeight.w600,
    //                 Constant.CONTAINER_SIZE_20,
    //               ),
    //             ),
    //             const SizedBox(height: 16),

    //             /// GridView inside Constrained Box
    //             LayoutBuilder(
    //               builder: (context, constraints) {
    //                 return GridView.builder(
    //                   shrinkWrap: true,
    //                   physics: const NeverScrollableScrollPhysics(),
    //                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    //                     crossAxisCount: 2,
    //                     crossAxisSpacing: 12,
    //                     mainAxisSpacing: 12,
    //                     childAspectRatio: 3.2,
    //                   ),
    //                   itemCount: fuelTypes.length,
    //                   itemBuilder: (context, index) {
    //                     final fuelType = fuelTypes[index];
    //                     return buildTextField(
    //                       context,
    //                       fuelType,
    //                       "Enter Text",
    //                       _controllers[fuelType]!,
    //                       validationState.totalAmountError,
    //                       onChanged: (value) {
    //                         ref
    //                             .read(addExpensesProvider.notifier)
    //                             .setTotalAmount(value);
    //                       },
    //                     );
    //                   },
    //                 );
    //               },
    //             ),

    //             const SizedBox(height: 16),
    //             SizedBox(
    //               width: double.infinity,
    //               height: 48,
    //               child: ElevatedButton(
    //                 style: ElevatedButton.styleFrom(
    //                   backgroundColor: const Color(0xff06883E),
    //                   foregroundColor: Constant.WHITE_PRIMARY,
    //                   shape: RoundedRectangleBorder(
    //                     borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_10),
    //                   ),
    //                   padding: EdgeInsets.symmetric(
    //                     vertical: Constant.CONTAINER_SIZE_12,
    //                   ),
    //                 ),
    //                 onPressed: () {
    //                   FocusScope.of(context).unfocus();

    //                   Utils.showCustomDialogueBox(
    //                     context: context,
    //                     title: "Confirm Approval?",
    //                     message:
    //                         "Are you sure you want to submit the announcement? This action cannot be undone?",
    //                     onConfirm: () async {
    //                       // Perform submission logic here
    //                     },
    //                   );
    //                 },
    //                 child: Text(
    //                   'Submit',
    //                   style: AppStyles.customTextStyle(
    //                     context,
    //                     Constant.WHITE_PRIMARY,
    //                     FontWeight.w500,
    //                     Constant.CONTAINER_SIZE_16,
    //                   ),
    //                 ),
    //               ),
    //             ),
    //             const SizedBox(height: 20),
    //           ],
    //         ),
    //       ),
    //     ),

    //     if (_isLoading)
    //         SizedBox(
    //         height: 320,
    //         child: Center(child: ColorLoader3()),
    //       ),
    //   ],
    // );
  }

  Widget buildTextField(
    BuildContext context,
    String label,
    String hintText,
    TextEditingController controller,
    String? errorText, {
    required Function(String) onChanged,
    bool enabled = true,
    bool autoCaptialTrue = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          textCapitalization: TextCapitalization.characters,
          enabled: enabled,
          inputFormatters: [
            FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX),
          ],
          keyboardType: TextInputType.name,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            hintText: hintText,
            hintStyle: AppStyles.customTextStyle(
              context,
              const Color(0xFFC6C6C6),
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFF666666), width: 0.3),
            ),
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFF007A4D), width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFF666666), width: 0.2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}


// class _DealerMarginBottomSheetState
//     extends ConsumerState<DealerMarginBottomSheet> {
//   final TextEditingController descriptionController = TextEditingController();
//     bool _isLoading = false;
//   @override
//   Widget build(BuildContext context) {
//     List<String> fuelTypes = [];
//     final dropdownData = ref.watch(dropdownProvider);
//     fuelTypes = Utils.getDropdownItems("fuel_type", dropdownData)
//         .where((item) => item != "Others")
//         .toList();
//     final validationState = ref.watch(addExpensesProvider);

//     return Stack(
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(
//             left: 16,
//             right: 16,
//             top: 10,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[400],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   widget.header,
//                   style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_PRIMARY,
//                     FontWeight.w600,
//                     Constant.CONTAINER_SIZE_20,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 GridView.count(
//                   shrinkWrap: true,
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                   childAspectRatio: 3,
//                   physics:const NeverScrollableScrollPhysics(),
//                   children: fuelTypes.map((fuelType) {
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         buildTextField(
//                             context,
//                             fuelType,
//                             "Enter Text",
//                             descriptionController,
//                             validationState.totalAmountError,
//                             onChanged: (value) {
//                           ref
//                               .watch(addExpensesProvider.notifier)
//                               .setTotalAmount(value);
//                         }),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         height: 48,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xff06883E),
//                             foregroundColor: Constant.WHITE_PRIMARY,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(
//                                   Constant.CONTAINER_SIZE_10),
//                             ),
//                             padding: EdgeInsets.symmetric(
//                               vertical: Constant.CONTAINER_SIZE_12,
//                             ),
//                           ),
//                           onPressed: () {
//                             FocusScope.of(context).unfocus();

//                             Utils.showCustomDialogueBox(
//                                 context: context,
//                                 title: "Confirm Approval?",
//                                 message:
//                                     "Are you sure you want to submit the announcement? This action cannot be undone?",
//                                 onConfirm: () async {});
//                           },
//                           child: Text(
//                             'Submit',
//                             style: AppStyles.customTextStyle(
//                               context,
//                               Constant.WHITE_PRIMARY,
//                               FontWeight.w500,
//                               Constant.CONTAINER_SIZE_16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//         if (_isLoading)
//           SizedBox(
//             height: 320,
//             child: Center(
//               child: ColorLoader3(),
//             ),
//           )
//       ],
//     );
//   }

//   Widget buildTextField(
//     BuildContext context,
//     String label,
//     String hintText,
//     TextEditingController controller,
//     String? errorText, {
//     required Function(String) onChanged,
//     bool enabled = true,
//     bool autoCaptialTrue = true,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             FontWeight.w400,
//             Constant.CONTAINER_SIZE_14,
//           ),
//         ),
//         const SizedBox(height: 5),
//         SizedBox(
//           child: TextField(
//             controller: controller,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               FontWeight.w400,
//               Constant.CONTAINER_SIZE_14,
//             ),
//             textCapitalization: TextCapitalization.characters,
//             enabled: enabled,
//             inputFormatters: [
//               FilteringTextInputFormatter.deny(StringsUtil.EMOJI_DENY_REGEX)
//             ],
//             keyboardType: TextInputType.name,
//             decoration: InputDecoration(
//               contentPadding:
//                   const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//               hintText: hintText,
//               hintStyle: AppStyles.customTextStyle(
//                 context,
//                 const Color(0xFFC6C6C6),
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),

//               filled: true,
//               fillColor: Colors.white,
//               // Default Border
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.3, // Reduce border width here
//                 ),
//               ),
//               errorText: errorText,
//               errorStyle: const TextStyle(
//                 color: Colors.transparent,
//                 fontSize: 0,
//               ),
//               // Focused Border (When clicked)
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF007A4D), // Green Border when focused
//                   width: 1.5,
//                 ),
//               ),

//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Color(0xFF666666),
//                   width: 0.2, // Reduced width
//                 ),
//               ),

//               // Error Border
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: const BorderSide(
//                   color: Colors.red, // Error color
//                   width: 1.5,
//                 ),
//               ),
//             ),
//             onChanged: onChanged,
//           ),
//         ),
//       ],
//     );
//   }
// }
