import 'package:efuelsoft/Screens/admin/approval_screens/fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/non_fuel_credit_approval_detail_screen.dart';
import 'package:efuelsoft/Screens/admin/approval_screens/view_advance_salary_approval_bottom_sheet.dart';
import 'package:efuelsoft/common/app_imports.dart';

class CreditApprovalList extends ConsumerStatefulWidget {
  const CreditApprovalList({super.key});

  @override
  CreditApprovalListState createState() => CreditApprovalListState();
}

class CreditApprovalListState extends ConsumerState<CreditApprovalList> {
  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(getCreditAndSalaryApprovalListProvider(''));

    return Container(
      color: Constant.WHITE_SECONDARY,
      child: asyncData.when(
        data: (list) => _buildList(context, list),
        loading: () => Center(child: ColorLoader3()),
        error: (err, _) => _buildErrorState(context, err),
      ),
    );
  }

  Widget _buildList(
      BuildContext context, List<AdvanceAndCreditListModel> list) {
    final filtered = list.where((item) {
      final type = item.creditRequestedType?.toUpperCase();
      return type == "FUEL" || type == "NON_FUEL";
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) => _buildListItem(context, filtered[index]),
    );
  }

  Widget _buildListItem(BuildContext context, AdvanceAndCreditListModel item) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: _buildTitleSection(context, item),
          trailing: _buildTrailingSection(context, item),
          onTap: () => _handleTap(context, item),
        ),
      ),
    );
  }

  Widget _buildTitleSection(
      BuildContext context, AdvanceAndCreditListModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.customerName?.isNotEmpty == true
              ? item.customerName!
              : 'Advance Salary',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_18,
          ),
        ),
        SizedBox(height: Constant.SIZE_04),
        Text(
          item.requestedByUser?.isNotEmpty == true
              ? item.requestedByUser!
              : item.createdBy ?? '',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.createdDate ?? '',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_SECONDARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_14,
          ),
        ),
      ],
    );
  }

  Widget _buildTrailingSection(
      BuildContext context, AdvanceAndCreditListModel item) {
    final isCredit = item.creditRequestedType?.isNotEmpty == true;
    final trailingText =
        isCredit ? item.creditRequestedType! : item.requestedAmount.toString();

    return SizedBox(
      width: Constant.CONTAINER_SIZE_100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            trailingText,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_SECONDARY,
              Constant.FONT_WEIGHT_400,
              Constant.CONTAINER_SIZE_14,
            ),
          ),
          SizedBox(width: Constant.CONTAINER_SIZE_10),
          SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        'No credit requests available.',
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          // FontWeight.w500,
          Constant.FONT_WEIGHT_500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
        child: Text(
          error.toString(),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            // FontWeight.w500,
            Constant.FONT_WEIGHT_500,
            Constant.CONTAINER_SIZE_16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, AdvanceAndCreditListModel item) {
    ref.invalidate(getFuelCreditDetailsProvider);

    final type = item.creditRequestedType?.toUpperCase();
    final id = item.customerId ?? 0;
    final date = item.createdDate ?? "";

    if (type == "NON_FUEL") {
      NavUtil.navigateToPushScreen(
          context, NonFuelCreditApprovalDetailScreen(id: id, date: date));
    } else if (type == "FUEL") {
      NavUtil.navigateToPushScreen(
          context, FuelCreditApprovalDetailScreen(id: id, date: date));
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(Constant.CONTAINER_SIZE_16)),
        ),
        builder: (context) =>
            ViewAdvanceSalaryApprovalBottomSheet(requestData: item),
      );
    }
  }
}




// import 'package:efuelsoft/Screens/admin/approval_screens/fuel_credit_approval_detail_screen.dart';
// import 'package:efuelsoft/Screens/admin/approval_screens/non_fuel_credit_approval_detail_screen.dart';
// import 'package:efuelsoft/Screens/admin/approval_screens/view_advance_salary_approval_bottom_sheet.dart';
// import 'package:efuelsoft/common/app_imports.dart';
 
// class CreditApprovalList extends ConsumerStatefulWidget {
//   const CreditApprovalList({super.key});

//   @override
//   CreditApprovalListState createState() => CreditApprovalListState();
// }

// class CreditApprovalListState extends ConsumerState<CreditApprovalList> {
//   @override
//   Widget build(BuildContext context) {
//     final getCreditListAsync =
//         ref.watch(getCreditAndSalaryApprovalListProvider(''));
//     return Container(
//       color: Constant.WHITE_SECONDARY,
//       child: Column(
//         children: [
//           Expanded(
//             child: getCreditListAsync.when(
//               data: (creditList) {
//                 // Debug: Check if data is received
//                 print("Data loaded successfully: ${creditList.length} items");
//                 print("Loaded Data: ${creditList.toString()}");

//                 // Check if creditList is empty

//                 final creditRequestList = creditList
//                     .where((item) =>
//                         item.creditRequestedType?.toUpperCase() == "FUEL" ||
//                         item.creditRequestedType?.toUpperCase() == "NON_FUEL")
//                     .toList();

