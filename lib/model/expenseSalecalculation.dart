
class ExpenseSaleCalCulation {
    List<DgFuelingResponses>? dgFuelingResponses;
    List<OtherExpenses>? otherExpenses;
    List<AdvanceSalary>? advanceSalary;

    ExpenseSaleCalCulation({this.dgFuelingResponses, this.otherExpenses, this.advanceSalary});

    ExpenseSaleCalCulation.fromJson(Map<String, dynamic> json) {
        dgFuelingResponses = json["dgFuelingResponses"] == null ? null : (json["dgFuelingResponses"] as List).map((e) => DgFuelingResponses.fromJson(e)).toList();
        otherExpenses = json["otherExpenses"] == null ? null : (json["otherExpenses"] as List).map((e) => OtherExpenses.fromJson(e)).toList();
        advanceSalary = json["advanceSalary"] == null ? null : (json["advanceSalary"] as List).map((e) => AdvanceSalary.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(dgFuelingResponses != null) {
            _data["dgFuelingResponses"] = dgFuelingResponses?.map((e) => e.toJson()).toList();
        }
        if(otherExpenses != null) {
            _data["otherExpenses"] = otherExpenses?.map((e) => e.toJson()).toList();
        }
        if(advanceSalary != null) {
            _data["advanceSalary"] = advanceSalary?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class AdvanceSalary {
    int? id;
    String? userName;
    int? userId;
    int? petrolPumpId;
    double? requestedAmount;
    String? requestedDate;
    String? purpose;
    dynamic status;
    dynamic remarks;

    AdvanceSalary({this.id, this.userName, this.userId, this.petrolPumpId, this.requestedAmount, this.requestedDate, this.purpose, this.status, this.remarks});

    AdvanceSalary.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        userName = json["userName"];
        userId = json["userId"];
        petrolPumpId = json["petrolPumpId"];
        requestedAmount = json["requestedAmount"];
        requestedDate = json["requestedDate"];
        purpose = json["purpose"];
        status = json["status"];
        remarks = json["remarks"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["userName"] = userName;
        _data["userId"] = userId;
        _data["petrolPumpId"] = petrolPumpId;
        _data["requestedAmount"] = requestedAmount;
        _data["requestedDate"] = requestedDate;
        _data["purpose"] = purpose;
        _data["status"] = status;
        _data["remarks"] = remarks;
        return _data;
    }
}

class OtherExpenses {
    String? title;
    double? amount;
    String? status;
    int? expenseId;
    String? expenseDate;

    OtherExpenses({this.title, this.amount, this.status, this.expenseId, this.expenseDate});

    OtherExpenses.fromJson(Map<String, dynamic> json) {
        title = json["title"];
        amount = json["amount"];
        status = json["status"];
        expenseId = json["expenseId"];
        expenseDate = json["expenseDate"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["title"] = title;
        _data["amount"] = amount;
        _data["status"] = status;
        _data["expenseId"] = expenseId;
        _data["expenseDate"] = expenseDate;
        return _data;
    }
}

class DgFuelingResponses {
    int? expenseId;
    int? userId;
    double? volume;
    double? amount;
    String? status;

    DgFuelingResponses({this.expenseId, this.userId, this.volume, this.amount, this.status});

    DgFuelingResponses.fromJson(Map<String, dynamic> json) {
        expenseId = json["expenseId"];
        userId = json["userId"];
        volume = json["volume"];
        amount = json["amount"];
        status = json["status"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["expenseId"] = expenseId;
        _data["userId"] = userId;
        _data["volume"] = volume;
        _data["amount"] = amount;
        _data["status"] = status;
        return _data;
    }
}