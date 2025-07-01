import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class PDFViewWidget extends StatelessWidget {
  final String filePath;

  const PDFViewWidget({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return PDFView(
      filePath: filePath,
      autoSpacing: true,
      enableSwipe: true,
      swipeHorizontal: false,
      pageSnap: true,
      fitEachPage: true,
      fitPolicy: FitPolicy.BOTH,
    );
  }
}
