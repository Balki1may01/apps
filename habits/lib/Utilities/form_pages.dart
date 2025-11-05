// ignore_for_file: unnecessary_statements

import 'dart:async';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:habits/Utilities/task.dart';
import 'package:intl/intl.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../database.dart';

enum ProfileState {
  NameAgeSex,
  HeightWeight,
  Activity,
  GenerateTasks,
  Reminder
}

List<Page<dynamic>> onGeneratePages(
  ProfileState state,
  List<Page<dynamic>> pages,
) {
  switch (state) {
    case ProfileState.NameAgeSex:
      return [MaterialPage(child: NameAgeSexForm())];
    case ProfileState.HeightWeight:
      return [
        MaterialPage(child: HeightWeight()),
      ];

    case ProfileState.Activity:
      return [
        MaterialPage(child: Activity()),
      ];
    case ProfileState.GenerateTasks:
      return [
        MaterialPage(child: GenerateTasks()),
      ];
    case ProfileState.Reminder:
      return [MaterialPage(child: Reminder())];
  }
}

class FormPage extends StatelessWidget {
  const FormPage._();

  static Route<ProfileState> route() {
    return MaterialPageRoute(builder: (_) => FormPage._());
  }

  @override
  Widget build(BuildContext context) {
    return FlowBuilder(
        state: ProfileState.NameAgeSex, onGeneratePages: onGeneratePages);
  }
}

class NameAgeSexForm extends StatefulWidget {
  const NameAgeSexForm({super.key});

  @override
  State<NameAgeSexForm> createState() => _NameAgeSexFormState();
}

class _NameAgeSexFormState extends State<NameAgeSexForm> {
  TextEditingController c1 = TextEditingController();
  TextEditingController c2 = TextEditingController();
  bool? ta;

  late DateTime data = DataBase.p.dob;
  late int c = 0;

  @override
  initState() {
    super.initState();
    c1.text = DataBase.p.name;
    c2.text = DateFormat('dd-MM-yyyy').format(data);
  }

  @override
  dispose() {
    super.dispose();
    c1.dispose();
    c2.dispose();
  }

