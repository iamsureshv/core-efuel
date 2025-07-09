import 'package:efuelsoft/common/app_imports.dart';

class PreviewSalesPaymentScreen extends ConsumerStatefulWidget {
  const PreviewSalesPaymentScreen({super.key});

  @override
  ConsumerState<PreviewSalesPaymentScreen> createState() =>
      _PreviewSalesPaymentScreenState();
}

class _PreviewSalesPaymentScreenState
    extends ConsumerState<PreviewSalesPaymentScreen> {
  @override
  Widget build(BuildContext context) {
    final savedData = ref.watch(salesCalculationProvider);
    final upiPaymentList = savedData.upiPaymentInputs ?? [];
    final salesPaymentList = savedData.salePaymentInputs ?? [];

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (upiPaymentList.any((input) =>
              (input.upi?.isNotEmpty ?? false) ||
              (input.carryForward != null && input.carryForward != 0) ||
              (input.paymentImage?.isNotEmpty ?? false)))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: upiPaymentList
                  .where((input) =>
                      (input.upi?.isNotEmpty ?? false) ||
                      (input.carryForward != null && input.carryForward != 0) ||
                      (input.paymentImage?.isNotEmpty ?? false))
                  .map((input) {
                return PreviewPaymentCard(
                  title: input.paymentType ?? "",
                  showTwoFields: false,
                  imageFile: input.paymentImage,
                  amountController: null,
                  utrController: input.upi,
                  carry: input.carryForward?.toString(),
                );
              }).toList(),
            ),
          if (salesPaymentList.any((input) =>
              (input.amount != null && input.amount != 0) ||
              (input.utrNo?.isNotEmpty ?? false) ||
              (input.paymentImage?.isNotEmpty ?? false) ||
              (input.carryForward != null && input.carryForward != 0)))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: salesPaymentList
                  .where((input) =>
                      (input.amount != null && input.amount != 0) ||
                      (input.utrNo?.isNotEmpty ?? false) ||
                      (input.paymentImage?.isNotEmpty ?? false) ||
                      (input.carryForward != null && input.carryForward != 0))
                  .map((input) {
                return PreviewPaymentCard(
                  title: input.paymentType ?? "",
                  showTwoFields: input.paymentType == "Online Payment",
                  imageFile: input.paymentImage,
                  amountController: input.amount?.toString(),
                  utrController: input.utrNo,
                  carry: input.carryForward?.toString(),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class PreviewPaymentCard extends StatelessWidget {
  final String title;
  final bool showTwoFields;
  final String? imageFile;
  final String? amountController;
  final String? utrController;
  final String? carry;

  const PreviewPaymentCard({
    super.key,
    required this.title,
    required this.showTwoFields,
    required this.imageFile,
    required this.amountController,
    this.utrController,
    this.carry,
  });

  @override
  Widget build(BuildContext context) {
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
          const SizedBox(height: 12),
          if (amountController != null)
            _buildRow(context, "Amount", amountController),
          if (utrController != null) ...[
            const DividerWidget(),
            _buildRow(context, title == "UPI" ? "Phone Number" : "UTR No",
                utrController),
          ],
          if (carry != null) ...[
            const DividerWidget(),
            _buildRow(context, "Carry Forward", carry),
          ],
          if (imageFile != null)
            GestureDetector(
              onTap: () => NavUtil.navigateToPushScreen(
                context,
                ImagePreviewPage(imageUrls: [imageFile]),
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Constant.WHITE_SECONDARY,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.image, color: Colors.black54),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "${title}_Image.png",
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
            ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value.toString(),
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:efuelsoft/common/app_imports.dart';

// class PreviewSalesPaymentScreen extends ConsumerStatefulWidget {
//   const PreviewSalesPaymentScreen({super.key});

//   @override
//   ConsumerState<PreviewSalesPaymentScreen> createState() =>
//       _PreviewSalesPaymentScreenState();
// }

// class _PreviewSalesPaymentScreenState
//     extends ConsumerState<PreviewSalesPaymentScreen> {
//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final savedData = ref.read(salesCalculationProvider);
//     final upiPaymentList = savedData.upiPaymentInputs ?? [];
//     final salesPaymentList = savedData.salePaymentInputs ?? [];

//     return Scaffold(
//       backgroundColor: Constant.WHITE_SECONDARY,
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           // Render UPI Payments
//           if (upiPaymentList.any((input) =>
//               (input.upi?.isNotEmpty ?? false) ||
//               (input.carryForward != null && input.carryForward != 0) ||
//               (input.paymentImage?.isNotEmpty ?? false)))
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: upiPaymentList
//                   .where((input) =>
//                       (input.upi?.isNotEmpty ?? false) ||
//                       (input.carryForward != null && input.carryForward != 0) ||
//                       (input.paymentImage?.isNotEmpty ?? false))
//                   .map((input) {
//                 return PaymentCard(
//                   title: input.paymentType ?? "",
//                   showTwoFields: false,
//                   imageFile: input.paymentImage,
//                   amountController: input.upi,
//                   carry: input.carryForward?.toString(),
//                 );
//               }).toList(),
//             ),

//           // Render Sales Payments
//           if (salesPaymentList.any((input) =>
//               (input.amount != null && input.amount != 0) ||
//               (input.utrNo?.isNotEmpty ?? false) ||
//               (input.paymentImage?.isNotEmpty ?? false)))
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: salesPaymentList
//                   .where((input) =>
//                       (input.amount != null && input.amount != 0) ||
//                       (input.utrNo?.isNotEmpty ?? false) ||
//                       (input.paymentImage?.isNotEmpty ?? false))
//                   .map((input) {
//                 return PaymentCard(
//                   title: input.paymentType ?? "",
//                   showTwoFields: input.paymentType == "Online Payment",
//                   imageFile: input.paymentImage,
//                   amountController: input.amount?.toString(),
//                   utrController: input.utrNo,
//                 );
//               }).toList(),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class PaymentCard extends StatelessWidget {
//   final String title;
//   final bool showTwoFields;
//   final String? imageFile;
//   final String? amountController;
//   final String? utrController;
//   final String? carry;

//   const PaymentCard(
//       {super.key,
//       required this.title,
//       required this.showTwoFields,
//       required this.imageFile,
//       required this.amountController,
//       this.utrController,
//       this.carry});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: AppStyles.cardContainerDecoration(context),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
//                   Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20)),
//           const SizedBox(height: 12),
//           _buildRow(context, "amount", amountController),
//           if (utrController != null) const DividerWidget(),
//           if (utrController != null) _buildRow(context, "URT", utrController),
//           if (carry != null) const DividerWidget(),
//           if (carry != null) _buildRow(context, "Carry Forward", carry),
//           if (imageFile != null)
//             GestureDetector(
//               onTap: () => NavUtil.navigateToPushScreen(
//                   context, ImagePreviewPage(imageUrls: [imageFile])),
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                 margin: const EdgeInsets.only(top: 8),
//                 decoration: BoxDecoration(
//                   color: Constant.WHITE_SECONDARY,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.image, color: Colors.black54),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         "${title}_Image.png",
//                         style: AppStyles.customTextStyle(
//                           context,
//                           Constant.BLACK_PRIMARY,
//                           Constant.FONT_WEIGHT_400,
//                           Constant.CONTAINER_SIZE_14,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRow(BuildContext context, String label, dynamic value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Text(label,
//                 style: AppStyles.customTextStyle(
//                     context,
//                     Constant.BLACK_SECONDARY,
//                     FontWeight.w400,
//                     Constant.CONTAINER_SIZE_14)),
//           ),
//           const Text(":"),
//           Expanded(
//             child: Align(
//               alignment: Alignment.topRight,
//               child: Text(
//                 value.toString(),
//                 style: AppStyles.customTextStyle(
//                   context,
//                   Constant.BLACK_PRIMARY,
//                   FontWeight.w500,
//                   Constant.CONTAINER_SIZE_16,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
