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
print("========== FULL SALES DATA ==========");
print(savedData.toJson());

print("---------- UPI PAYMENTS ----------");
for (var upi in savedData.upiPaymentInputs ?? []) {
  print(upi.toJson());
}

print("---------- SALE PAYMENTS ----------");
for (var sale in savedData.salePaymentInputs ?? []) {
  print(sale.toJson());
}

print("---------- FUEL SALE REQUESTS ----------");
for (var fuel in savedData.fuelSaleRequests ?? []) {
  print(fuel.toJson());
}

print("---------- CLOSING VOLUME INPUTS ----------");
for (var closing in savedData.closingVolumeInputs ?? []) {
  print(closing.toJson());
}

print("===========================================");

    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (upiPaymentList.any((input) =>
              (input.carryForward != null && input.carryForward != 0) ||
              (input.paymentImage?.isNotEmpty ?? false)))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: upiPaymentList
                  .where((input) =>
                      (input.carryForward != null && input.carryForward != 0) ||
                      (input.paymentImage?.isNotEmpty ?? false))
                  .map((input) {
                return PreviewPaymentCard(
                  title: input.paymentType ?? "",
                  showTwoFields: false,
                  imageFile: input.paymentImage,
                  amountController: input.amount?.toString(),
                  utrController: null,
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
// TODO  shreedhar ,change to consumer widget

class PreviewPaymentCard extends ConsumerWidget {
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
  Widget build(BuildContext context ,WidgetRef ref) {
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
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Constant.WHITE_SECONDARY,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      ImageAndSvgUtils.IMAGE_PLACEHOLDER_SVG,
                      color: Constant.BLACK_PRIMARY,
                    ),
                    const SizedBox(width: 12),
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

    // TODO  , Shreedhar , make one util , Utilizein all screen

  Widget _buildRow(BuildContext context, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
               if(label!="UTR No")   SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                      width: 12, height: 12),
                  const SizedBox(width: 4),
                  Text(
                    value.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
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
}
