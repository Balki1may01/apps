import 'dart:convert';

import 'package:flutter/material.dart';

class DB {
  static Profile pro = Profile();

  static Profile check(Profile p) {
    return p;
  }

  static Future<void> saveProfile() {
    return Future.value();
  }
}

class Profile {
  List<Task> taskList = [];
  bool isComplete = false,
      isUpdated = false,
      reset = false,
      reminderIsSet = false;
  int streak = 0;
  DateTime currentDate = DateTime.now();
  TimeOfDay reminder = TimeOfDay(hour: 8, minute: 0);

  static Profile fromMap(Map<String, dynamic> data) {
    Profile p = Profile();
    if (data.isNotEmpty) {
      List<dynamic> x = data['taskList'];
      p.taskList = [];
      for (var element in x) {
        p.taskList.add(Task.fromMap(jsonDecode(element)));
      }

      p.streak = data['streak'];
      p.isComplete = data['isComplete'];
      p.isUpdated = data['isUpdated'];
      p.reset = data['reset'];
      p.currentDate = DateTime.fromMillisecondsSinceEpoch(data['currentDate']);
      p.reminder = TimeOfDay(
          hour: int.parse(data['reminder'].split(":")[0]),
          minute: int.parse(data['reminder'].split(":")[1]));
      p.reminderIsSet = data['reminderIsSet'];
    }
    return p;
  }

  static String toMap(Profile p) {
    List<String> x = [];
    for (var element in p.taskList) {
      x.add(Task.toMap(element));
    }

    return jsonEncode({
      'taskList': x,
      'streak': p.streak,
      'isComplete': p.isComplete,
      'isUpdated': p.isUpdated,
      'reset': p.reset,
      'currentDate': p.currentDate.millisecondsSinceEpoch,
      'reminder': '${p.reminder.hour}:${p.reminder.minute}',
      'reminderIsSet': p.reminderIsSet
    });
  }
}

class Task {
  bool status = false;
  String name = '';

  Task(this.name);

  static Task fromMap(Map<String, dynamic> data) {
    Task t = Task("");
    if (data.isNotEmpty) {
      t.name = data['name'];
      t.status = data['status'];
    }
    return t;
  }

  static String toMap(Task t) {
    return jsonEncode({
      'name': t.name,
      'status': t.status,
    });
  }
}
