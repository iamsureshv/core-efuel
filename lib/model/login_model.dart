
class Login {
    String? token;
    int? userId;
    String? message;
    String? email;
    String? name;
    int? petrolpumpId;
    dynamic profilePicture;
    String? role;

    Login({this.token, this.userId, this.message, this.email, this.name, this.petrolpumpId, this.profilePicture, this.role});

    Login.fromJson(Map<String, dynamic> json) {
        token = json["token"];
        userId = json["userId"];
        message = json["message"];
        email = json["email"];
        name = json["name"];
        petrolpumpId = json["petrolpumpId"];
        profilePicture = json["profilePicture"];
        role = json["role"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["token"] = token;
        _data["userId"] = userId;
        _data["message"] = message;
        _data["email"] = email;
        _data["name"] = name;
        _data["petrolpumpId"] = petrolpumpId;
        _data["profilePicture"] = profilePicture;
        _data["role"] = role;
        return _data;
    }
}