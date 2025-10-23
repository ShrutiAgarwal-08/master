class Medicine {
  final String medicineName;
  final String medicineType;

  Medicine({
    required this.medicineName,
    required this.medicineType,
  });

  // From JSON
  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      medicineName: json['medicine_name'] as String,
      medicineType: json['medicine_type'] as String,
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'medicine_name': medicineName,
      'medicine_type': medicineType,
    };
  }

  // Optional: Convert a list of JSON to a list of Medicine
  static List<Medicine> listFromJson(List<dynamic> jsonList) {
    return jsonList.map((json) => Medicine.fromJson(json)).toList();
  }
}
