import 'package:efuelsoft/common/app_imports.dart';

class SubscriberDetailScreen extends StatefulWidget {
  final SubscriptionCustomer user;

  const SubscriberDetailScreen({super.key, required this.user});

  @override
  State<SubscriberDetailScreen> createState() => _SubscriberDetailScreenState();
}

class _SubscriberDetailScreenState extends State<SubscriberDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Constant.WHITE_SECONDARY,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Constant.WHITE_SECONDARY,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Subscriber Details",
          style: AppStyles.customTextStyle(context, Constant.BLACK_PRIMARY,
              FontWeight.w600, Constant.CONTAINER_SIZE_20),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          children: [
            _sectionCard(
              title: 'Personal Information',
              child: Column(
                children: [
                  _buildInfoRow("Subscriber Name", widget.user.fullName),
                  const DividerWidget(),
                  _buildInfoRow("Email ID", widget.user.email),
                  const DividerWidget(),
                  _buildInfoRow("User Mobile Number", widget.user.userMobile),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionCard(
              title: 'Company Information',
              child: Column(
                children: [
                  _buildInfoRow("Company Name", widget.user.companyName),
                  const DividerWidget(),
                  _buildInfoRow("Address", widget.user.address,
                      multiline: true),
                  const DividerWidget(),
                  _buildInfoRow("Petrol Pump Mobile Number",
                      widget.user.petrolPumpMobile),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionCard(
              title: 'Subscription Details',
              child: Column(
                children: [
                  _buildInfoRow("Subscription Type", widget.user.type),
                  const DividerWidget(),
                  _buildInfoRow("Start Date", widget.user.startDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      margin: EdgeInsets.only(bottom: Constant.CONTAINER_SIZE_16),
      child: Padding(
        padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: AppStyles.customTextStyle(
                        context,
                        Constant.BLACK_PRIMARY,
                        Constant.FONT_WEIGHT_600,
                        Constant.CONTAINER_SIZE_20)),
                if (trailing != null) trailing,
              ],
            ),
            SizedBox(height: Constant.CONTAINER_SIZE_16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool multiline = false}) {
    return Container(
      decoration: AppStyles.cardContainerDecoration(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              "$label ",
              style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_SECONDARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14),
            ),
          ),
          const Text(":"),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                value,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w600,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
