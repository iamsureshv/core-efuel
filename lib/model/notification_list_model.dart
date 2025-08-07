class NotificationListModel {
  int? notificationId;
  String? title;
  String? subject;
  String? status;
  bool? isRead;
  String? createdTime;

  NotificationListModel(
      {this.notificationId,
      this.title,
      this.subject,
      this.status,
      this.isRead,
      this.createdTime});

  NotificationListModel.fromJson(Map<String, dynamic> json) {
    notificationId = json['notificationId'];
    title = json['title'];
    subject = json['subject'];
    status = json['status'];
    isRead = json['isRead'];
    createdTime = json['createdTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['notificationId'] = this.notificationId;
    data['title'] = this.title;
    data['subject'] = this.subject;
    data['status'] = this.status;
    data['isRead'] = this.isRead;
    data['createdTime'] = this.createdTime;
    return data;
  }
}