  final _formkey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromARGB(200, 78, 79, 235),
          title: const Text('Personal Details'),
        ),
        body: Form(
            key: _formkey,
            child: Container(
              height: MediaQuery.of(context).size.height - 200,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Name"),
                          SizedBox(
                              width: MediaQuery.of(context).size.width / 2,
                              child: TextFormField(
                                cursorColor: Colors.black,
                                controller: c1,
                                decoration: InputDecoration(
                                    hintText: "Enter your name",
                                    isDense: true,
                                    iconColor: Colors.black,
                                    contentPadding: EdgeInsets.only(
                                        left: 16,
                                        right: 16,
                                        top: 10,
                                        bottom: 10),
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                textAlign: TextAlign.left,
                                textAlignVertical: TextAlignVertical.bottom,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Can\'t be empty.';
                                  else if (!RegExp('[a-zA-Z]').hasMatch(value))
                                    return 'Only characters are allowed.';
                                  else if (value.length < 5)
                                    return 'Can\'t be less than 5 characters';
                                  return null;
                                },
                              ))
                        ]),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Sex"),
                          Container(
                              width: MediaQuery.of(context).size.width / 2,
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                    isExpanded: true,
                                    alignment: Alignment.center,
                                    value: DataBase.p.sex,
                                    items: DataBase.p.l
                                        .map<DropdownMenuItem<String>>(
                                            (String value) {
                                      return DropdownMenuItem<String>(
                                        value: value,
                                        child: Center(
                                            child: Text(
                                          value,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.black),
                                        )),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        DataBase.p.sex = value!;
                                      });
                                    }),
                              ))
                        ]),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("DOB"),
                          Container(
                              width: MediaQuery.of(context).size.width / 2,
                              child: TextFormField(
                                  controller: c2,
                                  keyboardType: TextInputType.multiline,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    icon: Icon(
                                      Icons.calendar_today,
                                      color: Color.fromARGB(200, 78, 79, 235),
                                    ), //icon of text field
                                  ),
                                  readOnly: true,
                                  onTap: () async {
                                    DateTime? pickedDate = await showDatePicker(
                                        keyboardType: TextInputType.name,
                                        context: context,
                                        initialDate: data,
                                        firstDate: DateTime(1900),
                                        lastDate: DateTime.now());
                                    if (pickedDate != null) {
                                      setState(() {
                                        c2.text = DateFormat('dd-MM-yyyy')
                                            .format(pickedDate);
                                        data = pickedDate;
                                        DataBase.p.setDob(pickedDate);
                                      });
                                    }
                                  },
                                  validator: (value) {
                                    DataBase.p.calculateAge();
                                    if (DataBase.p.age < 18)
                                      return 'Age can\'t be less than 18';
                                    return null;
                                  }))
                        ])
                  ]),
            )),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              heroTag: 0,
              onPressed: () {
                if (_formkey.currentState!.validate()) {
                  DataBase.p.setName(c1.text);
                  DataBase.updateProfile();
                  context
                      .flow<ProfileState>()
                      .update((_) => ProfileState.HeightWeight);
                } else
                  null;
              },
              child: const Icon(Icons.arrow_forward_ios_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class HeightWeight extends StatefulWidget {
  const HeightWeight({super.key});

  @override
  State<HeightWeight> createState() => _HeightWeightState();
}

class _HeightWeightState extends State<HeightWeight> {
  final _formkey = GlobalKey<FormState>();
  TextEditingController c1 = TextEditingController();
  TextEditingController c2 = TextEditingController();
  @override
  initState() {
    super.initState();
    c1.text = DataBase.p.height;
    c2.text = DataBase.p.weight;
  }

  @override
  dispose() {
    super.dispose();
    c1.dispose();
    c2.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromARGB(200, 78, 79, 235),
          title: const Text('Personal details'),
        ),
        body: Form(
            key: _formkey,
            child: Container(
              height: MediaQuery.of(context).size.height - 200,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Height"),
                          SizedBox(
                              width: MediaQuery.of(context).size.width / 2,
                              child: TextFormField(
                                  cursorColor: Colors.black,
                                  controller: c1,
                                  decoration: InputDecoration(
                                      isDense: true,
                                      iconColor: Colors.black,
                                      hintText: "Enter Height in cms",
                                      contentPadding: EdgeInsets.only(
                                          left: 16,
                                          right: 16,
                                          top: 10,
                                          bottom: 10),
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10))),
                                  textAlign: TextAlign.left,
                                  textAlignVertical: TextAlignVertical.bottom,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  validator: (value) {
                                    if (value == null || value.isEmpty)
                                      return 'Can\'t be empty.';
                                    else if (value == '0')
                                      return 'Can\'t be zero';
                                    else if (int.parse(value) > 250 ||
                                        int.parse(value) < 150)
                                      return 'Enter your correct height.';
                                    return null;
                                  }))
                        ]),
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Weight"),
                          SizedBox(
                              width: MediaQuery.of(context).size.width / 2,
                              child: TextFormField(
                                  cursorColor: Colors.black,
                                  controller: c2,
                                  decoration: InputDecoration(
                                      isDense: true,
                                      iconColor: Colors.black,
                                      hintText: "Enter Weight in kgs",
                                      contentPadding: EdgeInsets.only(
                                          left: 16,
                                          right: 16,
                                          top: 10,
                                          bottom: 10),
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10))),
                                  textAlign: TextAlign.left,
                                  textAlignVertical: TextAlignVertical.bottom,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  validator: (value) {
                                    if (value == null || value.isEmpty)
                                      return 'Can\'t be empty.';
                                    else if (value == '0')
                                      return 'Can\'t be zero';
                                    else if (int.parse(value) > 200 ||
                                        int.parse(value) < 30)
                                      return 'Enter your correct weight';
                                    return null;
                                  }))
                        ])
                  ]),
            )),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              heroTag: 1,
              onPressed: () {
                if (_formkey.currentState!.validate()) {
                  DataBase.p.setHeight(c1.text);
                  DataBase.p.setWeight(c2.text);
                  DataBase.updateProfile();

                  context
                      .flow<ProfileState>()
                      .update((state) => ProfileState.NameAgeSex);
                }
              },
              child: const Icon(Icons.arrow_back_ios_rounded),
            ),
            FloatingActionButton(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              heroTag: 2,
              onPressed: () {
                if (_formkey.currentState!.validate()) {
                  DataBase.p.setHeight(c1.text);
                  DataBase.p.setWeight(c2.text);

                  DataBase.p.calculateBMI();
                  DataBase.updateProfile();
                  context
                      .flow<ProfileState>()
                      .update((_) => ProfileState.Activity);
                } else
                  null;
              },
              child: const Icon(Icons.arrow_forward_ios_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class Activity extends StatefulWidget {
  const Activity({super.key});

  @override
  State<Activity> createState() => _ActivityState();
}

class _ActivityState extends State<Activity> {
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey activity = GlobalKey();

  String s1 = DataBase.p.activity;
  String s2 = DataBase.p.pushUpCount;
  TextEditingController c = TextEditingController();
  bool? ta;
  @override
  initState() {
    super.initState();
    c.text = DataBase.p.plankDuration;
    ta = c.text == "";
    Timer(Duration(seconds: 2), () {
      if (ta == true) {
        initTargets();
        WidgetsBinding.instance.addPostFrameCallback(_layout);
      }
    });
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: activity,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Activity",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Container(
                    width: MediaQuery.of(context).size.width - 100,
                    child: AutoSizeText(
                      "Choose your activity level.Remember!!! Tasks are generated based on your activity level.",
                      maxLines: 2,
                      style: TextStyle(fontSize: 15, color: Colors.black),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              ],
            ),
          ))
        ]));
  }

  void _layout(_) {
    Future.delayed(Duration(milliseconds: 100));
    showTutorial();
  }

  showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
        skipWidget: ElevatedButton(
            style: ElevatedButton.styleFrom(
                foregroundColor: Color.fromARGB(200, 78, 79, 235),
                backgroundColor: Colors.white),
            onPressed: () {},
            child: Text("Skip")),
        opacityShadow: 0.9,
        targets: targets,
        textSkip: "Skip",
        onFinish: () {},
        onClickTarget: (target) {})
      ..show(context: context);
    ta = false;
  }

  @override
  dispose() {
    super.dispose();
    c.dispose();
  }

  final _formkey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              title: const Text('Activity Details'),
            ),
            body: Form(
              key: _formkey,
              child: Align(
                alignment: Alignment.center,
                child: Container(
                  height: MediaQuery.of(context).size.height - 250,
                  child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Container(
                                key: activity,
                                height: MediaQuery.of(context).size.height / 6,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Text("Activity",
                                          style:
                                              TextStyle(color: Colors.black)),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                2,
                                        child: DropdownButton<String>(
                                            isExpanded: true,
                                            alignment: Alignment.center,
                                            value: s1,
                                            items: DataBase.p.listForActivity
                                                .map<DropdownMenuItem<String>>(
                                                    (String value) {
                                              return DropdownMenuItem<String>(
                                                value: value,
                                                child: Center(
                                                    child: Text(
                                                  value,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      color: Colors.black),
                                                )),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              setState(() {
                                                s1 = value!;
                                              });
                                              DataBase.p.setActivity(value!);
                                              print(DataBase.p.activity);
                                            }),
                                      )
                                    ]),
                              ),
                              Container(
                                height: MediaQuery.of(context).size.height / 6,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Text("How many pushups can you do?",
                                          style:
                                              TextStyle(color: Colors.black)),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                2,
                                        child: DropdownButton<String>(
                                            isExpanded: true,
                                            alignment: Alignment.center,
                                            value: s2,
                                            items: DataBase.p.listForPushupCount
                                                .map<DropdownMenuItem<String>>(
                                                    (String value) {
                                              return DropdownMenuItem<String>(
                                                value: value,
                                                child: Center(
                                                    child: Text(
                                                  value,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      color: Colors.black),
                                                )),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              setState(() {
                                                s2 = value!;
                                              });
                                              DataBase.p.setPushUpCount(value!);
                                              print(DataBase.p.pushUpCount
                                                  .toString());
                                            }),
                                      )
                                    ]),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width,
                                height: MediaQuery.of(context).size.height / 6,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                3 /
                                                5,
                                        child: Text(
                                            "How many seconds can you hold in the high plank position?",
                                            textAlign: TextAlign.center,
                                            style:
                                                TextStyle(color: Colors.black)),
                                      ),
                                      SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              2,
                                          child: TextFormField(
                                              cursorColor: Colors.black,
                                              controller: c,
                                              onChanged: (value) {
                                                DataBase.p
                                                    .setPlankDuration(value);
                                                value += ' s';
                                              },
                                              decoration: InputDecoration(
                                                  isDense: true,
                                                  iconColor: Colors.black,
                                                  hintText:
                                                      "Duration in seconds",
                                                  contentPadding:
                                                      EdgeInsets.only(
                                                          left: 16,
                                                          right: 16,
                                                          top: 10,
                                                          bottom: 10),
                                                  border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10))),
                                              textAlign: TextAlign.left,
                                              textAlignVertical:
                                                  TextAlignVertical.bottom,
                                              keyboardType:
                                                  TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty)
                                                  return 'Can\'t be empty.';
                                                if (int.parse(value) > 600)
                                                  return 'Enter the correct duration in seconds';
                                                return null;
                                              }))
                                    ]),
                              ),
                            ],
                          ),
                        ],
                      )),
                ),
              ),
            ),
            floatingActionButton: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    heroTag: 3,
                    onPressed: () {
                      if (_formkey.currentState!.validate()) {
                        DataBase.updateProfile();
                        context
                            .flow<ProfileState>()
                            .update((state) => ProfileState.HeightWeight);
                      }
                    },
                    child: const Icon(Icons.arrow_back_ios_rounded),
                  ),
                  FloatingActionButton(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    heroTag: 4,
                    onPressed: () {
                      if (_formkey.currentState!.validate()) {
                        context
                            .flow<ProfileState>()
                            .update((_) => ProfileState.GenerateTasks);
                        DataBase.updateProfile();
                      } else
                        null;
                    },
                    child: const Icon(Icons.arrow_forward_ios_rounded),
                  )
                ])));
  }
}

