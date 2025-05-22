import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/model/certificate_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
              color: Constant.BLACK_PRIMARY,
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

                        final message = responseData.message?.isNotEmpty == true
                            ? responseData.message
                            : responseData.error;

                        if (message != null && message.isNotEmpty) {
                          if (mounted) {
                            Utils.showToasts(
                              message,
                              // ignore: use_build_context_synchronously
                              context,
                              ToastGravity.CENTER,
                            );
                            ref.invalidate(getAllCertificateProvider);
                            setState(() => _isLoading = false);
                            // ignore: use_build_context_synchronously
                            NavUtil.onBackPressed(context);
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
                                      NavUtil.navigateToPushScreen(
                                        context,
                                        ImagePreviewPage(
                                          imageUrls: [base64Image],
                                        ),
                                      );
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
}
