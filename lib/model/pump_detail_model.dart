class PumpDetails {
  final String pumpName;
  final String? omc;
  final String state;
  final String city;
  final String address;
  final String zipCode;
  final String email;

  PumpDetails({
    this.pumpName = '',
    this.omc,
    this.state = '',
    this.city = '',
    this.address = '',
    this.zipCode = '',
    this.email = '',
  });

  PumpDetails copyWith({
    String? pumpName,
    String? omc,
    String? state,
    String? city,
    String? address,
    String? zipCode,
    String? email,
  }) {
    return PumpDetails(
      pumpName: pumpName ?? this.pumpName,
      omc: omc ?? this.omc,
      state: state ?? this.state,
      city: city ?? this.city,
      address: address ?? this.address,
      zipCode: zipCode ?? this.zipCode,
      email: email ?? this.email,
    );
  }
}
