class FuelStockLogResponse {
  final String status;
  final String message;
  final List<MonthlyStockData> data;

  FuelStockLogResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FuelStockLogResponse.fromJson(Map<String, dynamic> json) {
    return FuelStockLogResponse(
      status: json['status'],
      message: json['message'],
      data: List<MonthlyStockData>.from(
        json['data'].map((x) => MonthlyStockData.fromJson(x)),
      ),
    );
  }
}

class MonthlyStockData {
  final String monthYear;
  final List<StockLevelData> stockLeveldata;

  MonthlyStockData({
    required this.monthYear,
    required this.stockLeveldata,
  });

  factory MonthlyStockData.fromJson(Map<String, dynamic> json) {
    return MonthlyStockData(
      monthYear: json['monthYear'],
      stockLeveldata: List<StockLevelData>.from(
        json['stockLeveldata'].map((x) => StockLevelData.fromJson(x)),
      ),
    );
  }
}

class StockLevelData {
  final String date;
  final List<TankStock> ms;
  final List<TankStock> hsd;
  final List<TankStock> xp95;

  StockLevelData({
    required this.date,
    required this.ms,
    required this.hsd,
    required this.xp95,
  });

  factory StockLevelData.fromJson(Map<String, dynamic> json) {
    return StockLevelData(
      date: json['date'],
      ms: json['MS'] != null
          ? List<TankStock>.from(json['MS'].map((x) => TankStock.fromJson(x)))
          : [],
      hsd: json['HSD'] != null
          ? List<TankStock>.from(json['HSD'].map((x) => TankStock.fromJson(x)))
          : [],
      xp95: json['XP95'] != null
          ? List<TankStock>.from(json['XP95'].map((x) => TankStock.fromJson(x)))
          : [],
    );
  }
}

class TankStock {
  final int tank;
  final double currentStock;

  TankStock({
    required this.tank,
    required this.currentStock,
  });

  factory TankStock.fromJson(Map<String, dynamic> json) {
    return TankStock(
      tank: json['tank'],
      currentStock: (json['currentStock'] as num).toDouble(),
    );
  }
}
