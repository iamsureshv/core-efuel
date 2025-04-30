
class GetCreateNonFuelDetails {
    int? status;
    String? message;
    List<Data>? data;

    GetCreateNonFuelDetails({this.status, this.message, this.data});

    GetCreateNonFuelDetails.fromJson(Map<String, dynamic> json) {
        status = json["status"];
        message = json["message"];
        data = json["data"] == null ? null : (json["data"] as List).map((e) => Data.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["status"] = status;
        _data["message"] = message;
        if(data != null) {
            _data["data"] = data?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class Data {
    String? productCategory;
    List<Products>? products;

    Data({this.productCategory, this.products});

    Data.fromJson(Map<String, dynamic> json) {
        productCategory = json["productCategory"];
        products = json["products"] == null ? null : (json["products"] as List).map((e) => Products.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["productCategory"] = productCategory;
        if(products != null) {
            _data["products"] = products?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class Products {
    String? productType;
    String? productName;
    double? uomQty;
    double? total;

    Products({this.productType, this.productName, this.uomQty, this.total});

    Products.fromJson(Map<String, dynamic> json) {
        productType = json["productType"];
        productName = json["productName"];
        uomQty = json["uomQty"];
        total = json["total"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["productType"] = productType;
        _data["productName"] = productName;
        _data["uomQty"] = uomQty;
        _data["total"] = total;
        return _data;
    }
}