
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:efuelsoft/common/app_imports.dart';

// final totalPaymentAmountProvider = StateProvider<double>((ref) => 0.0);
// final totalCarryForwardAmountProvider = StateProvider<double>((ref) => 0.0);

// class SalesPaymentScreen extends ConsumerStatefulWidget {
//   const SalesPaymentScreen(
//       {super.key, required this.isEdit, required this.saleDate});

//   final bool isEdit;
//   final String? saleDate;

//   @override
//   ConsumerState<SalesPaymentScreen> createState() => _SalesPaymentScreenState();
// }

// class _SalesPaymentScreenState extends ConsumerState<SalesPaymentScreen> {
//   // Store either a local File or the raw image string from API (base64/data-uri/URL)
//   final Map<String, Object?> _images = {};
//   final Map<String, TextEditingController> amountControllers = {};
//   final Map<String, TextEditingController> carryForwardControllers = {};
//   final Map<String, TextEditingController> utrControllers = {};
//   final Map<String, String?> amountErrors = {};
//   final Map<String, String?> utrErrors = {};

//   bool _isLoading = false;
//   Timer? _debounce;

//   List<UpiPaymentInputs> _upiList = []; // Store UPI inputs

//   @override
//   void initState() {
//     super.initState();
//     _initializeBaseControllers();

//     // if (widget.isEdit) {
//     //   WidgetsBinding.instance
//     //       .addPostFrameCallback((_) => _initializeControllersFromApi());
//     // }

//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (!widget.isEdit) {
//         // ✅ CREATE MODE → clear everything
//         ref.invalidate(salesCalculationProvider);
//         ref.invalidate(selectedpaymentdetailsProvider);
//         ref.invalidate(totalPaymentAmountProvider);
//         ref.invalidate(totalCarryForwardAmountProvider);
//       } else {
//         // ✅ EDIT MODE → prefer provider data (from cache) and fall back to API
//         final providerState = ref.read(salesCalculationProvider);
//         final providerPayments = providerState.salePaymentInputs ?? [];
//         final providerUpi = providerState.upiPaymentInputs ?? [];

//         if (providerPayments.isNotEmpty || providerUpi.isNotEmpty) {
//           // Populate non-UPI payments from provider
//           final paymentTypes =
//               Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));

//           for (final type in paymentTypes) {
//             final payment = providerPayments.firstWhereOrNull((p) =>
//                 p.paymentType?.trim().toLowerCase() ==
//                 type.trim().toLowerCase());
//             if (payment == null) continue;

//             amountControllers[type]?.text =
//                 payment.amount?.toStringAsFixed(2) ?? '';

//             if (type.trim().toLowerCase() == "online payment") {
//               utrControllers[type]?.text = payment.utrNo ?? '';
//             }

//             if (type.trim().toLowerCase() == "itps" ||
//                 type.trim().toLowerCase() == "upi payments") {
//               carryForwardControllers[type]?.text =
//                   (payment.carryForward ?? 0.0).toStringAsFixed(2);
//             }

//             if (payment.paymentImage != null &&
//                 payment.paymentImage!.isNotEmpty) {
//               _images[type] = payment.paymentImage!;
//             }
//           }

//           // Populate UPI entries from provider
//           _upiList = providerUpi.map((e) => e).toList();
//           ref.read(salesCalculationProvider.notifier).setUpiPayments(_upiList);
//           ref.read(selectedpaymentdetailsProvider.notifier).state = _upiList;

//           // Recalculate totals
//           await _storeSalesPaymentData();
//         } else {
//           // No provider data — fallback to API
//           await _initializeControllersFromApi();
//         }
//       }
//     });
//   }

// //   void _resetLocalState() {
// //   for (final controller in amountControllers.values) {
// //     controller.clear();
// //   }
// //   for (final controller in carryForwardControllers.values) {
// //     controller.clear();
// //   }
// //   for (final controller in utrControllers.values) {
// //     controller.clear();
// //   }

// //   _images.clear();
// //   _upiList.clear();
// // }

//   void _initializeBaseControllers() {
//     final paymentTypes =
//         Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
//     for (final type in paymentTypes) {
//       amountControllers.putIfAbsent(type, () => TextEditingController());
//       if (type == "Online Payment") {
//         utrControllers.putIfAbsent(type, () => TextEditingController());
//       }
//       if (type == "ITPS" || type == "UPI Payments") {
//         carryForwardControllers.putIfAbsent(
//             type, () => TextEditingController());
//       }
//     }
//   }

//   Future<void> _initializeControllersFromApi() async {
//     setState(() => _isLoading = true);

//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
//     final tabParams = jsonEncode({
//       'partUrl':
//           "efuel/salesCalculation/payment?petrolPumpId=$pumpId&date=${widget.saleDate}"
//     });

//     final apiData =
//         await ref.read(getSaleCalculationPaymentDetail(tabParams).future);

//     // debug: show raw API payment detail objects including any ids
//     Utils.printLog(
//         "API response payments: ${apiData.map((p) => p.toJson()).toList()}");

//     final paymentTypes =
//         Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));

//     // ---------------- Fill non-UPI payments ----------------
//     // also seed provider state immediately so ids are preserved when recomputing
//     final nonUpiList = <SalePaymentInputs>[];
//     for (final type in paymentTypes) {
//       final payment = apiData.firstWhereOrNull((p) =>
//           p.paymentType?.trim().toLowerCase() == type.trim().toLowerCase());
//       if (payment == null) continue;

//       // convert from API model to our internal type
//       nonUpiList.add(SalePaymentInputs(
//         paymentId: payment.paymentId,
//         paymentType: payment.paymentType,
//         amount: payment.amount,
//         utrNo: payment.utrNo,
//         carryForward: payment.carryForward,
//         paymentImage: payment.paymentImage,
//       ));

//       // Amount
//       amountControllers[type]?.text = payment.amount?.toStringAsFixed(2) ?? '';

//       // UTR for Online Payment
//       if (type.trim().toLowerCase() == "online payment") {
//         utrControllers[type]?.text = payment.utrNo ?? '';
//       }

//       // Carry Forward for ITPS and UPI
//       if (type.trim().toLowerCase() == "itps" ||
//           type.trim().toLowerCase() == "upi payments") {
//         carryForwardControllers[type]?.text =
//             (payment.carryForward ?? 0.0).toStringAsFixed(2);
//       }

//       // Top-level image (if any) — keep original API string so preview can render it directly
//       if (payment.paymentImage != null && payment.paymentImage!.isNotEmpty) {
//         setState(() {
//           _images[type] =
//               payment.paymentImage!; // keep raw string (data-uri or base64)
//         });
//       }
//     }

//     // update provider now with non-UPI payments retrieved from API
//     ref.read(salesCalculationProvider.notifier).setSalePayments(nonUpiList);

//     // ---------------- Handle UPI Payments separately ----------------
//     final upiPaymentsFromApi = apiData
//         .where((p) => p.paymentType?.trim().toLowerCase() == "upi payments");

