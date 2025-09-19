import 'dart:io';

import 'package:collection/collection.dart';
import 'package:efuelsoft/model/get_audit_report_by_date_model.dart';
import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/ExpenseProvider/add_expenses_provider.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/common_textfield.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AddNewAuditReportBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final bool isEdit;
  final AuditData? auditData;

  const AddNewAuditReportBottomSheet({
    super.key,
    required this.header,
    required this.isEdit,
    this.auditData,
  });

  @override
  ConsumerState<AddNewAuditReportBottomSheet> createState() =>
      _AddNewAuditReportBottomSheetState();
}

class _AddNewAuditReportBottomSheetState
    extends ConsumerState<AddNewAuditReportBottomSheet> {
  final TextEditingController descriptionController = TextEditingController();
  int certificateId = 0;
  List<File> receiptImages = [];
  Map<String, String> _initialValues = {};

  bool _isLoading = false;
  int auditId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    if (widget.isEdit) {
      final auditData = widget.auditData;
      auditId = auditData?.id ?? 0;
      Utils.printLog("Edit the Audit : ${auditData?.reportName ?? ""}");
      descriptionController.text = auditData?.reportName ?? "";

      _initialValues = {
        "description": descriptionController.text,
      };
    }
  }

  int loginUserId = 0;
  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
    });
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
                  widget.header,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w600,
                    Constant.CONTAINER_SIZE_20,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CommonTextFieldWidget(
                        header: "Report Name*",
                        placeholder: StringsUtil.ENTER_TEXT,
                        errorText: validationState.totalAmountError,
                        controller: descriptionController,
                        onChanged: (value) {
                          ref
                              .watch(addExpensesProvider.notifier)
                              .setTotalAmount(value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constant.GREEN_PRIMARY,
                            foregroundColor: Constant.WHITE_PRIMARY,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Constant.SIZE_10),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: Constant.CONTAINER_SIZE_12,
                            ),
                          ),
                          onPressed: () {
                            FocusScope.of(context).requestFocus(FocusNode());

                            bool hasChanges =
                                !const MapEquality().equals(_initialValues, {
                              "description": descriptionController.text,
                            });

                            if (widget.isEdit && !hasChanges) {
                              Utils.showToasts("No changes detected", context,
                                  ToastGravity.CENTER);
                              return;
                            }

                            bool isValid = ref
                                .watch(addExpensesProvider.notifier)
                                .validateCertificates(
                                    context, descriptionController.text);
                            if (isValid) {
                              Utils.showCustomDialogueBox(
                                  context: context,
                                  title: "Confirm Submission",
                                  message:
                                      "Are you sure you want to add this custom report name?",
                                  onConfirm: () async {
                                    if (receiptImages != null) {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = true;
                                        });
                                      }

                                      try {
                                        final params = {
                                          'jsonData': getAnnounceMentJsonData(),
                                          'url': widget.isEdit
                                              ? NetworkUrl.updateAuditReportsUrl
                                              : NetworkUrl
                                                  .addNewAuditReportsUrl,
                                        };

                                        // final responseData = await ref.read(
                                        //     createPostApiProvider(params)
                                        //         .future);

                                        final SuccessErrorMessageModel
                                            responseData;
                                        if (widget.isEdit) {
                                          responseData = await ref.read(
                                              updatePutApiProvider(params)
                                                  .future);
                                        } else {
                                          responseData = await ref.read(
                                              createPostApiProvider(params)
                                                  .future);
                                        }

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
                                                  getAllAuditReportProvider);
                                              NavUtil.onBackPressed(context);
                                              if (widget.isEdit) {
                                                NavUtil.onBackPressed(context);
                                              }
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
                                    } else {
                                      Utils.showToasts("please take selfie",
                                          context, ToastGravity.CENTER);
                                    }
                                  });
                            } else {
                              Utils.showToasts("Report name cannot be empty",
                                  context, ToastGravity.CENTER);
                            }
                          },
                          child: Text(
                            widget.isEdit ? 'Update' : 'Submit',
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
        ),
        if (_isLoading)
          SizedBox(
            height: 230,
            child: Center(
              child: ColorLoader3(),
            ),
          )
      ],
    );
  }

  Map<String, dynamic> getAnnounceMentJsonData() {
    Utils.printLog("Adding Announcement unit");
    final data = {
      "auditReportType": descriptionController.text,
      if (widget.isEdit) "id": auditId,
      if (!widget.isEdit) "petrolPumpId": petrolPumpId
    };
    return data;
  }
}
//298