class GenerateTasks extends StatefulWidget {
  const GenerateTasks({super.key});
  const GenerateTasks._();

  static Route<ProfileState> route() {
    return MaterialPageRoute(builder: (_) => GenerateTasks._());
  }

  @override
  State<GenerateTasks> createState() => _GenerateTasksState();
}

class _GenerateTasksState extends State<GenerateTasks> {
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey regenerate = GlobalKey();
  GlobalKey focus = GlobalKey();
  GlobalKey begin = GlobalKey();
  GlobalKey minus = GlobalKey();
  GlobalKey icon = GlobalKey();
  GlobalKey task = GlobalKey();
  bool? ta;
  List<Task> tl = [];
  bool? b;
  @override
  initState() {
    tl = DataBase.p.q.taskList;
    print(DataBase.p.q.taskList.isEmpty);
    super.initState();

    ta = DataBase.p.q.taskList.isEmpty;
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: focus,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Tasks",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                      "These are the tasks that you will be doing on a daily basis.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: task,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Task Details",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("These are the details of the task.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: icon,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Preview",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                      "Click this Icon to view a larger preview of the task",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: minus,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Remove task",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("Click this button to remove the task",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: regenerate,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Regenerate Quest",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("Click this to regenerate the tasks.",
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: begin,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              align: ContentAlign.top,
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Proceed",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text(
                          "Once you have got the desired tasks, click to proceed.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.black)),
                    )
                  ],
                ),
              ))
        ]));
  }

  void _layout(_) {
    Future.delayed(Duration(milliseconds: 100));
    showTutorial();
  }

  showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
        skipWidget: ElevatedButton(
            style: ElevatedButton.styleFrom(
                foregroundColor: Color.fromARGB(200, 78, 79, 235),
                backgroundColor: Colors.white),
            onPressed: () {},
            child: Text("Skip")),
        opacityShadow: 0.9,
        targets: targets,
        textSkip: "Skip",
        onFinish: () {},
        onClickTarget: (target) {})
      ..show(context: context);
    ta = false;
  }

  @override
  dispose() {
    super.dispose();
    if (DataBase.p.isProfileCreated) DataBase.updateProfile();
  }

  int i = 0;
