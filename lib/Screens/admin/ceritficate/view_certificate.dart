import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/utility/base_image_api.dart';

class CertificateDetailsScreen extends ConsumerStatefulWidget {
  final int id;
  final CertificateData certificateData;

  const CertificateDetailsScreen({
    super.key,
    required this.id,
    required this.certificateData,
  });

  @override
  ConsumerState<CertificateDetailsScreen> createState() =>
      _CertificateDetailsScreenState();
}

class _CertificateDetailsScreenState
    extends ConsumerState<CertificateDetailsScreen> {
  bool _isLoading = false;
  late CertificateData certificate;

  @override
  void initState() {
    super.initState();
    certificate = widget.certificateData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: Stack(
          children: [
            SafeArea(child: _buildContent(context)),
            if (_isLoading) Center(child: ColorLoader3()),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      leading: IconButton(
        onPressed: () => NavUtil.onBackPressed(context),
        icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
      ),
      title: StringsUtil.CERTIFICATE_DETAILS,
      backgroundColor: Constant.WHITE_SECONDARY,
      actions: [
        Utils.buildPopupMenus(
          context: context,
          color: Constant.BLACK_PRIMARY,
          menuItems: [
            PopupMenuEntryData(
              label: StringsUtil.EDIT_KEY,
              iconAsset: ImageAndSvgUtils.EDIT_SVG,
              value: StringsUtil.EDIT_VALUE,
              onTap: _editCertificate,
            ),
            PopupMenuEntryData(
              label: StringsUtil.REMOVE_KEY,
              iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
              value: StringsUtil.REMOVE_VALUE,
              onTap: _deleteCertificate,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final images = certificate.imageDetails ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Constant.CONTAINER_SIZE_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            certificate.certificateName ??StringsUtil.UNNAMED_CERTIFICATE,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          SizedBox(height: Constant.SIZE_04),
          Text(
            Utils.toSlashDateFormat(certificate.expireDate ?? ""),
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          SizedBox(height: Constant.CONTAINER_SIZE_14),
          Expanded(
            child: images.isNotEmpty
                ? ListView.separated(
                    itemCount: images.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: Constant.SIZE_08),
                    itemBuilder: (_, index) => _buildImageTile(images[index]),
                  )
                :  Center(child: Text("${StringsUtil.NO_CERTIFICATE_IMAGES_FOUND}")),
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile(ImageDetails image) {
    final fileName = image.imageName ?? "Unnamed";
    final base64Data = image.certificateImages;
    Utils.printLog("fileName: ${fileName}");

    final baseImageIssueApi = BaseApiImage.baseImageUrl(fileName);

    return GestureDetector(
      onTap: () {
        if (baseImageIssueApi.isNotEmpty == true) {
          NavUtil.navigateToPushScreen(
            context,
            ImagePreviewPage(imageUrls: [baseImageIssueApi]),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text(StringsUtil.IMAGE_NOT_AVAILABLE)),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_16),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.IMG_PLACEHOLDER,
              color: Constant.BLACK_SECONDARY,
            ),
            SizedBox(width: Constant.SIZE_10),
            Expanded(
              child: Text(
                fileName,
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
  }

  void _editCertificate() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => FuelInputDialog(
        fuelType: StringsUtil.EDIT_KEY,
        child: AddCertificateBottomSheet(
          header: StringsUtil.UPDATE_CERTIFICATE,
          isEdit: true,
          data: certificate,
        ),
      ),
    );
  }

  void _deleteCertificate() {
    Utils.showCustomDialogueBox(
      context: context,
      title: StringsUtil.CONFIRM_DELETION_HEADER,
      message: StringsUtil.CONFIRM_DELETION_MESSAGE,
      onConfirm: () async {
        setState(() => _isLoading = true);

        final params = {
          'selectedId': widget.id,
          'partUrl': NetworkUrl.deleteCertificateUrl,
        };

        final response =
            await ref.read(deleteCertificateProvider(params).future);
        final message = response.message?.isNotEmpty == true
            ? response.message
            : response.error;

        if (message != null && message.isNotEmpty) {
          // ignore: use_build_context_synchronously
          Utils.showToasts(message, context, ToastGravity.CENTER);
          ref.invalidate(getAllCertificateProvider);
          if (mounted) {
            setState(() => _isLoading = false);
            NavUtil.onBackPressed(context);
          }
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }
}
