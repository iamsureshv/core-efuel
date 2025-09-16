class CreditSaleCalculation {
  Data? data;
  String? message;

  CreditSaleCalculation({this.data, this.message});

  CreditSaleCalculation.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  List<CreditPaymentResponses>? creditPaymentResponses;
  List<CreditResponses>? creditResponses;
  List<AdvanceSalaryResponses>? advanceSalaryResponses;

  Data(
      {this.creditPaymentResponses,
      this.creditResponses,
      this.advanceSalaryResponses});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['creditPaymentResponses'] != null) {
      creditPaymentResponses = <CreditPaymentResponses>[];
      json['creditPaymentResponses'].forEach((v) {
        creditPaymentResponses!.add(new CreditPaymentResponses.fromJson(v));
      });
    }
    if (json['creditResponses'] != null) {
      creditResponses = <CreditResponses>[];
      json['creditResponses'].forEach((v) {
        creditResponses!.add(new CreditResponses.fromJson(v));
      });
    }
    if (json['advanceSalaryResponses'] != null) {
      advanceSalaryResponses = <AdvanceSalaryResponses>[];
      json['advanceSalaryResponses'].forEach((v) {
        advanceSalaryResponses!.add(new AdvanceSalaryResponses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.creditPaymentResponses != null) {
      data['creditPaymentResponses'] =
          this.creditPaymentResponses!.map((v) => v.toJson()).toList();
    }
    if (this.creditResponses != null) {
      data['creditResponses'] =
          this.creditResponses!.map((v) => v.toJson()).toList();
    }
    if (this.advanceSalaryResponses != null) {
      data['advanceSalaryResponses'] =
          this.advanceSalaryResponses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CreditPaymentResponses {
  String? name;
  double? amount;
  String? paymentType;

  CreditPaymentResponses({this.name, this.amount, this.paymentType});

  CreditPaymentResponses.fromJson(Map<String, dynamic> json) {
    name = json['name'] ?? "";
    amount = (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0;
    paymentType = json['paymentType'] ?? ""; // <-- Parse new field
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['amount'] = amount;
    data['paymentType'] = paymentType; 
    return data;
  }
}


class CreditResponses {
  int? customerId;
  String? name;
  double? amount;
  List<Fuel>? fuel;
  List<NonFuel>? nonFuel;

  CreditResponses(
      {this.customerId, this.name, this.amount, this.fuel, this.nonFuel});

  CreditResponses.fromJson(Map<String, dynamic> json) {
    customerId = json['customerId'] ?? 0;
    name = json['name'] ?? "";
    amount = (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0;

    if (json['fuel'] != null) {
      fuel = <Fuel>[];
      json['fuel'].forEach((v) {
        fuel!.add(new Fuel.fromJson(v));
      });
    }
    if (json['non_Fuel'] != null) {
      nonFuel = <NonFuel>[];
      json['non_Fuel'].forEach((v) {
        nonFuel!.add(new NonFuel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['customerId'] = this.customerId;
    data['name'] = this.name;
    data['amount'] = this.amount;
    if (this.fuel != null) {
      data['fuel'] = this.fuel!.map((v) => v.toJson()).toList();
    }
    if (this.nonFuel != null) {
      data['non_Fuel'] = this.nonFuel!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Fuel {
  String? fuelType;
  double? quantity;
  double? creditAmount;

  Fuel({this.fuelType, this.quantity, this.creditAmount});

  Fuel.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuel_type'] ?? "";
    quantity =
        (json['quantity'] is num) ? (json['quantity'] as num).toDouble() : 0.0;
    creditAmount = (json['creditAmount'] is num)
        ? (json['creditAmount'] as num).toDouble()
        : 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fuel_type'] = fuelType;
    data['quantity'] = quantity;
    data['creditAmount'] = creditAmount;
    return data;
  }
}

// class Fuel {
//   String? fuelType;
//   double? quantity;
//   double? creditAmount;

//   Fuel({this.fuelType, this.quantity, this.creditAmount});

//   Fuel.fromJson(Map<String, dynamic> json) {
//     fuelType = json['fuel_type'] ?? "";
//     quantity = json['quantity'] ?? 0.0;
//     creditAmount = json['creditAmount'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['fuel_type'] = this.fuelType;
//     data['quantity'] = this.quantity;
//     data['creditAmount'] = this.creditAmount;
//     return data;
//   }
// }

class NonFuel {
  String? productName;
  double? quantity;
  double? creditAmount;

  NonFuel({this.productName, this.quantity, this.creditAmount});

  NonFuel.fromJson(Map<String, dynamic> json) {
    productName = json['product_name'] ?? "";
    quantity =
        (json['quantity'] is num) ? (json['quantity'] as num).toDouble() : 0.0;
    creditAmount = (json['creditAmount'] is num)
        ? (json['creditAmount'] as num).toDouble()
        : 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_name'] = productName;
    data['quantity'] = quantity;
    data['creditAmount'] = creditAmount;
    return data;
  }
}

// class NonFuel {
//   String? productName;
//   double? quantity;
//   double? creditAmount;

//   NonFuel({this.productName, this.quantity, this.creditAmount});

//   NonFuel.fromJson(Map<String, dynamic> json) {
//     productName = json['product_name'] ?? "";
//     quantity = json['quantity'] ?? 0.0;
//     creditAmount = json['creditAmount'] ?? 0.0;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['product_name'] = this.productName;
//     data['quantity'] = this.quantity;
//     data['creditAmount'] = this.creditAmount;
//     return data;
//   }
// }

class AdvanceSalaryResponses {
  int? id;
  String? userName;
  int? userId;
  int? petrolPumpId;
  double? requestedAmount;
  String? requestedDate;
  String? purpose;
  String? status;
  String? remarks;

  AdvanceSalaryResponses(
      {this.id,
      this.userName,
      this.userId,
      this.petrolPumpId,
      this.requestedAmount,
      this.requestedDate,
      this.purpose,
      this.status,
      this.remarks});

  AdvanceSalaryResponses.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    userName = json['userName'] ?? "";
    userId = json['userId'] ?? 0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    requestedAmount = json['requestedAmount'] ?? 0.0;
    requestedDate = json['requestedDate'] ?? "";
    purpose = json['purpose'] ?? "";
    status = json['status'] ?? "";
    remarks = json['remarks'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['userName'] = this.userName;
    data['userId'] = this.userId;
    data['petrolPumpId'] = this.petrolPumpId;
    data['requestedAmount'] = this.requestedAmount;
    data['requestedDate'] = this.requestedDate;
    data['purpose'] = this.purpose;
    data['status'] = this.status;
    data['remarks'] = this.remarks;
    return data;
  }
}



// class CreditSaleCalculation {
//     Data? data;
//     String? message;

//     CreditSaleCalculation({this.data, this.message});

//     CreditSaleCalculation.fromJson(Map<String, dynamic> json) {
//         data = json["data"] == null ? null : Data.fromJson(json["data"]);
//         message = json["message"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         if(data != null) {
//             _data["data"] = data?.toJson();
//         }
//         _data["message"] = message;
//         return _data;
//     }
// }

// class Data {
//     List<CreditPaymentResponses>? creditPaymentResponses;
//     List<CreditResponses>? creditResponses;
//     List<AdvanceSalaryResponses>? advanceSalaryResponses;

//     Data({this.creditPaymentResponses, this.creditResponses, this.advanceSalaryResponses});

//     Data.fromJson(Map<String, dynamic> json) {
//         creditPaymentResponses = json["creditPaymentResponses"] == null ? null : (json["creditPaymentResponses"] as List).map((e) => CreditPaymentResponses.fromJson(e)).toList();
//         creditResponses = json["creditResponses"] == null ? null : (json["creditResponses"] as List).map((e) => CreditResponses.fromJson(e)).toList();
//         advanceSalaryResponses = json["advanceSalaryResponses"] == null ? null : (json["advanceSalaryResponses"] as List).map((e) => AdvanceSalaryResponses.fromJson(e)).toList();
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         if(creditPaymentResponses != null) {
//             _data["creditPaymentResponses"] = creditPaymentResponses?.map((e) => e.toJson()).toList();
//         }
//         if(creditResponses != null) {
//             _data["creditResponses"] = creditResponses?.map((e) => e.toJson()).toList();
//         }
//         if(advanceSalaryResponses != null) {
//             _data["advanceSalaryResponses"] = advanceSalaryResponses?.map((e) => e.toJson()).toList();
//         }
//         return _data;
//     }
// }

// class AdvanceSalaryResponses {
//     dynamic id;
//     String? userName;
//     dynamic userId;
//     dynamic petrolPumpId;
//     double? requestedAmount;
//     dynamic requestedDate;
//     dynamic purpose;
//     dynamic status;
//     dynamic remarks;

//     AdvanceSalaryResponses({this.id, this.userName, this.userId, this.petrolPumpId, this.requestedAmount, this.requestedDate, this.purpose, this.status, this.remarks});

//     AdvanceSalaryResponses.fromJson(Map<String, dynamic> json) {
//         id = json["id"];
//         userName = json["userName"];
//         userId = json["userId"];
//         petrolPumpId = json["petrolPumpId"];
//         requestedAmount = json["requestedAmount"];
//         requestedDate = json["requestedDate"];
//         purpose = json["purpose"];
//         status = json["status"];
//         remarks = json["remarks"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["id"] = id;
//         _data["userName"] = userName;
//         _data["userId"] = userId;
//         _data["petrolPumpId"] = petrolPumpId;
//         _data["requestedAmount"] = requestedAmount;
//         _data["requestedDate"] = requestedDate;
//         _data["purpose"] = purpose;
//         _data["status"] = status;
//         _data["remarks"] = remarks;
//         return _data;
//     }
// }

// class CreditResponses {
//     int? customerId;
//     String? name;
//     double? amount;
//     List<dynamic>? nonFuel;
//     List<dynamic>? fuel;

//     CreditResponses({this.customerId, this.name, this.amount, this.nonFuel, this.fuel});

//     CreditResponses.fromJson(Map<String, dynamic> json) {
//         customerId = json["customerId"];
//         name = json["name"];
//         amount = json["amount"];
//         nonFuel = json["non_Fuel"] ?? [];
//         fuel = json["fuel"] ?? [];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["customerId"] = customerId;
//         _data["name"] = name;
//         _data["amount"] = amount;
//         if(nonFuel != null) {
//             _data["non_Fuel"] = nonFuel;
//         }
//         if(fuel != null) {
//             _data["fuel"] = fuel;
//         }
//         return _data;
//     }
// }

// class CreditPaymentResponses {
//     String? name;
//     double? amount;

//     CreditPaymentResponses({this.name, this.amount});

//     CreditPaymentResponses.fromJson(Map<String, dynamic> json) {
//         name = json["name"];
//         amount = json["amount"];
//     }

//     Map<String, dynamic> toJson() {
//         final Map<String, dynamic> _data = <String, dynamic>{};
//         _data["name"] = name;
//         _data["amount"] = amount;
//         return _data;
//     }
// }