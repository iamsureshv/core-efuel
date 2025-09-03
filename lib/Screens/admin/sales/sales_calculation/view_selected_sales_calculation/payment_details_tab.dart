import 'package:efuelsoft/common/app_imports.dart';

class PaymentDetailsScreen extends ConsumerStatefulWidget {
  const PaymentDetailsScreen({super.key, required this.saleDate});
  final String saleDate;

  @override
  PaymentDetailsState createState() => PaymentDetailsState();
}

class PaymentDetailsState extends ConsumerState<PaymentDetailsScreen> {
  int? petrolpumpID;

  @override
  initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  bool _isInitialized = false;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    Utils.printLog("Login User ID $userId");
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      _isInitialized = true;
    });
  }

  Widget _buildInfoRow(String label, String value, {bool isCurrency = false}) {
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
              alignment: Alignment.topRight,
              child: Text(
                isCurrency ? "₹ $value" : value,
                style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(String fileName, String imageUrls) {
    return GestureDetector(
      onTap: () {
        // Handle file attachment tap, e.g., open the file
        Utils.printLog("File tapped: $fileName");
        NavUtil.navigateToPushScreen(
          context,
          ImagePreviewPage(imageUrls: [imageUrls]),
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
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(PayMentDetailSaleCalculation payment) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
              _buildInfoRow("Amount", payment.amount.toString(),
                  isCurrency: true),
            if (payment.carryForward != null)
              _buildInfoRow("Carry Forward", payment.carryForward.toString(),
                  isCurrency: true),
            if (payment.paymentImageFile != null)
       if(payment.paymentType!="Cash")       _buildFileAttachment(
                  payment.paymentImageFile ?? '', payment.paymentImage ?? ''),
          ],
        ),
      ),
    );
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Center(child: ColorLoader3());
    }
    final tabParams = jsonEncode({
      'partUrl':
          "efuel/salesCalculation/payment?petrolPumpId=$petrolPumpId&date=${widget.saleDate}",
    });

    final expensesSaleCalculation =
        ref.watch(getSaleCalculationPaymentDetail(tabParams));

    return expensesSaleCalculation.when(
      data: (data) {
        final payments = data;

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
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 5,
          ),
          itemBuilder: (context, index) {
            final item = payments[index];
            return _buildCard(item);
          },
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (error, _) {
        Utils.printLog("Pased Error $error");
        return Center(
          child: Text(
            "No Payment Data Available",
            // error.toString(),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              FontWeight.w500,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
        );
      },
    );
  }
}
