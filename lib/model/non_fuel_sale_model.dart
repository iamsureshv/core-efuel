import 'package:efuelsoft/common/app_imports.dart';

class NonFuleSaleModel {
  String? id;
  int? userId;
  int? petrolPumpId;
  String? productCategory;
  String? productName;
  String? productType;
  String? soldDate;
  double? uomQty;
  String? paymentType;
  double? total;

  NonFuleSaleModel(
      {this.id,
      this.userId,
      required this.petrolPumpId,
      this.productCategory,
      this.productName,
      this.productType,
      this.soldDate,
      this.uomQty,
      this.paymentType,
      this.total});

  NonFuleSaleModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? "";
    userId = json['userId'] ?? 0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    productCategory = json['productCategory'] ?? "";
    productName = json['productName'] ?? "";
    productType = json['productType'] ?? "";
    uomQty = json['uomQty'] ?? 0.0;
    paymentType = json['paymentType'] ?? "";
    total = json['total'] ?? 0.0;
    soldDate = json['soldDate'] ?? "";
  }

 Map<String, dynamic> toCreateNonFuelSaleJson() {
  final Map<String, dynamic> data = <String, dynamic>{};
  data['productCategory'] = this.productCategory;
  data['userId'] = this.userId;
  data['petrolPumpId'] = this.petrolPumpId;
  data['productName'] = this.productName;
  data['productType'] = this.productType;
  data['uomQty'] = this.uomQty;
  data['paymentType'] = this.paymentType;
  data['total'] = this.total;

  // Format soldDate only if it's not null and valid
  if (this.soldDate != null) {
    try {
      // Try to parse your existing String soldDate to DateTime
      final DateTime parsedDate = DateTime.parse(this.soldDate!);

      // Format it to the required pattern
      final DateFormat formatter = DateFormat('dd-MM-yyyy HH:mm');
      data['soldDate'] = formatter.format(parsedDate);
    } catch (e) {
      // Handle parsing error (optional)
      data['soldDate'] = this.soldDate; // fallback or set to null
    }
  } else {
    data['soldDate'] = null;
  }

  return data;
}
}
