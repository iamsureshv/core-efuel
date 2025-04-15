class FuelSelectionModel {
  final List<String> selectedFuelItems;
  final List<String> customFuelOthers;

  final List<String> selectedNonFuelItems;
  final List<String> customNonFuelOthers;

  FuelSelectionModel({
    required this.selectedFuelItems,
    required this.customFuelOthers,
    required this.selectedNonFuelItems,
    required this.customNonFuelOthers,
  });

  FuelSelectionModel copyWith({
    List<String>? selectedFuelItems,
    List<String>? customFuelOthers,
    List<String>? selectedNonFuelItems,
    List<String>? customNonFuelOthers,
  }) {
    return FuelSelectionModel(
      selectedFuelItems: selectedFuelItems ?? this.selectedFuelItems,
      customFuelOthers: customFuelOthers ?? this.customFuelOthers,
      selectedNonFuelItems: selectedNonFuelItems ?? this.selectedNonFuelItems,
      customNonFuelOthers: customNonFuelOthers ?? this.customNonFuelOthers,
    );
  }
}
