class FuelEntry {
  final int? id;
  final String fuelType;
  final double litres;
  final double baseValue;
  final double vat;
  final double tcs;
  final double amount;

  FuelEntry({
    required this.id,
    required this.fuelType,
    required this.litres,
    required this.baseValue,
    required this.vat,
    required this.tcs,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'fuelType': fuelType,
        'litres': litres,
        'baseValue': baseValue,
        'vat': vat,
        'tcs': tcs,
        'amount': amount,
      };

  Map<String, dynamic> toUpdateJson() => {
        'id': id,
        'fuelType': fuelType,
        'litres': litres,
        'baseValue': baseValue,
        'vat': vat,
        'tcs': tcs,
        'amount': amount,
      };
}
