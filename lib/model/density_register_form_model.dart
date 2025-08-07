class DensityRegisterFormModel {
  List<Map<String, String>> morningDensity;
  String receiptQuantity;
  List<String> chambers;
  String challanDensity;
  Map<String, String> preDecantation;
  Map<String, String> postDecantation;
  String remarks;

  DensityRegisterFormModel({
    required this.morningDensity,
    required this.receiptQuantity,
    required this.chambers,
    required this.challanDensity,
    required this.preDecantation,
    required this.postDecantation,
    required this.remarks,
  });

  factory DensityRegisterFormModel.empty(int tankCount) => DensityRegisterFormModel(
        morningDensity: List.generate(tankCount, (_) => {
              "observedDensity": "",
              "observedTemp": "",
              "correctedDensity": "",
            }),
        receiptQuantity: "",
        chambers: List.generate(4, (_) => ""),
        challanDensity: "",
        preDecantation: {
          "observedDensity": "",
          "observedTemp": "",
          "densityAt15": "",
        },
        postDecantation: {
          "observedDensity": "",
          "observedTemp": "",
          "densityAt15": "",
        },
        remarks: "",
      );

  DensityRegisterFormModel copyWith({
    List<Map<String, String>>? morningDensity,
    String? receiptQuantity,
    List<String>? chambers,
    String? challanDensity,
    Map<String, String>? preDecantation,
    Map<String, String>? postDecantation,
    String? remarks,
  }) {
    return DensityRegisterFormModel(
      morningDensity: morningDensity ?? this.morningDensity,
      receiptQuantity: receiptQuantity ?? this.receiptQuantity,
      chambers: chambers ?? this.chambers,
      challanDensity: challanDensity ?? this.challanDensity,
      preDecantation: preDecantation ?? this.preDecantation,
      postDecantation: postDecantation ?? this.postDecantation,
      remarks: remarks ?? this.remarks,
    );
  }
}
