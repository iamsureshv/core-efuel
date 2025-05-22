import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../utility/nav_util.dart';

class ImagePreviewPage extends StatefulWidget {
  final List<Object> imageUrls;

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
          // PageView.builder(
          //   controller: _controller,
          //   itemCount: widget.imageUrls.length,
          //   onPageChanged: (index) {
          //     setState(() {
          //       _currentIndex = index;
          //     });
          //   },
          //   itemBuilder: (context, index) {
          //     return Center(
          //       child: buildSmartImage(widget.imageUrls[index]),
          //     );
          //   },
          // ),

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
            top: 40,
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


  Widget buildSmartPhotoView(dynamic source) {
  const placeholder = ImageAndSvgUtils.NO_IMAGE_JPG;

  try {
    if (source == null) {
      return PhotoView(
        imageProvider: AssetImage(placeholder),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    if (source is File) {
      return PhotoView(
        imageProvider: FileImage(source),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    String path = source.toString();

    if (path.startsWith('data:image')) {
      final base64Str = path.split(',').last;
      return PhotoView(
        imageProvider: MemoryImage(base64Decode(base64Str)),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    if (path.length > 100 &&
        !path.startsWith('http') &&
        !File(path).existsSync()) {
      return PhotoView(
        imageProvider: MemoryImage(base64Decode(path)),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    if (File(path).existsSync()) {
      return PhotoView(
        imageProvider: FileImage(File(path)),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }

    if (path.startsWith('http')) {
      return PhotoView(
        imageProvider: NetworkImage(path),
        backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
      );
    }
  } catch (_) {}

  return PhotoView(
    imageProvider: AssetImage(placeholder),
    backgroundDecoration: BoxDecoration(color: Constant.BLACK_PRIMARY),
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
