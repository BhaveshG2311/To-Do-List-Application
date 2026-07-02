import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool wasDelayed;
  final bool isImportant; // NEW
  final bool isTrashed;   // NEW

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isCompleted = false,
    this.completedAt,
    this.wasDelayed = false,
    this.isImportant = false,
    this.isTrashed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'isCompleted': isCompleted,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'wasDelayed': wasDelayed,
      'isImportant': isImportant,
      'isTrashed': isTrashed,
    };
  }

  factory TaskModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return TaskModel(
      id: doc.id,
      title: data['title'],
      description: data['description'] ?? "",
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      isCompleted: data['isCompleted'] ?? false,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      wasDelayed: data['wasDelayed'] ?? false,
      isImportant: data['isImportant'] ?? false,
      isTrashed: data['isTrashed'] ?? false,
    );
  }
}