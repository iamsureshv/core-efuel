import 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ViewReceivedPaymentBottomSheet extends ConsumerStatefulWidget {
  final String header;
  final Map<String, dynamic> transactionData;

  const ViewReceivedPaymentBottomSheet({
    super.key,
    required this.header,
    required this.transactionData,
  });

  @override
  ConsumerState<ViewReceivedPaymentBottomSheet> createState() =>
      _ViewReceivedPaymentBottomSheetState();
}

class _ViewReceivedPaymentBottomSheetState
    extends ConsumerState<ViewReceivedPaymentBottomSheet> {
  PaymentReciveList? selectedTransaction;

  @override
  void initState() {
    super.initState();
    if (widget.transactionData.isNotEmpty) {
      selectedTransaction = PaymentReciveList.fromJson(widget.transactionData);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (selectedTransaction == null) {
      return const Center(child: Text("No transaction data available."));
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: SingleChildScrollView(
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

                /// Amount
                Text(
                  "₹ ${selectedTransaction?.amount?.toStringAsFixed(2) ?? '0.00'}",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_600,
                    Constant.CONTAINER_SIZE_25,
                  ),
                ),
                const SizedBox(height: 10),

                /// Date
                Text(
                  selectedTransaction?.date ?? "-",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    FontWeight.w500,
                    16,
                  ),
                ),
                DividerWidget(),

                /// Payment Type
                _buildLabelValue(
                  context,
                  label: "Payment Type",
                  value: selectedTransaction?.paymentType ?? "-",
                ),

                /// Transaction Number
                _buildLabelValue(
                  context,
                  label: "Transaction Number",
                  value: selectedTransaction?.transactionNumber ?? "-",
                ),

                /// Remark
                _buildLabelValue(
                  context,
                  label: "Remark",
                  value: selectedTransaction?.remark ?? "-",
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabelValue(BuildContext context,
      {required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF666666),
            FontWeight.w400,
            14,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: AppStyles.customTextStyle(
            context,
            const Color(0xFF000000),
            FontWeight.w500,
            16,
          ),
        ),
        DividerWidget(),
      ],
    );
  }
}

// import 'package:efuelsoft/model/all_credit_customer_tranaction_model.dart';
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:efuelsoft/utility/styles_utility.dart';
// import 'package:efuelsoft/widgets/divider_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class ViewReceivedPaymentBottomSheet extends ConsumerStatefulWidget {
//   final String header;
//   final Map<String, dynamic> transactionData;

//   const ViewReceivedPaymentBottomSheet({
//     super.key,
//     required this.header,
//     required this.transactionData,
//   });

//   @override
//   ConsumerState<ViewReceivedPaymentBottomSheet> createState() =>
//       _ViewReceivedPaymentBottomSheetState();
// }

// class _ViewReceivedPaymentBottomSheetState
//     extends ConsumerState<ViewReceivedPaymentBottomSheet> {
//   PaymentReciveList? selectedTransaction;

//   @override
//   void initState() {
//     super.initState();

//     selectedTransaction =
//         PaymentReciveList.fromJson(widget.transactionData ?? {});
//   }

//   @override
//   Widget build(BuildContext context) {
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
//                   "${selectedTransaction!.amount}",
//                   style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       Constant.FONT_WEIGHT_600,
//                       Constant.CONTAINER_SIZE_25),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(selectedTransaction!.date ?? "",
//                     style: AppStyles.customTextStyle(
//                         context,   Constant.BLACK_SECONDARY, FontWeight.w500, 16)),
//                 DividerWidget(),
//                 Text("Payment Type",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF666666), FontWeight.w400, 14)),
//                 const SizedBox(height: 10),
//                 Text(selectedTransaction!.paymentType ?? "",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF000000), FontWeight.w500, 16)),
//                 DividerWidget(),
//                 Text("Transaction Number",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF666666), FontWeight.w400, 14)),
//                 const SizedBox(height: 10),
//                 Text(selectedTransaction!.transactionNumber ?? "",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF000000), FontWeight.w500, 16)),
//                 DividerWidget(),
//                 Text("Remark",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF666666), FontWeight.w400, 14)),
//                 const SizedBox(height: 10),
//                 Text(selectedTransaction!.remark ?? "",
//                     style: AppStyles.customTextStyle(
//                         context, const Color(0xFF000000), FontWeight.w500, 16)),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//         // false
//       ],
//     );
//   }
// }
