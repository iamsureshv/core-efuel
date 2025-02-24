class ShiftStartAndEndModel {
  int? shiftId;
  String? shiftStartTime;
  String? shiftEndTime;
  String? status;
  String? month;
  String? shiftStartDay;
  String? shiftEndDay;
  String? shiftStartSelfie;
  String? shiftEndSelfie;
  String? latitude;
  String? longitude;

  ShiftStartAndEndModel(
      {this.shiftId,
      this.shiftStartTime,
      this.shiftEndTime,
      this.status,
      this.month,
      this.shiftStartDay,
      this.shiftEndDay,
      this.shiftStartSelfie,
      this.shiftEndSelfie,
      this.latitude,
      this.longitude});

  ShiftStartAndEndModel.fromJson(Map<String, dynamic> json) {
    shiftId = json['shiftId'] ?? 0;
    shiftStartTime = json['shiftStartTime'] ?? "";
    shiftEndTime = json['shiftEndTime'] ?? "";
    status = json['status'] ?? "";
    month = json['month'] ?? "";
    shiftStartDay = json['shiftStartDay'] ?? "";
    shiftEndDay = json['shiftEndDay'] ?? "";
    shiftStartSelfie = json['shiftStartSelfie'] ?? "";
    shiftEndSelfie = json['shiftEndSelfie'] ?? "";
    latitude = json['latitude'] ?? "";
    longitude = json['longitude'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['shiftId'] = this.shiftId;
    data['shiftStartTime'] = this.shiftStartTime;
    data['shiftEndTime'] = this.shiftEndTime;
    data['status'] = this.status;
    data['month'] = this.month;
    data['shiftStartDay'] = this.shiftStartDay;
    data['shiftEndDay'] = this.shiftEndDay;
    data['shiftStartSelfie'] = this.shiftStartSelfie;
    data['shiftEndSelfie'] = this.shiftEndSelfie;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    return data;
  }
}
