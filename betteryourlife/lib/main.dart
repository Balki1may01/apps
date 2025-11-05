import 'dart:convert';

import 'package:betteryourlife/utils.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        // home: const ProfilePage(),
        home: MainPage());
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  saveData() async {
    await DB.saveProfile();
  }

  b() {
    setState(() {
      DB.pro = DB.check(DB.pro);
    });
  }

  c() {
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Stack(
            children: [SingleChildScrollView(child: Column(children: c()))]));
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  getC() {
    List<Widget> l = [];
    for (var element in jsonDecode(Profile.toMap(Profile())).entries) {
      l.add(Text("${element.key}: ${element.value}"));
    }
    return l;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Stack(children: [
        SingleChildScrollView(child: Column(children: getC()))
      ])),
    );
  }
}
