import 'package:flutter/material.dart';

class Task {
  String name = "";
  String description = "";
  Color color = Colors.blue;
  String notes = "";
  Duration duration = const Duration();
  bool isComplete = false;
  bool isCurrent = false;

  Task(this.name, this.description, this.color, this.duration);

  static Task fromMap(Map<String, dynamic> data) {
    Task t = Task("", "", Colors.white, const Duration());
    if (data.isNotEmpty) {
      t.name = data['name'];
      t.description = data['description'];
      t.color = Color(data['color']);
      t.duration = Duration(milliseconds: data['duration']);
    }
    return t;
  }

  static Map<String, dynamic> toMap(Task t) {
    return {
      'name': t.name,
      'description': t.description,
      'color': t.color.value,
      'duration': t.duration.inMilliseconds
    };
  }

  @override
  String toString() {
    return '$name $color $description $duration $isComplete';
  }
}

class Break {
  Duration duration = const Duration();
}
