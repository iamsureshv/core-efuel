import 'package:efuelsoft/common/app_imports.dart';

class CustomerDetailsScreen extends ConsumerWidget {
  final AsyncValue<ViewCreditCustomerProfileModel> creditCustomerData;

  const CustomerDetailsScreen({super.key, required this.creditCustomerData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return creditCustomerData.when(
      data: (data) => _buildContent(context, data),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildContent(
      BuildContext context, ViewCreditCustomerProfileModel data) {
    final customer = data.profileData;
    final vehicle = customer?.vehicle!.first;
    final credit = customer?.creditTerms;

    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    'Customer Information',
                    trailing: Container(
                      margin: const EdgeInsets.only(left: 5),
                      height: 30,
                      width: 80,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final phone = customer?.phoneNumber ?? '';
                          if (phone.isNotEmpty) {
                            _makePhoneCall(phone);
                          }
                        },
                        icon: Icon(
                          Icons.call,
                          size: Constant.CONTAINER_SIZE_14,
                          color: Constant.GREEN_PRIMARY,
                        ),
                        label: Text(
                          'Call',
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.GREEN_PRIMARY,
                              Constant.FONT_WEIGHT_500,
                              Constant.CONTAINER_SIZE_14),
                        ),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(Constant.SIZE_10),
                          ),
                          side: const BorderSide(
                            color: Constant.GREEN_PRIMARY,
                          ),
                          padding:
                              EdgeInsets.symmetric(vertical: Constant.SIZE_08),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _infoRow(
                    context,
                    'Phone Number',
                    customer?.phoneNumber ?? '-',
                  ),
                  const DividerWidget(),
                  _infoRow(context, 'Address', customer?.address ?? '-'),
                  const DividerWidget(),
                  _infoRow(
                    context,
                    'Due amount',
                    '₹ ${Utils.formatAmountWithComma(customer?.dueAmount)}',
                  ),
                ],
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            Container(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, 'Identity Proof'),
                  const SizedBox(height: 6),
                  _fileDisplay(context, customer?.identityProof,
                      customer?.identityProofBase64),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, 'Blank Cheque'),
                  const SizedBox(height: 6),
                  _fileDisplay(context, customer?.bankCheque,
                      customer?.bankChequeBase64),
                ],
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            Container(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, 'Vehicle Information'),
                  const SizedBox(height: 6),
                  _infoRow(
                      context, 'Vehicle Type', vehicle?.vehicleType ?? '-'),
                  const DividerWidget(),
                  _infoRow(
                      context, 'Vehicle Number', vehicle?.vehicleNumber ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'Fuel Type', vehicle?.fuelType ?? '-'),
                  const DividerWidget(),
                  _infoRow(
                      context,
                      'Tank Capacity',
                      vehicle?.tankCapacity != null
                          ? '${vehicle!.tankCapacity} ltr'
                          : '-'),
                ],
              ),
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            Container(
              padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
              decoration: AppStyles.cardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, 'Credit Terms'),
                  const SizedBox(height: 6),
                  _infoRow(context, 'Start Date',
                      Utils.toSlashDateFormat(credit?.startDate ?? "") ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'End Date',
                      Utils.toSlashDateFormat(credit?.endDate ?? "") ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'Repayment Terms',
                      credit?.repaymentTerms ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'Interest Rate',
                      credit?.interestRate?.toString() ?? '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      throw 'Could not launch $callUri';
    }
  }

  Widget _sectionTitle(BuildContext context, String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_600,
            Constant.CONTAINER_SIZE_20,
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  // Widget _sectionTitle(BuildContext context, String title, {phoneNumber}) {
  //   return Text(
  //     title,
  //     style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
  //         Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
  //   );
  // }

  Widget _infoRow(BuildContext context, String label, String value,
      {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14),
            ),
          ),
          const Text(":"),
          Expanded(
            child: Align(
              alignment: Alignment.topRight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Text(value.toString(),
                          style: AppStyles.customTextStyle(
                              context,
                              Constant.BLACK_PRIMARY,
                              FontWeight.w500,
                              Constant.CONTAINER_SIZE_16)),
                    ),
                  ),
                  if (trailing != null) Container(child: trailing),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fileDisplay(
      BuildContext context, String? fileName, String? identityProofBase64) {
    if (fileName == null || fileName.isEmpty) return const Text('No file');
    return GestureDetector(
      onTap: () async {
        if (fileName.isNotEmpty) {
          NavUtil.navigateToPushScreen(
            context,
            ImagePreviewPage(
              imageUrls: [fileName],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image not available')),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Constant.WHITE_SECONDARY,
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SvgPicture.asset(
              ImageAndSvgUtils.IMG_PLACEHOLDER,
              color: Constant.BLACK_SECONDARY,
            ),
            const SizedBox(width: 10),
            if (fileName.isNotEmpty)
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
}
