// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:efuelsoft/utility/constant.dart'; 

// class CustomElevatedButton extends StatelessWidget {
//   final String buttonText;
//   final Future<void> Function(BuildContext context) onPressed;
//   final Alignment alignment; 

//   const CustomElevatedButton({
//     Key? key,
//     required this.buttonText,
//     required this.onPressed,
//     this.alignment = Alignment.bottomCenter,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: alignment,     
//       child: Container(
//         width: Constant.CONTAINER_SIZE_150,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_15),
//           gradient: const LinearGradient(
//             colors: [Constant.blue, Constant.blueAccent],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: ElevatedButton(
//           onPressed: () => onPressed(context),
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Constant.transparent,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_15),
//             ),
//             padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
//           ),
//           child: Container(
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   buttonText,
//                   style: TextStyle(
//                     color: Constant.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: Constant.CONTAINER_SIZE_18,
//                   ),
//                 ),
//                 SizedBox(width: Constant.CONTAINER_SIZE_10),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/utility/constant.dart';

class CustomElevatedButton extends StatelessWidget {
  final String buttonText;
  final Future<void> Function(BuildContext context) onPressed;
  final Alignment alignment;
  final LinearGradient? gradient; // Optional gradient parameter
  final Color? textColor; // Optional text color parameter

  const CustomElevatedButton({
    Key? key,
    required this.buttonText,
    required this.onPressed,
    this.alignment = Alignment.bottomCenter,
    this.gradient, // Default gradient can be passed here
    this.textColor, // Default text color can be passed here
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use the provided gradient, or fall back to a default gradient
    final LinearGradient finalGradient = gradient ??
        const LinearGradient(
          colors: [Constant.blue, Constant.blueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

    // Use the provided text color, or fall back to Constant.white
    final Color finalTextColor = textColor ?? Constant.white;

    return Align(
      alignment: alignment,
      child: Container(
        width: Constant.CONTAINER_SIZE_150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_15),
          gradient: finalGradient, 
        ),
        child: ElevatedButton(
          onPressed: () => onPressed(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Constant.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_15),
            ),
            padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
          ),
          child: Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  buttonText,
                  style: TextStyle(
                    color: finalTextColor, // Apply the text color here
                    fontWeight: FontWeight.bold,
                    fontSize: Constant.CONTAINER_SIZE_18,
                  ),
                ),
                SizedBox(width: Constant.CONTAINER_SIZE_10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
