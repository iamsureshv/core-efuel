class BoolieanApprovedRequest {
  bool? isApprovedRequest;

  BoolieanApprovedRequest({this.isApprovedRequest});

  BoolieanApprovedRequest.fromJson(Map<String, dynamic> json) {
    isApprovedRequest = json['isApprovedRequest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isApprovedRequest'] = this.isApprovedRequest;
    return data;
  }
}