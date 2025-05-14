import 'dart:io';

import 'package:efuelsoft/model/success_error_message_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/download_progress_bar_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as picker;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

// void showDateRangeBottomSheet(BuildContext context) {
//   showModalBottomSheet(
//     context: context,
//     shape: const RoundedRectangleBorder(
//       borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//     ),
//     isScrollControlled: true,
//     builder: (context) => const DateRangeBottomSheet(),
//   );
// }

class DateRangeBottomSheet extends ConsumerStatefulWidget {
  const DateRangeBottomSheet({super.key, required this.screenFrom});

  final String screenFrom;

  @override
  ConsumerState<DateRangeBottomSheet> createState() =>
      _DateRangeBottomSheetState();
}

class _DateRangeBottomSheetState extends ConsumerState<DateRangeBottomSheet> {
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController delivaryDateController = TextEditingController();
  bool _isLoading = false;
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
                  'Select date range for report download',
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_PRIMARY, FontWeight.w600, 20),
                ),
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
                          style: AppStyles.customTextStyle(context,
                              const Color(0xFF268F5D), FontWeight.w500, 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15.0),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final startDate = invoiceDateController.text;
                          final endDate = delivaryDateController.text;
                          const petrolPumpId = '2';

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
                                    "&endDate=$endDate";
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
                                baseUrl = "${NetworkUrl.downloadExpenseUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate"
                                    "&type=${widget.screenFrom}"
                                    "&petrolPumpId=$petrolPumpId";
                                break;
                              default:
                                baseUrl = "${NetworkUrl.downloadPurchaseUrl}"
                                    "?startDate=$startDate"
                                    "&endDate=$endDate";
                                break;
                            }

                            final params = {"url": baseUrl};
                            final Uint8List fileBytes = await ref.read(
                                downloadPurchaseListProvider(params).future);

                            final directory =
                                await getApplicationDocumentsDirectory();
                            final fileExtension =
                                widget.screenFrom == "Monthly Proof of Expense"
                                    ? "pdf"
                                    : "xlsx";
                            final filePath =
                                '${directory.path}/${widget.screenFrom}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

                            final file = File(filePath);
                            await file.writeAsBytes(fileBytes);
                            await OpenFile.open(filePath);

                            if (mounted) {
                              // ignore: use_build_context_synchronously
                              Utils.showToasts("Download complete", context,
                                  ToastGravity.CENTER);
                              setState(() => _isLoading = false);
                              // ignore: use_build_context_synchronously
                              NavUtil.onBackPressed(context);
                            }

                            ref.invalidate(getDespensingUnitListProvider);
                          } catch (e) {
                            setState(() => _isLoading = false);
                            Utils.showToasts(
                                e.toString(),
                                // ignore: use_build_context_synchronously
                                context,
                                ToastGravity.CENTER);
                          }
                        },

                        // onPressed: () async {
                        //   if (invoiceDateController.text.isNotEmpty &&
                        //       delivaryDateController.text.isNotEmpty) {
                        //     setState(() {
                        //       _isLoading = true;
                        //     });

                        //     String baseUrl = '';
                        //     final startDate = invoiceDateController.text;
                        //     final endDate = delivaryDateController.text;
                        //     const petrolPumpId = '2';

                        //     switch (widget.screenFrom) {
                        //       case "density":
                        //         baseUrl = "${NetworkUrl.downloadDensityUrl}"
                        //             "?startDate=$startDate"
                        //             "&endDate=$endDate"
                        //             "&petrolPumpId=$petrolPumpId";
                        //         break;
                        //       case "sales":
                        //         baseUrl = "${NetworkUrl.downloadDsrUrl}"
                        //             "?startDate=$startDate"
                        //             "&endDate=$endDate";
                        //         break;
                        //       case "Monthly Expense":
                        //       case "Monthly Proof of Expense":
                        //         baseUrl = "${NetworkUrl.downloadExpenseUrl}"
                        //             "?startDate=$startDate"
                        //             "&endDate=$endDate"
                        //             "&type=${widget.screenFrom}"
                        //             "&petrolPumpId=$petrolPumpId";
                        //         break;

                        //       default:
                        //         baseUrl = "${NetworkUrl.downloadPurchaseUrl}"
                        //             "?startDate=$startDate"
                        //             "&endDate=$endDate";
                        //         break;
                        //     }

                        //     final params = {"url": baseUrl};

                        //     try {
                        //       Uint8List fileBytes = await ref.read(
                        //           downloadPurchaseListProvider(params).future);

                        //       final directory =
                        //           await getApplicationDocumentsDirectory();
                        //       final filePath = widget.screenFrom ==
                        //               "Monthly Proof of Expense"
                        //           ? '${directory.path}/${widget.screenFrom}${DateTime.now().millisecondsSinceEpoch}.pdf'
                        //           : '${directory.path}/${widget.screenFrom}${DateTime.now().millisecondsSinceEpoch}.xlsx';
                        //       final file = File(filePath);
                        //       await file.writeAsBytes(fileBytes);

                        //       await OpenFile.open(filePath);

                        //       // ignore: use_build_context_synchronously
                        //       Utils.showToasts("Download complete", context,
                        //           ToastGravity.CENTER);
                        //       setState(() {
                        //         _isLoading = false;
                        //       });
                        //       // ignore: use_build_context_synchronously
                        //       NavUtil.onBackPressed(context);

                        //       if (mounted) setState(() {});
                        //       ref.invalidate(getDespensingUnitListProvider);
                        //     } catch (e) {
                        //       setState(() {
                        //         _isLoading = false;
                        //       });
                        //       Utils.showToasts(
                        //           // ignore: use_build_context_synchronously
                        //           e.toString(),
                        //           context,
                        //           ToastGravity.CENTER);
                        //     }
                        //   } else {
                        //     Utils.showToasts("Please select both dates",
                        //         context, ToastGravity.CENTER);
                        //   }
                        // },

                        style: AppStyles.alertBoxButtonStyle(),
                        child: Text(
                          "Download",
                          style: AppStyles.customTextStyle(context,
                              Constant.WHITE_PRIMARY, FontWeight.w500, 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(height: 200, child: Center(child: ColorLoader3())),
        ],
      ),
    );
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
            FontWeight.w400,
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
            FontWeight.w400,
            Constant.CONTAINER_SIZE_14,
          ),
          decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: SvgPicture.asset(
                ImageAndSvgUtils.CALENDAR_SVG,
                color: const Color(0xFF666666),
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
              const Color(0xFFC6C6C6),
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
                color: Color(0xFF007A4D),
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

  // Future<void> _selectDate(String label) async {
  //   DateTime now = DateTime.now();

  //   picker.DatePicker.showDatePicker(
  //     context,
  //     theme: const picker.DatePickerTheme(
  //       containerHeight: 210.0,
  //     ),
  //     minTime: now,
  //     maxTime: DateTime(2100, 12, 31),
  //     showTitleActions: true,
  //     onConfirm: (date) {
  //       // Check if the screen is from density
  //       bool isDensityScreen =
  //           widget.screenFrom == "density"; // or whatever your flag is

  //       String formattedDate = isDensityScreen
  //           ? DateFormat('dd/MM/yyyy').format(date)
  //           : DateFormat('dd-MM-yyyy').format(date);

  //       setState(() {
  //         if (label == "Start Date") {
  //           if (delivaryDateController.text.isNotEmpty) {
  //             DateTime endDate =
  //                 DateFormat(isDensityScreen ? 'dd/MM/yyyy' : 'dd-MM-yyyy')
  //                     .parse(delivaryDateController.text);
  //             if (date.isAfter(endDate)) {
  //               Utils.showToasts("Start date should be before end date",
  //                   context, ToastGravity.CENTER);
  //               return;
  //             }
  //           }
  //           invoiceDateController.text = formattedDate;
  //         } else {
  //           if (invoiceDateController.text.isNotEmpty) {
  //             DateTime startDate =
  //                 DateFormat(isDensityScreen ? 'dd/MM/yyyy' : 'dd-MM-yyyy')
  //                     .parse(invoiceDateController.text);
  //             if (date.isBefore(startDate)) {
  //               Utils.showToasts("End date should be after start date", context,
  //                   ToastGravity.CENTER);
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

  Future<void> _selectDate(String label) async {
    DateTime now = DateTime.now();
    DateTime minSelectableDate =
        now.subtract(const Duration(days: 30 * 7)); // 7 months back

    picker.DatePicker.showDatePicker(
      context,
      theme: const picker.DatePickerTheme(
        containerHeight: 210.0,
      ),
      minTime: minSelectableDate,
      maxTime: DateTime(2100, 12, 31),
      showTitleActions: true,
      onConfirm: (date) {
        // Check if the screen is from density
        bool isDensityScreen = widget.screenFrom == "density";

        String formattedDate = isDensityScreen
            ? DateFormat('dd/MM/yyyy').format(date)
            : DateFormat('dd-MM-yyyy').format(date);

        setState(() {
          if (label == "Start Date") {
            if (delivaryDateController.text.isNotEmpty) {
              DateTime endDate =
                  DateFormat(isDensityScreen ? 'dd/MM/yyyy' : 'dd-MM-yyyy')
                      .parse(delivaryDateController.text);
              if (date.isAfter(endDate)) {
                Utils.showToasts("Start date should be before end date",
                    context, ToastGravity.CENTER);
                return;
              }
            }
            invoiceDateController.text = formattedDate;
          } else {
            if (invoiceDateController.text.isNotEmpty) {
              DateTime startDate =
                  DateFormat(isDensityScreen ? 'dd/MM/yyyy' : 'dd-MM-yyyy')
                      .parse(invoiceDateController.text);
              if (date.isBefore(startDate)) {
                Utils.showToasts("End date should be after start date", context,
                    ToastGravity.CENTER);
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

  // Future<void> _selectDate(
  //   String label,
  // ) async {
  //   DateTime now = DateTime.now();

  //   picker.DatePicker.showDatePicker(
  //     context,
  //     theme: const picker.DatePickerTheme(
  //       containerHeight: 210.0,
  //     ),
  //     minTime: now.add(const Duration(days: 0)),
  //     maxTime: DateTime(2100, 12, 31),
  //     showTitleActions: true,
  //     onConfirm: (date) {
  //       print('Selected Date: $date');

  //       String formattedDate = DateFormat('dd-MM-yyyy').format(date);
  //       if (formattedDate != null) {
  //         setState(() {
  //           if (label == "Start Date") {
  //             invoiceDateController.text = formattedDate;
  //           } else {
  //             delivaryDateController.text = formattedDate;
  //           }
  //         });
  //       }
  //     },
  //     currentTime: now,
  //     locale: picker.LocaleType.en,
  //   );
  // }
}
