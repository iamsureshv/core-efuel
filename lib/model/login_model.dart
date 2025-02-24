class Login {
  String? message;
  Value? value;

  Login({this.message, this.value});

  Login.fromJson(Map<String, dynamic> json) {
    message = json['message'] ?? "";
    value = json['value'] != null ? new Value.fromJson(json['value']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.value != null) {
      data['value'] = this.value!.toJson();
    }
    return data;
  }
}

class Value {
  int? id;
  String? name;
  String? age;
  String? mobile;
  String? email;
  String? password;
  String? deviceId;
  String? status;

  Value(
      {this.id,
      this.name,
      this.age,
      this.mobile,
      this.email,
      this.password,
      this.deviceId,
      this.status});

  Value.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? 0;
    name = json['name'] ?? "";
    age = json['age'] ?? "";
    mobile = json['mobile'] ?? "";
    email = json['email'] ?? "";
    password = json['password'] ?? "";
    deviceId = json['deviceId'] ?? "";
    status = json['status'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['age'] = this.age;
    data['mobile'] = this.mobile;
    data['email'] = this.email;
    data['password'] = this.password;
    data['deviceId'] = this.deviceId;
    data['status'] = this.status;
    return data;
  }
}
