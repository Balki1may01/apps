// import 'package:flutter/material.dart';

class User {
  static int currentLevel = 0;
  static int lockedLevel = 5;
  List<Level> Levels = [];
  User() {
    for (int i = 0; i < 100; i++) {
      Levels.add(Level(i, []));
    }
  }
}

class Icons {}

class UserData {}

class Level {
  static int number = 0;
  static List<Task> workouts = [];

  Level(int n, List<Task> t) {
    workouts = t;
  }

  Level getLevel(Level l) {
    return l;
  }

  void SetLevel(int n, List<Task> t) {
    number = n;
    workouts = t;
  }
}

class Task {
  String name = "";
  Duration duration = Duration.zero;
  Task(this.name, this.duration);

  Task getTask(Task t) {
    return t;
  }

  void setTask(String n, Duration dur) {
    name = n;
    duration = dur;
  }
}
