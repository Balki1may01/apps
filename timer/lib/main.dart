// ignore_for_file: avoid_function_literals_in_foreach_calls, dead_code, use_build_context_synchronously

import 'dart:async';
import 'dart:convert';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:timer/Pages/routine_page.dart';
import 'package:timer/Utils/routine.dart';
// import 'package:timer/Utils/inputforms.dart';
// import 'package:timer/test.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true),
      home: const HomePage(),
      // home: const RoutinePage(),
      // home: const Test(),
      // home: const BreakOrTaskOption(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> s = [];
  List<Routine> rl = [];
  bool b = true;

  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey activity = GlobalKey();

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
    sharedPreferences.setBool("Tour", false);
  }

  void _layout(_) {
    showTutorial();
  }

  initTargets() {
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
                    "New Routine",
                    style: TextStyle(fontSize: 20, color: Colors.black),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 100,
                      child: const AutoSizeText(
                        "Click this icon to create a new Routine",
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
        opacityShadow: 0.5,
        targets: targets,
        alignSkip: Alignment.centerRight,
        onFinish: () {
          c();
        },
        hideSkip: true,
        onClickTarget: (target) {})
      ..show(context: context);
  }

  getC() {
    List<Widget> l = [];

    rl.forEach((r) async {
      Color cc = r.color;
      l.add(Ink(
        color: cc,
        child: ListTile(
          splashColor: r.color,
          title: Text(
            r.name,
            style: const TextStyle(fontSize: 24),
          ),
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => DisplayRoutine(routineName: r.name)));
          },
          onLongPress: () {
            showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Are you sure?'),
                    content: SingleChildScrollView(
                        child: Column(
                      children: [
                        const Text("Do you want to remove the Routine?"),
                        const SizedBox(height: 20),
                        ElevatedButton(
                            onPressed: () async {
                              rl.remove(r);
                              SharedPreferences sharedPreferences =
                                  await SharedPreferences.getInstance();

                              await sharedPreferences.remove(r.name);
                              List<String> s = sharedPreferences
                                  .getStringList("RoutineList")!;
                              s.remove(r.name);

                              sharedPreferences.setStringList("RoutineList", s);
                              setState(() {});
                              Navigator.pop(context);
                            },
                            child: const Icon(Icons.check))
                      ],
                    )),
                  );
                });
          },
        ),
      ));
    });
    return l;
  }

  Future<List<String>> getData() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    s = sharedPreferences.getStringList("RoutineList") ?? [];

    b = sharedPreferences.getBool("Tour") ?? true;
    // b = true;
    rl = [];
    if (s.isNotEmpty) {
      s.forEach((element) async {
        String a = sharedPreferences.getString(element)!;

        rl.add(Routine.fromMap(jsonDecode(a)));
      });
    }
    return s;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: getData(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text("Welcome"), backgroundColor: null),
            body: ListView(
              children: getC(),
            ),
            /*Stack(children: [
              ListView(
                children: getC(),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: ElevatedButton(
                    onPressed: () async {
                      SharedPreferences sharedPreferences =
                          await SharedPreferences.getInstance();
                      sharedPreferences.clear();
                      setState(() {});
                    },
                    child: Text("Clear"),
                  ),
                ),
              )
            ])*/
            floatingActionButton: FloatingActionButton(
              key: activity,
              onPressed: () {
                Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CreateRoutinePage()))
                    .then((value) {
                  setState(() {});
                });
              },
              child: const Icon(Icons.add),
            ),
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
