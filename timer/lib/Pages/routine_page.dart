// ignore_for_file: use_build_context_synchronously, unused_local_variable, no_leading_underscores_for_local_identifiers

import 'package:auto_size_text/auto_size_text.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../Utils/inputforms.dart';
import '../Utils/routine.dart';
import '../Utils/task.dart';
import 'package:pausable_timer/pausable_timer.dart';

class CreateRoutinePage extends StatefulWidget {
  const CreateRoutinePage({super.key});

  @override
  State<CreateRoutinePage> createState() => _CreateRoutinePageState();
}

class _CreateRoutinePageState extends State<CreateRoutinePage> {
  List<String> s = [];
  List<Task> tl = [];
  Routine r = Routine();

  bool b = true;
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey activity = GlobalKey();
  GlobalKey edit = GlobalKey();
  GlobalKey end = GlobalKey();
  final _formKey = GlobalKey<FormState>();
  @override
  initState() {
    super.initState();

    Future.delayed(Duration(seconds: 2), showTutorial1);
  }

  showTutorial1() {
    if (b == true) {
      initTargets();
      _layout(context);
    }
  }

  c() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setBool("CreateRoutine", false);
  }

  void _layout(_) {
    showTutorial();
    c();
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "Routine Edit",
        keyTarget: edit,
        color: const Color.fromARGB(1, 6, 143, 255),
        contents: [
          TargetContent(
              align: ContentAlign.bottom,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Routine Details",
                    style: TextStyle(fontSize: 20, color: Colors.black),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 100,
                      child: const AutoSizeText(
                        "Enter the name and description of the Routine",
                        maxLines: 2,
                        style: TextStyle(fontSize: 15, color: Colors.black),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                ],
              ))
        ]));
    targets.add(TargetFocus(
        shape: ShapeLightFocus.Circle,
        identify: "New Task",
        keyTarget: activity,
        color: const Color.fromARGB(1, 6, 143, 255),
        contents: [
          TargetContent(
              align: ContentAlign.top,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "New Task",
                    style: TextStyle(fontSize: 20, color: Colors.black),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 100,
                      child: const AutoSizeText(
                        "Click this icon to create a new Task",
                        maxLines: 2,
                        style: TextStyle(fontSize: 15, color: Colors.black),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                ],
              ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.Circle,
        identify: "Color",
        keyTarget: end,
        color: const Color.fromARGB(1, 6, 143, 255),
        contents: [
          TargetContent(
              align: ContentAlign.top,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Finish",
                    style: TextStyle(fontSize: 20, color: Colors.black),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 100,
                      child: const AutoSizeText(
                        "Click this icon to Finish creating the routine",
                        maxLines: 2,
                        style: TextStyle(fontSize: 15, color: Colors.black),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                ],
              ))
        ]));
  }

  showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
        hideSkip: true,
        opacityShadow: 0.5,
        targets: targets,
        alignSkip: Alignment.centerRight,
        textSkip: "Skip",
        onFinish: () {
          b = false;
        },
        onClickTarget: (target) {})
      ..show(context: context);
  }

  addToS(String a) {
    setState(() {
      s.add(a);
      tl.add(Task.fromMap(jsonDecode(a)));
    });
  }

  Future<List<String>> getData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    s = sharedPreferences.getStringList(r.name) ?? [];
    b = sharedPreferences.getBool("CreateRoutine") ?? true;
    // b = true;
    return s;
  }

  TextEditingController name = TextEditingController(),
      description = TextEditingController(),
      routineName = TextEditingController(),
      routineDescription = TextEditingController();

  bool changeRoutineName = true, changeRoutineDescription = true;
  void cRoutineName() {
    setState(() {
      changeRoutineName = !changeRoutineName;
    });
  }

  void cRoutineDescription() {
    setState(() {
      changeRoutineDescription = !changeRoutineDescription;
    });
  }

  bool validateRoutine() {
    bool k = false;

    k = _formKey.currentState!.validate();
    if (tl.isEmpty) {
      late TutorialCoachMark tutorialCoachMark1;
      List<TargetFocus> targets1 = [
        TargetFocus(
            shape: ShapeLightFocus.Circle,
            identify: "New Task",
            keyTarget: activity,
            color: const Color.fromARGB(1, 6, 143, 255),
            contents: [
              TargetContent(
                  align: ContentAlign.top,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "New Task",
                        style: TextStyle(fontSize: 20, color: Colors.black),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 100,
                          child: const AutoSizeText(
                            "Add a few tasks to create the routine.",
                            maxLines: 2,
                            style: TextStyle(fontSize: 15, color: Colors.black),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    ],
                  ))
            ])
      ];

      showTutorial1() {
        tutorialCoachMark1 = TutorialCoachMark(
            hideSkip: true,
            opacityShadow: 0.5,
            targets: targets1,
            alignSkip: Alignment.centerRight,
            textSkip: "Skip",
            onFinish: () {
              b = false;
            },
            onClickTarget: (target) {})
          ..show(context: context);
      }

      void _layout1(_) {
        showTutorial1();
        c();
      }

      WidgetsBinding.instance.addPostFrameCallback(_layout1);
      k = false;
    }
    _formKey.currentState?.reset();
    return k;
  }

  String? validateName(String? a) {
    if (a!.isEmpty) return "Empty";
    return null;
  }

  String? validateDescription(String? a) {
    if (a!.isEmpty) return "Empty";
    return null;
  }

  getEditOptions() {
    List<Widget> l = [];
    l.add(Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextWidgetWithSuffix(
          validator: validateName,
          controller: routineName,
          hintText: "Name of the Routine",
          change: changeRoutineName,
          ontap: cRoutineName,
          suffix: changeRoutineName
              ? const Icon(Icons.check)
              : const Icon(Icons.edit)),
    ));
    l.add(Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextWidgetWithSuffix(
          validator: validateDescription,
          controller: routineDescription,
          hintText: "Description of the Routine",
          change: changeRoutineDescription,
          ontap: cRoutineDescription,
          suffix: changeRoutineDescription
              ? const Icon(Icons.check)
              : const Icon(Icons.edit)),
    ));

    return l;
  }

  getTasks() {
    List<Widget> l = [];
    for (var element in tl) {
      Task t = element;

      l.add(Container(
        color: t.color,
        height: 60,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                  width: MediaQuery.of(context).size.width / 3,
                  child: Text(t.name)),
              const SizedBox(width: 20),
              SizedBox(
                  width: MediaQuery.of(context).size.width / 3,
                  child: Text("Duration : ${t.duration.inMinutes} Minutes")),
              const SizedBox(width: 20),
              IconButton(
                style: const ButtonStyle(
                    backgroundColor: MaterialStatePropertyAll(Colors.white)),
                onPressed: () async {
                  SharedPreferences sharedPreferences =
                      await SharedPreferences.getInstance();

                  s = sharedPreferences.getStringList(r.name) ?? [];
                  s.remove(jsonEncode(Task.toMap(t)));

                  setState(() {
                    tl.remove(t);
                  });
                },
                icon: const Icon(Icons.remove),
              )
            ],
          ),
        ),
      ));
    }
    return l;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: getData(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 75,
              title: const Text("New Routine"),
              actions: [
                StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState) {
                  void changeC(Color c) {
                    setState(() {
                      r.color = c;
                    });
                  }

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Material(
                      type: MaterialType.circle,
                      color: r.color,
                      child: SizedBox(
                        height: 50,
                        width: 50,
                        child: IconButton(
                          style: const ButtonStyle(
                              foregroundColor:
                                  MaterialStatePropertyAll(Colors.white)),
                          onPressed: () {
                            showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Pick a color!'),
                                    content: StatefulBuilder(builder:
                                        (BuildContext context,
                                            StateSetter setState) {
                                      return SingleChildScrollView(
                                          child: BlockPicker(
                                        pickerColor: r.color,
                                        onColorChanged: (value) {
                                          changeC(value);
                                        },
                                      ));
                                    }),
                                    actions: [
                                      ElevatedButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: const Icon(Icons.check))
                                    ],
                                  );
                                });
                          },
                          icon: const Icon(Icons.edit),
                        ),
                      ),
                    ),
                  );
                })
              ],
            ),
            body: Center(
              child: SizedBox(
                width: MediaQuery.of(context).size.width - 40,
                height: MediaQuery.of(context).size.height - 100,
                child: Stack(children: [
                  ListView(
                    shrinkWrap: true,
                    children: [
                      Form(
                        key: _formKey,
                        child: Column(
                          key: edit,
                          children: getEditOptions(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ReorderableListView(
                          scrollController: ScrollController(),
                          shrinkWrap: true,
                          onReorder: (oldIndex, newIndex) {
                            if (oldIndex < newIndex) {
                              newIndex -= 1;
                            }
                            setState(() {
                              Task t = tl[oldIndex];
                              tl[oldIndex] = tl[newIndex];
                              tl[newIndex] = t;
                            });
                          },
                          children: [
                            for (final item in tl)
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                key: ValueKey(item),
                                children: [
                                  Container(
                                    color: item.color,
                                    height: 60,
                                    width: MediaQuery.of(context).size.width,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                              width: 90,
                                              child: Text(item.name)),
                                          const SizedBox(width: 10),
                                          Row(
                                            children: [
                                              const Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    SizedBox(
                                                        child:
                                                            CircularProgressIndicator(
                                                      color: Colors.white,
                                                      value: 1,
                                                    )),
                                                    Icon(
                                                      Icons.timer,
                                                      color: Colors.white,
                                                    )
                                                  ]),
                                              const SizedBox(width: 10),
                                              Text(
                                                  "${item.duration.inMinutes} Minutes")
                                            ],
                                          ),
                                          const SizedBox(width: 10),
                                          IconButton(
                                            style: const ButtonStyle(
                                                backgroundColor:
                                                    MaterialStatePropertyAll(
                                                        Colors.white)),
                                            onPressed: () async {
                                              SharedPreferences
                                                  sharedPreferences =
                                                  await SharedPreferences
                                                      .getInstance();

                                              s = sharedPreferences
                                                      .getStringList(r.name) ??
                                                  [];
                                              s.remove(
                                                  jsonEncode(Task.toMap(item)));

                                              setState(() {
                                                tl.remove(item);
                                              });
                                            },
                                            icon: const Icon(Icons.remove),
                                          ),
                                          const SizedBox(width: 30),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20)
                                ],
                              )
                          ]),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: Material(
                        type: MaterialType.circle,
                        color: Colors.green,
                        child: SizedBox(
                          height: 50,
                          width: 50,
                          child: IconButton(
                            key: end,
                            onPressed: () async {
                              r.name = routineName.text;
                              r.description = routineDescription.text;

                              if (validateRoutine()) {
                                SharedPreferences sharedPreferences =
                                    await SharedPreferences.getInstance();

                                List<String> strl = sharedPreferences
                                        .getStringList("RoutineList") ??
                                    [];
                                strl.add(r.name);
                                sharedPreferences.setStringList(
                                    "RoutineList", strl);

                                r.taskList = tl;
                                sharedPreferences.setString(
                                    r.name, jsonEncode(Routine.toMap(r)));
                                Navigator.pop(context);
                                setState(() {});
                              }
                            },
                            icon: const Icon(Icons.check, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  )
                ]),
              ),
            ),
            floatingActionButton: FloatingActionButton(
                key: activity,
                isExtended: true,
                child: const Icon(Icons.add),
                onPressed: () {
                  showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        List<Widget> body = [];
                        int index = 0;

                        return AlertDialog(
                            contentPadding: const EdgeInsets.all(0),
                            content: StatefulBuilder(builder:
                                (BuildContext context, StateSetter setState) {
                              double width =
                                  MediaQuery.of(context).size.width - 50;
                              double height =
                                  MediaQuery.of(context).size.height / 2;
                              body = body +
                                  [
                                    SizedBox(
                                      width: width,
                                      height: height,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              setState(() => index = 1);
                                            },
                                            child: Container(
                                              height: height - 50,
                                              width: width / 2 - 25,
                                              color: Colors.blue,
                                              child: const Center(
                                                child: Text("Add Task"),
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              setState(() => index = 2);
                                            },
                                            child: Container(
                                              color: Colors.green,
                                              height: height - 50,
                                              width: width / 2 - 25,
                                              child: const Center(
                                                  child: Text("Add Break")),
                                            ),
                                          )
                                        ],
                                      ),
                                    )
                                  ];

                              body = body +
                                  [AddTask(r: r, c: addToS, isBreak: false)];

                              body = body +
                                  [AddTask(r: r, c: addToS, isBreak: true)];

                              return Stack(children: [
                                SizedBox(
                                    width: width + 100,
                                    height: height + 100,
                                    child: body[index])
                              ]);
                            }));
                      }).then((value) {
                    setState(() {
                      name.clear();
                      description.clear();
                    });
                  });
                }),
          );
        } else {
          return const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Stack(children: [
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("BG Art"),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 130.0),
                    child: Align(
                        alignment: Alignment.bottomCenter,
                        child: CircularProgressIndicator()),
                  )
                ]),
              ));
        }
      });
}

