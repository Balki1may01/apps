//A class to store the details of the task. which is the part of the quest.

import 'package:flutter/cupertino.dart';

class Task {
  late String name; //To store the name of the task
  late bool taskCompletionStatus; //To check if task is complete or not.
  late String taskData = ""; // Not needed
  late bool exIsDurationOrReps; //True means duration // false means reps
  late int durationOrReps; //to store duration / reps.
  late String id = "";
  late String targetMuscle = "";
  late String imgURL = "";
  late String equipment = "";
  late String target = "";
  late AssetImage image;

  //Getters and setters of the variables of the class.

  Task(
    this.name,
    this.exIsDurationOrReps,
    this.durationOrReps,
  ) {
    taskCompletionStatus = false;
  }
  String getName() {
    return name;
  }

  void setName(String n) {
    name = n;
  }

  bool getTaskCompletionStatus() {
    return taskCompletionStatus;
  }

  void setTaskCompletionStatus(bool s) {
    taskCompletionStatus = s;
  }

  void setExIsDurationOrReps(bool e) {
    exIsDurationOrReps = e;
  }

  bool getExIsDurationOrReps() {
    return exIsDurationOrReps;
  }

  void setDurationOrReps(int d) {
    durationOrReps = d;
  }

  int getDurationOrReps() {
    return durationOrReps;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'exIsDurationOrReps': exIsDurationOrReps,
      'durationOrReps': durationOrReps,
      'id': id,
      'equipment': equipment,
      'target': target,
      'taskCompletionStatus': taskCompletionStatus
    };
  }

  static Task fromJsonNew(Map<String, dynamic> data) {
    Task t = Task("", false, 0);
    t.name = data['name'];
    t.exIsDurationOrReps = data['exIsDurationOrReps'];
    t.durationOrReps = (data['durationOrReps'] is String)
        ? int.parse(data['durationOrReps'].toString().split(" ")[0])
        : data['durationOrReps'];
    t.id = data['id'];
    t.equipment = data['equipment'];
    t.target = data['target'];
    t.taskCompletionStatus = data['taskCompletionStatus'];
    return t;
  }

  static Task fromJson(Map<String, dynamic> data) {
    Task t = Task("", false, 0);

    t.name = data['name'];
    t.exIsDurationOrReps = data['exIsDurationOrReps'] ?? false;

    t.durationOrReps = (data['durationOrReps'] is String)
        ? int.parse(data['durationOrReps'].toString().split(" ")[0])
        : data['durationOrReps'];
    t.id = data['id'];
    t.equipment = data['equipment'];
    t.target = data['target'];
    t.taskCompletionStatus = data['taskCompletionStatus'];
    return t;
  }

  @override
  String toString() {
    return '$durationOrReps,$equipment,$exIsDurationOrReps,$id,$name,$target,$taskCompletionStatus';
  }
}
