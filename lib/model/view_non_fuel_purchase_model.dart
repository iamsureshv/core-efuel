class ViewNonFuelPurchaseModel {
  int? petrolPumpId;
  String? invoicePdf;
  String? invoicePdfFileName;
  NonFuelData? nonFuelData;
  List<ProductDetails>? productDetails;

  ViewNonFuelPurchaseModel(
      {this.petrolPumpId,
      this.invoicePdf,
      this.invoicePdfFileName,
      this.nonFuelData,
      this.productDetails});

  ViewNonFuelPurchaseModel.fromJson(Map<String, dynamic> json) {
    petrolPumpId = json['petrolPumpId'];
    invoicePdf = json['invoicePdf'];
    invoicePdfFileName = json['invoicePdfFileName'];
    nonFuelData = json['nonFuelData'] != null
        ? new NonFuelData.fromJson(json['nonFuelData'])
        : null;
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(new ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['petrolPumpId'] = this.petrolPumpId;
    data['invoicePdf'] = this.invoicePdf;
    data['invoicePdfFileName'] = this.invoicePdfFileName;
    if (this.nonFuelData != null) {
      data['nonFuelData'] = this.nonFuelData!.toJson();
    }
    if (this.productDetails != null) {
      data['productDetails'] =
          this.productDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NonFuelData {
  String? vendorName;
  String? invoiceDate;
  String? deliveryDate;
  String? invoiceNo;
  double? roundOff;
  int? petrolPumpId;
  double? grossAmount;
  double? schemaDiscount;
  double? taxableAmount;
  double? cgst;
  double? sgst;
  double? netTotal;
  double? invoiceAmount;
  int? purchaseId;

  NonFuelData(
      {this.vendorName,
      this.invoiceDate,
      this.deliveryDate,
      this.invoiceNo,
      this.roundOff,
      this.petrolPumpId,
      this.grossAmount,
      this.schemaDiscount,
      this.taxableAmount,
      this.cgst,
      this.sgst,
      this.netTotal,
      this.invoiceAmount,
      this.purchaseId});

  NonFuelData.fromJson(Map<String, dynamic> json) {
    vendorName = json['vendorName'] ?? "";
    invoiceDate = json['invoiceDate'] ?? "";
    deliveryDate = json['deliveryDate'] ?? "";
    invoiceNo = json['invoiceNo'] ?? "";
    roundOff = json['roundOff'] ?? 0.0;
    petrolPumpId = json['petrolPumpId'] ?? 0;
    grossAmount = json['grossAmount'] ?? 0.0;
    schemaDiscount = json['schemaDiscount'] ?? 0.0;
    taxableAmount = json['taxableAmount'] ?? 0.0;
    cgst = json['cgst'] ?? 0.0;
    sgst = json['sgst'] ?? 0.0;
    netTotal = json['netTotal'] ?? 0.0;
    invoiceAmount = json['invoiceAmount'] ?? 0.0;
    purchaseId = json['purchaseId'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vendorName'] = this.vendorName;
    data['invoiceDate'] = this.invoiceDate;
    data['deliveryDate'] = this.deliveryDate;
    data['invoiceNo'] = this.invoiceNo;
    data['roundOff'] = this.roundOff;
    data['petrolPumpId'] = this.petrolPumpId;
    data['grossAmount'] = this.grossAmount;
    data['schemaDiscount'] = this.schemaDiscount;
    data['taxableAmount'] = this.taxableAmount;
    data['cgst'] = this.cgst;
    data['sgst'] = this.sgst;
    data['netTotal'] = this.netTotal;
    data['invoiceAmount'] = this.invoiceAmount;
    data['purchaseId'] = this.purchaseId;
    return data;
  }
}

class ProductDetails {
  int? id;
  String? productCategory;
  String? productType;
  String? productName;
  double? price;
  double? uomQuantity;

  ProductDetails(
      {this.id,
      this.productCategory,
      this.productType,
      this.productName,
      this.price,
      this.uomQuantity});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    productCategory = json['productCategory'] ?? "";
    productType = json['productType'] ?? "";
    productName = json['productName'] ?? "";
    price = json['price'] ?? 0.0;
    uomQuantity = json['uomQuantity'] ?? 0.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['productCategory'] = this.productCategory;
    data['productType'] = this.productType;
    data['productName'] = this.productName;
    data['price'] = this.price;
    data['uomQuantity'] = this.uomQuantity;
    return data;
  }
}
