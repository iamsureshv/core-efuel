import 'package:flutter/material.dart';

class DottedHorizontalDivider extends StatelessWidget {
  final double height;
  final double spacing;
  final Color color;

  const DottedHorizontalDivider({
    super.key,
    this.height = 1,
    this.spacing = 4,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity, // <-- Add this line
      child: CustomPaint(
        painter: DottedLinePainter(
          isVertical: false,
          color: color,
          spacing: spacing,
        ),
      ),
    );
  }
}

class DottedVerticalDivider extends StatelessWidget {
  final double width;
  final double spacing;
  final Color color;
  final double height;

  const DottedVerticalDivider({
    super.key,
    this.width = 1,
    this.spacing = 4,
    this.color = Colors.grey,
    this.height = 100, // <-- Default height
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height, // <-- Add this line
      child: CustomPaint(
        painter: DottedLinePainter(
          isVertical: true,
          color: color,
          spacing: spacing,
        ),
      ),
    );
  }
}

class DottedLinePainter extends CustomPainter {
  final bool isVertical;
  final Color color;
  final double spacing;
  final double dashLength; // <-- New parameter

  DottedLinePainter({
    required this.isVertical,
    required this.color,
    required this.spacing,
    this.dashLength = 6, // <-- Default dash length
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = isVertical ? size.width : size.height;

    double max = isVertical ? size.height : size.width;
    double current = 0;

    while (current < max) {
      if (isVertical) {
        canvas.drawLine(
          Offset(0, current),
          Offset(0, current + dashLength), // <-- Use dashLength
          paint,
        );
      } else {
        canvas.drawLine(
          Offset(current, 0),
          Offset(current + dashLength, 0), // <-- Use dashLength
          paint,
        );
      }
      current += dashLength + spacing;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


// class DottedLinePainter extends CustomPainter {
//   final bool isVertical;
//   final Color color;
//   final double spacing;

//   DottedLinePainter({
//     required this.isVertical,
//     required this.color,
//     required this.spacing,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = isVertical ? size.width : size.height;

//     double max = isVertical ? size.height : size.width;
//     double current = 0;

//     while (current < max) {
//       if (isVertical) {
//         canvas.drawLine(Offset(0, current), Offset(0, current + 2), paint);
//       } else {
//         canvas.drawLine(Offset(current, 0), Offset(current + 2, 0), paint);
//       }
//       current += spacing;
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
