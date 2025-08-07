class FuelStockLogResponse {
  String? status;
  String? message;
  List<StockVeriationData>? data;

  FuelStockLogResponse({this.status, this.message, this.data});

  FuelStockLogResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <StockVeriationData>[];
      json['data'].forEach((v) {
        data!.add(new StockVeriationData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class StockVeriationData {
  String? monthYear;
  List<StockLeveldata>? stockLeveldata;

  StockVeriationData({this.monthYear, this.stockLeveldata});

  StockVeriationData.fromJson(Map<String, dynamic> json) {
    monthYear = json['monthYear'];
    if (json['stockLeveldata'] != null) {
      stockLeveldata = <StockLeveldata>[];
      json['stockLeveldata'].forEach((v) {
        stockLeveldata!.add(new StockLeveldata.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['monthYear'] = this.monthYear;
    if (this.stockLeveldata != null) {
      data['stockLeveldata'] =
          this.stockLeveldata!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class StockLeveldata {
  String? date;
  List<FuelDetails>? fuelDetails;

  StockLeveldata({this.date, this.fuelDetails});

  StockLeveldata.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    if (json['fuelDetails'] != null) {
      fuelDetails = <FuelDetails>[];
      json['fuelDetails'].forEach((v) {
        fuelDetails!.add(new FuelDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['date'] = this.date;
    if (this.fuelDetails != null) {
      data['fuelDetails'] = this.fuelDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FuelDetails {
  String? fuelType;
  List<Tanks>? tanks;

  FuelDetails({this.fuelType, this.tanks});

  FuelDetails.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'];
    if (json['tanks'] != null) {
      tanks = <Tanks>[];
      json['tanks'].forEach((v) {
        tanks!.add(new Tanks.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    if (this.tanks != null) {
      data['tanks'] = this.tanks!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Tanks {
  int? tank;
  double? currentStock;

  Tanks({this.tank, this.currentStock});

  Tanks.fromJson(Map<String, dynamic> json) {
    tank = json['tank'] ?? 0;
    currentStock = json['currentStock'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tank'] = this.tank;
    data['currentStock'] = this.currentStock;
    return data;
  }
}

// class FuelStockLogResponse {
//   final String status;
//   final String message;
//   final List<MonthlyStockData> data;

//   FuelStockLogResponse({
//     required this.status,
//     required this.message,
//     required this.data,
//   });

//   factory FuelStockLogResponse.fromJson(Map<String, dynamic> json) {
//     return FuelStockLogResponse(
//       status: json['status'],
//       message: json['message'],
//       data: List<MonthlyStockData>.from(
//         json['data'].map((x) => MonthlyStockData.fromJson(x)),
//       ),
//     );
//   }
// }

// class MonthlyStockData {
//   final String monthYear;
//   final List<StockLevelData> stockLeveldata;

//   MonthlyStockData({
//     required this.monthYear,
//     required this.stockLeveldata,
//   });

//   factory MonthlyStockData.fromJson(Map<String, dynamic> json) {
//     return MonthlyStockData(
//       monthYear: json['monthYear'],
//       stockLeveldata: List<StockLevelData>.from(
//         json['stockLeveldata'].map((x) => StockLevelData.fromJson(x)),
//       ),
//     );
//   }
// }

// class StockLevelData {
//   final String date;
//   final List<TankStock> ms;
//   final List<TankStock> hsd;
//   final List<TankStock> xp95;

//   StockLevelData({
//     required this.date,
//     required this.ms,
//     required this.hsd,
//     required this.xp95,
//   });

//   factory StockLevelData.fromJson(Map<String, dynamic> json) {
//     return StockLevelData(
//       date: json['date'],
//       ms: json['MS'] != null
//           ? List<TankStock>.from(json['MS'].map((x) => TankStock.fromJson(x)))
//           : [],
//       hsd: json['HSD'] != null
//           ? List<TankStock>.from(json['HSD'].map((x) => TankStock.fromJson(x)))
//           : [],
//       xp95: json['XP95'] != null
//           ? List<TankStock>.from(json['XP95'].map((x) => TankStock.fromJson(x)))
//           : [],
//     );
//   }
// }

// class TankStock {
//   final int tank;
//   final double currentStock;

//   TankStock({
//     required this.tank,
//     required this.currentStock,
//   });

//   factory TankStock.fromJson(Map<String, dynamic> json) {
//     return TankStock(
//       tank: json['tank'],
//       currentStock: (json['currentStock'] as num).toDouble(),
//     );
//   }
// }
