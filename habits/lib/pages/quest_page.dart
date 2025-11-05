import 'dart:async';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/d.dart';
import 'package:habits/Utilities/task.dart';
import 'package:habits/database.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'quest_status.dart';
import '../Utilities/quest.dart';
//import all the necessary packages to use them in the app.

//A class that returns a page with details of the current Quest of the user.   Functionality needs improvement.
class QuestPage extends StatefulWidget {
  const QuestPage({super.key, required this.q, required this.pastOrPresent});
  final Quest q;
  final bool pastOrPresent;
  @override
  State<QuestPage> createState() => _QuestPageState();
}

class _QuestPageState extends State<QuestPage> {
  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey quest = GlobalKey();

  @override
  initState() {
    super.initState();
    widget.q.checkCompletion();
    if (!DataBase.p.q.tour && widget.q.questCompletionStatus) {
      Timer(Duration(seconds: 2), () {
        initTargets();
        WidgetsBinding.instance.addPostFrameCallback(_layout);
      });
    }
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.RRect,
        identify: "PD",
        keyTarget: quest,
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
                  "Quest",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Text(
                    "Never forget to Complete the Quest. Else it will be marked as incomplete!!!",
                    style: TextStyle(fontSize: 15, color: Colors.black),
                    textAlign: TextAlign.center,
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
        targets: targets,
        textSkip: "Skip",
        onFinish: () {
          DataBase.p.q.tour = true;
        },
        onClickTarget: (target) {})
      ..show(context: context);
  }

  @override
  dispose() {
    super.dispose();
    DataBase.updateProfile();
  }

  late bool b = true;
  late String text = DataBase.p.q.getQuestCompletionStatus()
      ? "Mark as complete"
      : "Complete the tasks"; //To change text of button based on tasks completion status.

//////////////////        This function returns the widgets to be displayed in the page/popup.

  addWidgets() {
    List<Widget> l = [];

    if (DataBase.p.isTodaysQuestComplete) {
      List<dynamic> tl = DataBase.p.q.getTaskList();
      for (Task t in tl) {
        l.add(Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                  child: Container(
                      height: 70,
                      width: 70,
                      child: IconButton(
                          onPressed: () {
                            showDialog(
                                barrierDismissible: false,
                                context: context,
                                builder: (BuildContext context) {
                                  return Dialog(
                                      child: Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              3,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height /
                                              3,
                                          color: Colors.white,
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Center(
                                                  child: Text(
                                                      "Workout Name : ${t.name}"),
                                                ),
                                                Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                    .size
                                                                    .width /
                                                                3 +
                                                            50,
                                                    height:
                                                        MediaQuery.of(context)
                                                                    .size
                                                                    .width /
                                                                3 +
                                                            50,
                                                    child: Center(
                                                        child: Image(
                                                            image: t.image))),
                                                Center(
                                                  child: Text(
                                                      "Target : ${t.target}"),
                                                ),
                                                ElevatedButton(
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Color.fromARGB(
                                                              200, 78, 79, 235),
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                    child: Icon(Icons.check))
                                              ])));
                                });
                          },
                          icon: Image(image: t.image, fit: BoxFit.contain)))),
              Container(width: 20),
              Center(
                  child: Container(
                      width: 150,
                      child: AutoSizeText(
                        "${t.name}",
                        style: TextStyle(color: Colors.black),
                        maxLines: 2,
                      )))
            ]));
        l.add(Container(height: 5));
      }
    } else {
      List<dynamic> tl = DataBase.p.q.getTaskList();
      for (Task t in tl) {
        l.add(Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          Container(
              width: 65,
              height: 65,
              child: IconButton(
                  onPressed: () {
                    showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                              child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Container(
                                width:
                                    MediaQuery.of(context).size.width * 9 / 16,
                                height:
                                    MediaQuery.of(context).size.height * 9 / 16,
                                color: Colors.white,
                                child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            5, 15, 5, 15),
                                        child: Center(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text("Workout Name : "),
                                              Container(
                                                width: MediaQuery.of(context)
                                                            .size
                                                            .width /
                                                        3 -
                                                    10,
                                                child: AutoSizeText(t.name,
                                                    maxLines: 2),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                          width: MediaQuery.of(
                                                          context)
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
                                              child: Image(image: t.image))),
                                      Center(
                                          child: Text(
                                              "Equipment : ${t.equipment}")),
                                      Center(
                                          child: Text("Target : ${t.target}")),
                                      Center(
                                          child: Text(t.exIsDurationOrReps
                                              ? "Duration : ${t.durationOrReps.toString()} s"
                                              : "Reps : ${t.durationOrReps.toString()}")),
                                      ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color.fromARGB(
                                                200, 78, 79, 235),
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Icon(Icons.check))
                                    ])),
                          ));
                        });
                  },
                  icon: Image(
                    image: t.image,
                    fit: BoxFit.contain,
                  ))),
          Center(
              child: Container(
                  width: 120,
                  height: 70,
                  child: ListTile(
                      title: AutoSizeText(t.name,
                          style: TextStyle(color: Colors.black), maxLines: 2),
                      subtitle: AutoSizeText(
                          t.exIsDurationOrReps
                              ? "Duration : ${t.durationOrReps.toString()} s"
                              : "Reps : ${t.durationOrReps.toString()}",
                          maxLines: 2)))),
          Container(
              height: 40,
              child: Visibility(
                  visible: !t.taskCompletionStatus,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: CircleBorder(),
                          side: BorderSide(
                              color: Color.fromARGB(200, 78, 79, 235),
                              width: 2)),
                      onPressed: () {
                        t.setTaskCompletionStatus(true);
                        DataBase.p.q.checkCompletion();
                        if (DataBase.p.q.getQuestCompletionStatus()) {
                          text = "Complete the Quest";
                        } else {
                          DataBase.p.q.setQuestCompletionStatus(false);
                          text = "Complete the tasks.";
                        }
                        setState(() {});
                      },
                      child: Icon(
                        Icons.check,
                        color: Color.fromARGB(200, 78, 79, 235),
                      ))))
        ]));
        l.add(Container(height: 10));
      }
    }

    WidgetsFlutterBinding.ensureInitialized();
    return l;
  }

  getw() {
    List<Widget> w = [];
    w.add(Text("Workouts: ${widget.q.date}"));
    widget.q.taskList.forEach((e) {
      w.add(Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
                child: Container(
                    height: 70,
                    width: 70,
                    child: IconButton(
                        onPressed: () {
                          showDialog(
                              barrierDismissible: false,
                              context: context,
                              builder: (BuildContext context) {
                                return Dialog(
                                    child: Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                3,
                                        height:
                                            MediaQuery.of(context).size.height /
                                                3,
                                        color: Colors.white,
                                        child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Center(
                                                child: Text(
                                                    "Workout Name : ${e.name}"),
                                              ),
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
                                                    child:
                                                        Image(image: e.image)),
                                              ),
                                              Center(
                                                child: Text(
                                                    "Target : ${e.target}"),
                                              ),
                                              ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Color.fromARGB(
                                                            200, 78, 79, 235),
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Icon(Icons.check))
                                            ])));
                              });
                        },
                        icon: Image(image: e.image, fit: BoxFit.contain)))),
            Container(width: 20),
            Center(
                child: Container(
                    width: 150,
                    child: AutoSizeText(
                      "${e.name}",
                      style: TextStyle(color: Colors.black),
                      maxLines: 2,
                    )))
          ]));
    });

    w.add(Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("Completion Status : "),
          Container(
            width: 20,
          ),
          Center(
              child: Container(
                  width: 100,
                  child: Text(widget.q.questCompletionStatus == true
                      ? "Completed"
                      : "Incomplete")))
        ]));
    return w;
  }

