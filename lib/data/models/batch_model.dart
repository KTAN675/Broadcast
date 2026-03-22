import '../../constant/api_constant.dart';
class TeacherBrief {
  final int    id;
  final String name;

  const TeacherBrief({required this.id, required this.name});

  factory TeacherBrief.fromJson(Map<String, dynamic> json) {
    return TeacherBrief(
      id:   json["id"]   ?? 0,
      name: json["name"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {"id": id, "name": name};
}

class BatchModel {

  final int    id;
  final String name;

  /// Teacher-side response includes this; student-side does not.
  final int studentCount;

  /// Student-side response includes this; teacher-side does not.
  final List<TeacherBrief> teachers;
  final String? profileImage;

  const BatchModel({
    required this.id,
    required this.name,
    this.studentCount = 0,
    this.teachers     = const [],
    this.profileImage,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    // Parse teachers list if present (student API)
    final rawTeachers = json["Teachers"] as List? ?? [];
    final teachers = rawTeachers
        .whereType<Map<String, dynamic>>()
        .map((t) => TeacherBrief.fromJson(t))
        .toList();

    final rawImg = json["profile_image"] as String?;
    return BatchModel(
      id:           json["id"]            ?? 0,
      name:         json["name"]          ?? "",
      studentCount: json["student_count"] ?? 0,
      teachers:     teachers,
      profileImage: (rawImg != null && rawImg.isNotEmpty)
          ? (rawImg.startsWith('http') ? rawImg : '${ApiConstants.fileBaseUrl}$rawImg')
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id":            id,
      "name":          name,
      "student_count": studentCount,
      "Teachers":      teachers.map((t) => t.toJson()).toList(),
      "profile_image": profileImage,
    };
  }

  /// Teacher names joined for display (e.g. "Mr. Singh, Ms. Rao")
  String get teacherNames =>
      teachers.isEmpty ? "" : teachers.map((t) => t.name).join(", ");

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is BatchModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => name;
}