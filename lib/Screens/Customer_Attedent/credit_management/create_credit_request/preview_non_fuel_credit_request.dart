import 'package:efuelsoft/common/app_imports.dart';
import 'package:efuelsoft/model/non_fuel_vehicle_list_model.dart';

class PreviewNonFuelCreditScreen extends ConsumerStatefulWidget {
  final NonFuelVehicleListModel vehicleDetails;
  final List<NonFuelProduct> lubricants;
  final double total;
  final String userName;
  final int customerId;
  final bool isEdit;

  const PreviewNonFuelCreditScreen({
    Key? key,
    required this.vehicleDetails,
    required this.lubricants,
    required this.total,
    required this.userName,
    required this.customerId,
    required this.isEdit,
  }) : super(key: key);

  @override
  PreviewNonFuelCreditState createState() => PreviewNonFuelCreditState();
}

class PreviewNonFuelCreditState
    extends ConsumerState<PreviewNonFuelCreditScreen> {
  bool _isLoading = false;
  String userType = '';

  @override
  void initState() {
    super.initState();
    _getUserProfile();
  }

  Future<void> _getUserProfile() async {
    userType =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE) ??
            '';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        NavUtil.onBackPressed(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Constant.WHITE_SECONDARY,
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            _buildBody(),
            if (_isLoading)
              Center(
                child: ColorLoader3(),
              ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        // floatingActionButton: _buildBottomBar(),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      surfaceTintColor: Constant.transparent,
      backgroundColor: Constant.WHITE_SECONDARY,
      title: Text(
        "Preview",
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildBody() {
    final driverName = widget.vehicleDetails.driverFullName;
    final vehicleNumber = (widget.vehicleDetails.vehicleNumber.isNotEmpty)?widget.vehicleDetails.vehicleNumber:"-";

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle(widget.userName),
          _buildVehicleCard(driverName, vehicleNumber),
          const SizedBox(height: 16),
          ListView.builder(
            itemCount: widget.lubricants.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (_, index) {
              final lube = widget.lubricants[index];
              return _buildLubricantCard(
                lube.productCategory,
                lube.productName,
                lube.productType,
                lube.uomQuantity?.toString() ?? '',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_24,
        ),
      ),
    );
  }

  Widget _buildVehicleCard(String driverName, String vehicleNumber) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildCardTitle('Vehicle Details'),
            const SizedBox(height: 10),
            _buildDetailRow('Driver Full Name', driverName),
            const Divider(color: Color(0xFFC6C6C6), thickness: 0.5),
            _buildDetailRow('Vehicle Number', vehicleNumber),
          ],
        ),
      ),
    );
  }

  Widget _buildCardTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: AppStyles.customTextStyle(
          context,
          Constant.BLACK_PRIMARY,
          FontWeight.w600,
          Constant.CONTAINER_SIZE_20,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_SECONDARY,
                FontWeight.w400,
                Constant.CONTAINER_SIZE_14,
              ),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 6),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLubricantCard(
      String category, String name, String type, String qty) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppStyles.cardContainerDecoration(context),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_18,
                    ),
                  ),
                  Text(
                    name,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                  Text(
                    type,
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      FontWeight.w400,
                      Constant.CONTAINER_SIZE_14,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              qty,
              style: AppStyles.customTextStyle(
                context,
                Constant.BLACK_PRIMARY,
                FontWeight.w500,
                Constant.CONTAINER_SIZE_16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return SizedBox(
      height: 60,
      child: Container(
        // color: Constant.WHITE_SECONDARY,
         decoration: BoxDecoration(
      color: Constant.WHITE_SECONDARY,
      borderRadius: BorderRadius.circular(0),
      boxShadow: [
        BoxShadow(
          color: Constant.BLACK_PRIMARY.withOpacity(0.1),
          spreadRadius: 3,
          blurRadius: 8,
          offset: Offset(0, -4),
        ),
      ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Total Amount: ₹ ${widget.total}',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _submitCreditRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: Constant.GREEN_PRIMARY,
                foregroundColor: Constant.WHITE_PRIMARY,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Constant.SIZE_10),
                ),
              ),
              child: Text(
                "Send Request",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.WHITE_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitCreditRequest() async {
    await Utils.showCustomDialogueBox(
      context: context,
      title: 'Credit Request',
      message:
          "Are you sure you want to send ${widget.userName} credit request?",

      // title: 'Credit Card Request',
      // message: 'Are you sure want to sent request to ${widget.userName}?',
      onConfirm: () async {
        final isConnected =
            await ref.read(networkProvider.notifier).isNetworkAvailable();
        if (!isConnected) {
          Utils.printLog(StringsUtil.NO_CONNECTION_TEXT);
          return;
        }

        setState(() => _isLoading = true);

        try {
          final params = {
            'jsonData': widget.isEdit
                ? [widget.vehicleDetails.toMapJsons()]
                : [widget.vehicleDetails.toJson()],
            'url': widget.isEdit
                ? "${NetworkUrl.updateNonFuelCreditRequestUrl}?customerId=${widget.customerId}"
                : NetworkUrl.addNonFuelCreditRequestUrl,
          };

          final response = widget.isEdit
              ? await ref
                  .read(updateCreditCustomerRequestProvider(params).future)
              : await ref
                  .read(creditNonFuelCustomerRequestProvider(params).future);

          final message = response.message?.isNotEmpty == true
              ? response.message
              : response.error?.isNotEmpty == true
                  ? response.error
                  : "Something went wrong.";

          // ignore: use_build_context_synchronously
          Utils.showToasts(message!, context, ToastGravity.CENTER);

          if (response.statusCode == 200) {
            ref.invalidate(getCreditListProvider);
            ref.invalidate(getNonFuelCreditDetailsProvider);

            final screen = userType != "CUSTOMER_ATTENDANT"
                ? const AdminCreditListScreen()
                : const CreditScreen();

            if (mounted) {
              NavUtil.navigateToWithReplacement(context, screen);
            }
          }
        } catch (e) {
          Utils.printLog('Error during request: $e');
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }
}
