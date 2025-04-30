import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SalesSummaryReporttab extends ConsumerStatefulWidget {
  const SalesSummaryReporttab({super.key});

  @override
  SalesSummaryReporttabState createState() => SalesSummaryReporttabState();
}

class SalesSummaryReporttabState extends ConsumerState<SalesSummaryReporttab> {
  /// General key-value row builder with optional highlight and auto negative detection
  Widget _buildKeyValueRow(String key, String value, {bool isHighlighted = false}) {
    final isNegative = value.contains('-');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              key,
              style: AppStyles.customTextStyle(
                context,
                isHighlighted ? Constant.BLACK_PRIMARY : Constant.BLACK_SECONDARY,
                isHighlighted ? Constant.FONT_WEIGHT_500 : Constant.FONT_WEIGHT_400,
                isHighlighted ? Constant.CONTAINER_SIZE_16 : Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(":", style: TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/svgs/rupee.svg", width: 18, height: 18),
                  const SizedBox(width: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isNegative ? Colors.red : Colors.black,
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKeyValueRow('Opening Balance', '30,000', isHighlighted: true),
          const SizedBox(height: 10),

          // Fuel Sales Section
          Text(
            "Fuel Sales",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          _buildKeyValueRow('MS (50 ltr)', '5,000'),
          _buildKeyValueRow('XP 95 (20 ltr)', '2,500'),
          _buildKeyValueRow('HSD (50 ltr)', '4,500'),
          _buildKeyValueRow('XG (20 ltr)', '2,000'),
          const SizedBox(height: 10),

          // Non-fuel Sales Section
          Text(
            "Non-fuel Sales",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          _buildKeyValueRow('Lubricant (2)', '2,000'),
          _buildKeyValueRow('Snack (30)', '500'),
          const SizedBox(height: 10),

          // Other transactions
          _buildKeyValueRow('Credit Payment Received', '3,000'),
          _buildKeyValueRow('Credit Given & Expenses', '-4,000'),
          _buildKeyValueRow('Expenses', '-1,000'),
        ],
      ),
    );
  }
}
