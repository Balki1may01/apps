import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/d.dart';
import 'package:habits/database.dart';
import 'package:habits/pages/level_page.dart';
import '../Utilities/input_widget.dart';
//import all the necessary packages to use them in the app.

//A class that returns a page with details of the Profile of the user.
class ProfileAndLevelPages extends StatefulWidget {
  const ProfileAndLevelPages({super.key, required this.n});
  final int n;
  @override
  State<ProfileAndLevelPages> createState() => _ProfileAndLevelPagesState();
}

class _ProfileAndLevelPagesState extends State<ProfileAndLevelPages> {
  @override
  initState() {
    super.initState();
  }

  Future<bool> showExitPopup(context, String text) async {
    return (await showDialog(
            context: context,
            builder: (context) => AlertDialog(
                    title: Text('Are you sure?'),
                    content: Text(text),
                    actions: <Widget>[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () => {
                          if (text ==
                              'Do you want to Clear all data and Sign-out?')
                            DataBase.removeProfile(),
                          DataBase.signOut(context: context),
                          SystemChannels.platform
                              .invokeMethod('SystemNavigator.pop'),
                          Navigator.of(context).pop(true)
                        },
                        child: Text('Yes'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('No'),
                      )
                    ]))) ??
        false;
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  addWidgets() {
    List<Widget> w = [];

    w.add(Padding(padding: EdgeInsets.all(10)));
    w.add(Align(
        alignment: Alignment.center,
        child: SizedBox(
            width: 100,
            height: 100,
            child: CircleAvatar(
                backgroundColor: Color.fromARGB(200, 78, 79, 235),
                child: Text(DataBase.p.name[0],
                    style: TextStyle(color: Colors.white, fontSize: 20))))));
    w.add(const Padding(padding: EdgeInsets.all(10)));
    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color.fromARGB(200, 78, 79, 235),
        ),
        onPressed: () {
          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (BuildContext context) {
                return D(s: "Edit Profile", a: true);
              });
        },
        child: Text("Edit Details")));
    w.add(const Padding(padding: EdgeInsets.all(10)));
    w.add(ShowData(prompt: "Name", value: DataBase.p.name));
    w.add(ShowData(prompt: "Age", value: DataBase.p.age.toString()));
    w.add(ShowData(prompt: "Sex", value: DataBase.p.sex));
    w.add(ShowData(prompt: "Date of Birth", value: DataBase.p.getDob()));
    w.add(ShowData(prompt: "Weight", value: DataBase.p.weight));
    w.add(ShowData(prompt: "Height", value: DataBase.p.height));
    w.add(ShowData(prompt: "BMI", value: DataBase.p.bmi.toString()));
    w.add(ShowData(prompt: "BMI Category", value: DataBase.p.bmiCategory));
    w.add(ShowData(prompt: "Reminder at", value: DataBase.p.reminderText));
    w.add(Container(height: 10));

    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        onPressed: () {
          showExitPopup(context, 'Do you want to Sign-out');
        },
        child: Text("Sign-out")));
    w.add(Container(height: 10));
    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        onPressed: () {
          showExitPopup(context, 'Do you want to Clear all data and Sign-out?');
        },
        child: Text("Delete User data")));
    w.add(Container(height: 10));
    return w;
  }

///////// The build methid of the class.
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        initialIndex: widget.n,
        child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
                forceMaterialTransparency: true,
                toolbarHeight: 0,
                automaticallyImplyLeading: false,
                bottom: TabBar(tabs: [
                  Tab(
                      icon: Icon(Icons.person, color: Colors.black),
                      child: Text("Profile Details",
                          style: TextStyle(color: Colors.black))),
                  Tab(
                      icon: Icon(Icons.man, color: Colors.black),
                      child: Text("Level Stats",
                          style: TextStyle(color: Colors.black))),
                ], indicatorColor: Colors.transparent)),
            body: TabBarView(children: [
              Align(
                alignment: Alignment.center,
                child: ListView(shrinkWrap: true, children: [
                  Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: addWidgets())
                ]),
              ),
              Align(
                  alignment: Alignment.center,
                  child: ListView(shrinkWrap: true, children: [LevelPage()]))
            ])));
  }
}