//                 if (creditRequestList.isEmpty) {
//                   return Center(
//                     child: Text(
//                       'No credit requests available.',
//                       style: AppStyles.customTextStyle(
//                         context,
//                         Constant.BLACK_PRIMARY,
//                         FontWeight.w500,
//                         Constant.CONTAINER_SIZE_16,
//                       ),
//                     ),
//                   );
//                 }

//                 return ListView.builder(
//                   itemCount: creditRequestList.length,
//                   itemBuilder: (context, index) {
//                     final item = creditRequestList[index];

//                     return Padding(
//                       padding: EdgeInsets.symmetric(vertical: Constant.SIZE_05),
//                       child: Container(
//                         decoration:
//                             AppStyles.listCardContainerDecoration(context),
//                         child: ListTile(
//                           title: Column(
//                             children: [
//                               (item.customerName != null &&
//                                       item.customerName!.isNotEmpty)
//                                   ? Align(
//                                       alignment: Alignment.centerLeft,
//                                       child: Text(
//                                         item.customerName ?? '',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_PRIMARY,
//                                             Constant.FONT_WEIGHT_500,
//                                             Constant.CONTAINER_SIZE_18),
//                                       ),
//                                     )
//                                   : Align(
//                                       alignment: Alignment.centerLeft,
//                                       child: Text(
//                                         'Advance Salary',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_PRIMARY,
//                                             Constant.FONT_WEIGHT_500,
//                                             Constant.CONTAINER_SIZE_18),
//                                       ),
//                                     ),
//                               (item.requestedByUser != null &&
//                                       item.requestedByUser!.isNotEmpty)
//                                   ? Align(
//                                       alignment: Alignment.centerLeft,
//                                       child: Text(
//                                         item.requestedByUser ?? '',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_SECONDARY,
//                                             Constant.FONT_WEIGHT_400,
//                                             Constant.CONTAINER_SIZE_14),
//                                       ),
//                                     )
//                                   : Align(
//                                       alignment: Alignment.centerLeft,
//                                       child: Text(
//                                         item.createdBy ?? '',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_SECONDARY,
//                                             Constant.FONT_WEIGHT_400,
//                                             Constant.CONTAINER_SIZE_14),
//                                       ),
//                                     ),
//                               Align(
//                                 alignment: Alignment.centerLeft,
//                                 child: Text(
//                                   item.createdDate ?? '',
//                                   style: AppStyles.customTextStyle(
//                                       context,
//                                       Constant.BLACK_SECONDARY,
//                                       Constant.FONT_WEIGHT_400,
//                                       Constant.CONTAINER_SIZE_14),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           trailing: SizedBox(
//                             width: Constant.CONTAINER_SIZE_100,
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               children: [
//                                 (item.creditRequestedType != null &&
//                                         item.creditRequestedType!.isNotEmpty)
//                                     ? Text(
//                                         item.creditRequestedType ?? '',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_SECONDARY,
//                                             Constant.FONT_WEIGHT_400,
//                                             Constant.CONTAINER_SIZE_14),
//                                       )
//                                     : Text(
//                                         item.requestedAmount.toString() ?? '',
//                                         style: AppStyles.customTextStyle(
//                                             context,
//                                             Constant.BLACK_SECONDARY,
//                                             Constant.FONT_WEIGHT_400,
//                                             Constant.CONTAINER_SIZE_14),
//                                       ),
//                                 SizedBox(
//                                   width: Constant.CONTAINER_SIZE_10,
//                                 ),
//                                 SvgPicture.asset(
//                                     ImageAndSvgUtils.ARROW_FORWARD_IOS),
//                               ],
//                             ),
//                           ),
//                           onTap: () {
//                             ref.invalidate(getFuelCreditDetailsProvider);
//                             if (item.creditRequestedType == "NON_FUEL") {
//                               NavUtil.navigateToPushScreen(
//                                 context,
//                                 NonFuelCreditApprovalDetailScreen(
//                                     id: item.customerId ?? 0,
//                                     date: item.createdDate ?? ""),
//                               );
//                             } else if (item.creditRequestedType == "FUEL") {
//                               NavUtil.navigateToPushScreen(
//                                 context,
//                                 FuelCreditApprovalDetailScreen(
//                                     id: item.customerId ?? 0,
//                                     date: item.createdDate ?? ""),
//                               );
//                             } else {
//                               showModalBottomSheet(
//                                 context: context,
//                                 isScrollControlled: true,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.vertical(
//                                       top: Radius.circular(
//                                           Constant.CONTAINER_SIZE_16)),
//                                 ),
//                                 builder: (context) {
//                                   return ViewAdvanceSalaryApprovalBottomSheet(
//                                       requestData: item);
//                                 },
//                               );
//                             }
//                           },
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               },
//               loading: () => Center(child: ColorLoader3()),
//               error: (err, stack) => Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(Constant.CONTAINER_SIZE_10),
//                   child: Text(
//                     err.toString(),
//                     style: AppStyles.customTextStyle(
//                       context,
//                       Constant.BLACK_PRIMARY,
//                       FontWeight.w500,
//                       Constant.CONTAINER_SIZE_16,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
