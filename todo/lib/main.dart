// ignore_for_file: unnecessary_null_comparison, use_build_context_synchronously
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo/utils.dart';
import 'package:confetti/confetti.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomePage();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool? x;
  @override
  initState() {
    super.initState();
    a();
  }

  @override
  dispose() {
    super.dispose();
    DB.saveProfile();
  }

  a() async {
    await DB.getProfile();
    await DB.resetIfNewDay();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true),
      // home: const App(),
      home: const Test(),
    );
  }
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int k = 0;
  String x = "";
  TextEditingController t = TextEditingController();
  ConfettiController c = ConfettiController();
  @override
  initState() {
    super.initState();

    a();
  }

  @override
  void dispose() {
    super.dispose();
    DB.saveProfile();
  }

  a() async {
    await DB.getProfile();
    await DB.resetIfNewDay();
  }

  update() async {
    SharedPreferences s = await SharedPreferences.getInstance();
    x = s.getBool("Reset").toString();
  }

  b() {
    setState(() {
      DB.pro = DB.check(DB.pro);
    });
  }

  saveData() async {
    await DB.saveProfile();
  }

  getC() {
    List<Widget> w = [];

    w.add(
      ListView.builder(
          shrinkWrap: true,
          itemCount: DB.pro.taskList.length,
          itemBuilder: (context, int ind) {
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
              return InkWell(
                onLongPress: DB.pro.isComplete
                    ? null
                    : () {
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          30.0)), //this right here
                                  title: const Text("Are you sure?"),
                                  content: SizedBox(
                                      height: 120,
                                      width: MediaQuery.of(context).size.width /
                                              2 -
                                          100,
                                      child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            const AutoSizeText(
                                                "Do you want to remove the Task?"),
                                            const SizedBox(height: 20),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                IconButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                    icon: const Icon(
                                                        Icons.close)),
                                                IconButton(
                                                    onPressed: () async {
                                                      DB.pro.taskList
                                                          .removeAt(ind);
                                                      DB.check(DB.pro);
                                                      SharedPreferences
                                                          sharedPreferences =
                                                          await SharedPreferences
                                                              .getInstance();

                                                      await sharedPreferences
                                                          .remove("Profile");

                                                      sharedPreferences
                                                          .setString(
                                                              "Profile",
                                                              Profile.toMap(
                                                                  DB.pro));

                                                      Navigator.pop(context);
                                                    },
                                                    icon: const Icon(
                                                        Icons.check)),
                                              ],
                                            )
                                          ])));
                            }).then((value) => b());
                      },
                child: SizedBox(
                  height: 70,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 30,
                        ),
                        if (!DB.pro.isUpdated)
                          Checkbox(
                              value: DB.pro.taskList[ind].status,
                              onChanged: (value) {
                                setState(() {
                                  DB.pro.taskList[ind].status = value!;
                                  saveData();
                                  b();
                                });
                              }),
                        AutoSizeText(DB.pro.taskList[ind].name,
                            style: TextStyle(
                                decoration: DB.pro.taskList[ind].status
                                    ? TextDecoration.lineThrough
                                    : null,
                                fontSize: 18))
                      ]),
                ),
              );
            });
          }),
    );

    return w;
  }

  final _formkey = GlobalKey<FormState>();
  validate() {
    return;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark),
        home: Scaffold(
          appBar: AppBar(
            toolbarHeight: 80,
            title: const SizedBox(
                height: 80,
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: AutoSizeText("Welcome!"))),
            actions: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                        image: DB.pro.streak != 0
                            ? const DecorationImage(
                                image: AssetImage('flame.gif'),
                              )
                            : null),
                    height: 80,
                    width: 80,
                    child:
                        Center(child: AutoSizeText("Streak:${DB.pro.streak}")),
                  ),
                  /*InkWell(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(80),
                      ),
                      height: 80,
                      width: 80,
                      child: const Icon(
                        Icons.person,
                        fill: 1,
                      ),
                    ), 
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (a) => const ProfilePage()));
                    },*/
                  // ),
                ],
              )
            ],
          ),
          body: SafeArea(
              child: Stack(children: [
            SingleChildScrollView(child: Column(children: getC())),
            if (DB.pro.isComplete &&
                DB.pro.isUpdated == false &&
                DB.pro.taskList.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(bottom: 80.0),
                  child: Align(
                      alignment: Alignment.bottomCenter,
                      child: InkWell(
                          onTap: () {
                            DB.pro = DB.update(DB.pro);
                            setState(() {});
                            c.play();
                            Future.delayed(const Duration(seconds: 1), () {
                              c.stop();
                            });
                          },
                          child: Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(80),
                                color: Colors.green),
                            child: const Icon(Icons.check),
                          )))),
            /*Align(
              alignment: Alignment.bottomCenter,
              child: InkWell(
                onTap: () async {
                  SharedPreferences s = await SharedPreferences.getInstance();
                  s.setString("Profile", "");
                  a();
                },
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(80),
                      color: Colors.red),
                  child: const Icon(Icons.delete, fill: 1),
                ),
              ),
            ),*/
/*
            Padding(
              padding: const EdgeInsets.only(bottom: 100.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(x),
                  Text(Profile.toMap(DB.pro!)),
                  Text(DB.pro!.currentDate.toString()),
                  ElevatedButton(
                      onPressed: () async {
                        setState(() {
                          k++;
                          DB.pro!.currentDate = DateTime.now()
                              .copyWith(
                                  hour: 0,
                                  minute: 0,
                                  second: 0,
                                  microsecond: 0,
                                  millisecond: 0)
                              .add(Duration(days: k));
                        });
                        DB.saveProfile(DB.pro!);
                      },
                      child: const Text("SetNextDay")),
                  ElevatedButton(
                      onPressed: () {
                        setState(() {
                          DB.pro!.currentDate = DateTime.now().copyWith(
                              hour: 0,
                              minute: 0,
                              second: 0,
                              microsecond: 0,
                              millisecond: 0);
                          DB.saveProfile(DB.pro!);
                          k = 0;
                        });
                      },
                      child: const Text("SetToday")),
                  ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        update();
                      },
                      child: const Text("Refresh"))
                ],
              ),
            ),*/
            Align(
                alignment: Alignment.center,
                child: ConfettiWidget(
                    confettiController: c,
                    numberOfParticles: 7,
                    blastDirectionality: BlastDirectionality.explosive,
                    particleDrag: 0.009,
                    emissionFrequency: 1,
                    shouldLoop:
                        false, // start again as soon as the animation is finished
                    colors: const [
                      Colors.green,
                      Colors.blue,
                      Colors.pink,
                      Colors.orange,
                      Colors.purple,
                      Colors.yellow,
                      Colors.white
                    ]))
          ])),
          floatingActionButton: Visibility(
            visible: !DB.pro.isComplete,
            child: Visibility(
              visible: DB.pro.taskList.length < 10,
              child: FloatingActionButton(
                onPressed: !DB.pro.isUpdated
                    ? () {
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          30.0)), //this right here
                                  title: const Text("Add a Task"),
                                  content: SizedBox(
                                    height: 150,
                                    width:
                                        MediaQuery.of(context).size.width / 2,
                                    child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Form(
                                            key: _formkey,
                                            child: SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width /
                                                  2,
                                              child: TextFormField(
                                                controller: t,
                                                maxLength: 30,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Can\'t be empty.';
                                                  } else if (!RegExp('[a-zA-Z]')
                                                      .hasMatch(value)) {
                                                    return 'Only characters are allowed.';
                                                  } else if (value.length < 5) {
                                                    return 'Can\'t be less than 5 characters';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              IconButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);

                                                    t.clear();
                                                  },
                                                  icon:
                                                      const Icon(Icons.close)),
                                              IconButton(
                                                  onPressed: () async {
                                                    if (_formkey.currentState!
                                                        .validate()) {
                                                      Navigator.pop(context);
                                                      DB.pro.taskList
                                                          .add(Task(t.text));
                                                      setState(() {});
                                                      SharedPreferences
                                                          sharedPreferences =
                                                          await SharedPreferences
                                                              .getInstance();
                                                      sharedPreferences
                                                          .setString(
                                                              'Profile',
                                                              Profile.toMap(
                                                                  DB.pro));

                                                      t.clear();
                                                    }
                                                  },
                                                  icon:
                                                      const Icon(Icons.check)),
                                            ],
                                          )
                                        ]),
                                  ));
                            }).then((value) => b());
                      }
                    : null,
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ));
  }
}

