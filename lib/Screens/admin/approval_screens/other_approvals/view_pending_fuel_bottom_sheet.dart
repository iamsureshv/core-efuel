import 'dart:io';

import 'package:efuelsoft/Screens/admin/approval_screens/other_approvals/reject_fuel_bottom_sheet.dart';
import 'package:efuelsoft/Screens/admin_dashboard.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/model/pending_approval_list_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

class ViewPendingFuelBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final FuelApprovalModel? data;

  ViewPendingFuelBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.data,
  });

  @override
  ConsumerState<ViewPendingFuelBottomSheet> createState() =>
      _ViewPendingFuelBottomSheetState();
}

class _ViewPendingFuelBottomSheetState
    extends ConsumerState<ViewPendingFuelBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  int fuelID = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final selectedFuelID = widget.data;
    fuelID = selectedFuelID?.id ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(addExpensesProvider);

    return Stack(
      children: [
        Padding(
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
                Text(
                  "Leave Request",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                SizedBox(
                  height: Constant.SIZE_05,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Manager Name",
                        style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_SECONDARY,
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14)),
                    Text(widget.data?.status ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF000000),
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
                const DividerWidget(),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(StringsUtil.EMPLOYEE_TYPE,
                //         style: AppStyles.customTextStyle(
                //             context,
                //             const Color(0xFF666666),
                //             FontWeight.w400,
                //             Constant.CONTAINER_SIZE_14)),
                //     Text(widget.data.role ?? "",
                //         style: AppStyles.customTextStyle(
                //             context,
                //             const Color(0xFF000000),
                //             FontWeight.w500,
                //             Constant.CONTAINER_SIZE_16)),
                //   ],
                // ),
                // const Divider(
                //   color: Color(0xFFC6C6C6),
                //   thickness: 0.5,
                // ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(StringsUtil.LEAVE_TYPE,
                //         style: AppStyles.customTextStyle(
                //             context,
                //             const Color(0xFF666666),
                //             FontWeight.w400,
                //             Constant.CONTAINER_SIZE_14)),
                //     Text(widget.data.type,
                //         style: AppStyles.customTextStyle(
                //             context,
                //             const Color(0xFF000000),
                //             FontWeight.w500,
                //             Constant.CONTAINER_SIZE_16)),
                //   ],
                // ),
                // const Divider(
                //   color: Color(0xFFC6C6C6),
                //   thickness: 0.5,
                // ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(StringsUtil.FROM,
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF666666),
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14)),
                    Text(widget.data?.price.toString() ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF000000),
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(StringsUtil.TO,
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF666666),
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14)),
                    Text(widget.data?.price.toString() ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF000000),
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
                const Divider(
                  color: Color(0xFFC6C6C6),
                  thickness: 0.5,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(StringsUtil.PURPOSE_OF_LEAVE,
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF666666),
                            FontWeight.w400,
                            Constant.CONTAINER_SIZE_14)),
                    Text(widget.data?.remark ?? "",
                        style: AppStyles.customTextStyle(
                            context,
                            const Color(0xFF000000),
                            FontWeight.w500,
                            Constant.CONTAINER_SIZE_16)),
                  ],
                ),
                SizedBox(
                  height: Constant.CONTAINER_SIZE_15,
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                          Utils.showAnimatedBottomDialog(
                            context: context,
                            header: "",
                            child: RejectFuelBottomSheet(
                              header: "",
                              data: widget.data,
                              isEdit: false,
                            ),
                          );
                        },
                        // onPressed: () {
                        //   NavUtil.onBackPressed(context);

                        //   // showRejectionBottomSheet(
                        //   //     context, widget.leave.leaveId);
                        // },
                        style: AppStyles.errorOutlineButtonStyle(),
                        child: Text(
                          StringsUtil.REJECT,
                          style: AppStyles.customTextStyle(context,
                              Constant.RED_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    SizedBox(width: Constant.CONTAINER_SIZE_10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Constant.GREEN_PRIMARY,
                          minimumSize:
                              Size(double.infinity, Constant.CONTAINER_SIZE_50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                Constant.CONTAINER_SIZE_10),
                          ),
                        ),
                        onPressed: () async {
                          setState(() {
                            _isLoading = true;
                          });
                          final networkConnected = await ref
                              .read(networkProvider.notifier)
                              .isNetworkAvailable();

                          if (!networkConnected) {
                            Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
                            return;
                          } else {
                            final id = widget.data!.id;

                            final params = {
                              "partUrl":
                                  "${NetworkUrl.approveOrRejectFuelUrl}?id=$id&status=Approved",
                            };

                            try {
                              final responseData = await ref.read(
                                  postApiThroughUrlProvider(params).future);

                              if (responseData != null) {
                                setState(() {
                                  _isLoading = false;
                                });
                                Utils.showToasts(
                                  responseData.message!,
                                  // ignore: use_build_context_synchronously
                                  context,
                                  ToastGravity.CENTER,
                                );
                                ref.invalidate(getApprovalListProvider);

                                // ignore: use_build_context_synchronously
                                NavUtil.onBackPressed(context);

                                Utils.printLog(
                                    "Success Approved ${responseData}");
                              } else {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                            } catch (e) {
                              setState(() {
                                _isLoading = false;
                              });
                              Utils.printLog(
                                  'Error in Deletion button onPressed: $e');
                            }
                          }
                        },
                        child: Text(
                          StringsUtil.APPROVED_TEXT,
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (_isLoading)
          SizedBox(
            height: 320,
            child: Center(
              child: ColorLoader3(),
            ),
          )
      ],
    );
  }
}
