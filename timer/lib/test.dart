import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timer/Pages/routine_page.dart';
import 'package:timer/Utils/routine.dart';
import 'package:timer/Utils/task.dart';

class Test extends StatefulWidget {
  const Test({super.key});

  @override
  State<Test> createState() => _TestState();
}

class _TestState extends State<Test> {
  TextEditingController name = TextEditingController(),
      description = TextEditingController();
  Routine r = Routine();

  bool change = false;

  void c(bool b) {
    setState(() {
      change = !change;
    });
  }

  getWidgets() {
    List<Widget> l = [];

/*    Task t = Task(
        "Pushups", "Do 10 pushups", Colors.green, const Duration(minutes: 5));

    void setTime(Duration dur) {
      t.duration = dur;
    }

    Color col = t.color;
    void setColor(Color c) {
      col = c;
    }

    l.add(ElevatedButton(
        child: Text("Popup"),
        onPressed: () {
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                    content: StatefulBuilder(builder: (context, insetState) {
                  bool cname = false, cdesc = false;

                  void cnamev() {
                    cname = !cname;
                  }

                  void cdescv() {
                    cdesc = !cdesc;
                  }

                  return SizedBox(
                    height: MediaQuery.of(context).size.height / 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /*
                        TextWidgetWithSuffix(
                            controller: name,
                            hintText: "Name of the Task",
                            change: cname,
                            ontap: cnamev,
                            suffix: cname
                                ? const Icon(Icons.check)
                                : const Icon(Icons.edit)),
                        const SizedBox(height: 10),
                        TextWidgetWithSuffix(
                            controller: description,
                            hintText: "Description of the Task",
                            change: cdesc,
                            ontap: cdescv,
                            suffix: cdesc
                                ? const Icon(Icons.check)
                                : const Icon(Icons.edit)),
                        const SizedBox(height: 10),*/
                        DurationInput(fun: setTime, d: t.duration),
                        const SizedBox(height: 10),
                        ColorPicker(
                          fun: setColor,
                          color: col,
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                            onPressed: () async {
                              SharedPreferences sharedPreferences =
                                  await SharedPreferences.getInstance();

                              Navigator.pop(context);
                              t.name = name.text;
                              t.description = description.text;
                              List<String> s =
                                  sharedPreferences.getStringList("TaskList") ??
                                      [];
                              s.add(jsonEncode(Task.toMap(t)));
                              r.taskList.add(t);
                              sharedPreferences.setStringList("TaskList", s);
                            },
                            child: const Icon(Icons.check)),
                      ],
                    ),
                  );
                }));
              });
        }));
        */

    return l;
  }

  getWidgets1() {
    List<Widget> l = [];
    l.add(ElevatedButton(
        onPressed: () async {
          Routine r = Routine();
          r.name = "a";
          r.description = "Test";
          r.taskList = [
            Task("a", "Test", Colors.red, const Duration(minutes: 5))
          ];
          SharedPreferences s = await SharedPreferences.getInstance();
          List<String> rl = s.getStringList("RoutineList") ?? [];
          rl.add(r.name);
          s.setString(r.name, jsonEncode(Routine.toMap(r)));
        },
        child: const Text("Add to Map")));

    l.add(ElevatedButton(
        onPressed: () async {
          // SharedPreferences s = await SharedPreferences.getInstance();

          Routine r = Routine();
          r.name = "a";
          r.description = "Test";

          // Routine a = Routine.fromMap(jsonDecode(s.getString(r.name)!));
        },
        child: const Text("Get from Map")));

    return l;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: RunRoutine(r: r));
  }
}
