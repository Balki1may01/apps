// ignore_for_file: await_only_futures

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:habits/Utilities/task.dart';
import 'package:habits/database.dart';
import '../Utilities/d.dart';
import '../Utilities/input_widget.dart';

//Ignore this fils.
//A class that returns a page with ability to add tasks to the quest. This is done initially when the user needs to add tasks of his own.

//Pusihing it to next update

class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});
  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  List<Task> tl = [];
  bool? b;
  @override
  initState() {
    tl = DataBase.p.q.taskList;
    super.initState();
    tl = DataBase.p.q.taskList;

    //////////////             Need to come up with a way to generate quest with image url.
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
    Navigator.pop(context);
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  getW() {
    return tl.map((e) {
      return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              child: IconButton(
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
                                              child: Image.network(e.imgURL)),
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
                  icon: Image.network(
                    e.imgURL,
                    fit: BoxFit.contain,
                  )),
            ),
            Center(
                child: Container(
                    width: 150,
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
  Widget build(BuildContext context) => FutureBuilder(
      future: fetchData(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          return ListView(shrinkWrap: true, children: [
            Align(
                alignment: Alignment.center,
                child: SizedBox(
                    width: 700,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Center(
                                    child: Text(
                                  "These are the tasks Assigned to you Today. Do you accept it or wish to shuffle?",
                                  style: TextStyle(color: Colors.black),
                                )),
                                Container(height: 20),
                                Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: getW()),
                                Container(height: 20),
                                Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        child: ElevatedButton(
                                            onPressed: addRow,
                                            child: Text("Re-Generate Tasks")),
                                      ),
                                      Padding(padding: EdgeInsets.all(5)),
                                      Visibility(
                                          visible: tl.isNotEmpty,
                                          child: Container(
                                            child: ElevatedButton(
                                                onPressed: addData,
                                                child: Text("Begin the Quest")),
                                          )),
                                    ]),
                              ])
                        ])))
          ]);
        } else {
          return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [CircularProgressIndicator()]);
        }
      });
}

////This class is used to fetch the activity level details of the user.
class TaskCreation extends StatefulWidget {
  const TaskCreation({super.key});

  @override
  State<TaskCreation> createState() => _TaskCreationState();
}

class _TaskCreationState extends State<TaskCreation> {
  bool activity = false,
      pushupCount = false,
      plankDuration = false,
      frequency = false;
///////////////////         These are flags that can be used to prevent user from filling dummy values or prevent empty form to be submitted.

  @override
  dispose() {
    super.dispose();
    if (DataBase.p.isProfileCreated) DataBase.updateProfile();
  }

  ////////////////// this flag is used to make the close button visible based on the isProfileCreated flag.
  bool v = false;

  //////////////////        This function returns the widgets to be displayed in the page/popup.
  getData() {
    List<Widget> l = [];
    l.add(GetData(
      prompt: "Activity",
      change: DataBase.p.setActivity,
      hint: "",
      type: "Dropdown",
      ans: DataBase.p.activity,
      w: 100,
    ));

    l.add(GetData(
      prompt: "How many pushups can you do?",
      change: DataBase.p.setPushUpCount,
      hint: "",
      type: "Dropdown",
      ans: DataBase.p.pushUpCount,
      w: 100,
    ));
    l.add(GetData(
      prompt: "How many seconds can you hold in the high plank position?",
      change: DataBase.p.setPlankDuration,
      hint: "Time in s",
      type: "number",
      ans: DataBase.p.plankDuration,
      w: 150,
    ));

    l.add(Container(height: 20));
    l.add(Container(
        width: MediaQuery.of(context).size.width * 6 / 8,
        child: Padding(
            padding: EdgeInsets.all(10),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                      width: MediaQuery.of(context).size.width / 4 - 10,
                      child: Text(
                          "Whcih time would you like to be reminded of the quest?",
                          style: TextStyle(color: Colors.black))),
                  TimeInput(
                    t: DataBase.p.reminder,
                    fun: DataBase.p.setReminder,
                  )
                ]))));
    l.add(Container(height: 20));
    l.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
          width: MediaQuery.of(context).size.width / 2,
          child: const Text(
              "Based on your inputs, A Quest will be generated, Which you will have to do on the frequency you have set.",
              style: TextStyle(color: Colors.black)))
    ]));

    l.add(Padding(padding: EdgeInsets.all(10)));
    l.add(Center(
      child: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
                barrierDismissible: false,
                context: context,
                builder: (BuildContext context) {
                  return D(s: "Create Task", a: true);
                });
          },
          child: Text("Generate tasks")),
    ));

    return l;
  }

////////////////// The build method of the class.
  @override
  Widget build(BuildContext context) {
    return ListView(shrinkWrap: true, children: [
      Align(
          alignment: Alignment.center,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: getData()))
    ]);
  }
}
