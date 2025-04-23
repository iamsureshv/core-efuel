import 'package:efuelsoft/Screens/admin/approval_screens/fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/non_fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/view_advance_salary_approval_bottom_sheet.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CreditApprovalList extends ConsumerStatefulWidget {
  CreditApprovalListState createState() => CreditApprovalListState();
}

class CreditApprovalListState extends ConsumerState<CreditApprovalList> {
  @override
  Widget build(BuildContext context) {
    final getCreditListAsync =
        ref.watch(getCreditAndSalaryApprovalListProvider(''));
    return Container(
      color: Constant.WHITE_SECONDARY,
      child: Column(
        children: [
          Expanded(
            child: getCreditListAsync.when(
              data: (creditList) {
                // Debug: Check if data is received
                print("Data loaded successfully: ${creditList.length} items");
                print("Loaded Data: ${creditList.toString()}");

                // Check if creditList is empty

                final creditRequestList = creditList
                    .where((item) =>
                        item.creditRequestedType?.toUpperCase() == "FUEL" ||
                        item.creditRequestedType?.toUpperCase() == "NON_FUEL")
                    .toList();

                if (creditRequestList.isEmpty) {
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

                return ListView.builder(
                  itemCount: creditRequestList.length,
                  itemBuilder: (context, index) {
                    final item = creditRequestList[index];

                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
                      child: Container(
                        decoration:
                            AppStyles.listCardContainerDecoration(context),
                        child: ListTile(
                          title: Column(
                            children: [
                              (item.customerName != null &&
                                      item.customerName!.isNotEmpty)
                                  ? Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        item.customerName ?? '',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_18),
                                      ),
                                    )
                                  : Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Advance Salary',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_PRIMARY,
                                            Constant.FONT_WEIGHT_500,
                                            Constant.CONTAINER_SIZE_18),
                                      ),
                                    ),
                              (item.requestedByUser != null &&
                                      item.requestedByUser!.isNotEmpty)
                                  ? Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        item.requestedByUser ?? '',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      ),
                                    )
                                  : Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        item.createdBy ?? '',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      ),
                                    ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item.createdDate ?? '',
                                  style: AppStyles.customTextStyle(
                                      context,
                                      Constant.BLACK_SECONDARY,
                                      Constant.FONT_WEIGHT_400,
                                      Constant.CONTAINER_SIZE_14),
                                ),
                              ),
                            ],
                          ),
                          trailing: SizedBox(
                            width: Constant.CONTAINER_SIZE_100,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                (item.creditRequestedType != null &&
                                        item.creditRequestedType!.isNotEmpty)
                                    ? Text(
                                        item.creditRequestedType ?? '',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      )
                                    : Text(
                                        item.requestedAmount.toString() ?? '',
                                        style: AppStyles.customTextStyle(
                                            context,
                                            Constant.BLACK_SECONDARY,
                                            Constant.FONT_WEIGHT_400,
                                            Constant.CONTAINER_SIZE_14),
                                      ),
                                SizedBox(
                                  width: Constant.CONTAINER_SIZE_10,
                                ),
                                SvgPicture.asset(
                                    ImageAndSvgUtils.ARROW_FORWARD_IOS),
                              ],
                            ),
                          ),
                          onTap: () {
                            ref.invalidate(getFuelCreditDetailsProvider);
                            if (item.creditRequestedType == "NON_FUEL") {
                              NavUtil.navigateToPushScreen(
                                context,
                                NonFuelCreditApprovalDetailScreen(
                                    id: item.customerId ?? 0,
                                    date: item.createdDate ?? ""),
                              );
                            } else if (item.creditRequestedType == "FUEL") {
                              NavUtil.navigateToPushScreen(
                                context,
                                FuelCreditApprovalDetailScreen(
                                    id: item.customerId ?? 0,
                                    date: item.createdDate ?? ""),
                              );
                            } else {
                              // showRejectionBottomSheet(
                              //     BuildContext context, int id, requestData) {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(
                                          Constant.CONTAINER_SIZE_16)),
                                ),
                                builder: (context) {
                                  return ViewAdvanceSalaryApprovalBottomSheet(
                                      requestData: item);
                                },
                              );
                              // }
                              // NavUtil.navigateToPushScreen(
                              //   context,
                              //   ViewAdvanceSalaryApprovalBottomSheet(
                              //     id: item.customerId ?? 0,
                              //   ),
                              // );
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(child: ColorLoader3()),
              error: (err, stack) => Center(
                child: Padding(
                  padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
                  child: Text(
                    err.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
