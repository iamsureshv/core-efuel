import 'package:efuelsoft/common/app_imports.dart';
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

    Utils.printLog(" ImagePreviewPage initialized");
    Utils.printLog("Total images: ${widget.imageUrls.length}");
    if (widget.imageUrls.isNotEmpty) {
      Utils.printLog("First image data: ${widget.imageUrls.first}");
    } else {
      Utils.printLog(" No imageUrls provided");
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
              Utils.printLog(" Page changed to index $_currentIndex");
            },
            itemBuilder: (context, index) {
              final source = widget.imageUrls[index];
              Utils.printLog(" Rendering index $index with source: $source");
              return buildSmartPhotoView(source);
            },
          ),

          // Close Button
          Positioned(
            top: Constant.CONTAINER_SIZE_50,
            right: Constant.CONTAINER_SIZE_20,
            child: GestureDetector(
              onTap: () {
                Utils.printLog(" Close button tapped");
                NavUtil.onBackPressed(context);
              },
              child: SvgPicture.asset(
                ImageAndSvgUtils.CLOSE_SVG,
                height: Constant.CONTAINER_SIZE_15,
                width: Constant.CONTAINER_SIZE_15,
                color: Constant.WHITE_PRIMARY,
              ),
            ),
          ),

          // Arrows + indicator (if multiple images)
          if (!isSingle)
            Positioned(
              bottom: Constant.CONTAINER_SIZE_20,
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
                        Utils.printLog(" Navigated to previous image");
                      } else {
                        Utils.printLog(" Already at first image");
                      }
                    },
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_15),
                  Text(
                    "${_currentIndex + 1}/${widget.imageUrls.length}",
                    style: const TextStyle(color: Constant.WHITE_PRIMARY),
                  ),
                  SizedBox(width: Constant.CONTAINER_SIZE_15),
                  _buildNavArrow(
                    icon: ImageAndSvgUtils.ARROW_FORWARD_IOS,
                    onPressed: () {
                      if (_currentIndex < widget.imageUrls.length - 1) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                        Utils.printLog("Navigated to next image");
                      } else {
                        Utils.printLog(" Already at last image");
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

  /// Build smart handler for File / Base64 / Network
  Widget buildSmartPhotoView(dynamic source) {
    const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

    try {
      if (source == null) {
        Utils.printLog(" Source is null → showing placeholder");
        return _buildPlaceholderPhotoView(placeholder);
      }

      File? file;

      switch (source) {
        // --- 1. Local File (or filename pretending to be File) ---
        case File():
          final f = source;

          if (p.basename(f.path) == f.path) {
            // only filename → treat as network URL
            final url = BaseApiImage.baseImageUrl(f.path);
            Utils.printLog(
                "Rendering Image from network (from File filename): $url");
            return PhotoView(
              imageProvider: NetworkImage(url),
              backgroundDecoration:
                  const BoxDecoration(color: Constant.BLACK_PRIMARY),
            );
          } else {
            Utils.printLog(" Source is a local File: ${f.path}");
            file = f;
          }
          break;

        // --- 2. String Sources ---
        case String():
          final str = source.trim();

          if (str.startsWith('JVBER')) {
            // Base64 PDF
            Utils.printLog(" Source is a Base64 encoded PDF");
            final pdfBytes = base64Decode(str);
            final tempDir = Directory.systemTemp;
            file = File('${tempDir.path}/temp_invoice.pdf')
              ..writeAsBytesSync(pdfBytes);
            Utils.printLog(" Temp PDF file created at ${file.path}");
          } else if (str.startsWith('data:image') ||
              (str.length > 100 && !str.startsWith('http'))) {
            // Base64 Image
            Utils.printLog(" Rendering Base64 image");
            final base64Str = str.contains(',') ? str.split(',').last : str;
            return PhotoView(
              imageProvider: MemoryImage(base64Decode(base64Str)),
              backgroundDecoration:
                  const BoxDecoration(color: Constant.BLACK_PRIMARY),
            );
          } else if (str.toLowerCase().endsWith('.pdf')) {
            final File localFile = File(str);

            if (localFile.existsSync()) {
              Utils.printLog(" Opening LOCAL PDF: $str");
              return PDFViewWidget(filePath: localFile.path); //  LOCAL PDF VIEW
            } else {
              final url = BaseApiImage.baseImageUrl(str);
              Utils.printLog(" Opening NETWORK PDF: $url");
              return PDFUrlViewWidget(filePath: url); //  NETWORK PDF VIEW
            }
          } else if (str.startsWith('http')) {
            // Network Image
            final url = BaseApiImage.baseImageUrl(str);
            Utils.printLog(" Rendering Image from network: $url");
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
              Utils.printLog(" Source is a local file path: ${f.path}");
            } else {
              final url = BaseApiImage.baseImageUrl(str);
              Utils.printLog(" File does not exist locally: $str");
              Utils.printLog(" Rendering Image from network (filename): $url");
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
          Utils.printLog(" Unknown source type → showing placeholder");
          return _buildPlaceholderPhotoView(placeholder);
      }

      // --- 3. Local PDF ---
      final validFile = Utils.getValidFile(file);
      if (validFile.path.isNotEmpty &&
          validFile.existsSync() &&
          validFile.path.toLowerCase().endsWith('.pdf')) {
        Utils.printLog(" Rendering local PDF: ${validFile.path}");
        return PDFViewWidget(filePath: validFile.path);
      }

      // --- 4. Local Image ---
      if (file != null) {
        Utils.printLog(" Rendering local image: ${file.path}");
        return PhotoView(
          imageProvider: FileImage(file),
          backgroundDecoration:
              const BoxDecoration(color: Constant.BLACK_PRIMARY),
        );
      }
    } catch (e, st) {
      Utils.printLog(" Error rendering image/pdf: $e\n$st");
    }

    // --- 5. Fallback ---
    Utils.printLog(" Fallback → showing placeholder");
    return _buildPlaceholderPhotoView(placeholder);
  }

  /// Reusable nav arrow
  Widget _buildNavArrow(
      {required String icon, required VoidCallback onPressed}) {
    return Container(
      height: Constant.CONTAINER_SIZE_35,
      width: Constant.CONTAINER_SIZE_35,
      decoration: BoxDecoration(
        color: Constant.BLACK_SECONDARY_1,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(Constant.SIZE_06),
      ),
      child: IconButton(
        icon: SvgPicture.asset(icon,
            height: Constant.CONTAINER_SIZE_15,
            width: Constant.CONTAINER_SIZE_15,
            color: Constant.WHITE_PRIMARY),
        color: Constant.WHITE_PRIMARY,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildPlaceholderPhotoView(String assetPath) {
    Utils.printLog(" Displaying placeholder image: $assetPath");
    return Padding(
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      child: PhotoView(
        imageProvider: AssetImage(assetPath),
        backgroundDecoration:
            const BoxDecoration(color: Constant.BLACK_PRIMARY),
      ),
    );
  }
}
