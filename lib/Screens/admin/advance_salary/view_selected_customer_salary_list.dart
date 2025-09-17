import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/approved_advance_salary.dart';

class ViewSelectedUserSalaryScreen extends ConsumerWidget {
  const ViewSelectedUserSalaryScreen({super.key, required this.employee});
  final EmployeeList employee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Constant.transparent,
          backgroundColor: Constant.WHITE_SECONDARY,
          title: Text(
            "Advance Salary Details",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              FontWeight.w600,
              Constant.CONTAINER_SIZE_20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => NavUtil.onBackPressed(context),
          ),
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_15),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _fetchLoginUserDetails(employee),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: ColorLoader3());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    snapshot.error.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_600,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                );
              }

              final details = snapshot.data!;
              final params = jsonEncode({
                "userId": details["userId"],
                "petrolPumpId": details["petrolPumpId"],
                "partUrl": NetworkUrl.approvedAdvanceSalaryUrl,
              });

              final salaryDataAsync =
                  ref.watch(getApprovedAdvanceSalaryListProvider(params));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details["customerName"],
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w600,
                      Constant.CONTAINER_SIZE_24,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    details["customerRole"],
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_400,
                      Constant.CONTAINER_SIZE_18,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Expanded(
                    child: salaryDataAsync.when(
                      data: (salarydata) {
                        final data = salarydata.advanceSalaryList ??
                            <ApprovedAdvanceSalaryList>[];

                        if (data.isEmpty) {
                          return Center(
                            child: Text(
                              "No Data Available",
                              style: AppStyles.customTextStyle(
                                context,
                                Constant.BLACK_PRIMARY,
                                Constant.FONT_WEIGHT_600,
                                Constant.CONTAINER_SIZE_20,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: EdgeInsets.only(top: Constant.SIZE_08),
                          itemCount: data.length,
                          itemBuilder: (context, index) {
                            final item = data[index];
                            return _SalaryCard(item: item);
                          },
                        );
                      },
                      loading: () => Center(child: ColorLoader3()),
                      error: (err, _) => Center(
                        child: Text(
                          err.toString(),
                          style: AppStyles.customTextStyle(
                            context,
                            Constant.BLACK_PRIMARY,
                            Constant.FONT_WEIGHT_600,
                            Constant.CONTAINER_SIZE_20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _fetchLoginUserDetails(EmployeeList emp) async {
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);

    return {
      "userId": emp.id ?? 0,
      "customerName": emp.fullName ?? "",
      "customerRole": emp.designation ?? "",
      "petrolPumpId": pumpId,
    };
  }
}

class _SalaryCard extends StatelessWidget {
  const _SalaryCard({required this.item});
  final ApprovedAdvanceSalaryList item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Utils.showAnimatedBottomDialog(
          context: context,
          header: "",
          child: ViewPendingAdvanceSalaryBottomSheet(
            data: _convertToAdvanceSalaryList(item),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: Constant.SIZE_10),
        padding: EdgeInsets.all(Constant.SIZE_10),
        decoration: AppStyles.listCardContainerDecoration(context),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.purpose ?? "-",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  if (item.requestedDate != null)
                    Text(
                      Utils.toSlashDateFormat(item.requestedDate!),
                      style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_SECONDARY,
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                  if (item.status != null)
                    Text(
                      item.status!,
                      style: AppStyles.customTextStyle(
                        context,
                        Utils.handleStatusColor(item.status ?? ""),
                        Constant.FONT_WEIGHT_500,
                        Constant.CONTAINER_SIZE_14,
                      ),
                    ),
                ],
              ),
            ),
            if (item.requestedAmount != null)
              Row(
                children: [
                  SvgPicture.asset(
                    ImageAndSvgUtils.RUPEE_SVG,
                    color: item.status == "Rejected"
                        ? Constant.RED_PRIMARY
                        : Constant.GREEN_PRIMARY,
                    width: Constant.CONTAINER_SIZE_16,
                    height: Constant.CONTAINER_SIZE_16,
                  ),
                  SizedBox(width: Constant.SIZE_04),
                  Text(
                    item.requestedAmount.toString(),
                    style: AppStyles.customTextStyle(
                      context,
                      item.status == "Rejected"
                          ? Constant.RED_PRIMARY
                          : Constant.GREEN_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                ],
              ),
            SizedBox(width: Constant.CONTAINER_SIZE_20),
            SvgPicture.asset(
              ImageAndSvgUtils.ARROW_FORWARD_IOS,
              height: Constant.CONTAINER_SIZE_16,
              color: Constant.BLACK_SECONDARY,
            ),
          ],
        ),
      ),
    );
  }

  static AdvanceSalaryList _convertToAdvanceSalaryList(
      ApprovedAdvanceSalaryList approved) {
    return AdvanceSalaryList(
      purpose: approved.purpose,
      requestedDate: approved.requestedDate,
      requestedAmount: approved.requestedAmount,
      approvedAmount: approved.approvedAmount,
      status: approved.status,
    );
  }
}
