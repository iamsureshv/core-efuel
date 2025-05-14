import 'dart:convert';
import 'dart:io';

import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/provider/selected_image_provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CertificateDetailsScreen extends ConsumerStatefulWidget {
  const CertificateDetailsScreen({
    super.key,
    required this.id,
    required this.certificateData,
  });

  final int id;
  final CertificateData certificateData;

  @override
  ConsumerState<CertificateDetailsScreen> createState() =>
      _CertificateDetailsScreenState();
}

class _CertificateDetailsScreenState
    extends ConsumerState<CertificateDetailsScreen> {
  bool _isLoading = false;
  CertificateData? certificate;

  @override
  void initState() {
    super.initState();
    certificate = widget.certificateData;
  }

  void _showImagePopup(BuildContext context, String base64Image) {
    try {
      final Uint8List imageBytes = base64Decode(base64Image);
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Image.memory(
              imageBytes,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Text('Invalid image'),
            ),
          ),
        ),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to decode image')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageList = certificate?.imageDetails ?? [];

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Certificate Details",
        backgroundColor: Constant.WHITE_SECONDARY,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Utils.buildPopupMenus(
              context: context,
              menuItems: [
                PopupMenuEntryData(
                  label: 'Edit',
                  iconAsset: ImageAndSvgUtils.EDIT_SVG,
                  value: 'edit',
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      barrierColor: Colors.black54,
                      builder: (context) => FuelInputDialog(
                        fuelType: 'Ravi',
                        child: AddCertificateBottomSheet(
                            header: "Update Certificates",
                            isEdit: true,
                            data: certificate),
                      ),
                    );
                  },
                ),
                PopupMenuEntryData(
                  label: 'Remove',
                  iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                  value: 'remove',
                  onTap: () {
                    Utils.showCustomDialogueBox(
                      context: context,
                      title: "Confirm Deletion?",
                      message:
                          "Are you sure you want to delete this? This action cannot be undone.",
                      onConfirm: () async {
                        if (mounted) setState(() => _isLoading = true);

                        final params = {
                          'selectedId': widget.id,
                          'partUrl': NetworkUrl.deleteCertificateUrl
                        };

                        final responseData = await ref
                            .read(deleteCertificateProvider(params).future);

                        final message =
                            responseData?.message?.isNotEmpty == true
                                ? responseData?.message
                                : responseData?.error;

                        if (message != null && message.isNotEmpty) {
                          if (mounted) {
                            Utils.showToasts(
                              message,
                              context,
                              ToastGravity.CENTER,
                            );
                            ref.invalidate(getAllCertificateProvider);
                            setState(() => _isLoading = false);
                            Navigator.pop(context);
                          }
                        } else {
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      certificate?.certificateName ?? "Unnamed Certificate",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          Constant.FONT_WEIGHT_600,
                          Constant.CONTAINER_SIZE_24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      certificate?.expireDate ?? "No Expiry Date",
                      style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_SECONDARY,
                          Constant.FONT_WEIGHT_500,
                          Constant.CONTAINER_SIZE_18),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: imageList.isNotEmpty
                          ? ListView.builder(
                              itemCount: imageList.length,
                              itemBuilder: (context, index) {
                                final imageName =
                                    imageList[index].imageName ?? 'Unnamed';
                                final base64Image =
                                    imageList[index].certificateImages;

                                return GestureDetector(
                                  onTap: () async {
                                    if (base64Image != null &&
                                        base64Image.isNotEmpty) {
                                      showImagePopup(context, base64Image);
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content:
                                                  Text('Image not available')));
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    decoration:
                                        AppStyles.listCardContainerDecoration(
                                            context),
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                            ImageAndSvgUtils.IMG_PLACEHOLDER,
                                            color: Constant.BLACK_SECONDARY),

                                        const SizedBox(width: 10),
                                        // Show only the file name
                                        if (imageName != null)
                                          Expanded(
                                            child: Text(
                                              imageName,
                                              style: AppStyles.customTextStyle(
                                                context,
                                                Constant.BLACK_PRIMARY,
                                                Constant.FONT_WEIGHT_400,
                                                Constant.CONTAINER_SIZE_14,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            )
                          : const Center(
                              child: Text("No certificate images found."),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  void showImagePopup(BuildContext context, String base64Image) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Stack(
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    height: Constant.CONATAINER_SIZE_400,
                    color: Constant.transparent,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: Constant.CONTAINER_SIZE_20,
                        top: Constant.CONTAINER_SIZE_40,
                        bottom: Constant.CONTAINER_SIZE_20,
                        right: Constant.CONTAINER_SIZE_20,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(Constant.SIZE_10),
                        child: _buildImageWidget(base64Image),
                      ),
                    ),
                  ),
                  Positioned(
                    top: Constant.SIZE_07,
                    right: Constant.SIZE_05,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: const Icon(Icons.close, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedValue = Curves.easeOut.transform(animation.value) - 1.0;

        return Transform.translate(
          offset: Offset(0, curvedValue * -200),
          child: Opacity(
            opacity: animation.value,
            child: child,
          ),
        );
      },
    );
  }

// /**
//    * This method is used to show  profile image ,
//    * */
//   void showImagePopup(BuildContext context, var profile) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
//           child: Stack(
//             children: [
//               Container(
//                 width: double.infinity,
//                 height: Constant.CONATAINER_SIZE_400,
//                 color: Constant.transparent,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () {},
//                         child: Center(
//                           child: Padding(
//                             padding: EdgeInsets.only(
//                                 left: Constant.CONTAINER_SIZE_20,
//                                 top: Constant.CONTAINER_SIZE_40,
//                                 bottom: Constant.CONTAINER_SIZE_20,
//                                 right: Constant.CONTAINER_SIZE_20),
//                             child: Container(
//                               height: double.infinity,
//                               width: double.infinity,
//                               child: ClipRRect(
//                                 borderRadius:
//                                     BorderRadius.circular(Constant.SIZE_10),
//                                 child: _buildImageWidget(profile),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Positioned(
//                 top: Constant.SIZE_07,
//                 right: Constant.SIZE_05,
//                 child: GestureDetector(
//                   onTap: () {
//                     Navigator.pop(context);
//                   },
//                   child: const Icon(Icons.close),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

  Widget _buildImageWidget(dynamic profile) {
    if (profile is File) {
      Utils.printLog("Image Is File $profile");
      return Image.file(
        profile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
      );
    } else if (profile is String) {
      try {
        if (profile.contains(',') && profile.contains('base64')) {
          // Handle prefixed base64 string (e.g., data:image/png;base64,...)
          Utils.printLog("Image Is Prefixed Base64 $profile");
          final base64Str = profile.split(',').last;
          return Image.memory(
            base64Decode(base64Str),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        } else if (_isBase64(profile)) {
          // Handle raw base64 string
          Utils.printLog("Image Is Raw Base64 $profile");
          return Image.memory(
            base64Decode(profile),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        } else {
          // Treat as asset path
          Utils.printLog("Image Is Asset $profile");
          return Image.asset(
            profile,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallbackImage(),
          );
        }
      } catch (_) {
        return _buildFallbackImage();
      }
    } else {
      return _buildFallbackImage();
    }
  }

  /// Optional: A helper to loosely validate base64 strings
  bool _isBase64(String str) {
    final base64RegExp = RegExp(r'^[A-Za-z0-9+/=]+\s*$');
    return base64RegExp.hasMatch(str) &&
        str.length > 100; // add length to reduce false positives
  }

  Widget _buildFallbackImage() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(
          Icons.broken_image,
          color: Colors.grey,
          size: 50,
        ),
      ),
    );
  }
}
