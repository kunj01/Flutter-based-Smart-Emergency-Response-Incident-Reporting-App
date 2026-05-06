import 'package:hive/hive.dart';

part 'incident_model.g.dart';

@HiveType(typeId: 0)
class Incident extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category; // Medical, Fire, Security, Natural Disaster, Other

  @HiveField(4)
  String priority; // Low, Medium, High, Critical

  @HiveField(5)
  String status; // Reported, In Progress, Resolved

  @HiveField(6)
  String location;

  @HiveField(7)
  DateTime reportedAt;

  @HiveField(8)
  String? assignedResponder;

  @HiveField(9)
  bool isSynced;

  @HiveField(10)
  String? imageBase64;

  Incident({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.location,
    required this.reportedAt,
    this.assignedResponder,
    this.isSynced = false,
    this.imageBase64,
  });

  Incident copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? priority,
    String? status,
    String? location,
    DateTime? reportedAt,
    String? assignedResponder,
    bool? isSynced,
    String? imageBase64,
    bool clearResponder = false,
    bool clearImage = false,
  }) {
    return Incident(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      location: location ?? this.location,
      reportedAt: reportedAt ?? this.reportedAt,
      assignedResponder:
          clearResponder ? null : (assignedResponder ?? this.assignedResponder),
      isSynced: isSynced ?? this.isSynced,
      imageBase64: clearImage ? null : (imageBase64 ?? this.imageBase64),
    );
  }
}
