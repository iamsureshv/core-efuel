class FuelPriceDetails {
  String? fuelType;
  double? price;

  FuelPriceDetails({this.fuelType, this.price});

  FuelPriceDetails.fromJson(Map<String, dynamic> json) {
    fuelType = json['fuelType'] ?? "";
    price = json['price'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fuelType'] = this.fuelType;
    data['price'] = this.price;
    return data;
  }
}
