import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:efuelsoft/common/app_imports.dart';

class PDFViewWidget extends StatelessWidget {
  final String filePath;

  const PDFViewWidget({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return SfPdfViewer.file(
      File(filePath),
    );
  }
}

class PDFUrlViewWidget extends StatelessWidget {
  final String filePath;

  const PDFUrlViewWidget({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return SfPdfViewer.network(filePath);
  }
}