///////////////////          Added a futureBuilder function in order to provide a loading page.
  Future<bool?> fetchData() async {
    if (tl.isEmpty) {
      Timer(Duration(seconds: 0), () async {
        await DataBase.getTaskData().then((value) {
          setState(() {
            tl = value;
          });
        });
      });
      Timer(Duration(seconds: 2), () {
        a();

        if (ta == true) {
          initTargets();
          WidgetsBinding.instance.addPostFrameCallback(_layout);
        }
      });
      b = true;
    } else
      b = true;
    return b;
  }

  a() {
    setState(() {
      tl = tl;
    });
  }

//////////////////          This function is supposed to regenerate the quest.
  addRow() async {
    tl = [];
    setState(() {});
  }

/////////////////              This function is called after submit is pressed. User data is stored in rdb.
  addData() {
    setState(() {
      DataBase.p.isProfileCreated = true;
      DataBase.p.q.setTaskList(tl);
      DataBase.p.q.len = DataBase.p.q.taskList.length;
      DataBase.p.setQuest(DataBase.p.q);
    });

    DataBase.updateProfile();
    if (!DataBase.p.updateQuest)
      context.flow<ProfileState>().update((_) => ProfileState.Reminder);
    else {
      DataBase.p.updateQuest = false;

      DataBase.updateProfile();
      Navigator.of(context).pop();
    }
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  getW() {
    int index = 0;
    return tl.map((e) {
      index += 1;
      return Row(
          key: index == 1 ? task : null,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              child: IconButton(
                  key: index == 1 ? icon : null,
                  onPressed: () {
                    showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                              child: Container(
                                  width: MediaQuery.of(context).size.width / 3,
                                  height:
                                      MediaQuery.of(context).size.height / 3,
                                  color: Colors.white,
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: MediaQuery.of(context)
                                                      .size
                                                      .width /
                                                  3 +
                                              50,
                                          height: MediaQuery.of(context)
                                                      .size
                                                      .width /
                                                  3 +
                                              50,
                                          child: Center(
                                              child: Image(image: e.image)),
                                        ),
                                        ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                            ),
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Icon(Icons.check))
                                      ])));
                        });
                  },
                  icon: Image(
                    image: e.image,
                    fit: BoxFit.contain,
                  )),
            ),
            Center(
                child: Container(
                    width: 200,
                    height: 80,
                    child: ListTile(
                        title:
                            Text(e.name, style: TextStyle(color: Colors.black)),
                        subtitle: Text(
                          e.exIsDurationOrReps
                              ? "Duration : ${e.durationOrReps.toString()} s"
                              : "Reps : ${e.durationOrReps.toString()} ",
                        )))),
            Center(
              child: IconButton(
                  key: index == 1 ? minus : null,
                  onPressed: () {
                    tl.removeAt(tl.indexOf(e));
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.remove,
                    color: Colors.black,
                  )),
            )
          ]);
    }).toList();
  }

