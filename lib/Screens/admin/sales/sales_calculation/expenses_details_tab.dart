import 'dart:convert';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelAndExpenseScreen extends ConsumerWidget {
  const FuelAndExpenseScreen({super.key});

  Widget _buildInfoRow(String title, String value, {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          const Text(":", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                isCurrency ? "₹ $value" : value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabParams = jsonEncode({
      'partUrl': "efuel/salesCalculation/getsalesexpense?petrolPumpId=2",
    });

    final expensesSaleCalculation = ref.watch(getExpensesSaleCalculation(tabParams));

    return expensesSaleCalculation.when(
      data: (response) {
        Utils.printLog("ExpensesSaleCalculation ::: $response");
Utils.printLog("ExpensesSaleCalculation ::: ${jsonEncode(response.toJson())}");

        final dgFuelList = response.dgFuelingResponses??[];
        final otherExpensesList = response.otherExpenses??[];

        return ListView(
          children: [
            if (dgFuelList.isNotEmpty)
              _buildCard("DG Fuel", [
                _buildInfoRow("Volume", dgFuelList[0].volume.toString()),
                _buildInfoRow("Amount", dgFuelList[0].amount.toString(), isCurrency: true),
                Divider()
              ]),
            if (otherExpensesList.isNotEmpty)
              _buildCard("Expense", [
                for (final expense in otherExpensesList)
                  _buildInfoRow(expense.title??"", expense.amount.toString(), isCurrency: true),
                  Divider()
              ]),

                  if ((response.advanceSalary ?? []).isNotEmpty)
      _buildCard("Advance Salary", [
        for (final salary in response.advanceSalary!)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(salary.userName ?? "",  salary.requestedAmount.toString(), isCurrency: true),
              // _buildInfoRow("Requested Amount", salary.requestedAmount.toString(), isCurrency: true),
              // _buildInfoRow("Requested Date", salary.requestedDate ?? ""),
              // _buildInfoRow("Purpose", salary.purpose ?? ""),
              const Divider(),
            ],
          ),
      ]),
          ],
        );
      },
      loading: () =>  Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}
