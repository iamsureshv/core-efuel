class AllTransactionTypeModel {
  String? status;
  String? message;
  List<TransactionTypeList>? transactionTypeList;

  AllTransactionTypeModel(
      {this.status, this.message, this.transactionTypeList});

  AllTransactionTypeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['transaction_type_list'] != null) {
      transactionTypeList = <TransactionTypeList>[];
      json['transaction_type_list'].forEach((v) {
        transactionTypeList!.add(new TransactionTypeList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.transactionTypeList != null) {
      data['transaction_type_list'] =
          this.transactionTypeList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TransactionTypeList {
  int? id;
  String? transactionType;
  bool? isActive;

  TransactionTypeList({this.id, this.transactionType, this.isActive});

  TransactionTypeList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    transactionType = json['transactionType'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['transactionType'] = this.transactionType;
    data['isActive'] = this.isActive;
    return data;
  }
}