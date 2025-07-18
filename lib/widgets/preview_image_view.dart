import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/pdf_viewer_widget.dart';
import 'package:photo_view/photo_view.dart';

class ImagePreviewPage extends StatefulWidget {
  final List<Object?> imageUrls;

  final int initialIndex;

  const ImagePreviewPage({
    Key? key,
    required this.imageUrls,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<ImagePreviewPage> createState() => _ImagePreviewPageState();
}

class _ImagePreviewPageState extends State<ImagePreviewPage> {
  late PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isSingle = widget.imageUrls.length == 1;

    return Scaffold(
      backgroundColor: Constant.BLACK_PRIMARY,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return buildSmartPhotoView(widget.imageUrls[index]);
            },
          ),

          // Close Button
          Positioned(
            top: 50,
            right: 20,
            child: GestureDetector(
              onTap: () => NavUtil.onBackPressed(context),
              child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG,
                  height: 15, width: 15, color: Constant.WHITE_PRIMARY),
            ),
          ),
          // Arrows and index indicator (if multiple images)
          if (!isSingle)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      color: Constant.BLACK_SECONDARY_1,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(Constant.SIZE_06),
                    ),
                    // decoration: AppStyles.listCardContainerDecoration(context),
                    child: IconButton(
                      icon: SvgPicture.asset(
                          ImageAndSvgUtils.ARROW_BACKWORD_IOS,
                          height: 15,
                          width: 15,
                          color: Constant.WHITE_PRIMARY),
                      color: Colors.white,
                      onPressed: () {
                        if (_currentIndex > 0) {
                          _controller.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "${_currentIndex + 1}/${widget.imageUrls.length}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 15),
                  Container(
                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      color: Constant.BLACK_SECONDARY_1,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(Constant.SIZE_06),
                    ),
                    child: IconButton(
                      icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS,
                          height: 15, width: 15, color: Constant.WHITE_PRIMARY),
                      color: Colors.white,
                      onPressed: () {
                        if (_currentIndex < widget.imageUrls.length - 1) {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Widget buildSmartPhotoView(dynamic source) {
  //   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  //   try {
  //     if (source == null) {
  //       return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     String path = source.toString();

  //     // Check if it's a raw base64 PDF
  //     if (path.startsWith('JVBER')) {
  //       // Decode base64
  //       final pdfBytes = base64Decode(path);
  //       final tempDir = Directory.systemTemp;
  //       final file = File('${tempDir.path}/temp_invoice.pdf');
  //       file.writeAsBytesSync(pdfBytes);
  //       return PDFViewWidget(filePath: file.path);
  //     }

  //     // Check if it's a base64 image
  //     if (path.startsWith('data:image') ||
  //         (path.length > 100 && !path.startsWith('http'))) {
  //       final base64Str = path.contains(',') ? path.split(',').last : path;
  //       return PhotoView(
  //         imageProvider: MemoryImage(base64Decode(base64Str)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Local file
  //     if (File(path).existsSync()) {
  //       return PhotoView(
  //         imageProvider: FileImage(File(path)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Network image
  //     if (path.startsWith('http')) {
  //       return PhotoView(
  //         imageProvider: NetworkImage(path),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }
  //   } catch (_) {}

  //   return _buildPlaceholderPhotoView(placeholder);
  // }

  Widget buildSmartPhotoView(dynamic source) {
    const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

    try {
      if (source == null) {
        return _buildPlaceholderPhotoView(placeholder);
      }

      File? file;

      if (source is File) {
        file = source;
      } else if (source is String) {
        if (source.trim().startsWith('JVBER')) {
          // Base64 encoded PDF
          final pdfBytes = base64Decode(source);
          final tempDir = Directory.systemTemp;
          file = File('${tempDir.path}/temp_invoice.pdf')
            ..writeAsBytesSync(pdfBytes);
        } else {
          final f = File(source);
          if (f.existsSync()) file = f;
        }
      }

      if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
        return PDFViewWidget(filePath: file.path);
      }

      if (file != null) {
        return PhotoView(
          imageProvider: FileImage(file),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }

      // Base64 image
      if (source is String &&
          (source.startsWith('data:image') ||
              (source.length > 100 && !source.startsWith('http')))) {
        final base64Str =
            source.contains(',') ? source.split(',').last : source;
        return PhotoView(
          imageProvider: MemoryImage(base64Decode(base64Str)),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }

      // Network
      if (source is String && source.startsWith('http')) {
        return PhotoView(
          imageProvider: NetworkImage(source),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }
    } catch (e) {
      debugPrint('Error rendering image/pdf: $e');
    }

    return _buildPlaceholderPhotoView(placeholder);
  }

  // Widget buildSmartPhotoView(dynamic source) {
  //   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  //   try {
  //     if (source == null) {
  //       return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     // Handle File object properly
  //     if (source is File) {
  //       return PhotoView(
  //         imageProvider: FileImage(source),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     String path = source.toString();

  //     if (path.isNotEmpty && path.toLowerCase().endsWith('.pdf')) {
  //       return PDFViewWidget(filePath: path);
  //     }

  //     // Raw base64 PDF
  //     if (path.startsWith('JVBER')) {
  //       final pdfBytes = base64Decode(path);
  //       final tempDir = Directory.systemTemp;
  //       final file = File('${tempDir.path}/temp_invoice.pdf');
  //       file.writeAsBytesSync(pdfBytes);
  //       return PDFViewWidget(filePath: file.path);
  //     }

  //     // base64 image
  //     if (path.startsWith('data:image') ||
  //         (path.length > 100 && !path.startsWith('http'))) {
  //       final base64Str = path.contains(',') ? path.split(',').last : path;
  //       return PhotoView(
  //         imageProvider: MemoryImage(base64Decode(base64Str)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Local file path as string
  //     if (File(path).existsSync()) {
  //       return PhotoView(
  //         imageProvider: FileImage(File(path)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Network image
  //     if (path.startsWith('http')) {
  //       return PhotoView(
  //         imageProvider: NetworkImage(path),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }
  //   } catch (_) {}

  //   return _buildPlaceholderPhotoView(placeholder);
  // }

  Widget loadPDFViewWidget(String path) {
    // Check if the path is base64 PDF data (starts with 'JVBER')
    if (path.trim().startsWith('JVBER')) {
      try {
        final pdfBytes = base64Decode(path);
        final tempDir = Directory.systemTemp;
        final file = File('${tempDir.path}/temp_invoice.pdf');
        file.writeAsBytesSync(pdfBytes);
        return PDFViewWidget(filePath: file.path);
      } catch (e) {
        return Center(child: Text('Failed to load PDF: $e'));
      }
    }

    // Otherwise assume it's a local file path
    final file = File(path);
    if (file.existsSync()) {
      return PDFViewWidget(filePath: path);
    } else {
      return const Center(child: Text('PDF file not found.'));
    }
  }

  Widget _buildPlaceholderPhotoView(String assetPath) {
    return PhotoView(
      imageProvider: AssetImage(assetPath),
      backgroundDecoration: const BoxDecoration(color: Constant.BLACK_PRIMARY),
    );
  }

  Widget buildSmartImage(dynamic source) {
    const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG; // Your asset path

    try {
      if (source == null) {
        return Image.asset(placeholder, fit: BoxFit.contain);
      }

      // Handle File
      if (source is File) {
        return Image.file(source, fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
          return Image.asset(placeholder, fit: BoxFit.contain);
        });
      }

      // Convert to string if possible
      String path = source.toString();

      if (path.isEmpty) {
        return Image.asset(placeholder, fit: BoxFit.contain);
      }

      // Handle base64 with prefix
      if (path.startsWith('data:image')) {
        final base64Str = path.split(',').last;
        return Image.memory(base64Decode(base64Str), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
          return Image.asset(placeholder, fit: BoxFit.contain);
        });
      }

      // Handle raw base64
      if (path.length > 100 &&
          !path.startsWith('http') &&
          !File(path).existsSync()) {
        return Image.memory(base64Decode(path), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
          return Image.asset(placeholder, fit: BoxFit.contain);
        });
      }

      // Handle file path
      if (File(path).existsSync()) {
        return Image.file(File(path), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
          return Image.asset(placeholder, fit: BoxFit.contain);
        });
      }

      // Handle network URL
      if (path.startsWith('http')) {
        return Image.network(path, fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
          return Image.asset(placeholder, fit: BoxFit.contain);
        });
      }
    } catch (_) {
      // Any decoding or IO error
    }

    // Fallback
    return Image.asset(placeholder, fit: BoxFit.contain);
  }
}
