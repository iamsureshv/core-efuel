import 'dart:convert';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:intl/intl.dart';

class CreditDetailsTab extends ConsumerWidget {
  const CreditDetailsTab({super.key});

  void _showBottomDetails(BuildContext context, Map<String, dynamic> entry) {
    Utils.printLog("$entry");
    final List fuel = entry['fuel'] ?? [];
    final List nonFuel = entry['non_fuel'] ?? [];

    showModalBottomSheet(
      context: context,
      backgroundColor: Constant.WHITE_PRIMARY,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.horizontal_rule, size: 30),
              const SizedBox(height: 10),
              ...fuel.map((item) => _buildDetailRow(
                    "Fuel",
                    item.toString(),
                    "",
                    context,
                  )),
              if (fuel.isNotEmpty && nonFuel.isNotEmpty) const Divider(),
              ...nonFuel.map((item) => _buildDetailRow(
                    "Non-fuel",
                    item.toString(),
                    "",
                    context,
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(
      String title, String subtitle, String amount, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                subtitle,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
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
              flex: 2,
              child: Text(
                amount,
                textAlign: TextAlign.right,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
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
                              entry["name"] ?? '',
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
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Expanded(
                            flex: 3,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  "₹ ${entry["amount"] ?? 0}",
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

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final formattedDate = getFormattedDate(now);
    final tabParams = jsonEncode({
      'partUrl':
          "${NetworkUrl.creditsaleCalculationUrl}?date=$formattedDate&petrolPumpId=2",
    });

    final expensesSaleCalculation =
        ref.watch(getCreditSaleCalCulation(tabParams));

    return expensesSaleCalculation.when(
      data: (response) {
        final data = response.data;

        if (data == null) {
          return const Center(child: Text("No data available."));
        }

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
                      'fuel': e.fuel ?? [],
                      'non_fuel': e.nonFuel ?? [],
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
