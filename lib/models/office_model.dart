class OfficeModel {
  final String id;
  final String name;
  final String collegeId;

  const OfficeModel({
    required this.id,
    required this.name,
    required this.collegeId,
  });

  factory OfficeModel.fromJson(Map<String, dynamic> json) {
    return OfficeModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      collegeId: (json['collegeId'] ?? '').toString(),
    );
  }
}
