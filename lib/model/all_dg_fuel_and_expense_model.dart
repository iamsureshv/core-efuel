class AllDgFuelAndExpenseModel {
  String? message;
  String? status;
  List<DgFuelExpenseList>? dgFuelExpenseList;

  AllDgFuelAndExpenseModel({this.message, this.status, this.dgFuelExpenseList});

  AllDgFuelAndExpenseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    status = json['status'];
    if (json['dgFuel_expense_list'] != null) {
      dgFuelExpenseList = <DgFuelExpenseList>[];
      json['dgFuel_expense_list'].forEach((v) {
        dgFuelExpenseList!.add(new DgFuelExpenseList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    data['status'] = this.status;
    if (this.dgFuelExpenseList != null) {
      data['dgFuel_expense_list'] =
          this.dgFuelExpenseList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DgFuelExpenseList {
  int? id;
  String? approveMandatory;
  int? petrolPumpId;
  bool? isActive;

  DgFuelExpenseList(
      {this.id, this.approveMandatory, this.petrolPumpId, this.isActive});

  DgFuelExpenseList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    approveMandatory = json['approveMandatory'];
    petrolPumpId = json['petrolPumpId'];
    isActive = json['isActive'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['approveMandatory'] = this.approveMandatory;
    data['petrolPumpId'] = this.petrolPumpId;
    data['isActive'] = this.isActive;
    return data;
  }
}
