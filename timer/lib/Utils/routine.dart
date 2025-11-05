import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:timer/Utils/task.dart';

class Routine {
  String name = "";
  String description = "";
  Color color = Colors.green;
  List<Task> taskList = [];

  static Map<String, dynamic> toMap(Routine r) {
    List<String> tl = [];
    r.taskList.forEach((element) {
      tl.add(jsonEncode(Task.toMap(element)));
    });

    return {
      'name': r.name,
      'description': r.description,
      'taskList': tl,
      'color': r.color.value
    };
  }

  static Routine fromMap(Map<String, dynamic> data) {
    Routine r = Routine();
    if (data.isNotEmpty) {
      r.name = data['name'];
      r.description = data['description'];
      List<dynamic> sl = data['taskList'];
      r.color = Color(data['color']);
      List<Task> tl = [];
      sl.forEach((element) {
        tl.add(Task.fromMap(jsonDecode(element)));
      });
      r.taskList = tl;
    }
    return r;
  }

  @override
  String toString() {
    String s = "";
    taskList.forEach((element) {
      s += element.toString();
    });
    return '$name $description $s';
  }
}
