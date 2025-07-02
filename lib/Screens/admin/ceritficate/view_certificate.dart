import 'package:efuelsoft/Screens/admin/ceritficate/add_certificate_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/widgets/bottom_sheet_form.dart';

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
      title: "Certificate Details",
      backgroundColor: Constant.WHITE_SECONDARY,
      actions: [
        Padding(
          padding: EdgeInsets.only(right: Constant.CONTAINER_SIZE_16),
          child: Utils.buildPopupMenus(
            context: context,
            color: Constant.BLACK_PRIMARY,
            menuItems: [
              PopupMenuEntryData(
                label: 'Edit',
                iconAsset: ImageAndSvgUtils.EDIT_SVG,
                value: 'edit',
                onTap: _editCertificate,
              ),
              PopupMenuEntryData(
                label: 'Remove',
                iconAsset: ImageAndSvgUtils.TRASH_BIN_SVG,
                value: 'remove',
                onTap: _deleteCertificate,
              ),
            ],
          ),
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
            certificate.certificateName ?? "Unnamed Certificate",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_600,
              Constant.CONTAINER_SIZE_24,
            ),
          ),
          SizedBox(height: Constant.SIZE_04),
          Text(
            certificate.expireDate ?? "No Expiry Date",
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
                : const Center(child: Text("No certificate images found.")),
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile(ImageDetails image) {
    final fileName = image.imageName ?? "Unnamed";
    final base64Data = image.certificateImages;

    return GestureDetector(
      onTap: () {
        if (base64Data?.isNotEmpty == true) {
          NavUtil.navigateToPushScreen(
            context,
            ImagePreviewPage(imageUrls: [base64Data!]),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image not available')),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Constant.CONTAINER_SIZE_12,
            vertical: Constant.CONTAINER_SIZE_10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.IMG_PLACEHOLDER,
              color: Constant.BLACK_SECONDARY,
            ),
            SizedBox(width: Constant.CONTAINER_SIZE_10),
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
        fuelType: 'Edit',
        child: AddCertificateBottomSheet(
          header: "Update Certificates",
          isEdit: true,
          data: certificate,
        ),
      ),
    );
  }

  void _deleteCertificate() {
    Utils.showCustomDialogueBox(
      context: context,
      title: "Confirm Deletion?",
      message:
          "Are you sure you want to delete this? This action cannot be undone.",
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