//     _upiList.clear();

//     for (final upi in upiPaymentsFromApi) {
//       if (upi.upiBreakup?.apps != null) {
//         for (final entry in upi.upiBreakup!.apps!.entries) {
//           final appName = entry.key;
//           final transactions = entry.value;

//           for (final txn in transactions) {
//             File? imageFile;

//             // Convert base64 to File if image exists
//             if (txn.images != null && txn.images!.startsWith('data:image')) {
//               imageFile = await Utils.base64ToFile(
//                 txn.images!,
//                 'upi_${appName}_${DateTime.now().millisecondsSinceEpoch}.jpg',
//               );
//             }

//             _upiList.add(
//               UpiPaymentInputs(
//                 paymentId: txn.paymentId,
//                 paymentType: appName,
//                 amount: txn.amount ?? 0,
//                 carryForward: txn.carryForward ?? 0,
//                 paymentImage: txn.images, // keep base64 for saving
//               ),
//             );
//           }
//         }
//       }
//     }

//     // Save to providers
//     ref.read(salesCalculationProvider.notifier).setUpiPayments(_upiList);
//     ref.read(selectedpaymentdetailsProvider.notifier).state = _upiList;

//     // Recalculate totals after pre-filling all fields
//     await _storeSalesPaymentData();

//     setState(() => _isLoading = false);
//   }

