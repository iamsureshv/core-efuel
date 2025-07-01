import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/divider_widget.dart';
import 'package:efuelsoft/widgets/preview_image_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:efuelsoft/model/view_credit_customer_profile_model.dart';
import 'package:flutter_svg/svg.dart';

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
              decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    'Customer Information',
                  ),
                  const SizedBox(height: 6),
                  _infoRow(
                    context,
                    'Phone Number',
                    customer?.phoneNumber ?? '-',
                    trailing: Container(
                      margin: EdgeInsets.only(left: 5),
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.call,
                          size: 14,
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
                  const DividerWidget(),
                  _infoRow(context, 'Address', customer?.address ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'Due amount',
                      customer?.dueAmount.toString() ?? "0.0"),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.listCardContainerDecoration(context),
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
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.listCardContainerDecoration(context),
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.listCardContainerDecoration(context),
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(context, 'Credit Terms'),
                  const SizedBox(height: 6),
                  _infoRow(context, 'Srtaer Date', credit?.startDate ?? '-'),
                  const DividerWidget(),
                  _infoRow(context, 'End Date', credit?.endDate ?? '-'),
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

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_600, Constant.CONTAINER_SIZE_20),
    );
  }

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
              "$label",
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14),
            ),
          ),
          Text(":"),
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
          // if (trailing != null)
          //   Container(
          //       // margin: EdgeInsets.only(bottom: 30),
          //       child: trailing),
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
