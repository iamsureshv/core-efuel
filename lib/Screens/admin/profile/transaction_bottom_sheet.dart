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
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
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

class TransactionBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final CertificateData? data;

  const TransactionBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<TransactionBottomSheet> createState() =>
      _TransactionBottomSheetState();
}

class _TransactionBottomSheetState
    extends ConsumerState<TransactionBottomSheet> {
  bool _isLoading = false;
  final Map<String, bool> toggleStates = {};

  int loginUserId = 0;
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final userId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId = await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final params = jsonEncode({
      'petrolPumpId': petrolPumpId,
      'partUrl': NetworkUrl.allTransactionUrl,
    });

    final transactionList = ref.watch(getAllTransactionListProvider(params));

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHandle(),
                const SizedBox(height: 16),
                _buildHeader(context),
                // const SizedBox(height: 16),
                transactionList.when(
                  data: (data) {
                    final list = data.transactionTypeList ?? [];

                    if (toggleStates.isEmpty) {
                      for (var item in list) {
                        final key = item.transactionType ?? 'Unknown';
                        toggleStates[key] = item.isActive ?? false;
                      }
                    }

                    return ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, __) =>
                          Divider(color: Colors.grey.shade300),
                      itemBuilder: (context, index) {
                        final item = list[index];
                        final title = item.transactionType ?? 'Unnamed';

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              title,
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                FontWeight.w500,
                                Constant.CONTAINER_SIZE_18,
                              ),
                            ),
                            Switch(
                              value: toggleStates[title] ?? false,
                              onChanged: (value) async {
                                setState(() {
                                  toggleStates[title] = value;
                                });

                                final networkConnected = await ref
                                    .read(networkProvider.notifier)
                                    .isNetworkAvailable();

                                if (!networkConnected) {
                                  Utils.printLog(
                                      StringsUtil.NO_CONNECTION_TEXT);
                                  Utils.showToasts(
                                    StringsUtil.NO_CONNECTION_TEXT,
                                    // ignore: use_build_context_synchronously
                                    context,
                                    ToastGravity.CENTER,
                                  );
                                  return;
                                }

                                setState(() {
                                  _isLoading = true;
                                });

                                final transactionId = item
                                    .id; // <-- make sure `item.id` exists and is not null
                                final updateParams = {
                                  'url':
                                      "${NetworkUrl.updateTransactionUrl}?id=$transactionId&isActive=$value",
                                };

                                Utils.printLog(
                                    "Sending request: $updateParams");

                                try {
                                  final responseData = await ref.read(
                                      updateTransactionProvider(updateParams)
                                          .future);

                                  final message =
                                      responseData.message?.isNotEmpty == true
                                          ? responseData.message
                                          : responseData.error ??
                                              "Something went wrong";

                                  ref.invalidate(getAllTransactionListProvider);

                                  Utils.showToasts(
                                    message!,
                                    // ignore: use_build_context_synchronously
                                    context,
                                    ToastGravity.CENTER,
                                  );

                                  setState(() {
                                    _isLoading = false;
                                  });

                                  // ignore: use_build_context_synchronously
                                  // NavUtil.onBackPressed(context);
                                } catch (e) {
                                  Utils.printLog("API error: $e");
                                  Utils.showToasts(
                                    "Failed to update transaction",
                                    // ignore: use_build_context_synchronously
                                    context,
                                    ToastGravity.CENTER,
                                  );
                                  setState(() {
                                    _isLoading = false;
                                  });
                                }
                              },

                              // onChanged: (value) async {
                              //   setState(() {
                              //     toggleStates[title] = value;
                              //   });

                              //   final networkConnected = await ref
                              //       .read(networkProvider.notifier)
                              //       .isNetworkAvailable();

                              //   if (!networkConnected) {
                              //     Utils.printLog(
                              //         StringsUtil.NO_CONNECTION_TEXT);
                              //     return;
                              //   } else {
                              //     setState(() {
                              //       _isLoading = true;
                              //     });

                              //     final params = {
                              //       'url':
                              //           "${NetworkUrl.updateTransactionUrl}?id=29&isActive=false"
                              //     };
                              //     Utils.printLog("Json Params $params");

                              //     final SuccessErrorMessageModel responseData;

                              //     if (widget.isEdit) {
                              //       responseData = await ref.read(
                              //           updateCreditCustomerRequestProvider(
                              //                   params)
                              //               .future);

                              //       if (responseData != null) {
                              //         String? message =
                              //             responseData.message?.isNotEmpty ==
                              //                     true
                              //                 ? responseData.message
                              //                 : responseData.error;

                              //         Utils.printLog("Final Message: $message");

                              //         if (message != null &&
                              //             message.isNotEmpty) {
                              //           Utils.showToasts(
                              //               message,
                              //               // ignore: use_build_context_synchronously
                              //               context,
                              //               ToastGravity.CENTER);
                              //           setState(() {
                              //             _isLoading = false;
                              //           });

                              //           NavUtil.onBackPressed(
                              //             // ignore: use_build_context_synchronously
                              //             context,
                              //           );
                              //         } else {
                              //           if (mounted) {
                              //             setState(() {
                              //               _isLoading = false;
                              //             });
                              //           }
                              //         }
                              //       }
                              //     }
                              //   }
                              // },

                              splashRadius: 20,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,

                              // Same color for active/inactive thumbs ensures visual consistency
                              activeColor: Colors.white,
                              inactiveThumbColor: Colors.white,

                              // Matching thumbColor ensures shape and material behavior is consistent
                              thumbColor:
                                  MaterialStateProperty.all(Colors.white),

                              // Custom track color logic
                              trackColor:
                                  MaterialStateProperty.resolveWith<Color?>(
                                (states) {
                                  if (states.contains(MaterialState.selected)) {
                                    return Constant
                                        .GREEN_PRIMARY; // or Colors.green
                                  }
                                  return Colors.grey.shade300;
                                },
                              ),

                              // Removes any default outlines (optional)
                              trackOutlineColor:
                                  MaterialStateProperty.all(Colors.transparent),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  loading: () => SizedBox(
                    height: 320,
                    child: Center(child: ColorLoader3()),
                  ),
                  error: (err, _) => Center(
                    child: Text(
                      "Error loading transactions",
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      widget.header,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_PRIMARY,
        FontWeight.w600,
        Constant.CONTAINER_SIZE_20,
      ),
    );
  }
}
