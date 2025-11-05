// import 'package:habits/pages/main_page.dart';
// import 'package:habits/test.dart';
import 'Utilities/d.dart';

import 'package:intl/intl.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:habits/database.dart';
import 'package:habits/pages/create_task.dart';
import 'package:habits/pages/profile_page.dart';
// import 'package:habits/pages/quest_page.dart';
// import 'package:habits/pages/quest_status.dart';
import 'package:habits/pages/sign_in.dart';
import 'package:habits/pages/story_page.dart';
import 'Utilities/profile.dart';
import 'firebase_options.dart';
import 'package:internet_popup/internet_popup.dart';
//import all the necessary packages to use them in the app.

Future<void> main() async {
  //This is where the process of building the app begins.
  WidgetsFlutterBinding
      .ensureInitialized(); //This function is used to ensure whether all the widgets that are required to be used are already rendered.
  // Admob.initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SharedPreferences prefs = await SharedPreferences.getInstance();

  DataBase.getAllChapters();

  await DataBase.getProfile();
  runApp(MyApp(
      prefs: prefs)); //This is the function that creates the required app.
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? a, b, c;

  /////////////// The futureBuilder method. which is used to get the profile from rdb if user already signed-in.
  Future<bool?> fetchData() async {
    // SharedPreferences sp = await SharedPreferences.getInstance();

    await DataBase
        .getAllQuest(); /*
    DataBase.p.allQuestData = DataBase.p.allQuestData;
    DataBase.p.currentDate =
        // DateFormat('dd-MM-yyyy').format(DateTime(2023, 8, 12));
        DateFormat('dd-MM-yyyy').format(DateTime.now());
    DataBase.p.q.date = DataBase.p.currentDate;
    */

    print(DateFormat('dd-MM-yyyy').format(DateTime.now()) !=
        DataBase.p.currentDate);
    if (DateFormat('dd-MM-yyyy').format(DateTime.now()) !=
        // if (DateFormat('dd-MM-yyyy').format(DateTime(2023, 8, 12)) !=
        DataBase.p.currentDate) {
      await DataBase.resetUserQuest().then((value) async {
        await DataBase.getProfile().then((value) {
          DataBase.getQuest().then((value) {});

          DataBase.getAllQuest().then((value) {
            DataBase.p.allQuestData = value;
          });
          a = true;
          DataBase.updateProfile();
          setState(() {});
        });
      });
    } else {
      await DataBase.getProfile().then((value) {
        DataBase.getQuest().then((value) {});
        a = true;
      });
    }
    DataBase.pushNotifications();

    return a;
  }

///////////////// The build method of the class. along with CircularProgressIndicator.
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: fetchData(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData) {
          return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(brightness: Brightness.dark),
              home: AppMainPage());
        } else {
          return MaterialApp(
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
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 130.0),
                    child: Align(
                        alignment: Alignment.bottomCenter,
                        child: CircularProgressIndicator()),
                  )
                ]),
              ));
        }
      });
}

//A stateful Widget to form the base of the app.
class AppMainPage extends StatefulWidget {
  const AppMainPage({super.key});

  @override
  State<AppMainPage> createState() => _AppMainPageState();
}

class _AppMainPageState extends State<AppMainPage> {
  late Profile p = DataBase.p;
//Whenever a widget is rendered, all the contents inside the initState function are executed first.

//the build method returns a widget that gets rendered in the app. it should not be null.

  @override
  initState() {
    super.initState();
    InternetPopup().initialize(context: context);
  }

  @override
  dispose() {
    super.dispose();
    DataBase.updateProfile();
  }

  Future<bool> showExitPopup(context) async {
    return (await showDialog(
            context: context,
            builder: (context) => AlertDialog(
                    title: Text('Are you sure?'),
                    content: Text('Do you want to exit the App'),
                    actions: <Widget>[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () => Navigator.of(context).pop(true),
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

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => showExitPopup(context),
      child: MaterialApp(

          //MaterialApp is the basic plane of widget that can be used to have a child widget as anything. It is present in almost all of the widget's parent.
          debugShowCheckedModeBanner: false,
          //There will be a debug banner when this is set to true.
          theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
          //Theme of the MaterialApp is set here.
          initialRoute: p.user == "Empty"
              ? '/SignIn'
              : p.showStory
                  ? '/PreStoryPage'
                  : '/',
          routes: {
            // '/': (context) => MainPage(), // To test page wise uncomment this
            // '/': (context) => Test(), //To test popup uncomment this line
            '/': (context) => NewMainPage(),
            /*'/': (context) => MaterialApp(
                debugShowCheckedModeBanner: false,
                home: Scaffold(body: LogTextPage())),*/
            // '/MainPage': (context) => MainPage(),
            // '/': (context) => Scaffold(body: ProfilePage()),
            ';/CreateTaskPage': (context) => CreateTaskPage(),
            '/EditProfilePage': (context) => MaterialApp(
                debugShowCheckedModeBanner: false,
                home: Scaffold(body: EditProfilePage())),
            '/PreStoryPage': (context) => PreStory(storyName: 'Chapter : 1'),
            '/SignIn': (context) => SignInPage()
          }),
    );
    //home: SaveProfile(profile: p));
    // home: QuestStatus());
    //The home of MaterialApp must be any widget that is rendered upon it. It can be a page or a container or anything.
  }
}