/////////////////////// This is the build method of the class.

  @override
  Widget build(BuildContext context) {
    setState(() {
      b = !DataBase.p
          .isTodaysQuestComplete; //To make the button invisible after clicking once therefore preventing user from getting points more than once in a day.
    });
    if (widget.pastOrPresent)
      return ListView(
        shrinkWrap: true,
        children: [
          Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: getw()),
        ],
      );
    else if (DataBase.p.isTodaysQuestComplete)
      return ListView(shrinkWrap: true, children: [
        Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: DataBase.p.q.taskList.isNotEmpty,
                child: Column(
                    children:
                        addWidgets()), ///////////////// The taskList even if it is completed/not, it is displayed in this column.
              ),
              Align(alignment: Alignment.center, child: PartyPage()),
              Container(height: 10),
              Container(
                  width: MediaQuery.of(context).size.width * 5 / 8,
                  child: Center(
                      child: Text(
                          "You have successfully completed Today's Quest!!!🥳",
                          style: TextStyle(
                              color: Colors
                                  .black))) /////////////// Once the user completes the quest, this text is shown.
                  ),
            ])
      ]);
    else
      return ListView(shrinkWrap: true, children: [
        Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Visibility(
                visible: DataBase.p.q.taskList.isNotEmpty,
                child: Column(
                    children:
                        addWidgets()), ///////////////// The taskList even if it is completed/not, it is displayed in this column.
              ),
              Container(height: 50),
              Visibility(
                  visible: b,
                  child: DataBase.p.q.getQuestCompletionStatus()
                      ? ElevatedButton(
                          key: quest,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Color.fromARGB(200, 78, 79, 235),
                              foregroundColor: Colors.white),
                          onPressed: () {
                            DataBase.p.isTodaysQuestComplete = true;
                            DataBase.p.level.addPoint(500);
                            DataBase.p.updateStreak();
                            DataBase.addQuestDataToAllQuestData(DataBase.p.q);
                            Navigator.pop(context);
                            //To visit the QuestStatus page to view results.
                            DataBase.updateProfile();
                            showDialog(
                                barrierDismissible: false,
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                      contentPadding: EdgeInsets.all(0),
                                      backgroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              30.0)), //this right here
                                      titlePadding: EdgeInsets.all(0),
                                      content: Container(
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              3 /
                                              4,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          margin: EdgeInsets.fromLTRB(
                                              15, 0, 15, 20),
                                          child: Align(
                                              alignment: Alignment.center,
                                              child:
                                                  QuestStatus(status: true))));
                                });
                          },
                          child: Text(text))
                      : Visibility(
                          visible: DataBase.p.q.taskList.isNotEmpty,
                          child: Container(
                              width: MediaQuery.of(context).size.width / 2,
                              child: Center(
                                child: AutoSizeText(
                                  text,
                                ),
                              )),
                        )), /////////////////////////         To show the text / Button based on the completion of quest.
              Visibility(
                  visible: DataBase.p.q.taskList.isEmpty ? true : false,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Add a few tasks"),
                        IconButton(
                            onPressed: () {
                              DataBase.updateProfile();
                              Navigator.pop(context);
                              showDialog(
                                  barrierDismissible: false,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return D(s: "Create Task", a: true);
                                  });
                              setState(() {});
                            },
                            icon: const Icon(Icons.add))
                      ])) //////////////////// This is shown if the TaskList is empty. To redirect the user to add a few tasks.
            ])
      ]);
  }
}
