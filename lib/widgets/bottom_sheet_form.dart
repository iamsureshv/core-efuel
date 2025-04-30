import 'package:efuelsoft/Screens/admin/purchase/add_fuel_types_data_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelInputDialog extends ConsumerStatefulWidget {
  final String fuelType;
  final Widget child;

  const FuelInputDialog({
    super.key,
    required this.fuelType,
    required this.child,
  });

  @override
  ConsumerState<FuelInputDialog> createState() => _FuelInputDialogState();
}

class _FuelInputDialogState extends ConsumerState<FuelInputDialog>
    with WidgetsBindingObserver {
  double keyboardHeight = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final newKeyboardHeight = WidgetsBinding.instance.window.viewInsets.bottom /
        WidgetsBinding.instance.window.devicePixelRatio;
    setState(() {
      keyboardHeight = newKeyboardHeight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.only(bottom: keyboardHeight),
        child: Material(
          color: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Bottom Sheet
              Container(
                margin: const EdgeInsets.only(
                    top: 45), // add extra padding for close button space
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: widget.child,
              ),

              Positioned(
                top: 0,
                right: 16,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.close, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// class FuelInputDialog extends ConsumerStatefulWidget {
//   final String fuelType;
//   final Widget child;

//   const FuelInputDialog(
//       {super.key, required this.fuelType, required this.child});

//   @override
//   ConsumerState<FuelInputDialog> createState() => _FuelInputDialogState();
// }

// class _FuelInputDialogState extends ConsumerState<FuelInputDialog>
//     with WidgetsBindingObserver {
//   double keyboardHeight = 0.0;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeMetrics() {
//     final newKeyboardHeight = WidgetsBinding.instance.window.viewInsets.bottom /
//         WidgetsBinding.instance.window.devicePixelRatio;

//     setState(() {
//       keyboardHeight = newKeyboardHeight;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         // Bottom Sheet
//         Positioned(
//           bottom: 0,
//           left: 0,
//           right: 0,
//           child: AnimatedPadding(
//             duration: const Duration(milliseconds: 300),
//             padding: EdgeInsets.only(bottom: 0),
//             child: Material(
//               color: Colors.transparent,
//               child: Container(
//                 padding: const EdgeInsets.only(top: 20),
//                 decoration: const BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//                 ),
//                 child: widget.child,
//               ),
//             ),
//           ),
//         ),

//         Positioned(
//           bottom: (keyboardHeight + 410),
//           right: 16,
//           child: GestureDetector(
//             onTap: () {
//               Navigator.of(context).pop();
//             },
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black26,
//                     blurRadius: 6,
//                   ),
//                 ],
//               ),
//               child: const Icon(Icons.close, size: 20),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
