// Task model for Firestore tasks collection
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final Timestamp dueDate;
  final Timestamp? reminderAt;
  final bool isCompleted;
  final String userId;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.dueDate,
    this.reminderAt,
    required this.isCompleted,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'],
        title: map['title'],
        description: map['description'],
        category: map['category'],
        priority: map['priority'],
        dueDate: map['dueDate'],
        reminderAt: map['reminderAt'],
        isCompleted: map['isCompleted'],
        userId: map['userId'],
        createdAt: map['createdAt'],
        updatedAt: map['updatedAt'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'dueDate': dueDate,
        'reminderAt': reminderAt,
        'isCompleted': isCompleted,
        'userId': userId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
