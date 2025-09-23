import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';
import 'package:efuelsoft/widgets/pdf_viewer_widget.dart';
import 'package:photo_view/photo_view.dart';
import 'package:path/path.dart' as p;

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

    Utils.printLog("📸 ImagePreviewPage initialized");
    Utils.printLog("Total images: ${widget.imageUrls.length}");
    if (widget.imageUrls.isNotEmpty) {
      Utils.printLog("First image data: ${widget.imageUrls.first}");
    } else {
      Utils.printLog("⚠️ No imageUrls provided");
    }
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
              Utils.printLog("➡️ Page changed to index $_currentIndex");
            },
            itemBuilder: (context, index) {
              final source = widget.imageUrls[index];
              Utils.printLog("🔍 Rendering index $index with source: $source");
              return buildSmartPhotoView(source);
            },
          ),

          // Close Button
          Positioned(
            top: 50,
            right: 20,
            child: GestureDetector(
              onTap: () {
                Utils.printLog("❌ Close button tapped");
                NavUtil.onBackPressed(context);
              },
              child: SvgPicture.asset(
                ImageAndSvgUtils.CLOSE_SVG,
                height: 15,
                width: 15,
                color: Constant.WHITE_PRIMARY,
              ),
            ),
          ),

          // Arrows + indicator (if multiple images)
          if (!isSingle)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildNavArrow(
                    icon: ImageAndSvgUtils.ARROW_BACKWORD_IOS,
                    onPressed: () {
                      if (_currentIndex > 0) {
                        _controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                        Utils.printLog("⬅️ Navigated to previous image");
                      } else {
                        Utils.printLog("⚠️ Already at first image");
                      }
                    },
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "${_currentIndex + 1}/${widget.imageUrls.length}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 15),
                  _buildNavArrow(
                    icon: ImageAndSvgUtils.ARROW_FORWARD_IOS,
                    onPressed: () {
                      if (_currentIndex < widget.imageUrls.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                        Utils.printLog("➡️ Navigated to next image");
                      } else {
                        Utils.printLog("⚠️ Already at last image");
                      }
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // /// Build smart handler for File / Base64 / Network
  // Widget buildSmartPhotoView(dynamic source) {
  //   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  //   try {
  //     if (source == null) {
  //       Utils.printLog("⚠️ Source is null → showing placeholder");
  //       return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     File? file;

  //     // --- 1. Local File ---
  //     if (source is File) {
  //       Utils.printLog("📂 Source is a local File: ${source.path}");
  //       file = source;
  //     } else if (source is String) {
  //       // Base64 encoded PDF
  //       if (source.trim().startsWith('JVBER')) {
  //         Utils.printLog("📄 Source is a Base64 encoded PDF");
  //         final pdfBytes = base64Decode(source);
  //         final tempDir = Directory.systemTemp;
  //         file = File('${tempDir.path}/temp_invoice.pdf')
  //           ..writeAsBytesSync(pdfBytes);
  //         Utils.printLog("✅ Temp PDF file created at ${file.path}");
  //       } else {
  //         final f = File(source);
  //         if (f.existsSync()) {
  //           file = f;
  //           Utils.printLog("📂 Source is a local file path: ${f.path}");
  //         } else {
  //           final url = BaseApiImage.baseImageUrl(source);
  //           Utils.printLog("⚠️ File does not exist at path: $source");
  //           Utils.printLog("🌐 Rendering Image from network: $url");
  //           return PhotoView(
  //             imageProvider: NetworkImage(url),
  //             backgroundDecoration:
  //                 const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //           );
  //         }
  //       }
  //     }

  //     // --- 2. Local PDF ---
  //     final validFile = Utils.getValidFile(file);
  //     if (validFile.path.isNotEmpty &&
  //         validFile.existsSync() &&
  //         validFile.path.toLowerCase().endsWith('.pdf')) {
  //       Utils.printLog("📄 Rendering local PDF: ${validFile.path}");
  //       return PDFViewWidget(filePath: validFile.path);
  //     }

  //     // --- 3. Local Image ---
  //     if (file != null) {
  //       Utils.printLog("🖼️ Rendering local image: ${file.path}");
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
  //       Utils.printLog("🖼️ Rendering Base64 image");
  //       final base64Str =
  //           source.contains(',') ? source.split(',').last : source;
  //       return PhotoView(
  //         imageProvider: MemoryImage(base64Decode(base64Str)),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }

  //     // --- 5. Network PDF ---
  //     if (source is String && source.toLowerCase().endsWith('.pdf')) {
  //       final url = BaseApiImage.baseImageUrl(source);
  //       Utils.printLog("🌐 Rendering PDF from network: $url");
  //       return PDFUrlViewWidget(filePath: url);
  //     }

  //     // --- 6. Network Image ---
  //     if (source is String && source.startsWith('http')) {
  //       final url = BaseApiImage.baseImageUrl(source);
  //       Utils.printLog("🌐 Rendering Image from network: $url");
  //       return PhotoView(
  //         imageProvider: NetworkImage(url),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }
  //   } catch (e, st) {
  //     Utils.printLog("❌ Error rendering image/pdf: $e\n$st");
  //   }

  //   // --- 7. Fallback ---
  //   Utils.printLog("⚠️ Unknown source type → showing placeholder");
  //   return _buildPlaceholderPhotoView(placeholder);
  // }

  /// Build smart handler for File / Base64 / Network
  Widget buildSmartPhotoView(dynamic source) {
    const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

    try {
      if (source == null) {
        Utils.printLog("⚠️ Source is null → showing placeholder");
        return _buildPlaceholderPhotoView(placeholder);
      }

      File? file;

      switch (source) {
        // --- 1. Local File (or filename pretending to be File) ---
        case File():
          final f = source as File;

          if (p.basename(f.path) == f.path) {
            // only filename → treat as network URL
            final url = BaseApiImage.baseImageUrl(f.path);
            Utils.printLog(
                "🌐 Rendering Image from network (from File filename): $url");
            return PhotoView(
              imageProvider: NetworkImage(url),
              backgroundDecoration:
                  const BoxDecoration(color: Constant.BLACK_PRIMARY),
            );
          } else {
<<<<<<< Updated upstream
                final url = BaseApiImage.baseImageUrl(source);
        Utils.printLog("🌐 Rendering Image from network: $url");
        return PhotoView(
          imageProvider: NetworkImage(url),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
            // Utils.printLog("⚠️ File does not exist at path: $source");
=======
            Utils.printLog("📂 Source is a local File: ${f.path}");
            file = f;
>>>>>>> Stashed changes
          }
          break;

        // --- 2. String Sources ---
        case String():
          final str = source.trim();

          if (str.startsWith('JVBER')) {
            // Base64 PDF
            Utils.printLog("📄 Source is a Base64 encoded PDF");
            final pdfBytes = base64Decode(str);
            final tempDir = Directory.systemTemp;
            file = File('${tempDir.path}/temp_invoice.pdf')
              ..writeAsBytesSync(pdfBytes);
            Utils.printLog("✅ Temp PDF file created at ${file.path}");
          } else if (str.startsWith('data:image') ||
              (str.length > 100 && !str.startsWith('http'))) {
            // Base64 Image
            Utils.printLog("🖼️ Rendering Base64 image");
            final base64Str = str.contains(',') ? str.split(',').last : str;
            return PhotoView(
              imageProvider: MemoryImage(base64Decode(base64Str)),
              backgroundDecoration:
                  const BoxDecoration(color: Constant.BLACK_PRIMARY),
            );
          } else if (str.toLowerCase().endsWith('.pdf')) {
            // Network PDF
            final url = BaseApiImage.baseImageUrl(str);
            Utils.printLog("🌐 Rendering PDF from network: $url");
            return PDFUrlViewWidget(filePath: url);
          } else if (str.startsWith('http')) {
            // Network Image
            final url = BaseApiImage.baseImageUrl(str);
            Utils.printLog("🌐 Rendering Image from network: $url");
            return PhotoView(
              imageProvider: NetworkImage(url),
              backgroundDecoration:
                  const BoxDecoration(color: Constant.BLACK_PRIMARY),
            );
          } else {
            // Could be just a filename or local path
            final f = File(str);
            if (f.existsSync()) {
              file = f;
              Utils.printLog("📂 Source is a local file path: ${f.path}");
            } else {
              final url = BaseApiImage.baseImageUrl(str);
              Utils.printLog("⚠️ File does not exist locally: $str");
              Utils.printLog(
                  "🌐 Rendering Image from network (filename): $url");
              return PhotoView(
                imageProvider: NetworkImage(url),
                backgroundDecoration:
                    const BoxDecoration(color: Constant.BLACK_PRIMARY),
              );
            }
          }
          break;

        // --- Default ---
        default:
          Utils.printLog("⚠️ Unknown source type → showing placeholder");
          return _buildPlaceholderPhotoView(placeholder);
      }

      // --- 3. Local PDF ---
      final validFile = Utils.getValidFile(file);
      if (validFile.path.isNotEmpty &&
          validFile.existsSync() &&
          validFile.path.toLowerCase().endsWith('.pdf')) {
        Utils.printLog("📄 Rendering local PDF: ${validFile.path}");
        return PDFViewWidget(filePath: validFile.path);
      }

      // --- 4. Local Image ---
      if (file != null) {
        Utils.printLog("🖼️ Rendering local image: ${file.path}");
        return PhotoView(
          imageProvider: FileImage(file),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }
    } catch (e, st) {
      Utils.printLog("❌ Error rendering image/pdf: $e\n$st");
    }

    // --- 5. Fallback ---
    Utils.printLog("⚠️ Fallback → showing placeholder");
    return _buildPlaceholderPhotoView(placeholder);
  }

  // /// Build smart handler for File / Base64 / Network
  // Widget buildSmartPhotoView(dynamic source) {
  //   const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  //   try {
  //     if (source == null) {
  //       Utils.printLog("⚠️ Source is null → showing placeholder");
  //       return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     File? file;

  //     switch (source) {
  //       // --- 1. Local File ---
  //       case File():
  //         final f = source as File;

  //         // 🔍 Check if it's just a bare filename (no directory, no root)
  //         if (p.basename(f.path) == f.path) {
  //           // It's just a filename → treat as network URL
  //           final url = BaseApiImage.baseImageUrl(f.path);
  //           Utils.printLog(
  //               "🌐 Rendering Image from network (from File filename): $url");
  //           return PhotoView(
  //             imageProvider: NetworkImage(url),
  //             backgroundDecoration:
  //                 const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //           );
  //         } else {
  //           Utils.printLog("📂 Source is a local File: ${f.path}");
  //           file = f;
  //         }
  //         break;

  //       // --- 2. String Sources ---
  //       case String():
  //         final str = source.trim();

  //         if (str.startsWith('JVBER')) {
  //           // Base64 PDF
  //           Utils.printLog("📄 Source is a Base64 encoded PDF");
  //           final pdfBytes = base64Decode(str);
  //           final tempDir = Directory.systemTemp;
  //           file = File('${tempDir.path}/temp_invoice.pdf')
  //             ..writeAsBytesSync(pdfBytes);
  //           Utils.printLog("✅ Temp PDF file created at ${file.path}");
  //         } else if (str.startsWith('data:image') ||
  //             (str.length > 100 && !str.startsWith('http'))) {
  //           // Base64 Image
  //           Utils.printLog("🖼️ Rendering Base64 image");
  //           final base64Str = str.contains(',') ? str.split(',').last : str;
  //           return PhotoView(
  //             imageProvider: MemoryImage(base64Decode(base64Str)),
  //             backgroundDecoration:
  //                 const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //           );
  //         } else if (str.toLowerCase().endsWith('.pdf')) {
  //           // Network PDF
  //           final url = BaseApiImage.baseImageUrl(str);
  //           Utils.printLog("🌐 Rendering PDF from network: $url");
  //           return PDFUrlViewWidget(filePath: url);
  //         } else if (str.startsWith('http')) {
  //           // Network Image
  //           final url = BaseApiImage.baseImageUrl(str);
  //           Utils.printLog("🌐 Rendering Image from network: $url");
  //           return PhotoView(
  //             imageProvider: NetworkImage(url),
  //             backgroundDecoration:
  //                 const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //           );
  //         } else {
  //           // Try Local Path
  //           final f = File(str);
  //           if (f.existsSync()) {
  //             file = f;
  //             Utils.printLog("📂 Source is a local file path: ${f.path}");
  //           } else {
  //             final url = BaseApiImage.baseImageUrl(str);
  //             Utils.printLog("⚠️ File does not exist at path: $str");
  //             Utils.printLog("🌐 Rendering Image from network: $url");
  //             return PhotoView(
  //               imageProvider: NetworkImage(url),
  //               backgroundDecoration:
  //                   const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //             );
  //           }
  //         }
  //         break;

  //       // --- Default ---
  //       default:
  //         Utils.printLog("⚠️ Unknown source type → showing placeholder");
  //         return _buildPlaceholderPhotoView(placeholder);
  //     }

  //     // --- 3. Local PDF ---
  //     final validFile = Utils.getValidFile(file);
  //     if (validFile.path.isNotEmpty &&
  //         validFile.existsSync() &&
  //         validFile.path.toLowerCase().endsWith('.pdf')) {
  //       Utils.printLog("📄 Rendering local PDF: ${validFile.path}");
  //       return PDFViewWidget(filePath: validFile.path);
  //     }

  //     // --- 4. Local Image ---
  //     if (file != null) {
  //       Utils.printLog("🖼️ Rendering local image: ${file.path}");
  //       return PhotoView(
  //         imageProvider: FileImage(file),
  //         backgroundDecoration:
  //             const BoxDecoration(color: Constant.BLACK_PRIMARY),
  //       );
  //     }
  //   } catch (e, st) {
  //     Utils.printLog("❌ Error rendering image/pdf: $e\n$st");
  //   }

  //   // --- 5. Fallback ---
  //   Utils.printLog("⚠️ Fallback → showing placeholder");
  //   return _buildPlaceholderPhotoView(placeholder);
  // }

  /// Reusable nav arrow
  Widget _buildNavArrow(
      {required String icon, required VoidCallback onPressed}) {
    return Container(
      height: 35,
      width: 35,
      decoration: BoxDecoration(
        color: Constant.BLACK_SECONDARY_1,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(Constant.SIZE_06),
      ),
      child: IconButton(
        icon: SvgPicture.asset(icon,
            height: 15, width: 15, color: Constant.WHITE_PRIMARY),
        color: Colors.white,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildPlaceholderPhotoView(String assetPath) {
    Utils.printLog("📌 Displaying placeholder image: $assetPath");
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: PhotoView(
        imageProvider: AssetImage(assetPath),
        backgroundDecoration:
            const BoxDecoration(color: Constant.BLACK_PRIMARY),
      ),
    );
  }
}

// import 'package:efuelsoft/common/app_imports.dart';
// import 'package:efuelsoft/utility/base_image_api.dart';
// import 'package:efuelsoft/widgets/pdf_viewer_widget.dart';
// import 'package:photo_view/photo_view.dart';

// class ImagePreviewPage extends StatefulWidget {
//   final List<Object?> imageUrls;

//   final int initialIndex;

//   const ImagePreviewPage({
//     Key? key,
//     required this.imageUrls,
//     this.initialIndex = 0,
//   }) : super(key: key);

//   @override
//   State<ImagePreviewPage> createState() => _ImagePreviewPageState();
// }

// class _ImagePreviewPageState extends State<ImagePreviewPage> {
//   late PageController _controller;
//   late int _currentIndex;

//   @override
//   void initState() {
//     super.initState();
//     _currentIndex = widget.initialIndex;
//     _controller = PageController(initialPage: widget.initialIndex);
//     Utils.printLog("the image data : ${widget.imageUrls.length}");
//     Utils.printLog("images data :: ${widget.imageUrls.first}");
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isSingle = widget.imageUrls.length == 1;

//     return Scaffold(
//       backgroundColor: Constant.BLACK_PRIMARY,
//       body: Stack(
//         children: [
//           PageView.builder(
//             controller: _controller,
//             itemCount: widget.imageUrls.length,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentIndex = index;
//               });
//             },
//             itemBuilder: (context, index) {
//               return buildSmartPhotoView(widget.imageUrls[index]);
//             },
//           ),

//           // Close Button
//           Positioned(
//             top: 50,
//             right: 20,
//             child: GestureDetector(
//               onTap: () => NavUtil.onBackPressed(context),
//               child: SvgPicture.asset(ImageAndSvgUtils.CLOSE_SVG,
//                   height: 15, width: 15, color: Constant.WHITE_PRIMARY),
//             ),
//           ),
//           // Arrows and index indicator (if multiple images)
//           if (!isSingle)
//             Positioned(
//               bottom: 20,
//               left: 0,
//               right: 0,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     height: 35,
//                     width: 35,
//                     decoration: BoxDecoration(
//                       color: Constant.BLACK_SECONDARY_1,
//                       shape: BoxShape.rectangle,
//                       borderRadius: BorderRadius.circular(Constant.SIZE_06),
//                     ),
//                     child: IconButton(
//                       icon: SvgPicture.asset(
//                           ImageAndSvgUtils.ARROW_BACKWORD_IOS,
//                           height: 15,
//                           width: 15,
//                           color: Constant.WHITE_PRIMARY),
//                       color: Colors.white,
//                       onPressed: () {
//                         if (_currentIndex > 0) {
//                           _controller.previousPage(
//                             duration: const Duration(milliseconds: 300),
//                             curve: Curves.easeInOut,
//                           );
//                         }
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 15),
//                   Text(
//                     "${_currentIndex + 1}/${widget.imageUrls.length}",
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                   const SizedBox(width: 15),
//                   Container(
//                     height: 35,
//                     width: 35,
//                     decoration: BoxDecoration(
//                       color: Constant.BLACK_SECONDARY_1,
//                       shape: BoxShape.rectangle,
//                       borderRadius: BorderRadius.circular(Constant.SIZE_06),
//                     ),
//                     child: IconButton(
//                       icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS,
//                           height: 15, width: 15, color: Constant.WHITE_PRIMARY),
//                       color: Colors.white,
//                       onPressed: () {
//                         if (_currentIndex < widget.imageUrls.length - 1) {
//                           _controller.nextPage(
//                             duration: const Duration(milliseconds: 300),
//                             curve: Curves.easeInOut,
//                           );
//                         }
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget buildSmartPhotoView(dynamic source) {
//     const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

//     try {
//       if (source == null) {
//         return _buildPlaceholderPhotoView(placeholder);
//       }

//       File? file;

//       // --- 1. Local File ---
//       if (source is File) {
//         file = source;
//       } else if (source is String) {
//         // Base64 encoded PDF
//         if (source.trim().startsWith('JVBER')) {
//           final pdfBytes = base64Decode(source);
//           final tempDir = Directory.systemTemp;
//           file = File('${tempDir.path}/temp_invoice.pdf')
//             ..writeAsBytesSync(pdfBytes);
//         } else {
//           final f = File(source);
//           if (f.existsSync()) file = f;
//         }
//       }

//       // --- 2. Local PDF ---
//       if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
//         return PDFViewWidget(filePath: file.path);
//       }

//       // --- 3. Local Image ---
//       if (file != null) {
//         return PhotoView(
//           imageProvider: FileImage(file),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }

//       // --- 4. Base64 Image ---
//       if (source is String &&
//           (source.startsWith('data:image') ||
//               (source.length > 100 && !source.startsWith('http')))) {
//         final base64Str =
//             source.contains(',') ? source.split(',').last : source;
//         return PhotoView(
//           imageProvider: MemoryImage(base64Decode(base64Str)),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }

//       // --- 5. Network PDF ---
//       if (source is String && source.toLowerCase().endsWith('.pdf')) {
//         return PDFUrlViewWidget(filePath: BaseApiImage.baseImageUrl(source));
//       }

//       // --- 6. Network Image ---
//       if (source is String && source.startsWith('http')) {
//         return PhotoView(
//           imageProvider: NetworkImage(BaseApiImage.baseImageUrl(source)),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error rendering image/pdf: $e');
//     }

//     // --- 7. Fallback ---
//     return _buildPlaceholderPhotoView(placeholder);
//   }

//   Widget loadPDFViewWidget(String path) {
//     if (path.trim().startsWith('JVBER')) {
//       try {
//         final pdfBytes = base64Decode(path);
//         final tempDir = Directory.systemTemp;
//         final file = File('${tempDir.path}/temp_invoice.pdf');
//         file.writeAsBytesSync(pdfBytes);
//         return PDFViewWidget(filePath: file.path);
//       } catch (e) {
//         return Center(child: Text('Failed to load PDF: $e'));
//       }
//     }

//     final file = File(path);
//     if (file.existsSync()) {
//       return PDFViewWidget(filePath: path);
//     } else {
//       return const Center(child: Text('PDF file not found.'));
//     }
//   }

//   Widget _buildPlaceholderPhotoView(String assetPath) {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: PhotoView(
//         imageProvider: AssetImage(assetPath),
//         backgroundDecoration:
//             const BoxDecoration(color: Constant.BLACK_PRIMARY),
//       ),
//     );
//   }

//   Widget buildSmartImage(dynamic source) {
//     const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

//     try {
//       if (source == null) {
//         return _buildPlaceholderPhotoView(placeholder);
//       }

//       // --- 1. Base64 image (raw or with prefix) ---
//       if (source is String &&
//           (source.startsWith('data:image') ||
//               (source.length > 100 &&
//                   !source.startsWith('http') &&
//                   !File(source).existsSync()))) {
//         final base64Str =
//             source.contains(',') ? source.split(',').last : source;
//         return PhotoView(
//           imageProvider: MemoryImage(base64Decode(base64Str)),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }

//       // --- 2. Base64 PDF ---
//       if (source is String && source.trim().startsWith('JVBER')) {
//         final pdfBytes = base64Decode(source);
//         final tempDir = Directory.systemTemp;
//         final file = File('${tempDir.path}/temp_invoice.pdf')
//           ..writeAsBytesSync(pdfBytes);
//         return PDFViewWidget(filePath: file.path);
//       }

//       // --- 3. File ---
//       File? file;
//       if (source is File) {
//         file = source;
//       } else if (source is String) {
//         final f = File(source);
//         if (f.existsSync()) file = f;
//       }

//       if (file != null && file.path.toLowerCase().endsWith('.pdf')) {
//         return PDFViewWidget(filePath: file.path);
//       }

//       if (file != null) {
//         return PhotoView(
//           imageProvider: FileImage(file),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }

//       // --- 4. Network ---
//       if (source is String && source.startsWith('http')) {
//         return PhotoView(
//           imageProvider: NetworkImage(source),
//           backgroundDecoration:
//               const BoxDecoration(color: Constant.BLACK_PRIMARY),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error rendering image/pdf: $e');
//     }

//     return _buildPlaceholderPhotoView(placeholder);
//   }
// }
