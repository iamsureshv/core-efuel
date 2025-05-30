import 'package:efuelsoft/Screens/admin/profit_and_loss/profit_and_loss_list.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/strings_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:collection/collection.dart'; // for firstWhereOrNull

class PreviewProfitAndLossScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  final bool isEdit;

  const PreviewProfitAndLossScreen({
    Key? key,
    required this.data,
    required this.isEdit,
  }) : super(key: key);

  @override
  ConsumerState<PreviewProfitAndLossScreen> createState() =>
      _PreviewProfitAndLossScreenState();
}

class _PreviewProfitAndLossScreenState
    extends ConsumerState<PreviewProfitAndLossScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    final fuelInputs = data['fuelRevenueInputs'] ?? [];
    final nonFuelInputs = data['nonFuelRevenueInputs'] ?? [];
    final expenseInputs = data['profitLossExpenseInputs'] ?? [];
    final totalFuelRevenue = data['totalFuelRevenue'] ?? 0.0;
    final nonFuelRevenue = data['nonFuelRevenue'] ?? 0.0;
    final miscellaneous = data['miscellaneous'] ?? 0.0;
    final dealerMargin = data['dealerMargin'] ?? 0.0;
    final totalExpense = data['totalExpense'] ?? 0.0;
    final totalProfitAndLoss = data['totalProfitAndLoss'] ?? 0.0;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        surfaceTintColor: Constant.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        title: Text(
          "Preview",
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCard("Fuel Revenue", [
                    _buildAmountRow("Dealer Margin", dealerMargin),
                    ...fuelInputs.map<Widget>((item) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            item['fuelType'] ?? '',
                            style: AppStyles.customTextStyle(context,
                                Constant.BLACK_PRIMARY, FontWeight.w500, 16),
                          ),
                          _buildAmountRow(
                              "Sales Volume", "${item['salesVolume']} KL"),
                          const DividerWidget(),
                          _buildAmountRow("Sales Margin", item['salesMargin']),
                        ],
                      );
                    }).toList()
                  ]),
                  _buildCard("Non-fuel Revenue", [
                    ...List.generate(nonFuelInputs.length, (index) {
                      final item = nonFuelInputs[index];
                      return Column(
                        children: [
                          _buildAmountRow(
                              item['productType'] ?? '', item['amount']),
                          if (index != nonFuelInputs.length - 1)
                            const DividerWidget()
                        ],
                      );
                    }),
                  ]),
                  _buildCard("Miscellaneous", [
                    _buildAmountRow("Miscellaneous", miscellaneous),
                  ]),
                  _buildCard("Expense", [
                    ...List.generate(expenseInputs.length, (index) {
                      final item = expenseInputs[index];
                      return Column(
                        children: [
                          _buildAmountRow(
                              item['expenseType'] ?? '', item['expenseAmount']),
                          if (index != expenseInputs.length - 1)
                            const DividerWidget()
                        ],
                      );
                    }),
                  ]),
                  _buildCard("Total", [
                    _buildAmountRow("Dealer Margin", dealerMargin),
                    const DividerWidget(),
                    _buildAmountRow("Total Fuel Revenue", totalFuelRevenue),
                    const DividerWidget(),
                    _buildAmountRow("Total Non-fuel Revenue", nonFuelRevenue),
                    const DividerWidget(),
                    _buildAmountRow("Total Expense", "$totalExpense"),
                    const DividerWidget(),
                    _buildAmountRow("Miscellaneous", "$miscellaneous"),
                  ]),
                ],
              ),
            ),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, totalProfitAndLoss),
    );
  }

  Widget _buildBottomBar(BuildContext context, double totalProfitAndLoss) {
    return Container(
      height: Constant.CONTAINER_SIZE_110,
      color: Constant.WHITE_PRIMARY,
      padding: EdgeInsets.symmetric(
        horizontal: Constant.CONTAINER_SIZE_15,
        vertical: Constant.SIZE_05,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Profit/Loss",
                    style: AppStyles.customTextStyle(
                        context, Constant.BLACK_PRIMARY, FontWeight.w600, 18)),
                Text("₹ ${totalProfitAndLoss.toStringAsFixed(2)}",
                    style: AppStyles.customTextStyle(
                        context, Constant.GREEN_PRIMARY, FontWeight.w600, 20)),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _submitData(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff06883E),
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(Constant.CONTAINER_SIZE_10),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: Constant.CONTAINER_SIZE_12,
                ),
              ),
              child: Text(
                widget.isEdit ? "Update" : "Submit",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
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

  Widget _buildCard(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(title),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        title,
        style: AppStyles.customTextStyle(
            context, Constant.BLACK_PRIMARY, FontWeight.w600, 18),
      ),
    );
  }

  Widget _buildAmountRow(String label, dynamic amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(label,
                  style: AppStyles.customTextStyle(
                      context, Constant.BLACK_SECONDARY, FontWeight.w400, 14))),
          Text("₹ ${amount.toString()}",
              style: AppStyles.customTextStyle(
                  context, Constant.BLACK_PRIMARY, FontWeight.w500, 16)),
        ],
      ),
    );
  }

  Future<void> _submitData() async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_SUBMISSION,
      message:
          'Do you want to submit this data? Make sure all fields are filled accurately before proceeding',
      onConfirm: () async {
        final networkConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();

        if (!networkConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        try {
          setState(() => _isLoading = true);

          final raw = widget.data;

          // First, find the Licenses Fee entry (case‐insensitive)
          final licensesEntry =
              (raw["profitLossExpenseInputs"] as List<dynamic>?)
                  ?.cast<Map<String, dynamic>>()
                  .firstWhereOrNull((e) =>
                      (e["expenseType"] as String?)
                          ?.toLowerCase()
                          .contains("license") ==
                      true);

          final profitLossExpenseInputs = licensesEntry != null
              ? [
                  {
                    "id": licensesEntry["id"],
                    "expenseAmount": licensesEntry["expenseAmount"],
                    "expenseType": licensesEntry["expenseType"],
                  }
                ]
              : <Map<String, dynamic>>[];

          Map<String, dynamic> updatePayload = {
            "id": raw["id"],
            "dealerMargin": raw["dealerMargin"],
            "miscellaneous": raw["miscellaneous"],
            "totalProfitAndLoss": raw["profitAndLoss"] ?? raw["totalProfitAndLoss"],
            "totalFuelRevenue": raw["totalFuelRevenue"],
            "totalExpense": raw["totalExpense"],
            "profitLossExpenseInputs": profitLossExpenseInputs,
          };

          Utils.printLog("Editable Data $updatePayload");

          final params = {
            'jsonData': widget.isEdit ? updatePayload : raw,
            'url': widget.isEdit
                ? NetworkUrl.updateProfitLossUrl
                : NetworkUrl.createProfitLossUrl,
          };

          Utils.printLog("Submitting JSON Params: $params");

          final responseData = await ref.read(
            widget.isEdit
                ? updateCsoReportRequestProvider(params).future
                : createCsoReportRequestProvider(params).future,
          );

          if (responseData != null) {
            String? message = responseData.message?.isNotEmpty == true
                ? responseData.message
                : responseData.error;

            if (message != null && message.isNotEmpty) {
              // ignore: use_build_context_synchronously
              Utils.showToasts(message, context, ToastGravity.CENTER);
              ref.invalidate(getProfitAndLossProvider);
              NavUtil.navigateToWithReplacement(
                  // ignore: use_build_context_synchronously
                  context,
                  const ProfitAndLostList());
            }
          }
        } catch (e) {
          Utils.printLog('Error during submission: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }
}