class DisplayRoutine extends StatefulWidget {
  const DisplayRoutine({super.key, required this.routineName});
  final String routineName;
  @override
  State<DisplayRoutine> createState() => _DisplayRoutineState();
}

class _DisplayRoutineState extends State<DisplayRoutine> {
  List<String> s = [];
  Routine r = Routine();

  getW() {
    print(r.taskList);
    List<Widget> l = [];
    r.taskList.forEach((element) {
      l.add(Center(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: element.color,
          ),
          width: MediaQuery.of(context).size.width - 20,
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Center(child: Text(element.name)),
              Center(child: Text(element.description)),
              Center(child: Text(element.duration.inMinutes.toString())),
            ],
          ),
        ),
      ));

      l.add(const SizedBox(
        height: 10,
      ));
    });

    return l;
  }

  Future<List<String>> getData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    r = Routine.fromMap(
        jsonDecode(sharedPreferences.getString(widget.routineName)!));
    return s;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: getData(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Column(
                children: [
                  Text(r.name, style: const TextStyle(fontSize: 24)),
                  Text(r.description, style: const TextStyle(fontSize: 18)),
                ],
              ),
            ),
            body: Stack(children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text("Name of the task"),
                  Text("Description"),
                  Text("Duration")
                ],
              ),
              Align(
                  alignment: Alignment.center,
                  child: ListView(
                    shrinkWrap: true,
                    children: getW(),
                  )),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 70.0),
                  child: Material(
                      type: MaterialType.circle,
                      color: Colors.green,
                      child: SizedBox(
                          height: 50,
                          width: 50,
                          child: IconButton(
                            style: const ButtonStyle(
                                iconColor:
                                    MaterialStatePropertyAll(Colors.white),
                                backgroundColor:
                                    MaterialStatePropertyAll(Colors.green)),
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => RunRoutine(r: r)));
                            },
                            icon: const Icon(Icons.play_arrow),
                          ))),
                ),
              ),
            ]),
          );
        } else {
          return const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                body: Stack(children: [
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("BG Art"),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 0, 130.0),
                    child: Align(
                        alignment: Alignment.bottomCenter,
                        child: CircularProgressIndicator()),
                  )
                ]),
              ));
        }
      });
}

