import 'package:efuelsoft/common/app_imports.dart';

class CertificateList extends ConsumerStatefulWidget {
  const CertificateList({super.key});

  @override
  ConsumerState<CertificateList> createState() => _CertificateListState();
}

class _CertificateListState extends ConsumerState<CertificateList> {
  int pumpId = Constant.MAX_LINE_0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
  }

  Future<void> _initializeUserData() async {
    final id =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    setState(() {
      pumpId = id;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final requestParams = jsonEncode({
      'petrolPumpId': pumpId,
      'partUrl': NetworkUrl.getAllCertificateUrl,
    });

    final certificateAsync =
        ref.watch(getAllCertificateProvider(requestParams));

    return WillPopScope(
      onWillPop: () async {
        NavUtil.navigateToPushScreen(context, const DrawerScreen());
        return false;
      },
      child: RefreshIndicator(
        color: Constant.GREEN_PRIMARY,
        onRefresh: () async {
          ref.invalidate(getAllCertificateProvider);
        },
        child: Scaffold(
          appBar: CustomAppBar(
            title: StringsUtil.CERTIFICATE,
            backgroundColor: Constant.WHITE_SECONDARY,
            leading: IconButton(
              onPressed: () => NavUtil.navigateToWithReplacement(
                  context, const DrawerScreen()),
              icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            ),
          ),
          backgroundColor: Constant.WHITE_SECONDARY,
          floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
          floatingActionButton: _buildFAB(context, certificateAsync),
          body: certificateAsync.when(
            loading: () => const Center(child: ColorLoader3()),
            error: (_, __) => _buildErrorState(context),
            data: (data) {
              final certificates = data.certificateData;
              if (certificates == null || certificates.isEmpty) {
                return _buildEmptyState(context);
              }
              return _buildCertificateList(certificates);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context, AsyncValue<dynamic> asyncValue) {
    return asyncValue.maybeWhen(
      data: (data) {
        final hasCertificates = data.certificateData?.isNotEmpty ?? false;
        return hasCertificates
            ? Padding(
                padding: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_12),
                child: FloatingActionButton(
                  backgroundColor: Constant.GREEN_PRIMARY,
                  foregroundColor: Constant.WHITE_PRIMARY,
                  shape: const CircleBorder(),
                  onPressed: () => _showAddCertificateSheet(context),
                  child: Icon(Icons.add, size: Constant.CONTAINER_SIZE_30),
                ),
              )
            : const SizedBox.shrink();
      },
      orElse: () => const SizedBox.shrink(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(ImageAndSvgUtils.CRETIFICATE_SVG),
            SizedBox(height: Constant.CONTAINER_SIZE_30),
            Text(
              StringsUtil.NO_CERTIFICATES_UPLOADED_YET,
              textAlign: TextAlign.center,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                Constant.FONT_WEIGHT_400,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            ElevatedButton.icon(
              onPressed: () => _showAddCertificateSheet(context),
              style: AppStyles.alertBoxButtonStyle(),
              icon: const Icon(Icons.add, color: Constant.WHITE_PRIMARY),
              label: Text(
                StringsUtil.ADD_NEW_CERTIFICATE,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificateList(List<CertificateData> certificates) {
    return ListView.builder(
      padding: EdgeInsets.only(
        top: Constant.SIZE_08,
        left: Constant.SIZE_05,
        right: Constant.SIZE_05,
      ),
      itemCount: certificates.length,
      itemBuilder: (context, index) {
        final cert = certificates[index];
        return Padding(
          padding: EdgeInsets.symmetric(
            vertical: Constant.SIZE_04,
            horizontal: Constant.SIZE_08,
          ),
          child: GestureDetector(
            onTap: () {
              ref.invalidate(viewComplainesProvider);
              NavUtil.navigateToPushScreen(
                context,
                CertificateDetailsScreen(
                  id: cert.id ?? 0,
                  certificateData: cert,
                ),
              );
            },
            child: Container(
              decoration: AppStyles.listCardContainerDecoration(context),
              child: ListTile(
                title: Text(
                  cert.certificateName ?? "-",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
                subtitle: Text(
                  Utils.toSlashDateFormat(cert.expireDate ?? ""),
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_500,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
                trailing: SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Text(
        StringsUtil.ERROR_LOADING_DATA,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_SECONDARY,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  void _showAddCertificateSheet(BuildContext context) {
    Utils.showAnimatedBottomDialog(
      context: context,
      header: StringsUtil.ADD_CERTIFICATE,
      child: const AddCertificateBottomSheet(
        header: StringsUtil.ADD_CERTIFICATE,
        isEdit: false,
      ),
    );
  }
}
