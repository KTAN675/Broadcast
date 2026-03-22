import '../../constant/api_constant.dart';
class StudentModel {
  final int id;
  final String name;
  final String erpId;
  final String standard;
  final String? profileImage;

  StudentModel({
    required this.id,
    required this.name,
    required this.erpId,
    required this.standard,
    this.profileImage,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json["id"],
      name: json["name"] ?? "",
      erpId: json["erp_id"] ?? "",
      standard: json["standard"] ?? "",
      profileImage: _toFullUrl(json["profile_image"]),
    );
  }
}
String? _toFullUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${ApiConstants.fileBaseUrl}$path';
}