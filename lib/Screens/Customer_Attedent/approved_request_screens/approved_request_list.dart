import 'package:efuelsoft/common/app_imports.dart';
import 'approved_request_details_fuel.dart';
import 'approved_request_details_nonfuel.dart';

class ApprovedRequestList extends ConsumerStatefulWidget {
  const ApprovedRequestList({super.key});

  @override
  ConsumerState<ApprovedRequestList> createState() =>
      _ApprovedRequestListState();
}

class _ApprovedRequestListState extends ConsumerState<ApprovedRequestList> {
  int loginUserId = 0;
  int petrolPumpId = 0;

  @override
  void initState() {
    super.initState();
    _fetchLoginUserDetails();
  }

  Future<void> _fetchLoginUserDetails() async {
    loginUserId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID) ?? 0;
    petrolPumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID) ??
            0;

    Utils.printLog("Login User ID $loginUserId");
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final requestParams = jsonEncode({'petrolPumpId': petrolPumpId});

    final approvedRequests =
        ref.watch(getApprovedRequestProvider(requestParams));

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getApprovedRequestProvider);
      },
      child: Scaffold(
        appBar: CustomAppBar(
          leading: IconButton(
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
            onPressed: () => NavUtil.navigateToPushScreen(
                context, const CustomerAttendentDashboardScreen()),
          ),
          title: StringsUtil.APPROVED_REQUEST_TEXT,
          backgroundColor: Constant.WHITE_SECONDARY,
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
          child: approvedRequests.when(
            data: _buildApprovedRequestList,
            loading: () => const Center(child: ColorLoader3()),
            error: (_, __) => _buildErrorMessage(context),
          ),
        ),
      ),
    );
  }

  Widget _buildApprovedRequestList(List<dynamic>? data) {
    if (data == null || data.isEmpty) {
      return _buildNoDataMessage(context);
    }

    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final monthData = data[index];

        final sortedRequests = List.from(monthData.approvedRequests ?? []);
        sortedRequests.sort((a, b) {
          final dateA = DateFormat("dd-MM-yyyy HH:mm").parse(a.approvedDate);
          final dateB = DateFormat("dd-MM-yyyy HH:mm").parse(b.approvedDate);
          return dateB.compareTo(dateA);
        });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(monthData.month ?? "", context),
            ...sortedRequests.map((request) => RequestCard(
                  creditId: request.creditId ?? 0,
                  customerId: request.customerId ?? 0,
                  name: request.customerName ?? "",
                  role: request.approvedBy ?? "",
                  date: request.approvedDate ?? "",
                  category: request.creditRequestType == "NON_FUEL"
                      ? "Non-fuel"
                      : "Fuel",
                  status: request.customerName ?? "",
                )),
            SizedBox(height: Constant.SIZE_08),
          ],
        );
      },
    );
  }

  Widget _buildMonthHeader(String title, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: Constant.GREEN_SECONDARY,
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          Constant.FONT_WEIGHT_400,
          Constant.CONTAINER_SIZE_18,
        ),
      ),
    );
  }

  Widget _buildNoDataMessage(BuildContext context) {
    return Center(
      child: Text(
        "No Approved Request Available",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context) {
    return Center(
      child: Text(
        "Error loading data",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w500,
          Constant.CONTAINER_SIZE_16,
        ),
      ),
    );
  }
}

class RequestCard extends ConsumerWidget {
  final int creditId;
  final int customerId;
  final String name;
  final String role;
  final String date;
  final String category;
  final String status;

  const RequestCard({
    required this.creditId,
    required this.customerId,
    required this.name,
    required this.role,
    required this.date,
    required this.category,
    required this.status,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Constant.SIZE_10),
      child: Container(
        decoration: AppStyles.listCardContainerDecoration(context),
        child: ListTile(
          title: Text(
            name,
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_18,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSubText(role, context),
              _buildSubText(Utils.toSlashDateFormat(date), context),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
              SizedBox(width: Constant.CONTAINER_SIZE_20),
              SvgPicture.asset(ImageAndSvgUtils.ARROW_FORWARD_IOS),
            ],
          ),
          onTap: () {
            _handleTap(ref, context);
          },
        ),
      ),
    );
  }

  void _handleTap(WidgetRef ref, BuildContext context) {
    if (category == "Non-fuel") {
      ref.invalidate(getNonFuelCreditDetailsProvider);
      NavUtil.navigateToPushScreen(
        context,
        ApprovedRequestDetails(
          creditId: creditId,
          customerId: customerId,
          name: name,
          role: role,
          date: date,
          category: category,
          status: status,
        ),
      );
    } else {
      ref.invalidate(getFuelCreditDetailsProvider);
      NavUtil.navigateToPushScreen(
        context,
        ApprovedRequestFuelDetails(
          creditId: creditId,
          customerId: customerId,
          name: name,
          role: role,
          date: date,
          category: category,
        ),
      );
    }
  }

  Widget _buildSubText(String text, BuildContext context) {
    return Text(
      text,
      style: AppStyles.customTextStyle(
        context,
        Constant.BLACK_SECONDARY,
        Constant.FONT_WEIGHT_400,
        Constant.CONTAINER_SIZE_14,
      ),
    );
  }
}