//   void _onFieldChanged() {
//     Utils.printLog("OnChanging Fields");
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(
//         const Duration(milliseconds: 400), () => _storeSalesPaymentData());
//   }

//   bool validateInputs() {
//     bool isValid = true;
//     amountErrors.clear();
//     utrErrors.clear();

//     final paymentTypes =
//         Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
//     for (final type in paymentTypes) {
//       final amount = double.tryParse(amountControllers[type]?.text ?? '');
//       final utr = utrControllers[type]?.text ?? '';

//       if (amount == null || amount <= 0) {
//         amountErrors[type] = "Enter valid amount";
//         isValid = false;
//       }
//       if (type == "Online Payment" && (utr.isEmpty || utr.length < 5)) {
//         utrErrors[type] = "Enter valid UTR number";
//         isValid = false;
//       }
//     }

//     setState(() {});
//     return isValid;
//   }

//   Future<void> _storeSalesPaymentData() async {
//     final paymentTypes =
//         Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
//     final payments = <SalePaymentInputs>[];
//     double totalAmount = 0.0;
//     double totalCarryForward = 0.0;

//     // read previous payments once so we can copy ids
//     final existingList =
//         ref.read(salesCalculationProvider).salePaymentInputs ?? [];

//     for (final type in paymentTypes) {
//       // ✅ SKIP UPI Payments completely - it's handled separately
//       if (type == "UPI Payments") {
//         // Calculate totals from UPI data stored in provider
//         final upiEntries =
//             ref.read(salesCalculationProvider).upiPaymentInputs ?? [];
//         double upiAmount = 0.0;
//         double upiCarryForward = 0.0;
//         if (upiEntries.isNotEmpty) {
//           upiAmount =
//               upiEntries.fold<double>(0.0, (sum, e) => sum + (e.amount ?? 0.0));
//           upiCarryForward = upiEntries.fold<double>(
//               0.0, (sum, e) => sum + (e.carryForward ?? 0.0));
//         }
//         totalAmount += upiAmount;
//         totalCarryForward += upiCarryForward;
//         continue; // Don't add to payments list, skip to next iteration
//       }

//       final amount =
//           double.tryParse(amountControllers[type]?.text ?? '') ?? 0.0;
//       final carryForward =
//           double.tryParse(carryForwardControllers[type]?.text ?? '') ?? 0.0;
//       final utr = utrControllers[type]?.text;
//       final image = _images[type];
//       String? base64Image;

//       if (image == null) {
//         base64Image = null;
//       } else if (image is File) {
//         base64Image = await Utils.encodeFileToBase64(image);
//       } else if (image is String) {
//         final s = image;
//         base64Image = s.contains(',') ? s.split(',').last : s;
//       }

//       // look for existing record with same type so we can keep its paymentId
//       SalePaymentInputs? existingPayment;
//       for (var p in existingList) {
//         if (p.paymentType == type) {
//           existingPayment = p;
//           break;
//         }
//       }

//       // CASH always stored
//       if (type == "Cash Hand Over To The Owner") {
//         payments.add(SalePaymentInputs(
//           paymentId: existingPayment?.paymentId,
//           paymentType: type,
//           amount: amount,
//           paymentImage: base64Image,
//           carryForward: null,
//         ));
//         totalAmount += amount;
//       } else {
//         if (amount > 0 || carryForward > 0 || base64Image != null) {
//           payments.add(SalePaymentInputs(
//             paymentId: existingPayment?.paymentId,
//             paymentType: type,
//             amount: amount,
//             utrNo: type == "Online Payment" ? utr : null,
//             paymentImage: base64Image,
//             carryForward: type == "ITPS" ? carryForward : null,
//           ));
//         }
//         // Sum all non-Cash, non-UPI payments
//         totalAmount += amount;
//         totalCarryForward += carryForward;
//       }
//     }

//     Utils.printLog("Calculated totalAmount: $totalAmount");
//     Utils.printLog("Calculated totalCarryForward: $totalCarryForward");

//     // Save to provider
//     ref.read(salesCalculationProvider.notifier).setSalePayments(payments);
//     ref.read(totalPaymentAmountProvider.notifier).state =
//         double.parse(totalAmount.toStringAsFixed(2));
//     ref.read(totalCarryForwardAmountProvider.notifier).state =
//         double.parse(totalCarryForward.toStringAsFixed(2));
//   }

//   // Future<void> _storeSalesPaymentData() async {
//   //   final paymentTypes =
//   //       Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
//   //   final payments = <SalePaymentInputs>[];
//   //   double totalAmount = 0.0;
//   //   double totalCarryForward = 0.0;

//   //   for (final type in paymentTypes) {
//   //     final amount =
//   //         double.tryParse(amountControllers[type]?.text ?? '') ?? 0.0;
//   //     final carryForward =
//   //         double.tryParse(carryForwardControllers[type]?.text ?? '') ?? 0.0;
//   //     final utr = utrControllers[type]?.text;
//   //     final image = _images[type];
//   //     String? base64Image;

//   //     if (image == null) {
//   //       base64Image = null;
//   //     } else if (image is File) {
//   //       base64Image = await Utils.encodeFileToBase64(image);
//   //     } else if (image is String) {
//   //       final s = image;
//   //       base64Image = s.contains(',') ? s.split(',').last : s;
//   //     }

//   //     // CASH always stored
//   //     if (type == "Cash Hand Over To The Owner") {
//   //       payments.add(SalePaymentInputs(
//   //         paymentType: type,
//   //         amount: amount,
//   //         paymentImage: base64Image,
//   //         carryForward: null,
//   //       ));
//   //     } else {
//   //       if (amount > 0 || carryForward > 0 || base64Image != null) {
//   //         payments.add(SalePaymentInputs(
//   //           paymentType: type,
//   //           amount: amount,
//   //           utrNo: type == "Online Payment" ? utr : null,
//   //           paymentImage: base64Image,
//   //           carryForward: type == "ITPS" ? carryForward : null,
//   //         ));
//   //       }
//   //     }

//   //     // Sum non-UPI payments
//   //     if (type != "UPI Payments") {
//   //       totalAmount += amount;
//   //       totalCarryForward += carryForward;
//   //     }
//   //   }

//   //   // ✅ Add only top-level UPI amount & carryForward once
//   //   // Prefer UPI entries stored in provider (from UPIPaymentSection). If not present,
//   //   // fall back to any legacy top-level controllers.
//   //   final upiEntries = ref.read(salesCalculationProvider).upiPaymentInputs ?? [];
//   //   double upiAmount = 0.0;
//   //   double upiCarryForward = 0.0;
//   //   if (upiEntries.isNotEmpty) {
//   //     upiAmount = upiEntries.fold<double>(0.0, (sum, e) => sum + (e.amount ?? 0.0));
//   //     upiCarryForward = upiEntries.fold<double>(0.0, (sum, e) => sum + (e.carryForward ?? 0.0));
//   //   } else {
//   //     upiAmount = double.tryParse(amountControllers["UPI Payments"]?.text ?? '') ?? 0.0;
//   //     upiCarryForward = double.tryParse(carryForwardControllers["UPI Payments"]?.text ?? '') ?? 0.0;
//   //   }

//   //   totalAmount += upiAmount;
//   //   totalCarryForward += upiCarryForward;

//   //   Utils.printLog("Calculated totalAmount: $totalAmount");
//   //   Utils.printLog("Calculated totalCarryForward: $totalCarryForward");

//   //   // Save to provider
//   //   ref.read(salesCalculationProvider.notifier).setSalePayments(payments);
//   //   ref.read(totalPaymentAmountProvider.notifier).state =
//   //       double.parse(totalAmount.toStringAsFixed(2));
//   //   ref.read(totalCarryForwardAmountProvider.notifier).state =
//   //       double.parse(totalCarryForward.toStringAsFixed(2));
//   // }

//   @override
//   Widget build(BuildContext context) {
//     final paymentTypes =
//         Utils.getDropdownItems("paymentType", ref.watch(dropdownProvider));

//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: Stack(
//         children: [
//           ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: paymentTypes.length,
//             itemBuilder: (context, index) {
//               final title = paymentTypes[index];
//               final image = _images[title];

//               if (title == "UPI Payments") {
//                 return UPIPaymentSection(
//                   initialData: ref.watch(selectedpaymentdetailsProvider) ?? [],
//                   onChanged: (_) => _storeSalesPaymentData(),
//                   onImageSelected: (_) => _storeSalesPaymentData(),
//                 );
//               }

//               return PaymentCard(
//                 title: title,
//                 showTwoFields: title == "Online Payment",
//                 imageFile: image,
//                 amountController: amountControllers[title]!,
//                 utrController: utrControllers[title],
//                 carryForwardController: carryForwardControllers[title],
//                 onImageSelected: (file) {
//                   _images[title] = file;
//                   _storeSalesPaymentData();
//                 },
//                 amountError: amountErrors[title],
//                 utrError: utrErrors[title],
//                 onChanged: (_) => _onFieldChanged(),
//               );
//             },
//           ),
//           if (_isLoading) Center(child: ColorLoader3()),
//         ],
//       ),
//     );
//   }
// }

// // ------------------- UPI SECTION -------------------
// class UPIPaymentSection extends ConsumerStatefulWidget {
//   final Function(String) onChanged;
//   final List<UpiPaymentInputs>? initialData;
//   final Function(File?) onImageSelected;

//   const UPIPaymentSection({
//     super.key,
//     required this.onChanged,
//     required this.onImageSelected,
//     this.initialData,
//   });

//   @override
//   ConsumerState<UPIPaymentSection> createState() => _UPIPaymentSectionState();
// }

// class _UPIPaymentSectionState extends ConsumerState<UPIPaymentSection> {
//   final List<Map<String, dynamic>> upiEntries = [];

//   bool _initialized = false; // ✅ guard

//   @override
//   void initState() {
//     super.initState();
//     _tryInitialize();
//   }

//   @override
//   void didUpdateWidget(covariant UPIPaymentSection oldWidget) {
//     super.didUpdateWidget(oldWidget);

//     if (!_initialized &&
//         widget.initialData != null &&
//         widget.initialData!.isNotEmpty) {
//       _tryInitialize();
//     }
//   }

//   void _tryInitialize() {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (_initialized) return;

//       final upiData = widget.initialData ?? [];
//       if (upiData.isEmpty) {
//         Utils.printLog("⏳ UPI init skipped — data empty");
//         return;
//       }

//       _initialized = true;
//       upiEntries.clear();

//       Utils.printLog(
//         "✅ Initializing UPI with data: "
//         "${upiData.map((e) => e.toJson()).toList()}",
//       );

//       for (final upi in upiData) {
//         File? imageFile;

//         // If API provided a data-uri or raw base64, try to create a temp File for local preview;
//         // otherwise preserve the original string so ImagePreviewPage can render it.
//         if (upi.paymentImage != null && upi.paymentImage!.isNotEmpty) {
//           try {
//             // attempt to create a file from base64/data-uri; Utils.base64ToFile will strip data-uri prefix
//             imageFile = await Utils.base64ToFile(
//               upi.paymentImage!,
//               'upi_${upi.paymentType}_${DateTime.now().millisecondsSinceEpoch}.jpg',
//             );
//           } catch (e) {
//             // if conversion fails, fall back to keeping the original string
//             Utils.printLog(
//                 'Could not convert UPI image to file, keeping string: $e');
//             imageFile = null;
//           }
//         }

//         upiEntries.add({
//           'paymentId': upi.paymentId,

//           'selectedUpi': upi.paymentType ?? '',
//           'amount': TextEditingController(
//             text: (upi.amount ?? 0).toStringAsFixed(2),
//           ),
//           'carryForward': TextEditingController(
//             text: (upi.carryForward ?? 0).toStringAsFixed(2),
//           ),
//           // store either File (if created) or the original string for preview/storage
//           'image': imageFile ?? upi.paymentImage,
//         });
//       }

//       Utils.printLog(
//         "🎯 Final UPI Entries: ${upiEntries.map((e) => {
//               'upi': e['selectedUpi'],
//               'amount': e['amount'].text,
//               'carryForward': e['carryForward'].text,
//             }).toList()}",
//       );

//       setState(() {});
//       _storeData();
//     });
//   }

//   void _addEntry() {
//     setState(() {
//       upiEntries.add({
//         'selectedUpi': '',
//         'amount': TextEditingController(),
//         'carryForward': TextEditingController(),
//         'image': null,
//       });
//     });
//   }

//   void _removeEntry(int index) {
//     setState(() {
//       upiEntries.removeAt(index);
//     });
//     _storeData();
//   }

//   void _setImage(int index, File? file) {
//     setState(() => upiEntries[index]['image'] = file);
//     widget.onImageSelected(file);
//     _storeData();
//   }

//   Future<void> _storeData() async {
//     final data = <UpiPaymentInputs>[];

//     for (final entry in upiEntries) {
//       final amount = double.tryParse(entry['amount'].text.trim()) ?? 0;
//       final carryForward =
//           double.tryParse(entry['carryForward'].text.trim()) ?? 0;

//       if (amount == 0 && carryForward == 0) continue;

//       String? base64;
//       final img = entry['image'];
//       if (img == null) {
//         base64 = null;
//       } else if (img is File) {
//         base64 = await Utils.encodeFileToBase64(img);
//       } else if (img is String) {
//         base64 = img.contains(',') ? img.split(',').last : img;
//       } else {
//         base64 = null;
//       }

//       data.add(
//         UpiPaymentInputs(
//           paymentId: entry['paymentId'] as int?,
//           paymentType: entry['selectedUpi'],
//           amount: amount,
//           carryForward: carryForward,
//           paymentImage: base64,
//         ),
//       );
//     }

//     ref.read(salesCalculationProvider.notifier).setUpiPayments(data);
//     widget.onChanged("UPI Updated");
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
//       decoration: AppStyles.cardContainerDecoration(context),
//       padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "UPI Payments",
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   FontWeight.w600,
//                   Constant.CONTAINER_SIZE_20,
//                 ),
//               ),
//               Align(
//                 alignment: Alignment.topRight,
//                 child: IconButton(
//                   icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
//                   onPressed: _addEntry,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           ListView.builder(
//             itemCount: upiEntries.length,
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemBuilder: (context, index) {
//               final entry = upiEntries[index];

//               return Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: buildDropdownField(
//                           context,
//                           label: "UPI",
//                           selectedValue: entry['selectedUpi'],
//                           selecedType: "upi_payment",
//                           errorText: null,
//                           onSelected: (value) {
//                             setState(() {
//                               entry['selectedUpi'] = value;
//                             });
//                             _storeData();
//                           },
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           header: "Amount",
//                           placeholder: "Enter Amount",
//                           controller: entry['amount'],
//                           onChanged: (_) => _storeData(),
//                           isDecimal: true,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   CommonTextFieldWidget(
//                     header: "Carry Forward",
//                     placeholder: "Enter Carry Forward",
//                     controller: entry['carryForward'],
//                     onChanged: (_) => _storeData(),
//                     isDecimal: true,
//                   ),
//                   const SizedBox(height: 10),
//                   DottedBoxCaptureButton(
//                     initialFile: entry['image'],
//                     onImageSelected: (file) => _setImage(index, file),
//                   ),
//                   const SizedBox(height: 16),
//                 ],
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget buildDropdownField(
//     BuildContext context, {
//     required String label,
//     required String selectedValue,
//     required String selecedType,
//     required String? errorText,
//     bool isDisabled = false,
//     required Function(String) onSelected,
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
//         GestureDetector(
//           onTap: isDisabled
//               ? null
//               : () {
//                   ref.invalidate(searchQueryProvider);
//                   Utils.showAnimatedBottomDialog(
//                     context: context,
//                     header: "",
//                     child: CommonDropdownBottomSheet(
//                       selectedType: selecedType,
//                       title: label,
//                       initialSelectedValue: selectedValue,
//                       onSelected: onSelected,
//                     ),
//                   );
//                 },
//           child: Container(
//             padding: EdgeInsets.symmetric(
//               horizontal: Constant.CONTAINER_SIZE_12,
//               vertical: Constant.CONTAINER_SIZE_14,
//             ),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(Constant.SIZE_10),
//               border: Border.all(
//                 color: Constant.BLACK_SECONDARY,
//                 width: 0.3,
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   selectedValue.isEmpty ? "Please Select" : selectedValue,
//                 ),
//                 SvgPicture.asset(
//                   ImageAndSvgUtils.ARROW_DOWN_SVG,
//                   height: 10,
//                   width: 10,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class PaymentCard extends ConsumerWidget {
//   final String title;
//   final bool showTwoFields;
//   final Object? imageFile;
//   final String? amountError;
//   final String? utrError;

//   final TextEditingController amountController;
//   final TextEditingController? utrController;
//   final TextEditingController? carryForwardController;

//   final Function(File?) onImageSelected;
//   final Function(String) onChanged;

//   const PaymentCard({
//     super.key,
//     required this.title,
//     required this.amountError,
//     required this.utrError,
//     required this.showTwoFields,
//     required this.imageFile,
//     required this.amountController,
//     this.utrController,
//     this.carryForwardController,
//     required this.onImageSelected,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final showCarryForward = title == "ITPS";

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: AppStyles.cardContainerDecoration(context),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: AppStyles.customTextStyle(
//               context,
//               Constant.BLACK_PRIMARY,
//               Constant.FONT_WEIGHT_600,
//               Constant.CONTAINER_SIZE_20,
//             ),
//           ),
//           const SizedBox(height: 16),
//           if (showTwoFields)
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "UTR No",
//                     placeholder: "Enter Number",
//                     errorText: utrError,
//                     controller: utrController!,
//                     onChanged: onChanged,
//                     isDecimal: false,
//                     isNumberEnable: false,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Amount",
//                     placeholder: "Enter Number",
//                     errorText: amountError,
//                     controller: amountController,
//                     onChanged: onChanged,
//                     isDecimal: true,
//                   ),
//                 ),
//               ],
//             )
//           else
//             Row(
//               children: [
//                 Expanded(
//                   child: CommonTextFieldWidget(
//                     header: "Amount",
//                     placeholder: "Enter Number",
//                     errorText: amountError,
//                     controller: amountController,
//                     onChanged: onChanged,
//                     isDecimal: true,
//                   ),
//                 ),
//                 if (showCarryForward) ...[
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: CommonTextFieldWidget(
//                       header: "Carry Forward",
//                       placeholder: "Enter Number",
//                       errorText: null,
//                       controller: carryForwardController!,
//                       onChanged: onChanged,
//                       isDecimal: true,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           SizedBox(height: Constant.CONTAINER_SIZE_16),
//           if (title != "Cash Hand Over To The Owner")
//             DottedBoxCaptureButton(
//               initialFile: imageFile,
//               onImageSelected: onImageSelected,
//             ),
//         ],
//       ),
//     );
//   }
// }

// class DottedBoxCaptureButton extends StatefulWidget {
//   // Accept either a File (local) or a String (base64/data-uri/network/filename)
//   final Object? initialFile;
//   final Function(File?) onImageSelected;

//   const DottedBoxCaptureButton(
//       {super.key, this.initialFile, required this.onImageSelected});

//   @override
//   State<DottedBoxCaptureButton> createState() => _DottedBoxCaptureButtonState();
// }

// class _DottedBoxCaptureButtonState extends State<DottedBoxCaptureButton> {
//   File? _imageFile;
//   String? _initialString;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.initialFile is File) {
//       _imageFile = widget.initialFile as File;
//       _initialString = null;
//     } else if (widget.initialFile is String) {
//       _initialString = widget.initialFile as String;
//       _imageFile = null;
//     } else {
//       _imageFile = null;
//       _initialString = null;
//     }
//   }

//   @override
//   void didUpdateWidget(covariant DottedBoxCaptureButton oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     final oldInit = oldWidget.initialFile;
//     final newInit = widget.initialFile;
//     if (oldInit is File && newInit is File) {
//       if (oldInit.path != newInit.path) setState(() => _imageFile = newInit);
//     } else if (oldInit is String && newInit is String) {
//       if (oldInit != newInit) setState(() => _initialString = newInit);
//     } else if (oldInit != newInit) {
//       // Type changed (e.g., from String to File)
//       if (newInit is File) {
//         setState(() {
//           _imageFile = newInit;
//           _initialString = null;
//         });
//       } else if (newInit is String) {
//         setState(() {
//           _initialString = newInit;
//           _imageFile = null;
//         });
//       } else {
//         setState(() {
//           _imageFile = null;
//           _initialString = null;
//         });
//       }
//     }
//   }

//   Future<void> _takePicture() async {
//     final picker = ImagePicker();

//     Utils.takePicture(
//       context,
//       picker,
//       showDocument: false,
//       (pickedFile) async {
//         if (pickedFile != null) {
//           final file = File(pickedFile.path);
//           setState(() {
//             _imageFile = file;
//             _initialString = null;
//           });
//           widget.onImageSelected(file);
//         } else {
//           Utils.showToasts(
//             "No image captured.",
//             context,
//             ToastGravity.CENTER,
//           );
//         }
//       },
//     );
//   }

//   void _deleteImage() {
//     setState(() {
//       _imageFile = null;
//       _initialString = null;
//     });
//     widget.onImageSelected(null);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DottedBorder(
//       color: Colors.grey,
//       strokeWidth: 1,
//       dashPattern: [6, 3],
//       borderType: BorderType.RRect,
//       radius: Radius.circular(Constant.CONTAINER_SIZE_12),
//       child: Container(
//         padding: EdgeInsets.all(Constant.SIZE_10),
//         width: double.infinity,
//         child: Column(
//           children: [
//             Text(
//               "File upload field for screenshot. Upload files under 1MB.",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_500,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: Constant.CONTAINER_SIZE_12),
//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: _takePicture,
//                 icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
//                 label: Text(
//                   "Upload Image",
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.GREEN_PRIMARY,
//                       Constant.FONT_WEIGHT_500,
//                       Constant.CONTAINER_SIZE_14),
//                 ),
//                 style: AppStyles.outlineButtonStyle(),
//               ),
//             ),
//             SizedBox(height: Constant.CONTAINER_SIZE_12),
//             if (_imageFile != null || _initialString != null)
//               GestureDetector(
//                 onTap: () => NavUtil.navigateToPushScreen(
//                     context,
//                     ImagePreviewPage(
//                         imageUrls: [_imageFile ?? _initialString])),
//                 child: Container(
//                   padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
//                   decoration: BoxDecoration(
//                     color: Constant.WHITE_SECONDARY,
//                     borderRadius:
//                         BorderRadius.circular(Constant.CONTAINER_SIZE_12),
//                   ),
//                   child: Row(
//                     children: [
//                       SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
//                       SizedBox(width: Constant.SIZE_10),
//                       Expanded(
//                         child: Text(
//                           _imageFile != null
//                               ? _imageFile!.path.split('/').last
//                               : (_initialString != null
//                                   ? 'Uploaded Image'
//                                   : ''),
//                           style: AppStyles.customTextStyle(
//                             context,
//                             Constant.BLACK_PRIMARY,
//                             Constant.FONT_WEIGHT_400,
//                             Constant.CONTAINER_SIZE_14,
//                           ),
//                         ),
//                       ),
//                       Utils.buildPopupMenu(
//                           context: context, onRemove: _deleteImage),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/common/app_imports.dart';

final totalPaymentAmountProvider = StateProvider<double>((ref) => 0.0);
final totalCarryForwardAmountProvider = StateProvider<double>((ref) => 0.0);

class SalesPaymentScreen extends ConsumerStatefulWidget {
  const SalesPaymentScreen(
      {super.key, required this.isEdit, required this.saleDate});

  final bool isEdit;
  final String? saleDate;

  @override
  ConsumerState<SalesPaymentScreen> createState() => _SalesPaymentScreenState();
}

class _SalesPaymentScreenState extends ConsumerState<SalesPaymentScreen> {
  final Map<String, Object?> _images = {};
  final Map<String, TextEditingController> amountControllers = {};
  final Map<String, TextEditingController> carryForwardControllers = {};
  final Map<String, TextEditingController> utrControllers = {};
  final Map<String, String?> amountErrors = {};
  final Map<String, String?> utrErrors = {};

  bool _isLoading = false;
  Timer? _debounce;

  List<UpiPaymentInputs> _upiList = [];

  @override
  void initState() {
    super.initState();
    _initializeBaseControllers();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!widget.isEdit) {
        ref.invalidate(salesCalculationProvider);
        ref.invalidate(selectedpaymentdetailsProvider);
        ref.invalidate(totalPaymentAmountProvider);
        ref.invalidate(totalCarryForwardAmountProvider);
      } else {
        final providerState = ref.read(salesCalculationProvider);
        final providerPayments = providerState.salePaymentInputs ?? [];
        final providerUpi = providerState.upiPaymentInputs ?? [];

        if (providerPayments.isNotEmpty || providerUpi.isNotEmpty) {
          final paymentTypes =
              Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));

          for (final type in paymentTypes) {
            final payment = providerPayments.firstWhereOrNull((p) =>
                p.paymentType?.trim().toLowerCase() ==
                type.trim().toLowerCase());
            if (payment == null) continue;

            amountControllers[type]?.text =
                payment.amount?.toStringAsFixed(2) ?? '';

            if (type.trim().toLowerCase() == "online payment") {
              utrControllers[type]?.text = payment.utrNo ?? '';
            }

            if (type.trim().toLowerCase() == "itps" ||
                type.trim().toLowerCase() == "upi payments") {
              carryForwardControllers[type]?.text =
                  (payment.carryForward ?? 0.0).toStringAsFixed(2);
            }

            if (payment.paymentImage != null &&
                payment.paymentImage!.isNotEmpty) {
              _images[type] = payment.paymentImage!;
            }
          }

          _upiList = providerUpi.map((e) => e).toList();
          ref.read(salesCalculationProvider.notifier).setUpiPayments(_upiList);
          ref.read(selectedpaymentdetailsProvider.notifier).state = _upiList;

          await _storeSalesPaymentData();
        } else {
          await _initializeControllersFromApi();
        }
      }
    });
  }

  void _initializeBaseControllers() {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      amountControllers.putIfAbsent(type, () => TextEditingController());
      if (type == "Online Payment") {
        utrControllers.putIfAbsent(type, () => TextEditingController());
      }
      if (type == "ITPS" || type == "UPI Payments") {
        carryForwardControllers.putIfAbsent(
            type, () => TextEditingController());
      }
    }
  }

  Future<void> _initializeControllersFromApi() async {
    setState(() => _isLoading = true);

    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/payment?petrolPumpId=$pumpId&date=${widget.saleDate}"
    });

    final apiData =
        await ref.read(getSaleCalculationPaymentDetail(tabParams).future);

    Utils.printLog(
        "API response payments: ${apiData.map((p) => p.toJson()).toList()}");

    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));

    final nonUpiList = <SalePaymentInputs>[];
    for (final type in paymentTypes) {
      final payment = apiData.firstWhereOrNull((p) =>
          p.paymentType?.trim().toLowerCase() == type.trim().toLowerCase());
      if (payment == null) continue;

      nonUpiList.add(SalePaymentInputs(
        paymentId: payment.paymentId,
        paymentType: payment.paymentType,
        amount: payment.amount,
        utrNo: payment.utrNo,
        carryForward: payment.carryForward,
        paymentImage: payment.paymentImage,
      ));

      amountControllers[type]?.text = payment.amount?.toStringAsFixed(2) ?? '';

      if (type.trim().toLowerCase() == "online payment") {
        utrControllers[type]?.text = payment.utrNo ?? '';
      }

      if (type.trim().toLowerCase() == "itps" ||
          type.trim().toLowerCase() == "upi payments") {
        carryForwardControllers[type]?.text =
            (payment.carryForward ?? 0.0).toStringAsFixed(2);
      }

      if (payment.paymentImage != null && payment.paymentImage!.isNotEmpty) {
        setState(() {
          _images[type] = payment.paymentImage!;
        });
      }
    }

    ref.read(salesCalculationProvider.notifier).setSalePayments(nonUpiList);

    final upiPaymentsFromApi = apiData
        .where((p) => p.paymentType?.trim().toLowerCase() == "upi payments");

    _upiList.clear();

    for (final upi in upiPaymentsFromApi) {
      if (upi.upiBreakup?.apps != null) {
        for (final entry in upi.upiBreakup!.apps!.entries) {
          final appName = entry.key;
          final transactions = entry.value;

          for (final txn in transactions) {
            File? imageFile;

            if (txn.images != null && txn.images!.startsWith('data:image')) {
              imageFile = await Utils.base64ToFile(
                txn.images!,
                'upi_${appName}_${DateTime.now().millisecondsSinceEpoch}.jpg',
              );
            }

            _upiList.add(
              UpiPaymentInputs(
                paymentId: txn.paymentId,
                paymentType: appName,
                amount: txn.amount ?? 0,
                carryForward: txn.carryForward ?? 0,
                paymentImage: txn.images,
              ),
            );
          }
        }
      }
    }

    // FIX: update both providers so UPI section and totals are in sync
    ref.read(salesCalculationProvider.notifier).setUpiPayments(_upiList);
    ref.read(selectedpaymentdetailsProvider.notifier).state = _upiList;

    await _storeSalesPaymentData();

    setState(() => _isLoading = false);
  }

  void _onFieldChanged() {
    Utils.printLog("OnChanging Fields");
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(
        const Duration(milliseconds: 400), () => _storeSalesPaymentData());
  }

  bool validateInputs() {
    bool isValid = true;
    amountErrors.clear();
    utrErrors.clear();

    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    for (final type in paymentTypes) {
      final amount = double.tryParse(amountControllers[type]?.text ?? '');
      final utr = utrControllers[type]?.text ?? '';

      if (amount == null || amount <= 0) {
        amountErrors[type] = "Enter valid amount";
        isValid = false;
      }
      if (type == "Online Payment" && (utr.isEmpty || utr.length < 5)) {
        utrErrors[type] = "Enter valid UTR number";
        isValid = false;
      }
    }

    setState(() {});
    return isValid;
  }

  Future<void> _storeSalesPaymentData() async {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.read(dropdownProvider));
    final payments = <SalePaymentInputs>[];
    double totalAmount = 0.0;
    double totalCarryForward = 0.0;

    final existingList =
        ref.read(salesCalculationProvider).salePaymentInputs ?? [];

    for (final type in paymentTypes) {
      if (type == "UPI Payments") {
        final upiEntries =
            ref.read(salesCalculationProvider).upiPaymentInputs ?? [];
        double upiAmount = 0.0;
        double upiCarryForward = 0.0;
        if (upiEntries.isNotEmpty) {
          upiAmount =
              upiEntries.fold<double>(0.0, (sum, e) => sum + (e.amount ?? 0.0));
          upiCarryForward = upiEntries.fold<double>(
              0.0, (sum, e) => sum + (e.carryForward ?? 0.0));
        }
        totalAmount += upiAmount;
        totalCarryForward += upiCarryForward;
        continue;
      }

      final amount =
          double.tryParse(amountControllers[type]?.text ?? '') ?? 0.0;
      final carryForward =
          double.tryParse(carryForwardControllers[type]?.text ?? '') ?? 0.0;
      final utr = utrControllers[type]?.text;
      final image = _images[type];
      String? base64Image;

      if (image == null) {
        base64Image = null;
      } else if (image is File) {
        base64Image = await Utils.encodeFileToBase64(image);
      } else if (image is String) {
        final s = image;
        base64Image = s.contains(',') ? s.split(',').last : s;
      }

      SalePaymentInputs? existingPayment;
      for (var p in existingList) {
        if (p.paymentType == type) {
          existingPayment = p;
          break;
        }
      }

      if (type == "Cash Hand Over To The Owner") {
        payments.add(SalePaymentInputs(
          paymentId: existingPayment?.paymentId,
          paymentType: type,
          amount: amount,
          paymentImage: base64Image,
          carryForward: null,
        ));
        totalAmount += amount;
      } else {
        if (amount > 0 || carryForward > 0 || base64Image != null) {
          payments.add(SalePaymentInputs(
            paymentId: existingPayment?.paymentId,
            paymentType: type,
            amount: amount,
            utrNo: type == "Online Payment" ? utr : null,
            paymentImage: base64Image,
            carryForward: type == "ITPS" ? carryForward : null,
          ));
        }
        totalAmount += amount;
        totalCarryForward += carryForward;
      }
    }

    Utils.printLog("Calculated totalAmount: $totalAmount");
    Utils.printLog("Calculated totalCarryForward: $totalCarryForward");

    ref.read(salesCalculationProvider.notifier).setSalePayments(payments);
    ref.read(totalPaymentAmountProvider.notifier).state =
        double.parse(totalAmount.toStringAsFixed(2));
    ref.read(totalCarryForwardAmountProvider.notifier).state =
        double.parse(totalCarryForward.toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    final paymentTypes =
        Utils.getDropdownItems("paymentType", ref.watch(dropdownProvider));

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: paymentTypes.length,
            itemBuilder: (context, index) {
              final title = paymentTypes[index];
              final image = _images[title];

              if (title == "UPI Payments") {
                return UPIPaymentSection(
                  initialData: ref.watch(selectedpaymentdetailsProvider) ?? [],
                  onChanged: (_) => _storeSalesPaymentData(),
                  onImageSelected: (_) => _storeSalesPaymentData(),
                );
              }

              return PaymentCard(
                title: title,
                showTwoFields: title == "Online Payment",
                imageFile: image,
                amountController: amountControllers[title]!,
                utrController: utrControllers[title],
                carryForwardController: carryForwardControllers[title],
                onImageSelected: (file) {
                  _images[title] = file;
                  _storeSalesPaymentData();
                },
                amountError: amountErrors[title],
                utrError: utrErrors[title],
                onChanged: (_) => _onFieldChanged(),
              );
            },
          ),
          if (_isLoading) Center(child: ColorLoader3()),
        ],
      ),
    );
  }
}

