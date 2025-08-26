import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/creditSaleCalculation.dart';

// Separate providers for each double
final totalCreditGivenProvider = StateProvider<double>((ref) => 0.0);
final totalCreditReceivedProvider = StateProvider<double>((ref) => 0.0);
final totalAdvanceSalaryProvider = StateProvider<double>((ref) => 0.0);

class CreditDetailsTab extends ConsumerStatefulWidget {
  const CreditDetailsTab({super.key, required this.saleDate});
  final String? saleDate;

  @override
  CreditDetailsTabState createState() => CreditDetailsTabState();
}

class CreditDetailsTabState extends ConsumerState<CreditDetailsTab> {
  int petrolPumpId = 0;
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  fetchLoginUserDetails() async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    setState(() {
      petrolPumpId = pumpId;
    });
  }

  void _showBottomDetails(BuildContext context, Map<String, dynamic> entry) {
    final List<Fuel> fuels = (entry['fuel'] as List?)
            ?.map((e) => e is Fuel ? e : Fuel.fromJson(e))
            .toList() ??
        [];

    final List<NonFuel> nonFuels = (entry['non_fuel'] as List?)
            ?.map((e) => e is NonFuel ? e : NonFuel.fromJson(e))
            .toList() ??
        [];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                const SizedBox(height: 8),
                ...fuels.map((fuel) => _buildDetailRow(
                      "${fuel.fuelType} (${fuel.quantity})",
                      "",
                      "${fuel.creditAmount}",
                      context,
                    )),
                const SizedBox(height: 8),
                const DividerWidget(),
                const SizedBox(height: 8),
                Text(
                  "Non Fuel",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                const SizedBox(height: 8),
                ...nonFuels.map((nf) => _buildDetailRow(
                      nf.productName ?? "",
                      "Qty: ${nf.quantity}",
                      "${nf.creditAmount}",
                      context,
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required List<Map<String, dynamic>> entries,
    bool showArrow = false,
  }) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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

            // ✅ Show empty state if no entries
            if (entries.isEmpty)
              _buildNoDataText("No $title data available.")
            else
              ...List.generate(entries.length, (index) {
                final entry = entries[index];
                return Column(
                  children: [
                    InkWell(
                      onTap: showArrow
                          ? () => _showBottomDetails(context, entry)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                entry["name"]?.toString() ?? '',
                                style: AppStyles.customTextStyle(
                                  context,
                                  Constant.BLACK_PRIMARY,
                                  Constant.FONT_WEIGHT_400,
                                  Constant.CONTAINER_SIZE_14,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Text(":",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            Expanded(
                              flex: 3,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    "₹ ${entry["amount"]?.toString() ?? '0'}",
                                    style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_PRIMARY,
                                      Constant.FONT_WEIGHT_500,
                                      Constant.CONTAINER_SIZE_16,
                                    ),
                                  ),
                                  if (showArrow) const SizedBox(width: 5),
                                  if (showArrow)
                                    const Icon(Icons.chevron_right, size: 18),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index < entries.length - 1)
                      const Divider(height: 16, thickness: 1),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDataText(String message) {
    return SizedBox(
      height: Constant.CONTAINER_SIZE_50,
      child: Center(
        child: Text(
          message,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      String title, String subtitle, String amount, BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle.isNotEmpty) ...[
                Text(
                  subtitle,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                title,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ],
          ),
        ),
        const Text(":", style: TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SvgPicture.asset(ImageAndSvgUtils.RUPEE_SVG,
                    color: Constant.BLACK_PRIMARY, height: 10, width: 10),
                SizedBox(width: Constant.SIZE_04),
                Text(
                  amount,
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
        const SizedBox(height: 12),
      ],
    );
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl':
          "${NetworkUrl.creditsaleCalculationUrl}?date=${widget.saleDate}&petrolPumpId=$petrolPumpId",
    });

    final expensesSaleCalculation =
        ref.watch(getCreditSaleCalCulation(tabParams));

    return expensesSaleCalculation.when(
      data: (response) {
        final data = response.data;

        if (data == null) {
          return const Center(child: Text("No data available."));
        }

        // Build lists (your existing mapping)
        final creditReceived = data.creditPaymentResponses
                ?.map((e) => {
                      'name': e.name ?? '',
                      'amount': e.amount ?? 0,
                    })
                .toList() ??
            [];

        final creditGiven = data.creditResponses
                ?.map((e) => {
                      'name': e.name ?? '',
                      'amount': e.amount ?? 0,
                      'fuel': e.fuel?.map((f) => f.toJson()).toList() ??
                          [], // ✅ FIXED
                      'non_fuel':
                          e.nonFuel?.map((nf) => nf.toJson()).toList() ??
                              [], // ✅ FIXED
                    })
                .toList() ??
            [];

        final advanceSalary = data.advanceSalaryResponses
                ?.map((e) => {
                      'name': e.userName ?? '',
                      'amount': e.requestedAmount ?? 0,
                    })
                .toList() ??
            [];

        // ✅ Compute totals
        double totalCreditReceived = creditReceived.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        );

        double totalCreditGiven = creditGiven.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        );

        double totalAdvanceSalary = advanceSalary.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return; // ⛑ Prevent updates after dispose

          ref.read(totalCreditGivenProvider.notifier).state = totalCreditGiven;
          ref.read(totalCreditReceivedProvider.notifier).state =
              totalCreditReceived;
          ref.read(totalAdvanceSalaryProvider.notifier).state =
              totalAdvanceSalary;
        });

        //  WidgetsBinding.instance.addPostFrameCallback((_) {
        //   ref.read(totalCreditGivenProvider.notifier).state = totalCreditGiven;
        //   ref.read(totalCreditReceivedProvider.notifier).state =
        //       totalCreditReceived;
        //   ref.read(totalAdvanceSalaryProvider.notifier).state =
        //       totalAdvanceSalary;
        // });

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildCard(
                context: context,
                title: "Credit Payment Received",
                entries: creditReceived,
              ),
              _buildCard(
                context: context,
                title: "Credit Given",
                entries: creditGiven,
                showArrow: true,
              ),
              _buildCard(
                context: context,
                title: "Advance Salary",
                entries: advanceSalary,
              ),
            ],
          ),
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}
