class DensityResponse {
  final String message;

  DensityResponse({required this.message});

  // From JSON
  factory DensityResponse.fromJson(Map<String, dynamic> json) {
    return DensityResponse(
      message: json['message'],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'message': message,
    };
  }
}