// ------------------- UPI SECTION -------------------
class UPIPaymentSection extends ConsumerStatefulWidget {
  final Function(String) onChanged;
  final List<UpiPaymentInputs>? initialData;
  final Function(File?) onImageSelected;

  const UPIPaymentSection({
    super.key,
    required this.onChanged,
    required this.onImageSelected,
    this.initialData,
  });

  @override
  ConsumerState<UPIPaymentSection> createState() => _UPIPaymentSectionState();
}

class _UPIPaymentSectionState extends ConsumerState<UPIPaymentSection> {
  final List<Map<String, dynamic>> upiEntries = [];

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _tryInitialize();
  }

  @override
  void didUpdateWidget(covariant UPIPaymentSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_initialized &&
        widget.initialData != null &&
        widget.initialData!.isNotEmpty) {
      _tryInitialize();
    }
  }

  // FIX: reset _initialized on dispose so re-mount re-populates correctly
  @override
  void dispose() {
    _initialized = false;
    for (final entry in upiEntries) {
      (entry['amount'] as TextEditingController?)?.dispose();
      (entry['carryForward'] as TextEditingController?)?.dispose();
    }
    super.dispose();
  }

  void _tryInitialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_initialized) return;

      final upiData = widget.initialData ?? [];
      if (upiData.isEmpty) {
        Utils.printLog("UPI init skipped — data empty");
        return;
      }

      _initialized = true;
      upiEntries.clear();

      Utils.printLog(
        "Initializing UPI with data: "
        "${upiData.map((e) => e.toJson()).toList()}",
      );

      for (final upi in upiData) {
        File? imageFile;

        if (upi.paymentImage != null && upi.paymentImage!.isNotEmpty) {
          try {
            imageFile = await Utils.base64ToFile(
              upi.paymentImage!,
              'upi_${upi.paymentType}_${DateTime.now().millisecondsSinceEpoch}.jpg',
            );
          } catch (e) {
            Utils.printLog(
                'Could not convert UPI image to file, keeping string: $e');
            imageFile = null;
          }
        }

        upiEntries.add({
          'paymentId': upi.paymentId,
          'selectedUpi': upi.paymentType ?? '',
          'amount': TextEditingController(
            text: (upi.amount ?? 0).toStringAsFixed(2),
          ),
          'carryForward': TextEditingController(
            text: (upi.carryForward ?? 0).toStringAsFixed(2),
          ),
          'image': imageFile ?? upi.paymentImage,
        });
      }

      Utils.printLog(
        "Final UPI Entries: ${upiEntries.map((e) => {
              'upi': e['selectedUpi'],
              'amount': e['amount'].text,
              'carryForward': e['carryForward'].text,
            }).toList()}",
      );

      if (mounted) setState(() {});
      _storeData();
    });
  }

  void _addEntry() {
    setState(() {
      upiEntries.add({
        'paymentId': null,
        'selectedUpi': '',
        'amount': TextEditingController(),
        'carryForward': TextEditingController(),
        'image': null,
      });
    });
  }

  void _removeEntry(int index) {
    setState(() {
      upiEntries.removeAt(index);
    });
    _storeData();
  }

  void _setImage(int index, File? file) {
    setState(() => upiEntries[index]['image'] = file);
    widget.onImageSelected(file);
    _storeData();
  }

  Future<void> _storeData() async {
    final data = <UpiPaymentInputs>[];

    for (final entry in upiEntries) {
      final amount = double.tryParse(entry['amount'].text.trim()) ?? 0;
      final carryForward =
          double.tryParse(entry['carryForward'].text.trim()) ?? 0;

      if (amount == 0 && carryForward == 0) continue;

      String? base64;
      final img = entry['image'];
      if (img == null) {
        base64 = null;
      } else if (img is File) {
        base64 = await Utils.encodeFileToBase64(img);
      } else if (img is String) {
        base64 = img.contains(',') ? img.split(',').last : img;
      } else {
        base64 = null;
      }

      data.add(
        UpiPaymentInputs(
          paymentId: entry['paymentId'] as int?,
          paymentType: entry['selectedUpi'],
          amount: amount,
          carryForward: carryForward,
          paymentImage: base64,
        ),
      );
    }

    // FIX: also update selectedpaymentdetailsProvider so it stays in sync
    ref.read(salesCalculationProvider.notifier).setUpiPayments(data);
    ref.read(selectedpaymentdetailsProvider.notifier).state = data;
    widget.onChanged("UPI Updated");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
      decoration: AppStyles.cardContainerDecoration(context),
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "UPI Payments",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_20,
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: SvgPicture.asset("assets/svgs/add_plus.svg"),
                  onPressed: _addEntry,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ListView.builder(
            itemCount: upiEntries.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final entry = upiEntries[index];

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: buildDropdownField(
                          context,
                          label: "UPI",
                          selectedValue: entry['selectedUpi'],
                          selecedType: "upi_payment",
                          errorText: null,
                          onSelected: (value) {
                            setState(() {
                              entry['selectedUpi'] = value;
                            });
                            _storeData();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CommonTextFieldWidget(
                          header: "Amount",
                          placeholder: "Enter Amount",
                          controller: entry['amount'],
                          onChanged: (_) => _storeData(),
                          isDecimal: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CommonTextFieldWidget(
                    header: "Carry Forward",
                    placeholder: "Enter Carry Forward",
                    controller: entry['carryForward'],
                    onChanged: (_) => _storeData(),
                    isDecimal: true,
                  ),
                  const SizedBox(height: 10),
                  DottedBoxCaptureButton(
                    initialFile: entry['image'],
                    onImageSelected: (file) => _setImage(index, file),
                  ),
                  const SizedBox(height: 16),
                  // Remove button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _removeEntry(index),
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text("Remove"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget buildDropdownField(
    BuildContext context, {
    required String label,
    required String selectedValue,
    required String selecedType,
    required String? errorText,
    bool isDisabled = false,
    required Function(String) onSelected,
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
        GestureDetector(
          onTap: isDisabled
              ? null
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
            padding: EdgeInsets.symmetric(
              horizontal: Constant.CONTAINER_SIZE_12,
              vertical: Constant.CONTAINER_SIZE_14,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Constant.SIZE_10),
              border: Border.all(
                color: Constant.BLACK_SECONDARY,
                width: 0.3,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue.isEmpty ? "Please Select" : selectedValue,
                ),
                SvgPicture.asset(
                  ImageAndSvgUtils.ARROW_DOWN_SVG,
                  height: 10,
                  width: 10,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PaymentCard extends ConsumerWidget {
  final String title;
  final bool showTwoFields;
  final Object? imageFile;
  final String? amountError;
  final String? utrError;

  final TextEditingController amountController;
  final TextEditingController? utrController;
  final TextEditingController? carryForwardController;

  final Function(File?) onImageSelected;
  final Function(String) onChanged;

  const PaymentCard({
    super.key,
    required this.title,
    required this.amountError,
    required this.utrError,
    required this.showTwoFields,
    required this.imageFile,
    required this.amountController,
    this.utrController,
    this.carryForwardController,
    required this.onImageSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showCarryForward = title == "ITPS";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppStyles.cardContainerDecoration(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          const SizedBox(height: 16),
          if (showTwoFields)
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "UTR No",
                    placeholder: "Enter Number",
                    errorText: utrError,
                    controller: utrController!,
                    onChanged: onChanged,
                    isDecimal: false,
                    isNumberEnable: false,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Amount",
                    placeholder: "Enter Number",
                    errorText: amountError,
                    controller: amountController,
                    onChanged: onChanged,
                    isDecimal: true,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: CommonTextFieldWidget(
                    header: "Amount",
                    placeholder: "Enter Number",
                    errorText: amountError,
                    controller: amountController,
                    onChanged: onChanged,
                    isDecimal: true,
                  ),
                ),
                if (showCarryForward) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: CommonTextFieldWidget(
                      header: "Carry Forward",
                      placeholder: "Enter Number",
                      errorText: null,
                      controller: carryForwardController!,
                      onChanged: onChanged,
                      isDecimal: true,
                    ),
                  ),
                ],
              ],
            ),
          SizedBox(height: Constant.CONTAINER_SIZE_16),
          if (title != "Cash Hand Over To The Owner")
            DottedBoxCaptureButton(
              initialFile: imageFile,
              onImageSelected: onImageSelected,
            ),
        ],
      ),
    );
  }
}

class DottedBoxCaptureButton extends StatefulWidget {
  final Object? initialFile;
  final Function(File?) onImageSelected;

  const DottedBoxCaptureButton(
      {super.key, this.initialFile, required this.onImageSelected});

  @override
  State<DottedBoxCaptureButton> createState() => _DottedBoxCaptureButtonState();
}

class _DottedBoxCaptureButtonState extends State<DottedBoxCaptureButton> {
  File? _imageFile;
  String? _initialString;

  @override
  void initState() {
    super.initState();
    if (widget.initialFile is File) {
      _imageFile = widget.initialFile as File;
      _initialString = null;
    } else if (widget.initialFile is String) {
      _initialString = widget.initialFile as String;
      _imageFile = null;
    } else {
      _imageFile = null;
      _initialString = null;
    }
  }

  @override
  void didUpdateWidget(covariant DottedBoxCaptureButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldInit = oldWidget.initialFile;
    final newInit = widget.initialFile;
    if (oldInit is File && newInit is File) {
      if (oldInit.path != newInit.path) setState(() => _imageFile = newInit);
    } else if (oldInit is String && newInit is String) {
      if (oldInit != newInit) setState(() => _initialString = newInit);
    } else if (oldInit != newInit) {
      if (newInit is File) {
        setState(() {
          _imageFile = newInit;
          _initialString = null;
        });
      } else if (newInit is String) {
        setState(() {
          _initialString = newInit;
          _imageFile = null;
        });
      } else {
        setState(() {
          _imageFile = null;
          _initialString = null;
        });
      }
    }
  }

  Future<void> _takePicture() async {
    final picker = ImagePicker();

    Utils.takePicture(
      context,
      picker,
      showDocument: false,
      (pickedFile) async {
        if (pickedFile != null) {
          final file = File(pickedFile.path);
          setState(() {
            _imageFile = file;
            _initialString = null;
          });
          widget.onImageSelected(file);
        } else {
          Utils.showToasts(
            "No image captured.",
            context,
            ToastGravity.CENTER,
          );
        }
      },
    );
  }

  void _deleteImage() {
    setState(() {
      _imageFile = null;
      _initialString = null;
    });
    widget.onImageSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      color: Colors.grey,
      strokeWidth: 1,
      dashPattern: [6, 3],
      borderType: BorderType.RRect,
      radius: Radius.circular(Constant.CONTAINER_SIZE_12),
      child: Container(
        padding: EdgeInsets.all(Constant.SIZE_10),
        width: double.infinity,
        child: Column(
          children: [
            Text(
              "File upload field for screenshot. Upload files under 1MB.",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_14,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _takePicture,
                icon: SvgPicture.asset(ImageAndSvgUtils.CAMERA_SVG),
                label: Text(
                  "Upload Image",
                  style: AppStyles.customTextStyle(
                      context,
                      Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_14),
                ),
                style: AppStyles.outlineButtonStyle(),
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_12),
            if (_imageFile != null || _initialString != null)
              GestureDetector(
                onTap: () => NavUtil.navigateToPushScreen(
                    context,
                    ImagePreviewPage(
                        imageUrls: [_imageFile ?? _initialString])),
                child: Container(
                  padding: EdgeInsets.only(left: Constant.CONTAINER_SIZE_12),
                  decoration: BoxDecoration(
                    color: Constant.WHITE_SECONDARY,
                    borderRadius:
                        BorderRadius.circular(Constant.CONTAINER_SIZE_12),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG),
                      SizedBox(width: Constant.SIZE_10),
                      Expanded(
                        child: Text(
                          _imageFile != null
                              ? _imageFile!.path.split('/').last
                              : (_initialString != null
                                  ? 'Uploaded Image'
                                  : ''),
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_400,
                            Constant.CONTAINER_SIZE_14,
                          ),
                        ),
                      ),
                      Utils.buildPopupMenu(
                          context: context, onRemove: _deleteImage),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}