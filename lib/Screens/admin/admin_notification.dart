import 'dart:convert';

import 'package:efuelsoft/model/notification_list_model.dart';
import 'package:efuelsoft/provider/provider.dart';
import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/network_url.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:efuelsoft/utility/utils.dart';
import 'package:efuelsoft/widgets/fuel_loader_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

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
  Widget build(BuildContext context) {
    final params = jsonEncode({
      "petrolPumpId": 2,
      "userId": 1,
      "partUrl": NetworkUrl.notificaionUrl,
    });
    final notificationListAsync =
        ref.watch(getAllAdminNotificationListProvider(params));

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Notification",
        actions: [
          TextButton(
            onPressed: () => _markAllNotificationsAsRead(notificationListAsync),
            child: Text(
              "Mark all as read",
              style: AppStyles.customTextStyle(
                context,
                Constant.GREEN_PRIMARY,
                FontWeight.w400,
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
              loading: () => Center(child: ColorLoader3()),
              error: (err, _) => Center(
                child: Text(
                  "$err",
                  style: AppStyles.customTextStyle(
                    context,
                    Constant.BLACK_PRIMARY,
                    FontWeight.w500,
                    Constant.CONTAINER_SIZE_16,
                  ),
                ),
              ),
            ),
            if (_isLoading) Center(child: ColorLoader3())
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationList(
      BuildContext context, List<NotificationListModel> notifications) {
    if (notifications.isEmpty) {
      return Center(
        child: Text(
          "No Notification Available",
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
      itemCount: notifications.length,
      padding: EdgeInsets.symmetric(
        vertical: Constant.CONTAINER_SIZE_10,
        horizontal: Constant.CONTAINER_SIZE_12,
      ),
      itemBuilder: (context, index) {
        final item = notifications[index];
        return GestureDetector(
          onTap: () => _markNotificationAsRead(item.notificationId ?? 0),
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
            spreadRadius: 2,
            blurRadius: 6,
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
              FontWeight.w500,
              Constant.CONTAINER_SIZE_16,
            ),
          ),
          if (item.subject != null)
            Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Text(
                item.subject!,
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w500,
                  Constant.CONTAINER_SIZE_14,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                item.createdTime != null
                    ? DateFormat("dd/MM/yyyy")
                        .format(_dateTimeFormat.parse(item.createdTime!))
                    : '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_12,
                ),
              ),
              const SizedBox(width: 5),
              const VerticalDivider(width: 1, color: Colors.black26),
              const SizedBox(width: 5),
              Text(
                item.createdTime != null
                    ? DateFormat("hh:mm a")
                        .format(_dateTimeFormat.parse(item.createdTime!))
                    : '',
                style: AppStyles.customTextStyle(
                  context,
                  Constant.BLACK_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _markNotificationAsRead(int id) async {
    try {
      setState(() => _isLoading = true);

      final params = {
        "id": id,
        "petrolPumpId": 2,
        "userId": 1,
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
            "petrolPumpId": 2,
            "userId": 1,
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
