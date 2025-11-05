// ignore_for_file: library_prefixes

import 'dart:convert';
import 'package:cron/cron.dart' as Cron;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Profile {
  List<Task> taskList = [];
  int streak = 0;
  int k = 0;
  bool isComplete = false;
  bool isUpdated = false;
  bool? reset = false;
  DateTime currentDate = DateTime.now();

  bool reminderIsSet = false;
  TimeOfDay reminder = const TimeOfDay(hour: 8, minute: 0);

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
  String name = "";
  bool status = false;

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

class DB {
  static resetIfNewDay() async {
    final DateTime now = DateTime.now();
    SharedPreferences s = await SharedPreferences.getInstance();

    pro.reset = s.getBool('reset');
    print(_isSameDay(pro.currentDate, DateTime.now()));
    print(pro.reset);
    if (!_isSameDay(DB.pro.currentDate, now) && pro.reset != false) {
      // Reset your data or perform daily tasks here
      // For example, reset counters, scores, or any other daily data
      pro = reset(pro);
      pro.reset = false;
      saveProfile();
      // Update the last reset timestamp
    }
  }

  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  static Profile pro = Profile();
  static final cron = Cron.Cron();
  static Future<Profile> getProfile() async {
    Profile p = Profile();

    SharedPreferences s = await SharedPreferences.getInstance();

    String? a = s.getString('Profile');
    if (a != null && a != "") {
      Map<String, dynamic> b = jsonDecode(a);
      p = Profile.fromMap(b);
    }

    pro = p;

    return pro;
  }

  static Future<void> saveProfile() async {
    SharedPreferences s = await SharedPreferences.getInstance();
    s.setString("Profile", Profile.toMap(DB.pro));
  }

  static Profile check(Profile p) {
    bool k = true;
    if (p.taskList.isNotEmpty) {
      for (var element in p.taskList) {
        if (element.status == true) {
          k = true;
        } else {
          k = false;
        }
      }
      p.isComplete = k;
      pro = p;
    } else {
      p.isComplete = false;
      pro = p;
    }

    saveProfile();
    return pro;
  }

  static Profile update(Profile p) {
    if (p.isComplete) {
      p.isUpdated = true;

      p.streak += 1;
      pro = p;
      saveProfile();
    } else {
      p.isUpdated = true;
      p.streak = 0;
    }

    pro = p;

    saveProfile();
    return pro;
  }

  static Profile reset(Profile p) {
    List<Task> t = [];
    p = DB.check(p);
    if (p.isComplete && !p.isUpdated) {
      p = DB.update(p);
    }
    print(p.currentDate
            .copyWith(
                hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0)
            .difference(DateTime.now().copyWith(
                hour: 0,
                minute: 0,
                second: 0,
                microsecond: 0,
                millisecond: 0)) ==
        const Duration(days: 1));
    p.streak = (p.currentDate
                .copyWith(
                    hour: 0,
                    minute: 0,
                    second: 0,
                    microsecond: 0,
                    millisecond: 0)
                .difference(DateTime.now().copyWith(
                    hour: 0,
                    minute: 0,
                    second: 0,
                    microsecond: 0,
                    millisecond: 0)) ==
            const Duration(days: 1))
        ? p.streak
        : 0;
    for (var element in p.taskList) {
      element.status = false;
      t.add(element);
    }

    p.taskList = t;
    p.isUpdated = false;
    p.isComplete = false;

    pro = p;

    saveProfile();
    return pro;
  }
}