//////////////// The futureBuilder method. with CircularProgressIndicator.
  @override
  Widget build(BuildContext context) => WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: FutureBuilder(
            future: fetchData(),
            builder: (BuildContext context, AsyncSnapshot snapshot) {
              if (snapshot.hasData) {
                return Scaffold(
                  appBar: AppBar(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    title: const Text('Quest Details'),
                    leading: null,
                    automaticallyImplyLeading: false,
                  ),
                  body: Stack(children: [
                    Padding(
                        padding: const EdgeInsets.all(8),
                        child: ListView(shrinkWrap: true, children: [
                          Align(
                              alignment: Alignment.center,
                              child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Center(
                                              child: Text(
                                            "These are the tasks Assigned to you. Do you accept it or wish to shuffle?",
                                            textAlign: TextAlign.center,
                                            style:
                                                TextStyle(color: Colors.black),
                                          )),
                                          Container(height: 20),
                                          Column(
                                              key: focus,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: getW()),
                                          Container(height: 20),
                                          Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Container(
                                                  child: ElevatedButton(
                                                      key: regenerate,
                                                      onPressed: addRow,
                                                      child: Text(
                                                          "Re-Generate Tasks")),
                                                ),
                                                Padding(
                                                    padding: EdgeInsets.all(5)),
                                              ]),
                                        ])
                                  ]))
                        ])),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 130.0),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Visibility(
                            visible: tl.isNotEmpty,
                            child: Container(
                              height: 50,
                              width: MediaQuery.of(context).size.width / 2,
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      backgroundColor: Colors.green),
                                  key: begin,
                                  onPressed: addData,
                                  child: Text("Begin the Quest")),
                            )),
                      ),
                    ),
                  ]),
                  floatingActionButton: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Visibility(
                        visible: !DataBase.p.updateQuest,
                        child: FloatingActionButton(
                          backgroundColor: Color.fromARGB(200, 78, 79, 235),
                          heroTag: 5,
                          onPressed: () {
                            DataBase.updateProfile();
                            context
                                .flow<ProfileState>()
                                .update((state) => ProfileState.Activity);
                          },
                          child: const Icon(Icons.arrow_back_ios_rounded),
                        ),
                      ),
                      Visibility(
                        visible: DataBase.p.q.taskList.isNotEmpty,
                        child: Visibility(
                          visible: !DataBase.p.updateQuest,
                          child: FloatingActionButton(
                            backgroundColor: Color.fromARGB(200, 78, 79, 235),
                            heroTag: 3,
                            onPressed: () {
                              addData();
                            },
                            child: const Icon(Icons.arrow_forward_ios_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                return Scaffold(
                  backgroundColor: Colors.yellow,
                  appBar: AppBar(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    title: const Text('Welcome'),
                  ),
                  body: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Center(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [CircularProgressIndicator()]))),
                  floatingActionButton: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Visibility(
                        visible: !DataBase.p.updateQuest,
                        child: FloatingActionButton(
                          backgroundColor: Color.fromARGB(200, 78, 79, 235),
                          heroTag: 2,
                          onPressed: () {
                            context
                                .flow<ProfileState>()
                                .update((state) => ProfileState.Activity);
                            DataBase.updateProfile();
                          },
                          child: const Icon(Icons.arrow_back_ios_rounded),
                        ),
                      ),
                      Visibility(
                        visible: !DataBase.p.updateQuest,
                        child: Visibility(
                          visible: DataBase.p.q.taskList.isNotEmpty,
                          child: FloatingActionButton(
                            backgroundColor: Color.fromARGB(200, 78, 79, 235),
                            heroTag: 3,
                            onPressed: () {
                              context
                                  .flow<ProfileState>()
                                  .update((state) => ProfileState.Reminder);
                              DataBase.updateProfile();
                            },
                            child: const Icon(Icons.arrow_forward_ios_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
            }),
      );
}

class Reminder extends StatefulWidget {
  const Reminder({super.key});

  @override
  State<Reminder> createState() => _ReminderState();
}

class _ReminderState extends State<Reminder> {
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey focus = GlobalKey();
  bool a = false, b = false, c = false;

  TimeOfDay time = DataBase.p.reminder;

  int min = 0, hour = 0;

  String text = "";
  @override
  void initState() {
    super.initState();
    min = DataBase.p.reminder.minute;
    hour = DataBase.p.reminder.hour;

    text = time != TimeOfDay(hour: 8, minute: 0)
        ? hour.toString().padLeft(2, "0") + ":" + min.toString().padLeft(2, "0")
        : "Choose";

    c = text == "Choose";
    if (c == true) {
      initTargets();
      WidgetsBinding.instance.addPostFrameCallback(_layout);
    }
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "Reminder",
        keyTarget: focus,
        color: Color.fromARGB(100, 6, 143, 255),
        contents: [
          TargetContent(
              child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Click to choose the time.",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("By default, The reminder is set at 08:00 AM.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));
  }

  void _layout(_) {
    Future.delayed(Duration(milliseconds: 100));
    showTutorial();
  }

  showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
        skipWidget: ElevatedButton(
            style: ElevatedButton.styleFrom(
                foregroundColor: Color.fromARGB(200, 78, 79, 235),
                backgroundColor: Colors.white),
            onPressed: () {},
            child: Text("Skip")),
        opacityShadow: 0.9,
        targets: targets,
        textSkip: "Skip",
        onFinish: () {},
        onClickTarget: (target) {})
      ..show(context: context);
    c = false;
  }

  void selectTime() async {
    final TimeOfDay? newTime = await showTimePicker(
          context: context,
          initialTime: time,
        ) ??
        null;
    if (newTime != null) {
      setState(() {
        time = newTime;
        min = time.minute;
        hour = time.hour;
        DataBase.p.reminder = time;
        text = hour.toString().padLeft(2, "0") +
            ":" +
            min.toString().padLeft(2, "0");
        DataBase.p.setReminder(time);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color.fromARGB(200, 78, 79, 235),
          title: const Text('Reminder'),
          leading: null,
        ),
        body: Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(children: [
              Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: MediaQuery.of(context).size.width * 6 / 8,
                    child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                  width: MediaQuery.of(context).size.width / 4 -
                                      10,
                                  child: Text(
                                      "Which time would you like to be reminded of the quest?",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.black))),
                              ElevatedButton(
                                  key: focus,
                                  onPressed: selectTime,
                                  child: Text(text))
                            ])))
              ]))
            ])),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              heroTag: 6,
              onPressed: () {
                context
                    .flow<ProfileState>()
                    .update((state) => ProfileState.GenerateTasks);
              },
              child: const Icon(Icons.arrow_back_ios_rounded),
            ),
            FloatingActionButton(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              heroTag: 7,
              onPressed: () {
                DataBase.updateProfile();
                DataBase.p.setReminder(DataBase.p.reminder);
                a = DataBase.p.reminder !=
                    TimeOfDay.fromDateTime(DateTime.now());
                a
                    ? context
                        .flow<ProfileState>()
                        .complete((_) => ProfileState.Reminder)
                    : null;
              },
              child: const Icon(Icons.check),
            ),
          ],
        ),
      ),
    );
  }
}
