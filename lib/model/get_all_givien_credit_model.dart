class GetAllGivenCreditModel {
  String? status;
  String? message;
  List<Data>? data;

  GetAllGivenCreditModel({this.status, this.message, this.data});

  GetAllGivenCreditModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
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

class Data {
  String? month;
  List<Credits>? credits;

  Data({this.month, this.credits});

  Data.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    if (json['credits'] != null) {
      credits = <Credits>[];
      json['credits'].forEach((v) {
        credits!.add(new Credits.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['month'] = this.month;
    if (this.credits != null) {
      data['credits'] = this.credits!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Credits {
  String? creditReqType;
  String? createdBy;
  String? createdDate;
  int? totalAmount;
  Null? fuelDetails;
  List<ProductDetails>? productDetails;

  Credits(
      {this.creditReqType,
      this.createdBy,
      this.createdDate,
      this.totalAmount,
      this.fuelDetails,
      this.productDetails});

  Credits.fromJson(Map<String, dynamic> json) {
    creditReqType = json['creditReqType'];
    createdBy = json['createdBy'];
    createdDate = json['createdDate'];
    totalAmount = json['totalAmount'];
    fuelDetails = json['fuelDetails'];
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(new ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['creditReqType'] = this.creditReqType;
    data['createdBy'] = this.createdBy;
    data['createdDate'] = this.createdDate;
    data['totalAmount'] = this.totalAmount;
    data['fuelDetails'] = this.fuelDetails;
    if (this.productDetails != null) {
      data['productDetails'] =
          this.productDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductDetails {
  String? productName;
  String? productCategory;
  String? productType;
  int? price;
  int? givenQuantity;

  ProductDetails(
      {this.productName,
      this.productCategory,
      this.productType,
      this.price,
      this.givenQuantity});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    productName = json['productName'];
    productCategory = json['productCategory'];
    productType = json['productType'];
    price = json['price'];
    givenQuantity = json['givenQuantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['productName'] = this.productName;
    data['productCategory'] = this.productCategory;
    data['productType'] = this.productType;
    data['price'] = this.price;
    data['givenQuantity'] = this.givenQuantity;
    return data;
  }
}