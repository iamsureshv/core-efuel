import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';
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
    Utils.printLog("the image data : ${widget.imageUrls.length}");
    Utils.printLog("images data :: ${widget.imageUrls.first}");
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

  Widget buildSmartPhotoView(dynamic source) {
  const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  try {
    if (source == null) {
      return _buildPlaceholderPhotoView(placeholder);
    }

    File? file;

    // --- 1. Local File ---
    if (source is File) {
      file = source;
    } else if (source is String) {
      // Base64 encoded PDF
      if (source.trim().startsWith('JVBER')) {
        final pdfBytes = base64Decode(source);
        final tempDir = Directory.systemTemp;
        file = File('${tempDir.path}/temp_invoice.pdf')
          ..writeAsBytesSync(pdfBytes);
      } else {
        final f = File(source);
        if (f.existsSync()) file = f;
      }
    }

    // --- 2. Local PDF ---
    if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
      return PDFViewWidget(filePath: file.path);
    }

    // --- 3. Local Image ---
    if (file != null) {
      return PhotoView(
        imageProvider: FileImage(file),
        backgroundDecoration:
            const BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    // --- 4. Base64 Image ---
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

    // --- 5. Network PDF ---
    if (source is String && source.toLowerCase().endsWith('.pdf')) {
      return PDFUrlViewWidget(filePath: BaseApiImage.baseImageUrl(source));
    }

    // --- 6. Network Image ---
    if (source is String && source.startsWith('http')) {
      return PhotoView(
        imageProvider: NetworkImage(BaseApiImage.baseImageUrl(source)),
        backgroundDecoration:
            const BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }
  } catch (e) {
    debugPrint('Error rendering image/pdf: $e');
  }

  // --- 7. Fallback ---
  return _buildPlaceholderPhotoView(placeholder);
}


//   Widget buildSmartPhotoView(dynamic source) {
//   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;
//   final url = BaseApiImage.baseImageUrl(source);

//   try {
//     if (source == null) {
//       return _buildPlaceholderPhotoView(placeholder);
//     }

//     File? file;

//     // --- 1. Local File ---
//     if (source is File) {
//       file = source;
//     } else if (source is String) {
//       if (source.trim().startsWith('JVBER')) {
//         // Base64 encoded PDF
//         final pdfBytes = base64Decode(source);
//         final tempDir = Directory.systemTemp;
//         file = File('${tempDir.path}/temp_invoice.pdf')
//           ..writeAsBytesSync(pdfBytes);
//       } else {
//         final f = File(source);
//         if (f.existsSync()) file = f;
//       }
//     }

//     // --- 2. Local PDF ---
//     if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
//       return PDFViewWidget(filePath: file.path);
//     }

//     // --- 3. Local Image ---
//     if (file != null) {
//       return PhotoView(
//         imageProvider: FileImage(file),
//         backgroundDecoration:
//             const BoxDecoration(color: Constant.BLACK_PRIMARY),
//       );
//     }

//     // --- 4. Base64 Image ---
//     if (source is String &&
//         (source.startsWith('data:image') ||
//             (source.length > 100 && !source.startsWith('http')))) {
//       final base64Str =
//           source.contains(',') ? source.split(',').last : source;
//       return PhotoView(
//         imageProvider: MemoryImage(base64Decode(base64Str)),
//         backgroundDecoration:
//             const BoxDecoration(color: Constant.BLACK_PRIMARY),
//       );
//     }

//     // --- 5. Network PDF ---
//     if (source is String && url.toLowerCase().endsWith('.pdf')) {
//       // Directly open PDFViewWidget with network URL
//       return PDFUrlViewWidget(filePath: url);
//     }

//     // --- 6. Network Image ---
//     if (source is String && url.startsWith('http')) {
//       return PhotoView(
//         imageProvider: NetworkImage(url),
//         backgroundDecoration:
//             const BoxDecoration(color: Constant.BLACK_PRIMARY),
//       );
//     }
//   } catch (e) {
//     debugPrint('Error rendering image/pdf: $e');
//   }

//   return _buildPlaceholderPhotoView(placeholder);
// }


  // Widget buildSmartPhotoView(dynamic source) {
  //   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;
  //   final url = BaseApiImage.baseImageUrl(source);

  //   try {
  //     if (source == null) {
  //       return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     File? file;

  //     if (source is File) {
  //       file = source;
  //     } else if (source is String) {
  //       if (source.trim().startsWith('JVBER')) {
  //         // Base64 encoded PDF
  //         final pdfBytes = base64Decode(source);
  //         final tempDir = Directory.systemTemp;
  //         file = File('${tempDir.path}/temp_invoice.pdf')
  //           ..writeAsBytesSync(pdfBytes);
  //       } else {
  //         final f = File(source);
  //         if (f.existsSync()) file = f;
  //       }
  //     }

  //     if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
  //       return PDFViewWidget(filePath: file.path);
  //     }

  //     if (file != null) {
  //       return PhotoView(
  //         imageProvider: FileImage(file),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Base64 image
  //     if (source is String &&
  //         (source.startsWith('data:image') ||
  //             (source.length > 100 && !source.startsWith('http')))) {
  //       final base64Str =
  //           source.contains(',') ? source.split(',').last : source;
  //       return PhotoView(
  //         imageProvider: MemoryImage(base64Decode(base64Str)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // Network
  //     if (source is String && url.startsWith('http')) {
  //       return PhotoView(
  //         imageProvider: NetworkImage(url),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('Error rendering image/pdf: $e');
  //   }

  //   return _buildPlaceholderPhotoView(placeholder);
  // }

  Widget loadPDFViewWidget(String path) {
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

    final file = File(path);
    if (file.existsSync()) {
      return PDFViewWidget(filePath: path);
    } else {
      return const Center(child: Text('PDF file not found.'));
    }
  }

  Widget _buildPlaceholderPhotoView(String assetPath) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: PhotoView(
        imageProvider: AssetImage(assetPath),
        backgroundDecoration:
            const BoxDecoration(color: Constant.BLACK_PRIMARY),
      ),
    );
  }

  Widget buildSmartImage(dynamic source) {
    const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

    try {
      if (source == null) {
        return _buildPlaceholderPhotoView(placeholder);
      }

      // --- 1. Base64 image (raw or with prefix) ---
      if (source is String &&
          (source.startsWith('data:image') ||
              (source.length > 100 &&
                  !source.startsWith('http') &&
                  !File(source).existsSync()))) {
        final base64Str =
            source.contains(',') ? source.split(',').last : source;
        return PhotoView(
          imageProvider: MemoryImage(base64Decode(base64Str)),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }

      // --- 2. Base64 PDF ---
      if (source is String && source.trim().startsWith('JVBER')) {
        final pdfBytes = base64Decode(source);
        final tempDir = Directory.systemTemp;
        final file = File('${tempDir.path}/temp_invoice.pdf')
          ..writeAsBytesSync(pdfBytes);
        return PDFViewWidget(filePath: file.path);
      }

      // --- 3. File ---
      File? file;
      if (source is File) {
        file = source;
      } else if (source is String) {
        final f = File(source);
        if (f.existsSync()) file = f;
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

      // --- 4. Network ---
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
}
