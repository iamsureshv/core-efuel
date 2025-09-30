import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;

class ConfirmPaymentBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final int customerId;
  final bool isEdit;
  final PaymentReciveList? data;

  const ConfirmPaymentBottomSheet(
      {super.key,
      required this.header,
      required this.isEdit,
      required this.customerId,
      this.data});

  @override
  ConsumerState<ConfirmPaymentBottomSheet> createState() =>
      _ConfirmPaymentBottomSheetState();
}

class _ConfirmPaymentBottomSheetState
    extends ConsumerState<ConfirmPaymentBottomSheet> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController transactionController = TextEditingController();
  String? paymentType;
  int paymentId = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();

    if (widget.isEdit && widget.data != null) {
      final paymentData = widget.data!;
      Utils.printLog("Payment Data ${paymentData.paymentId}");

      paymentType = paymentData.paymentType;
      paymentId = paymentData.paymentId ?? 0;

      amountController.text = paymentData.amount != null
          ? paymentData.amount!.toStringAsFixed(2)
          : "";

      transactionController.text = paymentData.transactionNumber ?? "";
      descriptionController.text = paymentData.remark ?? "";
      dateController.text = paymentData.date ?? "";

      setState(() {});
    }
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userRole = "";

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    final roles =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userRole = roles;
    });
  }

  @override
  Widget build(BuildContext context) {
    final validationState = ref.watch(commonFormFieldsValidationProvider);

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
                const DragIndicatorWidget(),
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
                      child: buildDropdownField(
                        context,
                        label: "Payment Type*",
                        selectedValue: paymentType ?? "",
                        selecedType: "creditPaymentType",
                        onSelected: (val) {
                          setState(() {
                            paymentType = val;
                            transactionController.clear();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CommonTextFieldWidget(
                        header: "Amount*",
                        placeholder: "Enter Number",
                        errorText: validationState.firstFieldError,
                        controller: amountController,
                        onChanged: (value) => ref
                            .watch(commonFormFieldsValidationProvider.notifier)
                            .setfirstField(value),
                        maxLength: 10,
                        isDecimalEnable: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CommonTextFieldWidget(
                        header: "Transaction Number",
                        placeholder: StringsUtil.ENTER_TEXT,
                        errorText: null,
                        controller: transactionController,
                        maxLength: 30,
                        isReadOnly: paymentType == "Cash",
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CommonDateFieldWidget(
                        header: "Date*",
                        errorText: validationState.secondFieldError,
                        controller: dateController,
                        onTaped: (value) => {
                          _selectDate("Date*"),
                          Utils.printLog("selected Value $value"),
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CommonTextFieldWidget(
                  header: "Remarks",
                  placeholder: StringsUtil.ENTER_TEXT,
                  errorText: null,
                  controller: descriptionController,
                  onChanged: (value) => setState(() {}),
                  maxLines: 5,
                  maxLength: 100,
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
                            bool isValid = ref
                                .watch(
                                    commonFormFieldsValidationProvider.notifier)
                                .validateTwoFiels(context,
                                    amountController.text, dateController.text);
                            Utils.printLog("$isValid");
                            if (!isValid) {
                              Utils.showToasts(
                                  StringsUtil.MANDATORY_FIELDS_TEXT,
                                  context,
                                  ToastGravity.CENTER);
                              return;
                            }
                            if (paymentType == null || paymentType!.isEmpty) {
                              Utils.showToasts("Please select Payment Type",
                                  context, ToastGravity.CENTER);
                              return;
                            }
                            Utils.showCustomDialogueBox(
                                context: context,
                                title: widget.isEdit
                                    ? "Confirm Updation"
                                    : "Confirm Submission?",
                                message: widget.isEdit
                                    ? "Do you want to update this data? Make sure all fields are filled accurately before proceeding"
                                    : "Do you want to submit this data? Make sure all fields are filled accurately before proceeding",
                                onConfirm: () async {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                  }

                                  try {
                                    final params = {
                                      'jsonData': getDespensingUnitJsonData(),
                                      'url': widget.isEdit
                                          ? "${NetworkUrl.updateConfirmPaymentUrl}?paymentId=$paymentId"
                                          : NetworkUrl.confirmPaymentUrl,
                                    };
                                    Utils.printLog("Json Params $params");
                                    final SuccessErrorMessageModel responseData;
                                    if (widget.isEdit) {
                                      responseData = await ref.read(
                                          updatePutApiProvider(params).future);
                                    } else {
                                      responseData = await ref.read(
                                          createPostApiProvider(params).future);
                                    }

                                    if (!mounted) return;

                                    final message = responseData.message ??
                                        StringsUtil.SOMETHING_WENT_WRONG;
                                    final statusCode =
                                        responseData.statusCode ?? 500;

                                    if (!mounted) return;

                                    Utils.showToasts(
                                      message,
                                      // ignore: use_build_context_synchronously
                                      context,
                                      ToastGravity.CENTER,
                                    );

                                    setState(() => _isLoading = false);

                                    if (statusCode == 200) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                        ref.invalidate(
                                            getAllTransactionProvider);
                                        ref.invalidate(
                                            getCreditCustomerDetailsProvider);

                                        NavUtil.onBackPressed(context);
                                        if (mounted) {
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        }
                                      });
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
          Positioned.fill(
            child: Container(
              color: Constant.transparent,
              child: Center(
                child: ColorLoader3(),
              ),
            ),
          )
      ],
    );
  }

  Map<String, dynamic> getDespensingUnitJsonData() {
    final data = {
      "roleId": userRole == "ADMIN" ? 3 : 1,
      "paymentType": paymentType,
      "amount": double.tryParse(amountController.text),
      "transactionNumber": transactionController.text,
      "date": dateController.text,
      "remark": descriptionController.text,
      "petrolPumpId": petrolPumpId,
      "userId": loginUserId,
      "creditCustomerId": widget.customerId
    };

    return data;
  }

  Widget buildDropdownField(BuildContext context,
      {required String label,
      required String selectedValue,
      required String selecedType,
      required Function(String) onSelected,
      bool isDisabled = false}) {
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
        GestureDetector(
          onTap: isDisabled
              ? () {
                  Utils.showToasts("Please select Product Category first.",
                      context, ToastGravity.CENTER);
                }
              : () {
                  ref.invalidate(searchQueryProvider);

                  Utils.showAnimatedBottomDialog(
                    context: context,
                    header: "",
                    child: CommonDropdownBottomSheet(
                      selectedType: selecedType,
                      title: label,
                      initialSelectedValue: selectedValue,
                      onSelected: onSelected,
                    ),
                  );
                },
          child: Container(
            height: Constant.CONTAINER_SIZE_48,
            padding: EdgeInsets.symmetric(
                horizontal: Constant.CONTAINER_SIZE_12,
                vertical: Constant.SIZE_10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDisabled ? Colors.grey : Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
              color: isDisabled ? Colors.grey[200] : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue.isEmpty ? "Please Select" : selectedValue,
                    style: AppStyles.customTextStyle(
                      context,
                      isDisabled ? Colors.grey : Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                SizedBox(
                  height: Constant.SIZE_10,
                  width: Constant.SIZE_10,
                  child: SvgPicture.asset(
                    ImageAndSvgUtils.ARROW_DOWN_SVG,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: now.add(const Duration(days: 0)),
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        String formattedDate = DateFormat('dd-MM-yyyy').format(date);
        setState(() {
          dateController.text = formattedDate;
          ref
              .watch(commonFormFieldsValidationProvider.notifier)
              .setsecondField(dateController.text);
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }
}
