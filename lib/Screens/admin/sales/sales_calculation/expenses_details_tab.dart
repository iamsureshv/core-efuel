import 'dart:convert';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// class FuelAndExpenseScreen extends ConsumerWidget {
//   const FuelAndExpenseScreen({super.key});

class FuelAndExpenseScreen extends ConsumerStatefulWidget {
  const FuelAndExpenseScreen({super.key});

  @override
  _FuelAndExpenseScreenState createState() => _FuelAndExpenseScreenState();
}

class _FuelAndExpenseScreenState extends ConsumerState<FuelAndExpenseScreen>
    with TickerProviderStateMixin {
  Widget _buildInfoRow(String title, String value, {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(
            title,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
          )),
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

  Widget _buildCard(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.cardContainerDecoration(context),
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
                Constant.FONT_WEIGHT_500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl': "efuel/salesCalculation/getsalesexpense?petrolPumpId=2",
    });

    final expensesSaleCalculation =
        ref.watch(getExpensesSaleCalculation(tabParams));

    return expensesSaleCalculation.when(
      data: (response) {
        Utils.printLog("ExpensesSaleCalculation ::: $response");
        Utils.printLog(
            "ExpensesSaleCalculation ::: ${jsonEncode(response.toJson())}");

        final dgFuelList = response.dgFuelingResponses ?? [];
        final otherExpensesList = response.otherExpenses ?? [];

        return ListView(
          children: [
            if (dgFuelList.isNotEmpty)
              _buildCard("DG Fuel", [
                _buildInfoRow("Volume", dgFuelList[0].volume.toString()),
                const DividerWidget(),
                _buildInfoRow("Amount", dgFuelList[0].amount.toString(),
                    isCurrency: true),
              ]),
            if (otherExpensesList.isNotEmpty)
              _buildCard("Expense", [
                for (final expense in otherExpensesList)
                  _buildInfoRow(expense.title ?? "", expense.amount.toString(),
                      isCurrency: true),
              ]),
            if ((response.advanceSalary ?? []).isNotEmpty)
              _buildCard("Advance Salary", [
                for (final salary in response.advanceSalary!)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(salary.userName ?? "",
                          salary.requestedAmount.toString(),
                          isCurrency: true),
                      // _buildInfoRow("Requested Amount", salary.requestedAmount.toString(), isCurrency: true),
                      // _buildInfoRow("Requested Date", salary.requestedDate ?? ""),
                      // _buildInfoRow("Purpose", salary.purpose ?? ""),
                      // const Divider(),
                    ],
                  ),
              ]),
          ],
        );
      },
      loading: () => Center(child: ColorLoader3()),
      error: (err, stack) => Center(child: Text("Error: $err")),
    );
  }
}
