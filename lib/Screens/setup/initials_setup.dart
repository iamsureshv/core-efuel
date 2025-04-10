import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider to manage expanded state
final expandedIndexProvider = StateProvider<int?>((ref) => null);

class InitialSetupScreen extends ConsumerStatefulWidget {
  const InitialSetupScreen({super.key});

  @override
  ConsumerState<InitialSetupScreen> createState() => _InitialSetupScreenState();
}

class _InitialSetupScreenState extends ConsumerState<InitialSetupScreen>
    with TickerProviderStateMixin {
  final List<String> titles = [
    'Pump Details',
    'Fuel Types',
    'Non-fuel Products',
    'Fuel Storage and Capacity',
    'Non-fuel Stock',
    'Operational Hours',
    'Fuel Price',
    'Dealer Margin',
    'Admin Approvals',
    'Transaction',
  ];

  @override
  Widget build(BuildContext context) {
    final expandedIndex = ref.watch(expandedIndexProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Initial Setup', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Complete your initial setup to start managing your fuel station.",
                style: TextStyle(fontSize: 16),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                itemCount: titles.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final isExpanded = expandedIndex == index;

                  return Column(
                    children: [
                      ListTile(
                        onTap: () {
                          ref.read(expandedIndexProvider.notifier).state =
                              isExpanded ? null : index;
                        },
                        title: Text(
                          '${index + 1}. ${titles[index]}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        trailing: Icon(isExpanded ? Icons.remove : Icons.add),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: ClipRect(
                          child: isExpanded
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Expanded content for "${titles[index]}" goes here...',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      )
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF057A55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text("Continue", style: TextStyle(fontSize: 16)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}


// class _InitialSetupScreenState extends ConsumerState<InitialSetupScreen> {
//   final List<String> titles = [
//     'Pump Details',
//     'Fuel Types',
//     'Non-fuel Products',
//     'Fuel Storage and Capacity',
//     'Non-fuel Stock',
//     'Operational Hours',
//     'Fuel Price',
//     'Dealer Margin',
//     'Admin Approvals',
//     'Transaction',
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final expandedIndex = ref.watch(expandedIndexProvider);
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Initial Setup', style: TextStyle(color: Colors.black)),
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         elevation: 0,
//       ),
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Text(
//                 "Complete your initial setup to start managing your fuel station.",
//                 style: TextStyle(fontSize: 16),
//               ),
//             ),
//             const Divider(),
//             Expanded(
//               child: ListView.separated(
//                 itemCount: titles.length,
//                 separatorBuilder: (context, index) => const Divider(height: 1),
//                 itemBuilder: (context, index) {
//                   final isExpanded = expandedIndex == index;
//                   return Column(
//                     children: [
//                       ListTile(
//                         onTap: () {
//                           ref.read(expandedIndexProvider.notifier).state =
//                               isExpanded ? null : index;
//                         },
//                         title: Text(
//                           '${index + 1}. ${titles[index]}',
//                           style: const TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 16),
//                         ),
//                         trailing: Icon(isExpanded ? Icons.remove : Icons.add),
//                       ),
//                       if (isExpanded)
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Container(
//                             width: double.infinity,
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: Colors.grey[100],
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Text(
//                               'Expanded content for "${titles[index]}" goes here...',
//                               style: const TextStyle(fontSize: 14),
//                             ),
//                           ),
//                         ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 50,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF057A55),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   onPressed: () {},
//                   child: const Text("Continue", style: TextStyle(fontSize: 16)),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
