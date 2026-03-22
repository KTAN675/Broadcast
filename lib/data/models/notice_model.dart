class NoticeModel {

  final int id;
  final String title;
  final String body;
  final bool pinMessage;
  final bool highPriority;
  final String targetType;
  final DateTime createdAt;
  final DateTime? expiryDate;

  NoticeModel({
    required this.id,
    required this.title,
    required this.body,
    required this.pinMessage,
    required this.highPriority,
    required this.targetType,
    required this.createdAt,
    required this.expiryDate,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: json["id"],
      title: json["title"] ?? "",
      body: json["body"] ?? "",
      pinMessage: json["pin_message"] ?? false,
      highPriority: json["high_priority"] ?? false,
      targetType: json["target_type"] ?? "",
      createdAt: DateTime.parse(json["createdAt"]).toLocal(), // ← toLocal()
      expiryDate: json["expiry_date"] != null
          ? DateTime.parse(json["expiry_date"]).toLocal() // ← toLocal()
          : null,
    );
  }
}