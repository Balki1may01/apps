// ignore_for_file: sdk_version_since

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/forge.dart';
import 'package:habits/Utilities/quest.dart';
import 'package:habits/pages/create_task.dart';
import 'package:habits/pages/main_page.dart';
import 'package:habits/pages/profile_page.dart';
import 'package:habits/pages/quest_page.dart';
import 'package:habits/pages/quest_status.dart';
import 'package:habits/database.dart';
import 'package:habits/pages/story_page.dart';
import 'dart:async';
import 'package:habits/pages/level_page.dart';
import 'package:habits/test.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

////////////// This widget is used to display various kinds of popup based on the prompt.
class D extends StatefulWidget {
  D({super.key, required this.s, required this.a});
  final String s;
  final bool a;
  @override
  State<D> createState() => _DState();
}

class _DState extends State<D> {
//////////////////        This function returns the widgets to be displayed in the page/popup.
  ///     Based on the prompt, the corresponding page is returned.
  f() {
    String str = widget.s;
    Widget a = MainPage();
    if (str == "Profile")
      a = ProfilePage();
    else if (str == "Level")
      a = LevelPage();
    else if (str == "Quest")
      a = QuestPage(q: Quest(), pastOrPresent: false);
    else if (str == "Quest Status")
      a = QuestStatus(status: widget.a);
    else if (str == "Edit Profile")
      a = EditProfilePage();
    else if (str == "Create Task") a = CreateTaskPage();
    return a;
  }

///////// This is the build method of the class
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        contentPadding: EdgeInsets.all(0),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0)), //this right here
        titlePadding: EdgeInsets.all(0),
        title: Container(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            DataBase.p.isProfileCreated
                ? Visibility(
                    visible: DataBase.p.isProfileCreated,
                    child: CloseButton(
                      color: Colors.black,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ))
                : Container(height: 50)
          ]),
        ),
        content: Container(
          height: MediaQuery.of(context).size.height * 3 / 4,
          width: MediaQuery.of(context).size.width,
          margin: EdgeInsets.fromLTRB(15, 0, 15, 20),
          child: Align(alignment: Alignment.center, child: f()),
        ));
  }
}

class PartyPage extends StatefulWidget {
  const PartyPage({super.key});

  @override
  State<PartyPage> createState() => _PartyPageState();
}

class _PartyPageState extends State<PartyPage> {
  ConfettiController confettiController =
      ConfettiController(duration: Duration(seconds: 1));
  @override
  initState() {
    super.initState();
    confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: ConfettiWidget(
        confettiController: confettiController,
        numberOfParticles: 7,
        blastDirectionality: BlastDirectionality.explosive,
        particleDrag: 0.009,
        emissionFrequency: 1,
        shouldLoop: false, // start again as soon as the animation is finished
        colors: const [
          Colors.green,
          Colors.blue,
          Colors.pink,
          Colors.orange,
          Colors.purple,
          Colors.yellow,
          Colors.white
        ], // manually specify the colors to be used// define a custom shape/path.
      ),
    );
  }
}

class MangaPage extends StatefulWidget {
  const MangaPage({super.key});

  @override
  State<MangaPage> createState() => _MangaPageState();
}

class _MangaPageState extends State<MangaPage> {
  getW() {
    List<Widget> w = [];

    DataBase.s.chapters.forEach((element) {
      int num = int.parse(element.split(" ")[2]);

      w.add(Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(element),
          if (num <= DataBase.s.currentChapter)
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    foregroundColor: Colors.white),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PreStory(
                                storyName: element,
                              )));
                },
                child: Text("Open"))
          else
            InkWell(
                onTap: () {
                  showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (BuildContext context) {
                        return Dialog(
                            child: Container(
                          width: MediaQuery.of(context).size.width / 3,
                          height: MediaQuery.of(context).size.height / 3,
                          color: Colors.white,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Please Level up to continue"),
                                SizedBox(height: 20),
                                SizedBox(height: 20),
                                ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor:
                                            Color.fromARGB(200, 78, 79, 235)),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Icon(Icons.check)),
                              ]),
                        ));
                      });
                },
                child: ElevatedButton(onPressed: null, child: Text("Open")))
        ],
      ));

      w.add(Container(height: 10));
    });
    return w;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
      children: [
        Container(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center, children: getW())),
        Align(alignment: Alignment.center, child: Text("BG Art"))
      ],
    ));
  }
}

class NewMainPage extends StatefulWidget {
  const NewMainPage({super.key});
  @override
  State<NewMainPage> createState() => _NewMainPageState();
}

class _NewMainPageState extends State<NewMainPage> {
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey mainPage = GlobalKey();
  GlobalKey inventorypage = GlobalKey();
  GlobalKey mangapage = GlobalKey();
  GlobalKey levelMappage = GlobalKey();

  @override
  void initState() {
    super.initState();
    Timer(Duration.zero, () {
      setState(() {});
      if (!DataBase.p.isTourShown && DataBase.p.isProfileCreated) {
        initTargets();
        WidgetsBinding.instance.addPostFrameCallback(_layout);
      }
      setState(() {});
    });
  }

  initTargets() {
    targets.add(TargetFocus(
        identify: "PD",
        keyTarget: mainPage,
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
                      "Main page",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Click this to view the main page",
                          style: TextStyle(fontSize: 15, color: Colors.black)),
                    )
                  ],
                ),
              ))
        ]));

    targets.add(TargetFocus(
        identify: "Story page",
        keyTarget: mangapage,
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
                      "Story page",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Click this to view the story.",
                          style: TextStyle(fontSize: 15, color: Colors.black)),
                    )
                  ])))
        ],
        shape: ShapeLightFocus.Circle));

    targets.add(TargetFocus(
        identify: "",
        keyTarget: inventorypage,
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
                      "The Inventory Page",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Click this to view the Inventory.",
                          style: TextStyle(fontSize: 15, color: Colors.black)),
                    )
                  ],
                ),
              ))
        ]));
    targets.add(TargetFocus(
        identify: "",
        keyTarget: levelMappage,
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
                      "The Progress page",
                      style: TextStyle(fontSize: 20, color: Colors.black),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text("Click this to view your progress",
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
      alignSkip: Alignment.centerRight,
      onFinish: () {},
      onClickTarget: (target) {},
      onSkip: () {
        DataBase.p.isTourShown = true;
      },
    )..show(context: context);

    DataBase.p.isTourShown = true;
    DataBase.updateProfile();
  }

  int index = 1;
  var _body = [MangaPage(), MainPage(), InventoryPage(), ShowAllQuestsPage()];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
            body: _body[index],
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.shifting,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.menu_book,
                    key: mangapage,
                  ),
                  label: "Story",
                  backgroundColor: Color.fromARGB(255, 78, 79, 235),
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.home, key: mainPage),
                  label: "Home",
                  backgroundColor: Color.fromARGB(255, 78, 79, 235),
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.shield,
                    key: inventorypage,
                  ),
                  label: "Inventory",
                  backgroundColor: Color.fromARGB(255, 78, 79, 235),
                ),
                BottomNavigationBarItem(
                  icon: Icon(
                    Icons.stairs_rounded,
                    key: levelMappage,
                  ),
                  label: "Progress",
                  backgroundColor: Color.fromARGB(255, 78, 79, 235),
                ),
              ],
              currentIndex: index,
              onTap: (value) {
                setState(() {
                  index = value;
                });
              },
              unselectedItemColor: Colors.white54,
              selectedItemColor: Colors.white,
            )));
  }
}
