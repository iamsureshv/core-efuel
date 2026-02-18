// class PayMentDetailSaleCalculation {
//   String? paymentType;
//   double? amount;
//   double? carryForward;
//   String? utrNo;
//   String? paymentImage;
//   String? paymentImageFile;

//   PayMentDetailSaleCalculation(
//       {this.paymentType,
//       this.amount,
//       this.carryForward,
//       this.utrNo,
//       this.paymentImage,
//       this.paymentImageFile});

//   PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
//     paymentType = json['paymentType']??"";
//     amount = json['amount']??0;
//     carryForward = json['carryForward']??0;
//     utrNo = json['utrNo']??"";
//     paymentImage = json['paymentImage']??"";
//     paymentImageFile = json['paymentImageFile']??"";
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['paymentType'] = this.paymentType;
//     data['amount'] = this.amount;
//     data['carryForward'] = this.carryForward;
//     data['utrNo'] = this.utrNo;
//     data['paymentImage'] = this.paymentImage;
//     data['paymentImageFile'] = this.paymentImageFile;
//     return data;
//   }
// }

// class PayMentDetailSaleCalculation {
//   String? paymentType;
//   double? amount;
//   String? utrNo;
//   double? carryForward;
//   String? paymentImage;
//   UpiBreakup? upiBreakup;

//   PayMentDetailSaleCalculation({
//     this.paymentType,
//     this.amount,
//     this.utrNo,
//     this.carryForward,
//     this.paymentImage,
//     this.upiBreakup,
//   });

//   PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
//     paymentType = json["paymentType"];
//     amount = (json["amount"] as num?)?.toDouble();
//     utrNo = json["utrNo"];
//     carryForward = (json["carryForward"] as num?)?.toDouble();
//     paymentImage = json["paymentImage"];
//     upiBreakup = json["upiBreakup"] != null
//         ? UpiBreakup.fromJson(json["upiBreakup"])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = {};
//     data["paymentType"] = paymentType;
//     data["amount"] = amount;
//     data["utrNo"] = utrNo;
//     data["carryForward"] = carryForward;
//     data["paymentImage"] = paymentImage;
//     if (upiBreakup != null) {
//       data["upiBreakup"] = upiBreakup!.toJson();
//     }
//     return data;
//   }
// }
// class UpiBreakup {
//   /// key = App name (Phone Pay, GPay, Paytm...)
//   Map<String, UpiApp>? apps;

//   UpiBreakup({this.apps});

//   UpiBreakup.fromJson(Map<String, dynamic> json) {
//     apps = {};
//     json.forEach((key, value) {
//       apps![key] = UpiApp.fromJson(value);
//     });
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = {};
//     apps?.forEach((key, value) {
//       data[key] = value.toJson();
//     });
//     return data;
//   }
// }
// class UpiApp {
//   double? amount;
//   double? carryForward;
//   List<String>? images;

//   UpiApp({
//     this.amount,
//     this.carryForward,
//     this.images,
//   });

//   UpiApp.fromJson(Map<String, dynamic> json) {
//     amount = (json["amount"] as num?)?.toDouble();
//     carryForward = (json["carryForward"] as num?)?.toDouble();
//     images = json["images"] != null
//         ? List<String>.from(json["images"])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = {};
//     data["amount"] = amount;
//     data["carryForward"] = carryForward;
//     if (images != null) {
//       data["images"] = images;
//     }
//     return data;
//   }
// }

class PayMentDetailSaleCalculation {
  int? paymentId;
  String? paymentType;
  double? amount;
  String? utrNo;
  double? carryForward;
  String? paymentImage;
  UpiBreakup? upiBreakup;

  PayMentDetailSaleCalculation({
    this.paymentId,
    this.paymentType,
    this.amount,
    this.utrNo,
    this.carryForward,
    this.paymentImage,
    this.upiBreakup,
  });

  PayMentDetailSaleCalculation.fromJson(Map<String, dynamic> json) {
    // backend sometimes uses different key names
    paymentId = json["paymentId"] ?? json["id"] ?? json["paymentid"];
    paymentType = json["paymentType"];
    amount = (json["amount"] as num?)?.toDouble();
    utrNo = json["utrNo"];
    carryForward = (json["carryForward"] as num?)?.toDouble();
    paymentImage = json["paymentImage"];
    upiBreakup = json["upiBreakup"] != null
        ? UpiBreakup.fromJson(json["upiBreakup"])
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = {
      "paymentType": paymentType,
      "amount": amount,
      "utrNo": utrNo,
      "carryForward": carryForward,
      "paymentImage": paymentImage,
      "upiBreakup": upiBreakup?.toJson(),
      "paymentId": paymentId,
    };

    return data;
  }
}

class UpiBreakup {
  /// key = App name (Phone Pay, GPay, Paytm...)
  Map<String, List<UpiApp>>? apps;

  UpiBreakup({this.apps});

  UpiBreakup.fromJson(Map<String, dynamic> json) {
    apps = {};
    json.forEach((key, value) {
      apps![key] = (value as List).map((e) => UpiApp.fromJson(e)).toList();
    });
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    apps?.forEach((key, value) {
      data[key] = value.map((e) => e.toJson()).toList();
    });
    return data;
  }
}

class UpiApp {
  String? paymentType;
  int? paymentId;
  double? amount;
  double? carryForward;
  String? images;

  UpiApp({
    this.paymentType,
    this.paymentId,
    this.amount,
    this.carryForward,
    this.images,
  });

  UpiApp.fromJson(Map<String, dynamic> json) {
    paymentType = json["paymentType"];
    paymentId = json["paymentId"] ?? json["id"] ?? json["paymentid"];
    amount = (json["amount"] as num?)?.toDouble();
    carryForward = (json["carryForward"] as num?)?.toDouble();
    images = json["images"];
  }

  Map<String, dynamic> toJson() {
    return {
      "paymentType": paymentType,
      "paymentId": paymentId,
      "amount": amount,
      "carryForward": carryForward,
      "images": images,
    };
  }
}