class Test extends StatefulWidget {
  const Test({super.key});

  @override
  State<Test> createState() => _TestState();
}

class _TestState extends State<Test> {
  int k = 0;
  String x = "";
  ref() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    String x = sharedPreferences.getString("k") ?? "0";
    setState(() {
      k = int.parse(x);
    });
  }

  @override
  dispose() {
    super.dispose();
    DB.saveProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Stack(children: [
        Align(
          alignment: Alignment.center,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(x),
                Text(Profile.toMap(DB.pro)),
                Text(DB.pro.currentDate.toString()),
                ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        k--;
                        DB.pro.currentDate = DateTime.now()
                            .copyWith(
                                hour: 0,
                                minute: 0,
                                second: 0,
                                microsecond: 0,
                                millisecond: 0)
                            .add(Duration(days: k));
                      });
                      DB.saveProfile();
                    },
                    child: const Text("SetNextDay")),
                ElevatedButton(
                    onPressed: () {
                      setState(() {
                        DB.pro.currentDate = DateTime.now().copyWith(
                            hour: 0,
                            minute: 0,
                            second: 0,
                            microsecond: 0,
                            millisecond: 0);
                        DB.saveProfile();
                        k = 0;
                      });
                    },
                    child: const Text("SetToday")),
                ElevatedButton(
                    onPressed: () {
                      setState(() {});
                    },
                    child: const Text("Refresh")),
                ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (a) => Scaffold(
                                      body: Stack(children: [
                                    const App(),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 200),
                                      child: Align(
                                        alignment: Alignment.topRight,
                                        child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Text("Close")),
                                      ),
                                    )
                                  ]))));
                    },
                    child: const Text("Tasks"))
              ],
            ),
          ),
        ),
        Container()
      ])),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool k = false;

  String text = "Select Time";

  int min = 0, hour = 0, index = 0;

  TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);

  @override
  void initState() {
    super.initState();
    k = DB.pro.reminderIsSet;
    time = DB.pro.reminder;
    min = DB.pro.reminder.minute;
    hour = DB.pro.reminder.hour;
    text = !k
        ? text
        : "${hour.toString().padLeft(2, "0")}:${min.toString().padLeft(2, "0")}";
  }

  void selectTime() async {
    final TimeOfDay? newTime = await showTimePicker(
      context: context,
      initialTime: time,
    );
    if (newTime != null) {
      setState(() {
        time = newTime;
        min = time.minute;
        hour = time.hour;

        text =
            "${hour.toString().padLeft(2, "0")}:${min.toString().padLeft(2, "0")}";
        DB.pro.reminder = TimeOfDay(hour: hour, minute: min);
      });
    }
  }

  check() {}

  List<List<Widget>> w = [];
  getC() {
    return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
      if (k == false) {
        return Column(children: [
          ListTile(
              title: const Text("Notification Settings"),
              subtitle: const Text("Do you want to get notified Everyday?"),
              trailing: Switch(
                  value: k,
                  onChanged: (v) {
                    setState(() {
                      k = v;
                      check();
                    });
                  }))
        ]);
      } else {
        return Column(children: [
          ListTile(
              title: const Text("Notification Settings"),
              subtitle: const Text("Do you want to get notified Everyday?"),
              trailing: Switch(
                  value: k,
                  onChanged: (v) {
                    setState(() {
                      k = v;
                      check();
                    });
                  })),
          Container(height: 20),
          ListTile(
              title: const Text("Notification time:"),
              trailing:
                  ElevatedButton(onPressed: selectTime, child: Text(text)))
        ]);
      }
    });
  }

  a() {
    return Column(
      children: [
        ElevatedButton(
            onPressed: () {}, child: const Text("Send notifications")),
        ElevatedButton(
            onPressed: () {}, child: const Text("Cancel notifications")),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: SafeArea(
          child: SingleChildScrollView(
        child: Column(
          // children: [getC()],
          children: [a()],
        ),
      )),
    );
  }
}
