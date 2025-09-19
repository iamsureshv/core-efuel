import 'dart:io';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PDFViewWidget extends StatelessWidget {
  final String filePath;

  const PDFViewWidget({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    if (filePath.isEmpty || !File(filePath).existsSync()) {
      return const Center(child: Text("PDF file not found"));
    }
    return SfPdfViewer.file(File(filePath));
  }
}

class PDFUrlViewWidget extends StatelessWidget {
  final String filePath;

  const PDFUrlViewWidget({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    if (filePath.isEmpty) {
      return const Center(child: Text("Invalid PDF URL"));
    }
    return SfPdfViewer.network(filePath);
  }
}



// import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
// import 'package:efuelsoft/common/app_imports.dart';

// class PDFViewWidget extends StatelessWidget {
//   final String filePath;

//   const PDFViewWidget({super.key, required this.filePath});

//   @override
//   Widget build(BuildContext context) {
//     return SfPdfViewer.file(
//       File(filePath),
//     );
//   }
// }

// class PDFUrlViewWidget extends StatelessWidget {
//   final String filePath;

//   const PDFUrlViewWidget({super.key, required this.filePath});

//   @override
//   Widget build(BuildContext context) {
//     return SfPdfViewer.network(filePath);
//   }
// }
