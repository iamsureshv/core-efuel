class ExpansesList {
  String? month;
  List<ExpenseList>? expenseList;

  ExpansesList({this.month, this.expenseList});

  ExpansesList.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['expenseList'] != null) {
      expenseList = <ExpenseList>[];
      json['expenseList'].forEach((v) {
        expenseList!.add(ExpenseList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['month'] = this.month;
    if (this.expenseList != null) {
      data['expenseList'] = this.expenseList!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  ExpansesList copyWith({
    String? month,
    List<ExpenseList>? expenseList,
  }) {
    return ExpansesList(
      month: month ?? this.month,
      expenseList: expenseList ?? this.expenseList,
    );
  }
}

class ExpenseList {
  String? createdDate;
  String? title;
  String? expenseDate;
  double? amount;
  String? status;
  String? rejectionReason;
  int? expenseId;
  String? createdBy;

  ExpenseList(
      {this.title,
      this.amount,
      this.createdDate,
      this.expenseDate,
      this.status,
      this.rejectionReason,
      this.expenseId,
      this.createdBy});

  ExpenseList.fromJson(Map<String, dynamic> json) {
    createdDate = json['createdDate'];
    expenseId = json['expenseId'];
    createdBy = json['createdBy'];
    status = json['status'] ?? "";
    rejectionReason = json['rejectionReason'] ?? "";

    title = json['title'] ?? "";
    amount = json['amount'] ?? 0.0;
    expenseDate = json['expenseDate'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['createdDate'] = this.createdDate;
    data['expenseId'] = this.expenseId;
    data['createdBy'] = this.createdBy;
    data['status'] = this.status;
    data['rejectionReason'] = this.rejectionReason;

    data['title'] = this.title;
    data['amount'] = this.amount;
    data['expenseDate'] = this.expenseDate;
    return data;
  }

  ExpenseList copyWith({
    String? createdDate,
    int? expenseId,
    String? createdBy,
    String? title,
    String? status,
    double? amount,
    String? expenseDate,
  }) {
    return ExpenseList(
      createdDate: createdDate ?? this.createdDate,
      expenseId: expenseId ?? this.expenseId,
      createdBy: createdBy ?? this.createdBy,
      title: title ?? this.title,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
    );
  }
}


// class ExpansesList {
//   String? month;
//   List<ExpenseList>? expenseList;

//   ExpansesList({this.month, this.expenseList});

//   ExpansesList.fromJson(Map<String, dynamic> json) {
//     month = json['month'];
//     if (json['expenseList'] != null) {
//       expenseList = <ExpenseList>[];
//       json['expenseList'].forEach((v) {
//         expenseList!.add(new ExpenseList.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['month'] = this.month;
//     if (this.expenseList != null) {
//       data['expenseList'] = this.expenseList!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class ExpenseList {
//   String? createdDate;
//   int? expenseId;
//   String? createdBy;

//   ExpenseList({this.createdDate, this.expenseId, this.createdBy});

//   ExpenseList.fromJson(Map<String, dynamic> json) {
//     createdDate = json['createdDate'];
//     expenseId = json['expenseId'];
//     createdBy = json['createdBy'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['createdDate'] = this.createdDate;
//     data['expenseId'] = this.expenseId;
//     data['createdBy'] = this.createdBy;
//     return data;
//   }
// }