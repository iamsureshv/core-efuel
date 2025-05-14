import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/Customer_Attedent/shift_management/month_filter_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin/ceritficate/certificate_list.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/add_purchase_model.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/price_details_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/model/view_expanse_model.dart';
import 'package:efuelsoft/provider/DespensingUnitProvider/despensing_unit_provider.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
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
import 'package:efuelsoft/widgets/common_dropdown_bottom_sheet.dart';
import 'package:efuelsoft/widgets/dotted_border_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class DeleteCompitatorBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  DeleteCompitatorBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<DeleteCompitatorBottomSheet> createState() =>
      _DeleteCompitatorBottomSheetState();
}

class _DeleteCompitatorBottomSheetState
    extends ConsumerState<DeleteCompitatorBottomSheet> {
  bool _isLoading = false;
  String? selectedMonth;
  List<String> selectedPrimary = [];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final primaryCompetitorParams = jsonEncode({
      'petrolPumpId': "2",
      'partUrl': NetworkUrl.getPrimaryCompitatorUrl,
    });

    final competitorList =
        ref.watch(getprimaryCompitatorProvider(primaryCompetitorParams));
    return Stack(
      children: [
        competitorList.when(
          data: (data) {
            final list = data.competitorList ?? [];
            return Padding(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 10,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.header,
                            style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w600,
                              Constant.CONTAINER_SIZE_20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownCard(
                            context,
                            title: "Competitor Name*",
                            items: list,
                            selectedValues: selectedPrimary,
                            onItemsSelected: (selected) {
                              setState(() {
                                selectedPrimary = selected;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff06883E),
                                foregroundColor: Constant.WHITE_PRIMARY,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      Constant.CONTAINER_SIZE_10),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: Constant.CONTAINER_SIZE_12,
                                ),
                              ),
                              onPressed: () {
                                Utils.showCustomDialogueBox(
                                    context: context,
                                    title: "Confirm Deletion?",
                                    message:
                                        "Are you sure you want to remove this competitor from the system? This action cannot be undone.",
                                    onConfirm: () async {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = true;
                                        });
                                      }

                                      try {
                                        final params = {
                                          'requestData': selectedPrimary,
                                          'url': NetworkUrl.deleteCompitatorUrl,
                                        };

                                        final responseData = await ref.read(
                                            deleteCompitatorProvider(params)
                                                .future);

                                        if (responseData != null) {
                                          String? message = responseData
                                                      .message?.isNotEmpty ==
                                                  true
                                              ? responseData.message
                                              : responseData.error;

                                          Utils.printLog(
                                              "Final Message: $message");

                                          if (message != null &&
                                              message.isNotEmpty) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                              Utils.showToasts(message, context,
                                                  ToastGravity.CENTER);

                                              if (mounted) {
                                                setState(() {
                                                  _isLoading = false;
                                                });
                                              }
                                              ref.invalidate(
                                                  getprimaryCompitatorProvider);
                                              NavUtil.onBackPressed(context);
                                            });
                                          }
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      }
                                    });
                              },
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
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => Center(child: ColorLoader3()),
          error: (e, s) =>
              const Center(child: Text("Failed to load competitors")),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          ),
      ],
    );
  }

  Widget _buildDropdownCard(
    BuildContext context, {
    required String title,
    required List<String> items,
    required List<String> selectedValues,
    required Function(List<String>) onItemsSelected,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        final scrollController = ScrollController();

        double contentHeight = (items.length * 50) + 50;
        double maxHeight = 400;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: contentHeight > maxHeight ? maxHeight : contentHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Constant.CONTAINER_SIZE_16),
                ),
                color: Constant.WHITE_PRIMARY,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Scrollbar(
                      controller: scrollController, // ✅ attach controller
                      thumbVisibility: true,
                      thickness: Constant.SIZE_04,
                      radius: Radius.circular(Constant.SIZE_08),
                      child: SingleChildScrollView(
                        controller:
                            scrollController, // ✅ attach controller here too
                        child: Column(
                          children: [
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final isSelected =
                                    selectedValues.contains(item);
                                return ListTile(
                                  title: Text(
                                    item,
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                  trailing: Checkbox(
                                    value: isSelected,
                                    activeColor: Constant.GREEN_PRIMARY,
                                    onChanged: (checked) {
                                      setState(() {
                                        if (checked == true) {
                                          selectedValues.add(item);
                                        } else {
                                          selectedValues.remove(item);
                                        }
                                      });
                                      onItemsSelected(selectedValues);
                                    },
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 0),
                                  visualDensity: VisualDensity.compact,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        );
      },
    );
  }
}

//   Widget _buildDropdownCard(
//     BuildContext context, {
//     required String title,
//     required List<String> items,
//     required List<String> selectedValues, // change from single string
//     required Function(List<String>)
//         onItemsSelected, // updated to accept multiple
//   }) {
//     return StatefulBuilder(
//       builder: (context, setState) {
//         double contentHeight = (items.length * 50) + 50;
//         double maxHeight = 400;
//         return Stack(
//           clipBehavior: Clip.none,
//           children: [
//             Container(
//               height: contentHeight > maxHeight ? maxHeight : contentHeight,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(Constant.CONTAINER_SIZE_16),
//                 ),
//                 color: Constant.WHITE_PRIMARY,
//               ),
//               child: Column(
//                 children: [
//                   Expanded(
//                     child: Scrollbar(
//                       thumbVisibility: true,
//                       thickness: Constant.SIZE_04,
//                       radius: Radius.circular(Constant.SIZE_08),
//                       child: SingleChildScrollView(
//                         child: Column(
//                           children: [
//                             ListView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount: items.length,
//                               itemBuilder: (context, index) {
//                                 final item = items[index];
//                                 final isSelected =
//                                     selectedValues.contains(item);
//                                 return ListTile(
//                                   title: Text(
//                                     item,
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_400,
//                                       Constant.CONTAINER_SIZE_16,
//                                     ),
//                                   ),
//                                   trailing: Checkbox(
//                                     value: isSelected,
//                                     activeColor: Constant.GREEN_PRIMARY,
//                                     onChanged: (checked) {
//                                       setState(() {
//                                         if (checked == true) {
//                                           selectedValues.add(item);
//                                         } else {
//                                           selectedValues.remove(item);
//                                         }
//                                       });
//                                       onItemsSelected(selectedValues);
//                                     },
//                                   ),
//                                   contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 16, vertical: 0),
//                                   visualDensity: VisualDensity.compact,
//                                 );
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           ],
//         );
//       },
//     );
//   }
// }
