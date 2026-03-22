import 'student_model.dart';

class BatchDetailModel {
  final int batchId;
  final String batchName;
  final String teacherName;
  final int studentCount;
  final List<StudentModel> students;

  BatchDetailModel({
    required this.batchId,
    required this.batchName,
    required this.teacherName,
    required this.studentCount,
    required this.students,
  });

  factory BatchDetailModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"];
    return BatchDetailModel(
      batchId: data["batch_id"],
      batchName: data["batch_name"] ?? "",
      teacherName: data["teacher_name"] ?? "",
      studentCount: data["student_count"] ?? 0,
      students: (data["students"] as List? ?? [])
          .map((e) => StudentModel.fromJson(e))
          .toList(),
    );
  }
}