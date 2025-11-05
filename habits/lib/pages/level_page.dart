import 'package:flutter/material.dart';
import '../database.dart';
//import all the necessary packages to use them in the app.

//A class that returns a page with details of the current level of the user.
class LevelPage extends StatefulWidget {
  const LevelPage({super.key});
  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> {
  late double data = 0; //To display it in CircularProgressIndicator.

  @override
  initState() {
    super.initState();
    setNewData();
  }

  @override
  dispose() {
    super.dispose();
    DataBase.updateProfile();
  }

  setNewData() {
    setState(() {
      data = DataBase.p.level.points / DataBase.p.level.currLevelMaxpoints;
    });
    DataBase.p.level.levelCleared();
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  addW() {
    List<Widget> w = [];
    w.add(Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Current Level : ", style: TextStyle(color: Colors.black)),
        Text(DataBase.p.level.currLevel.toString(),
            style: TextStyle(color: Colors.black)),
      ],
    )); /////////////       1st row displaying current level of the user.
    w.add(SizedBox(
      width: 100,
      height: 100,
      child: CircularProgressIndicator(
        strokeWidth: 10,
        value: data,
        color: Color.fromARGB(255, 78, 79, 235),
        backgroundColor: Color.fromARGB(120, 6, 143, 255),
      ),
    )); /////////////////      Progress indicator for current level of the user.
    w.add(Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Current points : ", style: TextStyle(color: Colors.black)),
        Text(DataBase.p.level.points.toString(),
            style: TextStyle(color: Colors.black)),
      ],
    )); /////////////////////////////     Row to display current points of the user.
    w.add(Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Container(
              width: MediaQuery.of(context).size.width * 3 / 7,
              child: Text("Points required to reach next level : ",
                  style: TextStyle(color: Colors.black))),
          Text(DataBase.p.level.currLevelMaxpoints.toString(),
              style: TextStyle(color: Colors.black))
        ])); ///////////////////////// Row to display the max Points in current level - Current points     of the user.
    w.add(Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Streak : ", style: TextStyle(color: Colors.black)),
        Text(DataBase.p.streak.toString(),
            style: TextStyle(color: Colors.black)),
      ],
    ));
/*
    w.add(ElevatedButton(
        onPressed: () {
          DataBase.p.level.addPoint(50);
          setNewData();
        },
        child: Text("Add 50 points")));
    w.add(ElevatedButton(
        onPressed: () {
          DataBase.p.level.addPoint(5);
          setNewData();
        },
        child: Text("Add 5 points")));
*/
    return w;
  }

//////////////////// The build method of the class.
  @override
  Widget build(BuildContext context) {
    return Align(
        alignment: Alignment.center,
        child: SizedBox(
            width: 500,
            height: MediaQuery.of(context).size.height * 3 / 4 - 100,
            child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: addW())));
  }
}