class RunRoutine extends StatefulWidget {
  const RunRoutine({super.key, required this.r});
  final Routine r;

  @override
  State<RunRoutine> createState() => _RunRoutineState();
}

class _RunRoutineState extends State<RunRoutine>

/* {
  Task t = Task("", "", Colors.white, const Duration());
  int i = 0;

  List<Task> tl = [];
  List<Task> inComplete = [];
  List<Task> completed = [];
  @override
  initState() {
    super.initState();
    t = widget.r.taskList[i];
    tl = widget.r.taskList;
    inComplete = widget.r.taskList;
  }

  getCurrentTask() {
    for (var element in widget.r.taskList) {
      if (element.isCurrent) {
        t = element;
        break;
      }
    }
  }

  markAsComplete() {
    setState(() {
      completed.add(inComplete[i]);
      inComplete.removeAt(i);
    });
  }

  getListOfTasks() {
    List<Widget> l = [];
    if (inComplete.isNotEmpty) {
      l.add(const Text("Upcoming Tasks:", style: TextStyle(fontSize: 20)));
      inComplete.forEach((element) {
        if (!element.isComplete) {
          l.add(Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("${element.name} ${element.duration.inMinutes} minutes"),
            ],
          ));
        }
      });
    } else {
      l.add(ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Complete Routine")));
    }
    return l;
  }

  getCompletedTasks() {
    List<Widget> l = [];
    if (completed.isNotEmpty) {
      l.add(const Text("Completed Tasks:", style: TextStyle(fontSize: 20)));
      completed.forEach((element) {
        l.add(Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${element.name} ${element.duration.inMinutes} minutes"),
          ],
        ));
      });
    }
    return l;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: inComplete.isNotEmpty
            ? Stack(children: [
                PositionedDirectional(
                    top: 20,
                    start: 5,
                    child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(Icons.arrow_back))),
                Container(
                    alignment: Alignment.center,
                    child: RemainingTime(
                      t: t,
                      callback: markAsComplete,
                    )),
                PositionedDirectional(
                  bottom: 50,
                  start: 1,
                  end: 1,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: getListOfTasks()),
                ),
                PositionedDirectional(
                  top: 50,
                  start: 1,
                  end: 1,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: getCompletedTasks()),
                )
              ])
            : SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: Stack(alignment: Alignment.center, children: [
                  PositionedDirectional(
                      top: 20,
                      start: 5,
                      child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Icon(Icons.arrow_back))),
                  Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: getListOfTasks())
                ]),
              ));
  }
}

*/
{
  List<Task> tl = [];
  Task? currentTask;
  int index = 0;
  late PausableTimer t = PausableTimer(const Duration(seconds: 1), () {});
  bool pause = true, start = true, isLastTask = false, isComplete = false;
  double v = 0;
  int _start = 0;

  @override
  initState() {
    super.initState();
    tl = widget.r.taskList;
    currentTask = tl[index];
    _start = currentTask!.duration.inSeconds;
    v = _start / currentTask!.duration.inSeconds;
  }

  startTimer() {
    start = false;
    setState(() {
      _start = currentTask!.duration.inSeconds;
      v = _start / currentTask!.duration.inSeconds;
    });
    t = PausableTimer.periodic(
      const Duration(seconds: 1),
      () {
        if (_start <= 0) {
          setState(() {
            stopTimer();
            pause = true;
            start = true;
          });
        } else {
          setState(() {
            _start--;
            v = _start / currentTask!.duration.inSeconds;
          });
        }
      },
    );
    resumeTimer();
  }

  resumeTimer() {
    t.start();
  }

  pauseTimer() {
    t.pause();
  }

  stopTimer() {
    t.cancel();
    pushNextTask();
  }

  String currentTime(int s) {
    int k = s % 60;
    return "${(s ~/ 60) < 10 ? '0${s ~/ 60}' : '${s ~/ 60}'}:${k < 10 ? '0$k' : '$k'}";
  }

  pushNextTask() {
    start = true;

    setState(() {
      index += 1;
      if (index < tl.length) currentTask = tl[index];
      if (index == tl.length) isComplete = true;
      _start = currentTask!.duration.inSeconds;
      v = _start / currentTask!.duration.inSeconds;
      pause = true;
    });
  }

  getRemainingTasks() {
    List<Widget> w = [];
    for (int i = index + 1; i < tl.length; i++) {
      String a = currentTime(tl[i].duration.inSeconds);
      w.add(Text(
        "${tl[i].name} $a",
        style: const TextStyle(fontSize: 18),
      ));
    }
    return w;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: !isComplete
                  ? [
                      const Text("Current Task: ",
                          style: TextStyle(fontSize: 24)),
                      const SizedBox(height: 20),
                      Text("${currentTask!.name} ",
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 20),
                      CircularPercentIndicator(
                          lineWidth: 20,
                          radius: 100.0,
                          percent: v,
                          progressColor: Colors.red,
                          circularStrokeCap: CircularStrokeCap.round,
                          center: Text(
                            currentTime(_start),
                            style: const TextStyle(fontSize: 24),
                          )),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                              onPressed: pause
                                  ? () {
                                      setState(() {
                                        pause = !pause;
                                      });
                                      start ? startTimer() : resumeTimer();
                                    }
                                  : () {
                                      setState(() {
                                        pause = !pause;
                                        pauseTimer();
                                      });
                                    },
                              icon: pause
                                  ? const Icon(Icons.play_arrow)
                                  : const Icon(Icons.pause)),
                          IconButton(
                              onPressed: () {
                                stopTimer();
                              },
                              icon: const Icon(Icons.skip_next))
                        ],
                      ),
                      Column(
                        children: getRemainingTasks(),
                      )
                    ]
                  : [
                      Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 100,
                          child: const AutoSizeText(
                              "You have successfully completed the Routine!",
                              style: TextStyle(fontSize: 24)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.done))
                    ])),
    );
  }
}
