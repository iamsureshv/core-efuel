// import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_given_credit_bottom_sheet.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// // Separate providers for each double
// final totalCreditGivenProvider = StateProvider<double>((ref) => 0.0);
// final totalCreditReceivedProvider = StateProvider<double>((ref) => 0.0);
// final totalAdvanceSalaryProvider = StateProvider<double>((ref) => 0.0);

// class CreditDetailsTab extends ConsumerStatefulWidget {
//   const CreditDetailsTab({super.key, required this.saleDate});
//   final String? saleDate;

//   @override
//   CreditDetailsTabState createState() => CreditDetailsTabState();
// }

// class CreditDetailsTabState extends ConsumerState<CreditDetailsTab> {
//   int petrolPumpId = 0;
//   @override
//   void initState() {
//     super.initState();
//     fetchLoginUserDetails();
//   }

//   fetchLoginUserDetails() async {
//     final pumpId =
//         await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

//     setState(() {
//       petrolPumpId = pumpId;
//     });
//   }

//   Widget _buildCard({
//     required BuildContext context,
//     required String title,
//     required List<Map<String, dynamic>> entries,
//     bool showArrow = false,
//   }) {
//     return Container(
//       decoration: AppStyles.cardContainerDecoration(context),
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: AppStyles.customTextStyle(
//                 context,
//                 Constant.BLACK_PRIMARY,
//                 Constant.FONT_WEIGHT_600,
//                 Constant.CONTAINER_SIZE_20,
//               ),
//             ),
//             const SizedBox(height: 12),

//             // ✅ Show empty state if no entries
//             if (entries.isEmpty)
//               _buildNoDataText("No $title data available.")
//             else
//               ...List.generate(entries.length, (index) {
//                 final entry = entries[index];
//                 return Column(
//                   children: [
//                     InkWell(
//                       onTap: showArrow
//                           ? () => Utils.showAnimatedBottomDialog(
//                               context: context,
//                               header: "",
//                               child: ViewGivenCreditBottomSheet(entry: entry))
//                           : null,
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 6),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Expanded(
//                               flex: 3,
//                               child: Text(
//                                 entry["name"]?.toString() ?? '',
//                                 style: AppStyles.customTextStyle(
//                                   context,
//                                   Constant.BLACK_PRIMARY,
//                                   Constant.FONT_WEIGHT_400,
//                                   Constant.CONTAINER_SIZE_14,
//                                 ),
//                               ),
//                             ),
//                             const Padding(
//                               padding: EdgeInsets.symmetric(horizontal: 4),
//                               child: Text(":",
//                                   style:
//                                       TextStyle(fontWeight: FontWeight.bold)),
//                             ),
//                             Expanded(
//                               flex: 3,
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.end,
//                                 children: [
//                                   Text(
//                                     "₹ ${entry["amount"]?.toString() ?? '0'}",
//                                     style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_PRIMARY,
//                                       Constant.FONT_WEIGHT_500,
//                                       Constant.CONTAINER_SIZE_16,
//                                     ),
//                                   ),
//                                   if (showArrow) const SizedBox(width: 5),
//                                   if (showArrow)
//                                     const Icon(Icons.chevron_right, size: 18),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     if (index < entries.length - 1) const DividerWidget(),
//                   ],
//                 );
//               }),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildNoDataText(String message) {
//     return SizedBox(
//       height: Constant.CONTAINER_SIZE_50,
//       child: Center(
//         child: Text(
//           message,
//           style: AppStyles.customTextStyle(
//             context,
//             Constant.BLACK_SECONDARY,
//             Constant.FONT_WEIGHT_500,
//             Constant.CONTAINER_SIZE_18,
//           ),
//         ),
//       ),
//     );
//   }

//   String getFormattedDate(DateTime date) {
//     final DateFormat formatter = DateFormat('dd/MM/yyyy');
//     return formatter.format(date);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final tabParams = jsonEncode({
//       'partUrl':
//           "${NetworkUrl.creditsaleCalculationUrl}?date=${widget.saleDate}&petrolPumpId=$petrolPumpId",
//     });

//     final expensesSaleCalculation =
//         ref.watch(getCreditSaleCalCulation(tabParams));

//     return expensesSaleCalculation.when(
//       data: (response) {
//         final data = response.data;

//         if (data == null) {
//           return const Center(child: Text("No data available."));
//         }

//         final creditReceived = data.creditPaymentResponses
//                 ?.map((e) => {
//                       'name': e.name ?? '',
//                       'amount': e.amount ?? 0,
//                     })
//                 .toList() ??
//             [];

//         final creditGiven = data.creditResponses
//                 ?.map((e) => {
//                       'name': e.name ?? '',
//                       'amount': e.amount ?? 0,
//                       'fuel': e.fuel?.map((f) => f.toJson()).toList() ?? [],
//                       'non_fuel':
//                           e.nonFuel?.map((nf) => nf.toJson()).toList() ?? [],
//                     })
//                 .toList() ??
//             [];

//         final advanceSalary = data.advanceSalaryResponses
//                 ?.map((e) => {
//                       'name': e.userName ?? '',
//                       'amount': e.requestedAmount ?? 0,
//                     })
//                 .toList() ??
//             [];

//         // ✅ Compute totals
//         double totalCreditReceived = creditReceived.fold<double>(
//           0.0,
//           (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
//         );

//         double totalCreditGiven = creditGiven.fold<double>(
//           0.0,
//           (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
//         );

//         double totalAdvanceSalary = advanceSalary.fold<double>(
//           0.0,
//           (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
//         );

//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           if (!mounted) return; // ⛑ Prevent updates after dispose

//           ref.read(totalCreditGivenProvider.notifier).state = totalCreditGiven;
//           ref.read(totalCreditReceivedProvider.notifier).state =
//               totalCreditReceived;
//           ref.read(totalAdvanceSalaryProvider.notifier).state =
//               totalAdvanceSalary;
//         });

//         return Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: ListView(
//             children: [
//               _buildCard(
//                 context: context,
//                 title: "Credit Payment Received",
//                 entries: creditReceived,
//               ),
//               _buildCard(
//                 context: context,
//                 title: "Credit Given",
//                 entries: creditGiven,
//                 showArrow: true,
//               ),
//               _buildCard(
//                 context: context,
//                 title: "Advance Salary",
//                 entries: advanceSalary,
//               ),
//             ],
//           ),
//         );
//       },
//       loading: () => Center(child: ColorLoader3()),
//       error: (err, stack) => Center(child: Text("Error: $err")),
//     );
//   }
// }
import 'package:efuelsoft/Screens/admin/sales/sales_calculation/view_given_credit_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

// State providers for totals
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

  // 👉 GROUPED card builder
  Widget _buildGroupedCard({
    required BuildContext context,
    required String title,
    required Map<String, List<Map<String, dynamic>>> groupedEntries,
  }) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Title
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

            // Each payment type group
            ...groupedEntries.entries.expand((entry) {
              final paymentType = entry.key;
              final entries = entry.value;

              return [
                // Group Title (e.g. Online, Cash)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                   paymentType=="Online Payment" ?"Online"   :   paymentType,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),

                // Entries
                ...List.generate(entries.length, (index) {
                  final entry = entries[index];
                  return Column(
                    children: [
                      Padding(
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
                              child: Text(":", style: TextStyle(fontWeight: FontWeight.bold)),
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
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (index < entries.length - 1) const DividerWidget(),
                    ],
                  );
                }),
              ];
            }),
          ],
        ),
      ),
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

            if (entries.isEmpty)
              _buildNoDataText("No $title data available.")
            else
              ...List.generate(entries.length, (index) {
                final entry = entries[index];
                return Column(
                  children: [
                    InkWell(
                      onTap: showArrow
                          ? () => Utils.showAnimatedBottomDialog(
                              context: context,
                              header: "",
                              child: ViewGivenCreditBottomSheet(entry: entry))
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
                              child: Text(":", style: TextStyle(fontWeight: FontWeight.bold)),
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
                    if (index < entries.length - 1) const DividerWidget(),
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

        // Grouped Credit Received
       final groupedCreditReceived = <String, List<Map<String, dynamic>>>{};

for (var entry in data.creditPaymentResponses ?? []) {
  Utils.printLog(" entry.paymentType   ::: ${entry.paymentType}");
  final paymentType = entry.paymentType ?? 'Unknown';

  groupedCreditReceived.putIfAbsent(paymentType, () => []);
  groupedCreditReceived[paymentType]!.add({
    'name': entry.name ?? '',
    'amount': entry.amount ?? 0.0,
    'paymentType': paymentType,
  });
}


        final creditGiven = data.creditResponses
                ?.map((e) => {
                      'name': e.name ?? '',
                      'amount': e.amount ?? 0,
                      'fuel': e.fuel?.map((f) => f.toJson()).toList() ?? [],
                      'non_fuel':
                          e.nonFuel?.map((nf) => nf.toJson()).toList() ?? [],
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

        // Totals
        // double totalCreditReceived = groupedCreditReceived.values.expand((list) => list).fold<double>(
        //   0.0,
        //   (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        // );
        double totalCreditReceived = groupedCreditReceived['Cash Hand Over to the Owner']
        ?.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        ) ??
    0.0;

        double totalCreditGiven = creditGiven.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        );

        double totalAdvanceSalary = advanceSalary.fold<double>(
          0.0,
          (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0.0),
        );

        // Update providers
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(totalCreditGivenProvider.notifier).state = totalCreditGiven;
          ref.read(totalCreditReceivedProvider.notifier).state = totalCreditReceived;
          ref.read(totalAdvanceSalaryProvider.notifier).state = totalAdvanceSalary;
        });

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildGroupedCard(
                context: context,
                title: "Credit Payment",
                groupedEntries: groupedCreditReceived,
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
      loading: () =>  Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}
