class AdvanceAndCreditListModel {
  String? customerName;
  int? customerId;
  String? createdBy;
  String? creditRequestedType;
  int? requestedByUserId;
  String? requestedPurpose;
  int? requestedId;
  String? requestedByUser;
  double? requestedAmount;
  String? createdDate;

  AdvanceAndCreditListModel({
    this.customerName,
    this.customerId,
    this.createdBy,
    this.creditRequestedType,
    this.requestedPurpose,
    this.requestedByUserId,
    this.requestedId,
    this.requestedByUser,
    this.requestedAmount,
    this.createdDate,
  });

  factory AdvanceAndCreditListModel.fromJson(Map<String, dynamic> json) {
    return AdvanceAndCreditListModel(
      customerName: json['customerName'] ?? "",
      customerId: json['customerId'] ?? 0,
      createdBy: json['createdBy'] ?? "",
      creditRequestedType: json['creditRequestedType'] ?? "",
      requestedPurpose: json['requestedPurpose'] ?? "",
      requestedByUserId: json['requestedByUserId'] ?? 0,
      requestedId: json['requestedId'] ?? 0,
      requestedByUser: json['requestedByUser'] ?? '',
      requestedAmount: (json['requestedAmount'] != null)
          ? double.tryParse(json['requestedAmount'].toString())
          : null,
      createdDate: json['createdDate'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "customerName": customerName,
      "customerId": customerId,
      "createdBy": createdBy,
      "creditRequestedType": creditRequestedType,
      "requestedPurpose": requestedPurpose,
      "requestedByUserId": requestedByUserId,
      "requestedId": requestedId,
      "requestedByUser": requestedByUser,
      "requestedAmount": requestedAmount,
      "createdDate": createdDate,
    };
  }

  /// Utility method to parse a list of JSON objects into a list of models
  static List<AdvanceAndCreditListModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => AdvanceAndCreditListModel.fromJson(json))
        .toList();
  }
}
