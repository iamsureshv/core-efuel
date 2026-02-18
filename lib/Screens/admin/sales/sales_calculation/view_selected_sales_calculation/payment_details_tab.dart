
// import 'dart:convert';
// import 'package:efuelsoft/common/app_imports.dart';

// class PaymentDetailsScreen extends ConsumerStatefulWidget {
//   const PaymentDetailsScreen({super.key, required this.saleDate});
//   final String saleDate;

//   @override
//   PaymentDetailsState createState() => PaymentDetailsState();
// }

// class PaymentDetailsState extends ConsumerState<PaymentDetailsScreen> {
//   int loginUserId = 0;
//   int petrolPumpId = 0;
//   bool _isInitialized = false;

//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   Future<void> fetchLoginUserDetails() async {
//     final userId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       loginUserId = userId;
//       petrolPumpId = pumpId;
//       _isInitialized = true;
//     });
//   }

//   // ---------------- INFO ROW ----------------
//   Widget _buildInfoRow(String label, String value,
//       {bool isCurrency = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(
//               label,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 Constant.FONT_WEIGHT_400,
//                 Constant.CONTAINER_SIZE_14,
//               ),
//             ),
//           ),
//           const Text(":", style: TextStyle(fontSize: 14)),
//           Expanded(
//             child: Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 isCurrency ? "₹ $value" : value,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------- FILE ATTACHMENT ----------------
//   Widget _buildFileAttachment(String fileName, String imageUrl) {
//     return GestureDetector(
//       onTap: () {
//         NavUtil.navigateToPushScreen(
//           context,
//           ImagePreviewPage(imageUrls: [imageUrl]),
//         );
//       },
//       child: Container(
//         margin: const EdgeInsets.only(top: 12),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF0F0F0),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Row(
//           children: [
//             const Icon(Icons.image_outlined,
//                 size: 18, color: Colors.grey),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 fileName,
//                 overflow: TextOverflow.ellipsis,
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_400,
//                   Constant.CONTAINER_SIZE_14,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---------------- UPI APP CARD ----------------
//   // Widget _buildUpiAppCard(String appName, UpiApp app) {
//   //   return Container(
//   //     margin: const EdgeInsets.only(top: 16),
//   //     padding: const EdgeInsets.all(12),
//   //     decoration: BoxDecoration(
//   //       color: Colors.grey.shade100,
//   //       borderRadius: BorderRadius.circular(8),
//   //     ),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Text(
//   //           appName,
//   //           style: AppStyles.customTextStyle(
//   //             context,
//   //             Constant.BLACK_PRIMARY,
//   //             Constant.FONT_WEIGHT_600,
//   //             Constant.CONTAINER_SIZE_16,
//   //           ),
//   //         ),
//   //         const SizedBox(height: 8),

//   //         if (app.amount != null)
//   //           _buildInfoRow(
//   //             "Amount",
//   //             app.amount!.toStringAsFixed(2),
//   //             isCurrency: true,
//   //           ),

//   //         if (app.carryForward != null && app.carryForward! > 0)
//   //           _buildInfoRow(
//   //             "Carry Forward",
//   //             app.carryForward!.toStringAsFixed(2),
//   //             isCurrency: true,
//   //           ),

//   //         if (app.images != null && app.images!.isNotEmpty)
//   //           Column(
//   //             children: app.images!
//   //                 .map((img) => _buildFileAttachment(img, img))
//   //                 .toList(),
//   //           ),
//   //       ],
//   //     ),
//   //   );
//   // }


//   Widget _buildUpiAppCard(
//   String appName,
//   List<UpiApp> apps,
// ) {
//   final totalAmount = apps.fold<double>(
//     0,
//     (sum, e) => sum + (e.amount ?? 0),
//   );

//   final totalCarryForward = apps.fold<double>(
//     0,
//     (sum, e) => sum + (e.carryForward ?? 0),
//   );

//   final images = apps
//       .where((e) => e.images != null && e.images!.isNotEmpty)
//       .map((e) => e.images!)
//       .toList();

//   return Container(
//     margin: const EdgeInsets.only(top: 16),
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Colors.grey.shade100,
//       borderRadius: BorderRadius.circular(8),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           appName,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_PRIMARY,
//             Constant.FONT_WEIGHT_600,
//             Constant.CONTAINER_SIZE_16,
//           ),
//         ),
//         const SizedBox(height: 8),

//         _buildInfoRow(
//           "Amount",
//           totalAmount.toStringAsFixed(2),
//           isCurrency: true,
//         ),

//         if (totalCarryForward > 0)
//           _buildInfoRow(
//             "Carry Forward",
//             totalCarryForward.toStringAsFixed(2),
//             isCurrency: true,
//           ),

//         if (images.isNotEmpty)
//           Column(
//             children:
//                 images.map((img) => _buildFileAttachment(img, img)).toList(),
//           ),
//       ],
//     ),
//   );
// }


//   // ---------------- PAYMENT CARD ----------------
//   Widget _buildCard(PayMentDetailSaleCalculation payment) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       decoration: AppStyles.cardContainerDecoration(context),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               payment.paymentType ?? "Unknown",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_600,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),

//             const SizedBox(height: 12),

//             if (payment.amount != null)
//               _buildInfoRow(
//                 "Amount",
//                 payment.amount!.toStringAsFixed(2),
//                 isCurrency: true,
//               ),

