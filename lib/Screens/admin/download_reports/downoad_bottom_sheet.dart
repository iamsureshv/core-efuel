import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:open_file/open_file.dart';

class DateRangeBottomSheet extends ConsumerStatefulWidget {
  const DateRangeBottomSheet(
      {super.key, required this.screenFrom, this.header, this.userId});

  final String screenFrom;
  final int? userId;
  final String? header;
  @override
  ConsumerState<DateRangeBottomSheet> createState() =>
      _DateRangeBottomSheetState();
}

class _DateRangeBottomSheetState extends ConsumerState<DateRangeBottomSheet> {
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController delivaryDateController = TextEditingController();

  bool _isLoading = false;

  int petrolPumpId = 0;

  fetchLoginUserDetails() async {
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.header != null
                      ? widget.header ?? ""
                      : 'Select date range for report download',
                  style: AppStyles.customTextStyle(context,
                      Constant.BLACK_PRIMARY, Constant.FONT_WEIGHT_600, 20),
                ),
                if (widget.header != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Select date range for report download',
                    style: AppStyles.customTextStyle(context,
                        Constant.BLACK_SECONDARY, Constant.FONT_WEIGHT_500, 18),
                  ),
                ],
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child:
                          _buildDateField("Start Date", invoiceDateController),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child:
                          _buildDateField("End Date", delivaryDateController),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          NavUtil.onBackPressed(context);
                        },
                        style: AppStyles.outlineButtonStyle(),
                        child: Text(
                          'Cancel',
                          style: AppStyles.customTextStyle(
                              context,
                              const Color(0xFF268F5D),
                              Constant.FONT_WEIGHT_500,
                              16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15.0),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final startDate = invoiceDateController.text;
                          final endDate = delivaryDateController.text;
                          final userId = widget.userId;

                          if (startDate.isEmpty || endDate.isEmpty) {
                            Utils.showToasts("Please select both dates",
                                context, ToastGravity.CENTER);
                            return;
                          }

                          setState(() => _isLoading = true);

                          try {
                            String baseUrl;

                            switch (widget.screenFrom) {
                              case "density":
                                baseUrl = "${NetworkUrl.downloadDensityUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "sales":
                                baseUrl = "${NetworkUrl.downloadDsrUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "employee":
                                baseUrl = "${NetworkUrl.downloadEmployeeUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "salary":
                                baseUrl =
                                    "${NetworkUrl.downloadAdvanceSalaryUrl}"
                                    "?fromDate=$startDate"
                                    "&toDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "stockVeriation":
                                baseUrl =
                                    "${NetworkUrl.downloadStockVariationUrl}"
                                    "?fromDate=$startDate"
                                    "&toDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "employeeAttendance":
                                baseUrl =
                                    "${NetworkUrl.downloadEmployeeAttendanceUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&userId=$userId";
                                break;

                              case "Monthly Expense":
                              case "Monthly Proof of Expense":
                                baseUrl = "${NetworkUrl.downloadExpenseUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&type=${widget.screenFrom}"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "profitAndLoss":
                                baseUrl = "${NetworkUrl.downloadProfitLossUrl}"
                                    "?startMonthYear=$startDate"
                                    "&endMonthYear=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "credit":
                                baseUrl = "${NetworkUrl.downloadCreditUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;

                              case "gstReport":
                                baseUrl = "${NetworkUrl.downloadGstUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;
                              default:
                                baseUrl = "${NetworkUrl.downloadPurchaseUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&petrolPumpId=$petrolPumpId";
                                break;
                            }
                            final params = {"url": baseUrl};
                            final Uint8List fileBytes = await ref.read(
                                downloadPurchaseListProvider(params).future);

                            if (fileBytes != null) {
                              await _downloadPdf(fileBytes);
                            } else {
                              Utils.showToasts("No data received", context,
                                  ToastGravity.CENTER);
                            }
                          } catch (e) {
                            setState(() => _isLoading = false);
                            Utils.showToasts(
                                e.toString(),
                                // ignore: use_build_context_synchronously
                                context,
                                ToastGravity.CENTER);
                          }
                        },
                        style: AppStyles.alertBoxButtonStyle(),
                        child: Text(
                          "Download",
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.WHITE_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isLoading)
            SizedBox(
              height: Constant.CONTAINER_SIZE_200,
              child: Center(child: ColorLoader3()),
            ),
        ],
      ),
    );
  }

  /**
 * this methos used to store file in local storage
 */

  Future<void> _downloadPdf(Uint8List byteArray) async {
    var now = DateTime.now();
    var formatter = DateFormat('yyyy-MM-dd_hh-mm-ss');
    String formattedDate = formatter.format(now);

    final String fileExtension =
        widget.screenFrom == "Monthly Proof of Expense" ? "pdf" : "xlsx";
    final String baseFileName = widget.screenFrom;

    try {
      if (Utils.isiOSDevice) {
        // iOS: Save in app document directory
        final directory = await getApplicationDocumentsDirectory();
        final savePath =
            '${directory.path}/$baseFileName-$formattedDate.$fileExtension';

        final file = File(savePath);
        await file.writeAsBytes(byteArray);

        Utils.printLog("iOS file saved at: $savePath");

        Utils.showToasts(
          "File downloaded successfully",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );

        await OpenFile.open(savePath);
        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);
      } else {
        // Android: Save in public Downloads directory
        final hasPermission = await Utils.requestStoragePermission();

        if (!hasPermission) {
          Utils.printLog("Storage permission denied");
          return;
        }

        final Directory downloadsDir =
            Directory('/storage/emulated/0/Download');

        if (!downloadsDir.existsSync()) {
          downloadsDir.createSync(recursive: true);
        }

        String filePath =
            '${downloadsDir.path}/$baseFileName-$formattedDate.$fileExtension';

// Ensure uniqueness (optional fallback if file exists)
        int count = 1;
        while (File(filePath).existsSync()) {
          filePath =
              '${downloadsDir.path}/$baseFileName-$formattedDate($count).$fileExtension';
          count++;
        }

        // int count = 1;
        // String filePath =
        //     '${downloadsDir.path}/$baseFileName$count.$fileExtension';

        // // Avoid overwriting existing files
        // while (File(filePath).existsSync()) {
        //   count++;
        //   filePath = '${downloadsDir.path}/$baseFileName$count.$fileExtension';
        // }

        final file = File(filePath);
        await file.writeAsBytes(byteArray);

        Utils.printLog("Android file saved at: $filePath");
        Utils.showToasts(
          "File downloaded successfully",
          // ignore: use_build_context_synchronously
          context,
          ToastGravity.CENTER,
        );

        await OpenFile.open(filePath);

        // ignore: use_build_context_synchronously
        NavUtil.onBackPressed(context);

        // Optional delay to avoid race condition before opening
        await Future.delayed(const Duration(milliseconds: 300));
      }
    } catch (e) {
      Utils.printLog("Error saving file: $e");
      Utils.showToasts("Failed to download file", context, ToastGravity.CENTER);
    }
  }

  Widget _buildDateField(
      String label, TextEditingController selectedController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          readOnly: true,
          controller: selectedController,
          onTap: () => _selectDate(label),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: Constant.BLACK_SECONDARY,
                height: 18.8,
                width: 15,
              ),
              onPressed: () => _selectDate(label),
            ),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            hintText: "DD/MM/YYYY",
            hintStyle: AppStyles.customTextStyle(
              context,
              Constant.GREYISH_BLUE,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
            filled: true,
            fillColor: Colors.white,
            // Default Border
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.3, // Reduce border width here
              ),
            ),

            // Focused Border (When clicked)
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Constant.GREEN_PRIMARY,
                width: 1.5,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF666666),
                width: 0.2, // Reduced width
              ),
            ),

            // Error Border
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Colors.red, // Error color
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    DateTime minSelectableDate = now.subtract(const Duration(days: 30 * 7));

    bool isDensityScreen = widget.screenFrom == "density";
    bool isSalesScreen = widget.screenFrom == "sales";
    bool isProfitScreen = widget.screenFrom == "profitAndLoss";
    bool isGstReportScreen = widget.screenFrom == "gstReport";
    bool isMonthlyExpenseScreen = widget.screenFrom == "Monthly Expense";
    bool isMonthlyExpenseProofScreen =
        widget.screenFrom == "Monthly Proof of Expense";

    // ✅ Screens where future dates are not allowed
    bool restrictFutureDate = isDensityScreen ||
        isSalesScreen ||
        isGstReportScreen ||
        isMonthlyExpenseScreen ||
        isMonthlyExpenseProofScreen;

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: minSelectableDate,
      maxTime: restrictFutureDate ? DateTime.now() : DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        String formattedDate = isDensityScreen
            ? DateFormat('dd/MM/yyyy').format(date)
            : isSalesScreen
                ? DateFormat('dd-MM-yyyy').format(date) // sales format
                : isProfitScreen
                    ? DateFormat('MMMM-yyyy').format(date)
                    : DateFormat('dd-MM-yyyy').format(date);

        setState(() {
          if (label == "Start Date") {
            if (delivaryDateController.text.isNotEmpty) {
              DateTime endDate = DateFormat(
                isDensityScreen
                    ? 'dd/MM/yyyy'
                    : isSalesScreen
                        ? 'dd-MM-yyyy'
                        : isProfitScreen
                            ? 'MMMM-yyyy'
                            : 'dd-MM-yyyy',
              ).parse(delivaryDateController.text);

              if (date.isAfter(endDate)) {
                Utils.showToasts(
                  "Start date should be before end date",
                  context,
                  ToastGravity.CENTER,
                );
                return;
              }
            }
            invoiceDateController.text = formattedDate;
          } else {
            if (invoiceDateController.text.isNotEmpty) {
              DateTime startDate = DateFormat(
                isDensityScreen
                    ? 'dd/MM/yyyy'
                    : isSalesScreen
                        ? 'dd-MM-yyyy'
                        : isProfitScreen
                            ? 'MMMM-yyyy'
                            : 'dd-MM-yyyy',
              ).parse(invoiceDateController.text);

              if (date.isBefore(startDate)) {
                Utils.showToasts(
                  "End date should be after start date",
                  context,
                  ToastGravity.CENTER,
                );
                return;
              }
            }
            delivaryDateController.text = formattedDate;
          }
        });
      },
      currentTime: now,
      locale: picker.LocaleType.en,
    );
  }

  // Future<void> _selectDate(String label) async {
  //   DateTime now = DateTime.now();
  //   DateTime minSelectableDate = now.subtract(const Duration(days: 30 * 7));

  //   bool isDensityScreen = widget.screenFrom == "density";
  //   bool isSalesScreen = widget.screenFrom == "sales";
  //   bool isProfitScreen = widget.screenFrom == "profitAndLoss";

  //   bool isGstReportScreen = widget.screenFrom == "gstReport";
  //   bool isMonthlyExpenseScreen = widget.screenFrom == "Monthly Expense";
  //   bool isMonthlyExpenseProofScreen =
  //       widget.screenFrom == "Monthly Proof of Expense";

  //   picker.DatePicker.showDatePicker(
  //     context,
  //     theme: const picker.DatePickerTheme(
  //       containerHeight: 210.0,
  //     ),
  //     minTime: minSelectableDate,
  //     maxTime: (isDensityScreen || isSalesScreen)
  //         ? DateTime.now() // ✅ restrict to today for both density & sales
  //         : widget.screenFrom == "gstReport"
  //             ? DateTime.now()
  //             : DateTime(2100, 12, 31), // fallback for others

  //     showTitleActions: true,
  //     onConfirm: (date) {
  //       String formattedDate = isDensityScreen
  //           ? DateFormat('dd/MM/yyyy').format(date)
  //           : isSalesScreen
  //               ? DateFormat('dd-MM-yyyy').format(date) // ✅ sales own format
  //               : isProfitScreen
  //                   ? DateFormat('MMMM-yyyy').format(date)
  //                   : DateFormat('dd-MM-yyyy').format(date);

  //       setState(() {
  //         if (label == "Start Date") {
  //           if (delivaryDateController.text.isNotEmpty) {
  //             DateTime endDate = DateFormat(
  //               isDensityScreen
  //                   ? 'dd/MM/yyyy'
  //                   : isSalesScreen
  //                       ? 'dd-MM-yyyy'
  //                       : isProfitScreen
  //                           ? 'MMMM-yyyy'
  //                           : 'dd-MM-yyyy',
  //             ).parse(delivaryDateController.text);

  //             if (date.isAfter(endDate)) {
  //               Utils.showToasts(
  //                 "Start date should be before end date",
  //                 context,
  //                 ToastGravity.CENTER,
  //               );
  //               return;
  //             }
  //           }
  //           invoiceDateController.text = formattedDate;
  //         } else {
  //           if (invoiceDateController.text.isNotEmpty) {
  //             DateTime startDate = DateFormat(
  //               isDensityScreen
  //                   ? 'dd/MM/yyyy'
  //                   : isSalesScreen
  //                       ? 'dd-MM-yyyy'
  //                       : isProfitScreen
  //                           ? 'MMMM-yyyy'
  //                           : 'dd-MM-yyyy',
  //             ).parse(invoiceDateController.text);

  //             if (date.isBefore(startDate)) {
  //               Utils.showToasts(
  //                 "End date should be after start date",
  //                 context,
  //                 ToastGravity.CENTER,
  //               );
  //               return;
  //             }
  //           }
  //           delivaryDateController.text = formattedDate;
  //         }
  //       });
  //     },
  //     currentTime: now,
  //     locale: picker.LocaleType.en,
  //   );
  // }

  // Future<void> _selectDate(String label) async {
  //   DateTime now = DateTime.now();
  //   DateTime minSelectableDate = now.subtract(const Duration(days: 30 * 7));

  //   // ✅ Check if the screen is density
  //   bool isDensityScreen = widget.screenFrom == "density";
  //   bool sales = widget.screenFrom == "sales";

  //   bool isProfitScreen = widget.screenFrom == "profitAndLoss";

  //   picker.DatePicker.showDatePicker(
  //     context,
  //     theme: const picker.DatePickerTheme(
  //       containerHeight: 210.0,
  //     ),
  //     minTime: minSelectableDate,
  //     maxTime: isDensityScreen
  //         ? DateTime.now() // ✅ restrict to today for density
  //         : widget.screenFrom == "gstReport"
  //             ? DateTime.now() // keep existing logic
  //             : DateTime(2100, 12, 31), // fallback for others

  //     showTitleActions: true,
  //     onConfirm: (date) {
  //       String formattedDate = isDensityScreen
  //           ? DateFormat('dd/MM/yyyy').format(date)
  //           : isProfitScreen
  //               ? DateFormat('MMMM-yyyy').format(date)
  //               : DateFormat('dd-MM-yyyy').format(date);

  //       setState(() {
  //         if (label == "Start Date") {
  //           if (delivaryDateController.text.isNotEmpty) {
  //             DateTime endDate = DateFormat(
  //               isDensityScreen
  //                   ? 'dd/MM/yyyy'
  //                   : isProfitScreen
  //                       ? 'MMMM-yyyy'
  //                       : 'dd-MM-yyyy',
  //             ).parse(delivaryDateController.text);

  //             if (date.isAfter(endDate)) {
  //               Utils.showToasts(
  //                 "Start date should be before end date",
  //                 context,
  //                 ToastGravity.CENTER,
  //               );
  //               return;
  //             }
  //           }
  //           invoiceDateController.text = formattedDate;
  //         } else {
  //           if (invoiceDateController.text.isNotEmpty) {
  //             DateTime startDate = DateFormat(
  //               isDensityScreen
  //                   ? 'dd/MM/yyyy'
  //                   : isProfitScreen
  //                       ? 'MMMM-yyyy'
  //                       : 'dd-MM-yyyy',
  //             ).parse(invoiceDateController.text);

  //             if (date.isBefore(startDate)) {
  //               Utils.showToasts(
  //                 "End date should be after start date",
  //                 context,
  //                 ToastGravity.CENTER,
  //               );
  //               return;
  //             }
  //           }
  //           delivaryDateController.text = formattedDate;
  //         }
  //       });
  //     },
  //     currentTime: now,
  //     locale: picker.LocaleType.en,
  //   );
  // }
}
