import 'package:flutter/foundation.dart';
import 'recurrence.dart';

class Task {
  String id;
  String title;
  bool done;
  DateTime? createdAt;
  Recurrence? recurrence; // optional: if this task is date-fixed
  String? fromTaskSetId; // optional link to a taskset

  Task({
    required this.id,
    required this.title,
    this.done = false,
    DateTime? createdAt,
    this.recurrence,
    this.fromTaskSetId,
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    String? id,
    String? title,
    bool? done,
    DateTime? createdAt,
    Recurrence? recurrence,
    String? fromTaskSetId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
      createdAt: createdAt ?? this.createdAt,
      recurrence: recurrence ?? this.recurrence,
      fromTaskSetId: fromTaskSetId ?? this.fromTaskSetId,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
      createdAt: json['createdAt'] == null ? null : DateTime.parse(json['createdAt']),
      recurrence: json['recurrence'] == null ? null : Recurrence.fromJson(Map<String, dynamic>.from(json['recurrence'])),
      fromTaskSetId: json['fromTaskSetId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'done': done,
    'createdAt': createdAt?.toIso8601String(),
    'recurrence': recurrence?.toJson(),
    'fromTaskSetId': fromTaskSetId,
  };
}