//             if (payment.carryForward != null && payment.carryForward! > 0)
//               _buildInfoRow(
//                 "Carry Forward",
//                 payment.carryForward!.toStringAsFixed(2),
//                 isCurrency: true,
//               ),

//             if (payment.paymentImage != null &&
//                 payment.paymentImage!.isNotEmpty &&
//                 payment.paymentType != "Cash Hand Over To The Owner")
//               _buildFileAttachment(
//                 payment.paymentImage!,
//                 payment.paymentImage!,
//               ),

//             if (payment.upiBreakup?.apps != null)
//               ...payment.upiBreakup!.apps!.entries.map(
//                 (e) => _buildUpiAppCard(e.key, e.value),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ---------------- BUILD ----------------
//   @override
//   Widget build(BuildContext context) {
//     if (!_isInitialized) {
//       return const Center(child: ColorLoader3());
//     }

//     final tabParams = jsonEncode({
//       'partUrl':
//           "efuel/salesCalculation/payment?petrolPumpId=$petrolPumpId&date=${widget.saleDate}",
//     });

//     final paymentsAsync =
//         ref.watch(getSaleCalculationPaymentDetail(tabParams));

//     return paymentsAsync.when(
//       loading: () => const Center(child: ColorLoader3()),
//       error: (error, _) => Center(
//         child: Text(
//           "No Payment Data Available",
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             FontWeight.w500,
//             Constant.CONTAINER_SIZE_20,
//           ),
//         ),
//       ),
//       data: (payments) {
//         if (payments.isEmpty) {
//           return Center(
//             child: Text(
//               "No Payment Data Available",
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_SECONDARY,
//                 FontWeight.w500,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//           );
//         }

//         return ListView.builder(
//           itemCount: payments.length,
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           itemBuilder: (context, index) {
//             return _buildCard(payments[index]);
//           },
//         );
//       },
//     );
//   }
// }


import 'dart:convert';
import 'package:efuelsoft/common/app_imports.dart';

class PaymentDetailsScreen extends ConsumerStatefulWidget {
  const PaymentDetailsScreen({super.key, required this.saleDate});
  final String saleDate;

  @override
  PaymentDetailsState createState() => PaymentDetailsState();
}

class PaymentDetailsState extends ConsumerState<PaymentDetailsScreen> {
  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  Future<void> fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  // ---------------- INFO ROW ----------------
  Widget _buildInfoRow(String label, String value,
      {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                isCurrency ? "₹ $value" : value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- FILE ATTACHMENT ----------------
  Widget _buildFileAttachment(String fileName, String imageUrl) {
    return GestureDetector(
      onTap: () {
        NavUtil.navigateToPushScreen(
          context,
          ImagePreviewPage(imageUrls: [imageUrl]),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.image_outlined, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                fileName,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- UPI TRANSACTION CARD ----------------
  Widget _buildUpiTransactionCard(String appName, UpiApp txn) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appName,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          const SizedBox(height: 8),
          if (txn.amount != null)
            _buildInfoRow("Amount", txn.amount!.toStringAsFixed(2),
                isCurrency: true),
          if (txn.carryForward != null && txn.carryForward! > 0)
            _buildInfoRow("Carry Forward", txn.carryForward!.toStringAsFixed(2),
                isCurrency: true),
          if (txn.images != null && txn.images!.isNotEmpty)
            Column(
              children: [_buildFileAttachment(txn.images!, txn.images!)],
            ),
        ],
      ),
    );
  }

  // ---------------- PAYMENT CARD ----------------
  Widget _buildCard(PayMentDetailSaleCalculation payment) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              payment.paymentType ?? "Unknown",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                Constant.FONT_WEIGHT_600,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
            const SizedBox(height: 12),
            if (payment.amount != null)
              _buildInfoRow(
                  "Amount", payment.amount!.toStringAsFixed(2),
                  isCurrency: true),
            if (payment.carryForward != null && payment.carryForward! > 0)
              _buildInfoRow(
                  "Carry Forward", payment.carryForward!.toStringAsFixed(2),
                  isCurrency: true),
            if (payment.paymentImage != null &&
                payment.paymentImage!.isNotEmpty &&
                payment.paymentType != "Cash Hand Over To The Owner")
              _buildFileAttachment(
                  payment.paymentImage!, payment.paymentImage!),

            // ---------------- UPI TRANSACTIONS ----------------
            if (payment.upiBreakup?.apps != null)
              ...payment.upiBreakup!.apps!.entries.expand((entry) {
                final appName = entry.key;
                final transactions = entry.value;
                return transactions
                    .map((txn) => _buildUpiTransactionCard(appName, txn));
              }).toList(),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }

    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/payment?petrolPumpId=$petrolPumpId&date=${widget.saleDate}",
    });

    final paymentsAsync =
        ref.watch(getSaleCalculationPaymentDetail(tabParams));

    return paymentsAsync.when(
      loading: () => const Center(child: ColorLoader3()),
      error: (error, _) => Center(
        child: Text(
          "No Payment Data Available",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
      ),
      data: (payments) {
        if (payments.isEmpty) {
          return Center(
            child: Text(
              "No Payment Data Available",
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_20,
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: payments.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, index) {
            return _buildCard(payments[index]);
          },
        );
      },
    );
  }
}