////////// This is a widget that is used to get the Name, age ....... details from the user.
///Planning  on moving it to page-wise form.
///As of now working fine.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  int age = 1;

  late bool b = false, name = false, ag = false, weight = false, height = false;

  /////////////// This function is called Onsubmit. Used to store user data into rdb.
  addData() {
    DataBase.updateProfile();
    Navigator.pop(context);
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  getData() {
    List<Widget> l = [];
    l.add(GetData(
      type: "Text",
      prompt: "Name",
      change: DataBase.p.setName,
      hint: "Enter your name",
      ans: DataBase.p.name,
      w: 150,
    ));
    l.add(GetData(
      prompt: "Sex",
      change: DataBase.p.setSex,
      hint: "",
      type: "Dropdown",
      ans: DataBase.p.sex,
      w: 150,
    ));
    l.add(Container(
        width: MediaQuery.of(context).size.width * 6 / 8,
        height: 50,
        child: Padding(
            padding: EdgeInsets.all(10),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("DOB", style: TextStyle(color: Colors.black)),
                  DateInput(
                    fun: DataBase.p.setDob,
                    ans: DataBase.p.dob,
                  )
                ]))));
    l.add(GetData(
      type: "number",
      prompt: "Weight",
      change: DataBase.p.setWeight,
      hint: "Weight in kgs",
      ans: DataBase.p.weight,
      w: 150,
    ));
    l.add(GetData(
      type: "number",
      prompt: "Height",
      change: DataBase.p.setHeight,
      hint: "Height in cms",
      ans: DataBase.p.height,
      w: 150,
    ));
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

    l.add(Container(height: 50));
    l.add(ElevatedButton(onPressed: addData, child: const Text("Submit data")));

    return l;
  }

//////// This is the build method of the class.
  @override
  Widget build(BuildContext context) {
    return ListView(shrinkWrap: true, children: [
      Container(
          height: MediaQuery.of(context).size.height * 6 / 8,
          width: MediaQuery.of(context).size.width,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: getData())),
    ]);
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<bool> showExitPopup(context, String text) async {
    return (await showDialog(
            context: context,
            builder: (context) => AlertDialog(
                    title: Text('Are you sure?'),
                    content: Text(text),
                    actions: <Widget>[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () => {
                          if (text ==
                              'Do you want to Clear all data and Sign-out?')
                            DataBase.removeProfile(),
                          DataBase.signOut(context: context),
                          SystemChannels.platform
                              .invokeMethod('SystemNavigator.pop'),
                          Navigator.of(context).pop(true)
                        },
                        child: Text('Yes'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('No'),
                      )
                    ]))) ??
        false;
  }

//////////////////        This function returns the widgets to be displayed in the page/popup.
  addWidgets() {
    List<Widget> w = [];
    w.add(Padding(padding: EdgeInsets.all(10)));
    w.add(Align(
        alignment: Alignment.center,
        child: SizedBox(
            width: 100,
            height: 100,
            child: CircleAvatar(
                backgroundColor: Color.fromARGB(200, 78, 79, 235),
                child: Text(DataBase.p.name[0].toUpperCase(),
                    style: TextStyle(color: Colors.white, fontSize: 20))))));
    w.add(const Padding(padding: EdgeInsets.all(10)));
    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Color.fromARGB(200, 78, 79, 235),
        ),
        onPressed: () {
          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (BuildContext context) {
                return D(s: "Edit Profile", a: true);
              }).then((value) {
            DataBase.p.calculateBMI();
            setState(() {});
          });
        },
        child: Text("Edit Details")));
    w.add(const Padding(padding: EdgeInsets.all(10)));
    w.add(ShowData(prompt: "Name", value: DataBase.p.name));
    w.add(ShowData(prompt: "Age", value: DataBase.p.age.toString()));
    w.add(ShowData(prompt: "Sex", value: DataBase.p.sex));
    w.add(ShowData(prompt: "Date of Birth", value: DataBase.p.getDob()));
    w.add(ShowData(prompt: "Weight", value: DataBase.p.weight));
    w.add(ShowData(prompt: "Height", value: DataBase.p.height));
    w.add(ShowData(prompt: "BMI", value: DataBase.p.bmi.toString()));
    w.add(ShowData(prompt: "BMI Category", value: DataBase.p.bmiCategory));
    w.add(ShowData(prompt: "Reminder at", value: DataBase.p.reminderText));
    w.add(Container(height: 10));
    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        onPressed: () {
          showExitPopup(context, 'Do you want to Sign-out');
        },
        child: Text("Sign-out")));
    w.add(Container(height: 10));
    w.add(ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        onPressed: () {
          showExitPopup(context, 'Do you want to Clear all data and Sign-out?');
        },
        child: Text("Delete User data")));
    w.add(Container(height: 10));
    return w;
  }

///////// The build methid of the class.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.transparent,
        body: Align(
          alignment: Alignment.center,
          child: ListView(shrinkWrap: true, children: [
            Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: addWidgets())
          ]),
        ));
  }
}
