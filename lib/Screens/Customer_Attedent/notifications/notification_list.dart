import 'package:efuelsoft/utility/constant.dart';
import 'package:efuelsoft/utility/customappbar.dart';
import 'package:efuelsoft/utility/image_svg_utility.dart';
import 'package:efuelsoft/utility/nav_util.dart';
import 'package:efuelsoft/utility/styles_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatelessWidget {
  final List<NotificationItem> notifications = [
    NotificationItem(
      title: "Credit Request Approved!",
      subtitle: "Kiran Kumar",
      content: "Manager Name",
      color: Constant.GREEN_PRIMARY,
      dateTime: DateTime(2024, 12, 1, 10, 0),
    ),
    NotificationItem(
      title: "Credit Request Rejected!",
      subtitle: "Kiran Kumar",
      content:
          "Your credit request has been rejected by the (manager Name). Please contact them for further clarification.",
      color: Constant.RED_PRIMARY,
      dateTime: DateTime(2024, 12, 1, 10, 0),
    ),
    NotificationItem(
      title: "Announcement",
      content:
          "Lorem ipsum dolor sit amet consectetur. Ut porttitor dictum et morbi at ipsum at. Enim feugiat sed enim vitae pretium.",
      dateTime: DateTime(2024, 11, 27, 10, 23),
    ),
    NotificationItem(
      title: "New Credit Assigned!",
      subtitle: "Kiran Kumar",
      content:
          "Admin has created a credit for you. Please verify the details and proceed with the necessary actions.",
      color: Constant.GREEN_PRIMARY,
      dateTime: DateTime(2024, 11, 28, 18, 0),
    ),
    NotificationItem(
      title: "Advance Salary Approved",
      amount: "₹ 1,000",
      content:
          "Your advance salary request has been approved by Admin. The amount will be credited shortly",
      dateTime: DateTime(2024, 11, 27, 12, 23),
    ),
    NotificationItem(
      title: "Advance Salary Rejected",
      amount: "₹ 1,000",
      content:
          "Your advance salary request has been rejected. Please contact your manager for more details.",
      dateTime: DateTime(2024, 11, 27, 12, 23),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   leading: BackButton(),
      //   title:
      //       Text("Notification", style: TextStyle(fontWeight: FontWeight.bold)),
      //   actions: [
      //     TextButton(
      //       onPressed: () {},
      //       child:
      //           Text("Mark all as read", style: TextStyle(color: Colors.green)),
      //     ),
      //   ],
      //   backgroundColor: Constant.WHITE_SECONDARY,

      //   // backgroundColor: Colors.white,
      //   foregroundColor: Colors.black,
      //   elevation: 0,
      // ),
      appBar: CustomAppBar(
        leading: IconButton(
          onPressed: () => NavUtil.onBackPressed(context),
          icon: SvgPicture.asset(ImageAndSvgUtils.ARROW_BACKWORD_IOS),
        ),
        title: "Notification",
        actions: [
          TextButton(
            onPressed: () {},
            child: Text("Mark all as read",
                style: AppStyles.customTextStyle(
                  context,
                  Constant.GREEN_PRIMARY,
                  FontWeight.w400,
                  Constant.CONTAINER_SIZE_14,
                ),
                textAlign: TextAlign.end),
          ),
        ],
        backgroundColor: Constant.WHITE_SECONDARY,
      ),
      body: Container(
        color: Constant.WHITE_SECONDARY,
        child: ListView.builder(
          itemCount: notifications.length,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          itemBuilder: (context, index) {
            final item = notifications[index];
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Constant.WHITE_PRIMARY,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    spreadRadius: 2,
                    blurRadius: 6,
                  ),
                ],
              ),
              // decoration: AppStyles.listCardContainerDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,

                    style: AppStyles.customTextStyle(
                      context,
                      item.color ?? Constant.BLACK_PRIMARY,
                      FontWeight.w500,
                      Constant.CONTAINER_SIZE_16,
                    ),
                    // style: TextStyle(
                    //   fontSize: 16,
                    //   fontWeight: FontWeight.bold,
                    //   color: item.color ?? Colors.black,
                    // ),
                  ),
                  if (item.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        item.subtitle!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_14,
                        ),
                        // style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (item.amount != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        item.amount!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w500,
                          Constant.CONTAINER_SIZE_16,
                        ),
                        // style: const TextStyle(
                        //   fontSize: 18,
                        //   fontWeight: FontWeight.bold,
                        // ),
                      ),
                    ),
                  if (item.content != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        item.content!,
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_14,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat("dd/MM/yyyy").format(item.dateTime),
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_12,
                        ),
                        // style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(width: 5),
                      const VerticalDivider(width: 1, color: Colors.black26),

                      // VerticalDivider(
                      //   width: 1.5,
                      //   color: Constant.BLACK_PRIMARY,
                      // ),
                      const SizedBox(width: 5),
                      Text(
                        DateFormat("hh:mm a").format(item.dateTime),
                        style: AppStyles.customTextStyle(
                          context,
                          Constant.BLACK_PRIMARY,
                          FontWeight.w400,
                          Constant.CONTAINER_SIZE_12,
                        ),
                        // style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class NotificationItem {
  final String title;
  final String? subtitle;
  final String? content;
  final String? amount;
  final Color? color;
  final DateTime dateTime;

  NotificationItem({
    required this.title,
    required this.dateTime,
    this.subtitle,
    this.content,
    this.amount,
    this.color,
  });
}
