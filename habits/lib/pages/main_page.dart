import 'dart:async';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/d.dart';
import 'package:habits/Utilities/form_pages.dart';
import 'package:habits/database.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
//import all the necessary packages to use them in the app.

//A class that returns the main page of the app.
class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  //////// initState should be removed. FutureBuilder to be used.
  ///
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey profilePage = GlobalKey();
  GlobalKey questPage = GlobalKey();

  GlobalKey progress = GlobalKey();
  @override
  initState() {
    super.initState();
    DataBase.p.calculateAge();
    Timer(Duration(seconds: 0), () async {
      if (DataBase.p.isProfileCreated == false &&
          DataBase.p.showStory == false) {
        Navigator.of(context).push(FormPage.route()).then((value) {
          if (!DataBase.p.isTourShown) {
            initTargets();
            WidgetsBinding.instance.addPostFrameCallback(_layout);
          }
          setState(() {});
        });
      }
      if (DataBase.p.level.levelCompleted)
        Timer(Duration(seconds: 1), () {
          DataBase.p.updateQuest = true;
          Navigator.of(context).push(GenerateTasks.route()).then((value) {
            setState(() {
              DataBase.p.level.levelCompleted = false;
              DataBase.updateProfile();
            });
          });
        });
    });
  }

  @override
  dispose() async {
    super.dispose();
    DataBase.updateProfile();
  }

  initTargets() {
    targets.add(TargetFocus(
        identify: "Profile page",
        keyTarget: profilePage,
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
                  "The Profile Page",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("This leads to the profile details.",
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));

    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: progress,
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
                  "Level Stats",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("Click this to View the current level stats",
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ],
            ),
          ))
        ]));
    targets.add(TargetFocus(
        identify: "Quest page",
        keyTarget: questPage,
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
                  "The Quest.",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text("This leads to the Quest details.",
                      style: TextStyle(fontSize: 15, color: Colors.black)),
                )
              ])))
        ],
        shape: ShapeLightFocus.Circle));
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
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  getMainPage() {
    Widget w = Align(
        alignment: Alignment.center,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("BG Art"),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(200, 78, 79, 235),
                      foregroundColor: Colors.white),

                  //To go to Quest page.
                  onPressed: () => {
                        DataBase.updateProfile(),
                        showDialog(
                            barrierDismissible: false,
                            context: context,
                            builder: (BuildContext context) {
                              return D(s: "Quest", a: true);
                            }).then((value) {
                          DataBase.updateProfile();
                          setState(() {});
                        })
                      },
                  child: Container(
                      key: questPage,
                      height: 150,
                      width: 150,
                      child: const Center(
                          child: Text(
                        "Quest",
                        style: TextStyle(fontSize: 20),
                      )))),
            ]));

    return w;
  }

///////////// the build function of the class.
  ///To be changed to futureBuilder.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          appBar: AppBar(
              forceMaterialTransparency: true,
              toolbarHeight: 0,
              automaticallyImplyLeading: false,
              bottom: PreferredSize(
                  preferredSize: Size(100, 100),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        key: progress,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 200,
                              height: 30,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Text(
                                    "Progress in Level ${DataBase.p.level.currLevel}: ",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                  Container(
                                    color: Colors.transparent,
                                    width: 70,
                                    height: 10,
                                    child: LinearProgressIndicator(
                                      semanticsLabel: "Current Points",
                                      semanticsValue: (DataBase.p.level.points /
                                              DataBase
                                                  .p.level.currLevelMaxpoints)
                                          .toString(),
                                      color: Color.fromARGB(200, 78, 79, 235),
                                      backgroundColor:
                                          Color.fromARGB(100, 6, 143, 255),
                                      value: DataBase.p.level.points /
                                          DataBase.p.level.currLevelMaxpoints,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 20,
                              width: 140,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Current Streak : ",
                                      style: TextStyle(color: Colors.black)),
                                  Container(
                                    height: 20,
                                    width: 20,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                          filterQuality: FilterQuality.high,
                                          image: NetworkImage(
                                            "https://i.gifer.com/origin/18/1881d8691bd9ff18bea62c0a275e1da6_w200.gif",
                                          ),
                                          fit: BoxFit.fill),
                                    ),
                                  ),
                                  Text(DataBase.p.streak.toString(),
                                      style: TextStyle(color: Colors.black))
                                ],
                              ),
                            )
                          ],
                        ),
                        onTap: () {
                          showDialog(
                              barrierDismissible: false,
                              context: context,
                              builder: (BuildContext context) {
                                return D(s: "Level", a: true);
                              }).then((value) {
                            setState(() {});
                          });
                        },
                      ),
                      Container(
                          height: 100,
                          width: 100,
                          child: IconButton(
                            //To visit profile page
                            onPressed: () {
                              DataBase.updateProfile();
                              showDialog(
                                  barrierDismissible: false,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return D(s: "Profile", a: true);
                                  }).then((value) {
                                setState(() {});
                              });
                            },
                            icon: CircleAvatar(
                                key: profilePage,
                                backgroundColor:
                                    Color.fromARGB(200, 78, 79, 235),
                                radius: 50,
                                child: Text(
                                    DataBase.p.getName().length == 0
                                        ? ""
                                        : DataBase.p.getName()[0].toUpperCase(),
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 20))),
                          )),
                    ],
                  ))),
          body: getMainPage(),
        ));
  }
}
