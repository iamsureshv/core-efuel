import 'package:efuelsoft/model/approvals_models/sales_calculation_approval_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/credit_and_payment_approvals/view_pending_credit_bottom_sheet.dart';

class SalesCalculationApprovalList extends ConsumerStatefulWidget {
  const SalesCalculationApprovalList({super.key});

  @override
  ConsumerState<SalesCalculationApprovalList> createState() =>
      SalesCalculationApprovalListState();
}

class SalesCalculationApprovalListState
    extends ConsumerState<SalesCalculationApprovalList> {
  @override
  Widget build(BuildContext context) {
    final creditListAsync = ref.watch(getSalesCalculationApprovalProvider(''));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: creditListAsync.when(
        loading: () => Center(child: ColorLoader3()),
        error: (err, stack) => _buildErrorMessage(context, err.toString()),
        data: (creditList) {
          final items = creditList;

          if (items == null || items.isEmpty) {
            return _buildNoDataMessage(context);
          }

          return ListView.separated(
            padding: const EdgeInsets.all(6),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildCreditPaymentTile(context, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildCreditPaymentTile(
      BuildContext context, dynamic item) {
    return Container(
      decoration: AppStyles.listCardContainerDecoration(context),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.createdDate?.isNotEmpty ?? false)
              Text(
                item.createdDate!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_18,
                ),
              ),
            if (item.createdBy?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  item.createdBy!,
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_SECONDARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_14,
                  ),
                ),
              ),
            // if (item.date?.isNotEmpty ?? false)
            //   Padding(
            //     padding: const EdgeInsets.only(top: 2),
            //     child: Text(
            //       item.date!,
            //       style: AppStyles.customTextStyle(
            //         context,
            //         Constant.BLACK_SECONDARY,
            //         Constant.FONT_WEIGHT_400,
            //         Constant.CONTAINER_SIZE_14,
            //       ),
            //     ),
            //   ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // if (item.amount != null)
            //   Text(
            //     "₹ ${item.amount.toStringAsFixed(2)}",
            //     style: AppStyles.customTextStyle(
            //       context,
            //       Constant.GREEN_PRIMARY,
            //       Constant.FONT_WEIGHT_400,
            //       Constant.CONTAINER_SIZE_14,
            //     ),
            //   ),
            const SizedBox(width: 15),
            SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
          ],
        ),
        onTap: () {
          // Utils.showAnimatedBottomDialog(
          //   context: context,
          //   header: item.customerName ?? "Customer",
          //   child: ViewPendingCreditBottomSheet(
          //     header: item.customerName ?? "Customer",
          //     data: item,
          //     isEdit: false,
          //   ),
          // );
        },
      ),
    );
  }

  Widget _buildNoDataMessage(BuildContext context) {
    return Center(
      child: Text(
        'No credit requests available.',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          message,
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            FontWeight.w500,
            Constant.CONTAINER_SIZE_16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
