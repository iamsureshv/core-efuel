import 'package:efuelsoft/common/app_imports.dart';

class AdminNotificationScreen extends ConsumerStatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  ConsumerState<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState
    extends ConsumerState<AdminNotificationScreen> {
  bool _isLoading = false;
  final DateFormat _dateTimeFormat = DateFormat("dd-MM-yyyy HH:mm");
  @override
  void initState() {
    super.initState();
    fetchLoginUserDetails();
  }

  int loginUserId = 0;
  int petrolPumpId = 0;
  String userRole = "";
  bool _isInitialized = false;

  fetchLoginUserDetails() async {
    final userId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.USERID);
    final pumpId =
        await SharedPreferenceUtils.getIntValuesSF(StringsUtil.PETROLPUMPID);
    final role =
        await SharedPreferenceUtils.getStringValuesSF(StringsUtil.USERROLE);
    ref.invalidate(getAllAdminNotificationListProvider);
    setState(() {
      loginUserId = userId;
      petrolPumpId = pumpId;
      userRole = role;
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Center(child: ColorLoader3());
    }
    final params = jsonEncode({
      "petrolPumpId": petrolPumpId,
      "userId": loginUserId,
      "partUrl": NetworkUrl.notificaionUrl,
    });
    final notificationListAsync =
        ref.watch(getAllAdminNotificationListProvider(params));

    return RefreshIndicator(
      color: Constant.GREEN_PRIMARY,
      onRefresh: () async {
        ref.invalidate(getAllAdminNotificationListProvider);
      },
      child: Scaffold(
        appBar: CustomAppBar(
          leading: IconButton(
            onPressed: () => NavUtil.onBackPressed(context),
            icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
          ),
          title: "Notification",
          actions: [
            TextButton(
              onPressed: () =>
                  _markAllNotificationsAsRead(notificationListAsync),
              child: Text(
                "Mark all as read",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  Constant.FONT_WEIGHT_400,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          ],
          backgroundColor: Constant.WHITE_SECONDARY,
        ),
        body: Container(
          color: Constant.WHITE_SECONDARY,
          child: Stack(
            children: [
              notificationListAsync.when(
                data: (data) => _buildNotificationList(context, data),
                loading: () => const Center(child: ColorLoader3()),
                error: (err, _) => Center(
                  child: Text(
                    "$err",
                    style: AppStyles.customTextStyle(
                      context,
                      Constant.BLACK_PRIMARY,
                      Constant.FONT_WEIGHT_500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                  ),
                ),
              ),
              if (_isLoading) const Center(child: ColorLoader3())
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationList(
      BuildContext context, List<NotificationListModel> notifications) {
    if (notifications.isEmpty) {
      return Utils.buildErrorMessage(context, "No Notification Available");
    }

    // ✅ Sort by createdTime in descending order
    notifications.sort((a, b) {
      try {
        final dateA = _dateTimeFormat.parseStrict(a.createdTime ?? "");
        final dateB = _dateTimeFormat.parseStrict(b.createdTime ?? "");
        return dateB.compareTo(dateA); // Newest first
      } catch (e) {
        return 0;
      }
    });

    return ListView.builder(
      itemCount: notifications.length,
      padding: EdgeInsets.symmetric(
        vertical: Constant.SIZE_10,
        horizontal: Constant.CONTAINER_SIZE_12,
      ),
      itemBuilder: (context, index) {
        final item = notifications[index];
        return GestureDetector(
          onTap: () => _handleNotificationTap(item),
          child: _buildNotificationCard(context, item),
        );
      },
    );
  }

  Widget _buildNotificationCard(
      BuildContext context, NotificationListModel item) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Constant.SIZE_06),
      padding: EdgeInsets.all(Constant.CONTAINER_SIZE_16),
      decoration: BoxDecoration(
        color: item.isRead! ? const Color(0xFFF1F1F1) : Constant.WHITE_PRIMARY,
        borderRadius: BorderRadius.circular(Constant.CONTAINER_SIZE_16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: Constant.SIZE_02,
            blurRadius: Constant.SIZE_06,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title ?? "",
            style: AppStyles.customTextStyle(
              context,
              Constant.BLACK_PRIMARY,
              Constant.FONT_WEIGHT_500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          if (item.subject != null)
            Padding(
              padding: EdgeInsets.only(top: Constant.SIZE_06),
              child: Text(
                item.subject!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  Constant.FONT_WEIGHT_500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (item.createdTime != null &&
                  item.createdTime!.trim().isNotEmpty)
                ..._buildDateTimeWidgets(context, item.createdTime!)
              else
                Text(
                  'Invalid Date',
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    Constant.FONT_WEIGHT_400,
                    Constant.CONTAINER_SIZE_12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDateTimeWidgets(BuildContext context, String rawDate) {
    try {
      final parsedDate = _dateTimeFormat.parseStrict(rawDate);

      return [
        Text(
          DateFormat("dd/MM/yyyy").format(parsedDate),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_12,
          ),
        ),
        SizedBox(width: Constant.SIZE_05),
        VerticalDivider(width: Constant.SIZE_01, color: Constant.BLACK_PRIMARY),
        SizedBox(width: Constant.SIZE_05),
        Text(
          DateFormat("hh:mm a").format(parsedDate),
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_12,
          ),
        ),
      ];
    } catch (e) {
      Utils.printLog('Date parse error: $e');
      return [
        Text(
          'Invalid Date',
          style: AppStyles.customTextStyle(
            context,
            Constant.BLACK_PRIMARY,
            Constant.FONT_WEIGHT_400,
            Constant.CONTAINER_SIZE_12,
          ),
        ),
      ];
    }
  }

  Future<void> _handleNotificationTap(NotificationListModel item) async {
    // Step 1: Mark as read
    await _markNotificationAsRead(item.notificationId ?? 0);

    // Step 2: Navigate based on title
    switch (item.title) {
      case "Confirm Payment":
        ref.invalidate(getCreditPaymentApprovalListProvider);
        NavUtil.navigateToPushScreen(
          context,
          const AdminApprovalScreen(
            selectedTab: ApprovalTab.creditPayment,
          ),
        );
        break;
      case "Advance Salary Request":
        ref.invalidate(getCreditAndSalaryApprovalListProvider);
        NavUtil.navigateToPushScreen(
          context,
          const AdminApprovalScreen(
            selectedTab: ApprovalTab.advanceSalary,
          ),
        );
        break;
      case "Certificate Expiry Alert":
        ref.invalidate(getAllCertificateProvider);
        NavUtil.navigateToPushScreen(context, const CertificateList());
        break;

      case "Leave Request Approved":
      case "Leave Request Rejected":
        ref.invalidate(getShiftLitProvider);
        NavUtil.navigateToPushScreen(
          context,
          const OnShiftScreen(),
        );
        break;
      case "New Credit Request - FUEL":
      case "New Credit Request - NON_FUEL":
        ref.invalidate(getCreditAndSalaryApprovalListProvider);

        NavUtil.navigateToPushScreen(
          context,
          const AdminApprovalScreen(
            selectedTab: ApprovalTab.credit,
          ),
        );
        break;
      case "Leave Request Submitted":
        ref.invalidate(getApprovalListProvider);
        NavUtil.navigateToPushScreen(
          context,
          const AdminApprovalScreen(
            selectedTab: ApprovalTab.other,
          ),
        );
        break;

      case "Expense Approved":
      case "Expense Rejected":
        ref.invalidate(getExpansesListProvider);
        NavUtil.navigateToPushScreen(
          context,
          const ExpanseTabsScreen(),
        );
        break;

      case "CUSTOMER_ATTENDANT Shift Started":
      case "CUSTOMER_ATTENDANT Shift Ended":
      case "MANAGER Shift Started":
        NavUtil.navigateToPushScreen(context, const EmployeesScreen());
        break;
    }
  }

  Future<void> _markNotificationAsRead(int id) async {
    try {
      setState(() => _isLoading = true);

      final params = {
        "id": id,
        "petrolPumpId": petrolPumpId,
        "userId": loginUserId,
        "partUrl": NetworkUrl.markAsReadUrl,
      };
      Utils.printLog("Params $params");
      final responseData =
          await ref.read(updateApiByIdsProvider(params).future);

      if (responseData != null) {
        final message = responseData.message?.isNotEmpty == true
            ? responseData.message
            : responseData.error;

        if (message != null && message.isNotEmpty) {
          // ignore: use_build_context_synchronously
          Utils.showToasts(message, context, ToastGravity.CENTER);
        }
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.invalidate(getAllAdminNotificationListProvider);
      });
    } catch (e) {
      Utils.printLog("Error processing notification $id: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllNotificationsAsRead(
      AsyncValue<List<dynamic>> notificationListAsync) async {
    notificationListAsync.whenOrNull(
      data: (data) async {
        if (data.isEmpty) return;

        try {
          setState(() => _isLoading = true);

          // Step 1: Collect all notificationIds
          final List<int> ids = data
              .map<int>(
                  (item) => int.tryParse(item.notificationId.toString()) ?? 0)
              .where((id) => id != 0)
              .toList();

          if (ids.isEmpty) return;

          // Step 2: Send all IDs in one request
          final params = {
            "id": ids,
            "partUrl": NetworkUrl.markAsReadUrl,
            "petrolPumpId": petrolPumpId,
            "userId": loginUserId,
          };

          final responseData =
              await ref.read(updateApiByIdsProvider(params).future);

          if (responseData != null) {
            final message = responseData.message?.isNotEmpty == true
                ? responseData.message
                : responseData.error;

            if (message != null && message.isNotEmpty) {
              // ignore: use_build_context_synchronously
              Utils.showToasts(message, context, ToastGravity.CENTER);
            }
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.invalidate(getAllAdminNotificationListProvider);
          });
        } catch (e) {
          Utils.printLog("Error marking all as read: $e");
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }
}
