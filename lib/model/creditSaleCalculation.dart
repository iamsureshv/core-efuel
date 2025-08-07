
class CreditSaleCalculation {
    Data? data;
    String? message;

    CreditSaleCalculation({this.data, this.message});

    CreditSaleCalculation.fromJson(Map<String, dynamic> json) {
        data = json["data"] == null ? null : Data.fromJson(json["data"]);
        message = json["message"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(data != null) {
            _data["data"] = data?.toJson();
        }
        _data["message"] = message;
        return _data;
    }
}

class Data {
    List<CreditPaymentResponses>? creditPaymentResponses;
    List<CreditResponses>? creditResponses;
    List<AdvanceSalaryResponses>? advanceSalaryResponses;

    Data({this.creditPaymentResponses, this.creditResponses, this.advanceSalaryResponses});

    Data.fromJson(Map<String, dynamic> json) {
        creditPaymentResponses = json["creditPaymentResponses"] == null ? null : (json["creditPaymentResponses"] as List).map((e) => CreditPaymentResponses.fromJson(e)).toList();
        creditResponses = json["creditResponses"] == null ? null : (json["creditResponses"] as List).map((e) => CreditResponses.fromJson(e)).toList();
        advanceSalaryResponses = json["advanceSalaryResponses"] == null ? null : (json["advanceSalaryResponses"] as List).map((e) => AdvanceSalaryResponses.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(creditPaymentResponses != null) {
            _data["creditPaymentResponses"] = creditPaymentResponses?.map((e) => e.toJson()).toList();
        }
        if(creditResponses != null) {
            _data["creditResponses"] = creditResponses?.map((e) => e.toJson()).toList();
        }
        if(advanceSalaryResponses != null) {
            _data["advanceSalaryResponses"] = advanceSalaryResponses?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class AdvanceSalaryResponses {
    dynamic id;
    String? userName;
    dynamic userId;
    dynamic petrolPumpId;
    double? requestedAmount;
    dynamic requestedDate;
    dynamic purpose;
    dynamic status;
    dynamic remarks;

    AdvanceSalaryResponses({this.id, this.userName, this.userId, this.petrolPumpId, this.requestedAmount, this.requestedDate, this.purpose, this.status, this.remarks});

    AdvanceSalaryResponses.fromJson(Map<String, dynamic> json) {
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

class CreditResponses {
    int? customerId;
    String? name;
    double? amount;
    List<dynamic>? nonFuel;
    List<dynamic>? fuel;

    CreditResponses({this.customerId, this.name, this.amount, this.nonFuel, this.fuel});

    CreditResponses.fromJson(Map<String, dynamic> json) {
        customerId = json["customerId"];
        name = json["name"];
        amount = json["amount"];
        nonFuel = json["non_Fuel"] ?? [];
        fuel = json["fuel"] ?? [];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["customerId"] = customerId;
        _data["name"] = name;
        _data["amount"] = amount;
        if(nonFuel != null) {
            _data["non_Fuel"] = nonFuel;
        }
        if(fuel != null) {
            _data["fuel"] = fuel;
        }
        return _data;
    }
}

class CreditPaymentResponses {
    String? name;
    double? amount;

    CreditPaymentResponses({this.name, this.amount});

    CreditPaymentResponses.fromJson(Map<String, dynamic> json) {
        name = json["name"];
        amount = json["amount"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["name"] = name;
        _data["amount"] = amount;
        return _data;
    }
}