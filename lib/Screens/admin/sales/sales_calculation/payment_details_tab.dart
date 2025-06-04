import 'dart:convert';

import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/sharedPreferenceUtil.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class PaymentDetailsScreen extends ConsumerStatefulWidget {
  @override
  PaymentDetailsState createState() => PaymentDetailsState();
}

class PaymentDetailsState extends ConsumerState<PaymentDetailsScreen> {
  int? petrolpumpID;

  final List<Map<String, dynamic>> payments = const [
    {
      "title": "CCMS",
      "amount": "1000",
      "file": "IMG20241232_23232",
    },
    {
      "title": "ITPS",
      "amount": "2000",
      "file": "IMG20241232_67554",
    },
    {
      "title": "Paytm",
      "amount": "2000",
      "file": "IMG20241232_97867",
    },
  ];

  @override
  initState() {
    super.initState();
    FetchpetrolPumpID();
  }

  Widget _buildInfoRow(String label, String value, {bool isCurrency = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const Text(":", style: TextStyle(fontSize: 14)),
          Text(
            isCurrency ? "₹ $value" : value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(String fileName) {
    return Container(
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
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> payment) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            payment["title"],
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
            // style:
            //     const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
          ),
          const SizedBox(height: 12),
          _buildInfoRow("Amount", payment["amount"], isCurrency: true),
          _buildFileAttachment(payment["file"]),
        ]),
      ),
    );
  }

  String getFormattedDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(date);
  }

  FetchpetrolPumpID() async {
    //  var params = jsonEncode({
    //   'partUrl':
    //       "efuel/densityDetails/getAllDatesForSubmittedOrnot?petrolPumpId=$petrolpumpID",
    // });
    //   ref.invalidate(getDensityListProvider(params));
    await SharedPreferenceUtils.getIntValuesSF("PETROLPUMPID")
        .then((petrolpumpId) {
      Utils.printLog("petrolpumpId   ::: $petrolpumpId");
      setState(() {
        petrolpumpID = petrolpumpId;
        Utils.printLog("petrolpumpID   ::: $petrolpumpID");
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabParams = jsonEncode({
      'partUrl':
          "/efuel/salesCalculation/payment?petrolPumpId=$petrolpumpID&date=$getFormattedDate",
    });

    final expensesSaleCalculation =
        ref.watch(getSaleCalculationPaymentDetail(tabParams));

    return ListView(
      children: payments.map(_buildCard).toList(),
    );
  }
}
