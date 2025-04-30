
// import 'package:efuelsoft/utility/constant.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class CreditDetailsTab extends ConsumerWidget {
 

//   final List<Map<String, dynamic>> paymentData = const [
//     {
//       "title": "Credit Payment Received",
//       "showArrow": false,
//       "entries": [
//         {"name": "Kiran Kumar", "amount": 1000},
//         {"name": "Suresh Kumar", "amount": 1000},
//       ],
//       "total": 2000,
//     },
//     {
//       "title": "Credit Given",
//       "showArrow": true,
//       "entries": [
//         {"name": "Kiran Kumar", "amount": 2000},
//         {"name": "Suresh Kumar", "amount": 3000},
//         {"name": "Shreedhar", "amount": 1000},
//       ],
//     },
//     {
//       "title": "Advance Salary",
//       "showArrow": false,
//       "entries": [
//         {"name": "Karan Karthick", "amount": 1000},
//       ],
//     },
//   ];

//   @override
//   Widget build(BuildContext context , WidgetRef ref) {
//     return
    
//      Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: ListView.builder(
//           itemCount: paymentData.length,
//           itemBuilder: (context, index) {
//             final data = paymentData[index];
//             return Card(
//               color: Constant.WHITE_PRIMARY,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               margin: const EdgeInsets.only(bottom: 16),
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       data["title"],
//                       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 12),
//                     ...data["entries"].map<Widget>((entry) {
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(vertical: 6),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Expanded(child: Text(entry["name"])),
//                             Row(
//                               children: [
//                                 Text(
//                                   "₹ ${entry["amount"]}",
//                                   style: const TextStyle(
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                                 if (data["showArrow"])
//                                   const Icon(Icons.chevron_right, size: 18)
//                               ],
//                             )
//                           ],
//                         ),
//                       );
//                     }).toList(),
//                     if (data["total"] != null) const Divider(),
//                     if (data["total"] != null)
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           const Text(
//                             'Shreedhar',
//                             style: TextStyle(fontWeight: FontWeight.w600),
//                           ),
//                           Text(
//                             '₹ ${data["total"]}',
//                             style: const TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold),
//                           )
//                         ],
//                       )
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       );
    
//   }
// }



// import 'package:efuelsoft/utility/constant.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class CreditDetailsTab extends ConsumerWidget {
//   const CreditDetailsTab({super.key});

//   final List<Map<String, dynamic>> creditReceived = const [
//     {"name": "Kiran Kumar", "amount": 1000},
//     {"name": "Suresh Kumar", "amount": 1000},
//   ];

//   final List<Map<String, dynamic>> creditGiven = const [
//     {"name": "Kiran Kumar", "amount": 2000},
//     {"name": "Suresh Kumar", "amount": 3000},
//     {"name": "Shreedhar", "amount": 1000},
//   ];

//   final List<Map<String, dynamic>> advanceSalary = const [
//     {"name": "Karan Karthick", "amount": 1000},
//   ];

//   Widget _buildCard({
//     required String title,
//     required List<Map<String, dynamic>> entries,
//     bool showArrow = false,
//     int? total,
//   }) {
//     return Card(
//       color: Constant.WHITE_PRIMARY,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             ...List.generate(entries.length, (index) {
//               final entry = entries[index];
//               return Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 6),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(child: Text(entry["name"])),
//                         Row(
//                           children: [
//                             Text(
//                               "₹ ${entry["amount"]}",
//                               style: const TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                             if (showArrow)
//                               const Icon(Icons.chevron_right, size: 18),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (index < entries.length - 1)
//                     const Divider(height: 16, thickness: 1),
//                 ],
//               );
//             }),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: ListView(
//         children: [
//           _buildCard(title: "Credit Payment Received", entries: creditReceived, total: 2000),
//           _buildCard(title: "Credit Given", entries: creditGiven, showArrow: true),
//           _buildCard(title: "Advance Salary", entries: advanceSalary),
//         ],
//       ),
//     );
//   }
// }

import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreditDetailsTab extends ConsumerWidget {
  const CreditDetailsTab({super.key});

  final List<Map<String, dynamic>> creditReceived = const [
    {"name": "Kiran Kumar", "amount": 1000},
    {"name": "Suresh Kumar", "amount": 1000},
  ];

  final List<Map<String, dynamic>> creditGiven = const [
    {"name": "Kiran Kumar", "amount": 2000},
    {"name": "Suresh Kumar", "amount": 3000},
    {"name": "Shreedhar", "amount": 1000},
  ];

  final List<Map<String, dynamic>> advanceSalary = const [
    {"name": "Karan Karthick", "amount": 1000},
  ];

  void _showBottomDetails(BuildContext context, Map<String, dynamic> entry) {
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
              _buildDetailRow("Fuel", "MS (10 ltr)", "₹ 1,000", context),
              const Divider(),
              _buildDetailRow("Non-fuel", "Castrol\nMagnetic 5W-30 Oil Full Synthetic (2)", "₹ 1,000", context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String title, String subtitle, String amount, BuildContext context) {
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
      ],
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required List<Map<String, dynamic>> entries,
    bool showArrow = false,
  }) {
    return Card(
      color: Constant.WHITE_PRIMARY,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                              entry["name"],
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Text(":", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          Expanded(
                            flex: 2,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  "₹ ${entry["amount"]}",
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
  }
}

