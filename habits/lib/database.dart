import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:habits/pages/story_page.dart';
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/services.dart';
import 'Utilities/notification_service.dart';
import 'Utilities/quest.dart';
import 'Utilities/task.dart';
import 'Utilities/profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_storage/firebase_storage.dart' as Storage;
import 'package:cron/cron.dart' as Cron;

class DataBase {
  static User? userG;

  static Future<List<Task>> readTaskDataFromJson() async {
    List<Task> tl = [];
    final g = await rootBundle
        .loadString('assets/DATA/All_Body_Weight_Workouts.json');
    final data = jsonDecode(g);
    Map<String, Task> all = Map();

    for (int i = 0; i < data.length; i++) {
      Task t = Task.fromJsonNew(data[i]);

      all[t.id] = t;
    }

    p.q.taskList.forEach((element) {
      tl.add(all[element.id]!);
    });
    print(tl.length);
    return tl;
  }

  static StoryLogic s = StoryLogic();
  static DatabaseReference databaseReference = FirebaseDatabase.instance.ref();

  static Set<String> chapters = Set();

  static Future<void> getAllChapters() async {
    Storage.ListResult lr =
        await Storage.FirebaseStorage.instance.ref().child("Story").listAll();
    lr.prefixes.forEach((element) {
      chapters.add(element.name);
      s.chapters.add(element.name);
    });
    await getImageURLS();
  }

  static Future<void> getImageURLS() async {
    chapters.forEach((element) async {
      Storage.ListResult lr = await Storage.FirebaseStorage.instance
          .ref()
          .child("Story")
          .child(element)
          .listAll();
      List<String> images = [];
      if (lr.items.length != 0)
        lr.items.forEach((e) async {
          await e.getDownloadURL().then((value) {
            images.add(value);
            images.sort();
          });
          s.eachChapterImages[element] = images;
        });
    });
  }

  static final cron = new Cron.Cron();

  static resetUserQuest() async {
    print("Called Ho");
    print("Reset");

    p.q.checkCompletion();
    print(p.q.toString() + " \neafu");
    print(p.currentDate);
    if (p.q.questCompletionStatus) addQuestDataToAllQuestData(p.q);
    updateProfile();
    if (p.isStreakUpdated == false) p.updateStreak();
    DataBase.p.isYesterdaysQuestComplete = DataBase.p.isTodaysQuestComplete;

    p.isQuestStatusShown = false;
    p.isStreakUpdated = false;

    DataBase.p.currentDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    DataBase.p.q.date = DataBase.p.currentDate;
    resetQuest();

    getAllQuest();
    updateProfile();
  }

/////////   This function is used to send notification to the user.
  static Future<void> pushNotifications() async {
    print("Called No");
    NotificationServices notificationServices = NotificationServices();
    notificationServices.initialiseNotifications();
    /*int min = p.reminder.minute, hour = p.reminder.hour;
    cron.schedule(new Cron.Schedule.parse("$min $hour * * *"), () {
      DataBase.p.notification = true;
      DataBase.p.q.setTaskNames();
      DataBase.updateProfile();
      print("Hi from notofication");
      // minute* hour* dayOfMonth* month* dayOfWeek* * = Everytime.*/
    String a = "";
    p.isTodaysQuestComplete
        ? a = "Congratulations! You have completed Today's Quest"
        : DataBase.p.q.taskNames == ""
            ? a = "Add some tasks."
            : a = "Check out today's Quest:\n\n${DataBase.p.q.taskNames}";
    // notificationServices.sendNotification("Hello there.", a);

    notificationServices.scheduleNotification("Hello there.", a);
    // });
  }

/////////   This function is used to store the unique uid of the user into the rdb.
  static Future<String?> getUserUID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? a = prefs.getString("user") ?? null;
    p.user = a ?? "Empty";
    return a;
  }

//// This function is used to sign-In with google.
  static Future<User?> signInWithGoogle({required BuildContext context}) async {
    FirebaseAuth auth = FirebaseAuth.instance;
    User? user;

    if (kIsWeb) {
      GoogleAuthProvider authProvider = GoogleAuthProvider();

      try {
        final UserCredential userCredential =
            await auth.signInWithPopup(authProvider);

        user = userCredential.user;
      } catch (e) {
        // print(e);
      }
    } else {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      final GoogleSignInAccount? googleSignInAccount =
          await googleSignIn.signIn();

      if (googleSignInAccount != null) {
        final GoogleSignInAuthentication googleSignInAuthentication =
            await googleSignInAccount.authentication;

        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleSignInAuthentication.accessToken,
          idToken: googleSignInAuthentication.idToken,
        );

        try {
          final UserCredential userCredential =
              await auth.signInWithCredential(credential);

          user = userCredential.user;
          p.user = user?.uid ?? "Empty";
        } on FirebaseAuthException catch (e) {
          if (e.code == 'account-exists-with-different-credential') {
            // ...
          } else if (e.code == 'invalid-credential') {
            // ...
          }
        } catch (e) {
          // ...
        }
      }
    }

    return user;
  }

  static SnackBar customSnackBar({required String content}) {
    return SnackBar(
      backgroundColor: Colors.black,
      content: Text(
        content,
        style: TextStyle(color: Colors.redAccent, letterSpacing: 0.5),
      ),
    );
  }

//////////// This function is used to Sign-out of google acc.
  static Future<void> signOut({required BuildContext context}) async {
    final GoogleSignIn googleSignIn = GoogleSignIn();

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.remove("user");
      // DataBase.removeProfile();
      p.user = "";

      if (!kIsWeb) {
        await googleSignIn.signOut();
      }
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        customSnackBar(
          content: 'Error signing out. Try again.',
        ),
      );
    }
  }

  static Profile p = Profile();

///////////// This function is used to create a new profile and store it in rdb.
  static createProfile() async {
    databaseReference
        .child("ALL USERS")
        .child("${p.user}/Profile")
        .set(p.toJson());
    addQuest(p.q);
  }

/////////////// This function is used to retrieve Profile data from rdb.
  static Future<bool> getProfile() async {
    String s = (await getUserUID()) ?? "Empty";
    if (s != 'Empty') {
      DatabaseEvent once =
          await databaseReference.child("ALL USERS").child("$s/Profile").once();

      if (once.snapshot.value != null) {
        Map<String, dynamic> data =
            jsonDecode(jsonEncode(once.snapshot.value)) as Map<String, dynamic>;
        final value = data;
        p = p.fromJson(value);
        await getQuest();
        return true;
      }
    }
    return false;
  }

/////////////// This function is used to update te profile details in rdb.
  static updateProfile() async {
    databaseReference
        .child("ALL USERS")
        .child("${p.user}/Profile")
        .set(p.toJson());
    addQuest(p.q);
  }

/////////////// This function is used to remove the user data from rdb.
  static removeProfile() async {
    databaseReference.child("ALL USERS").child("${p.user}").remove();
  }

/////////////// This function is used to add All Quests of the user.

  static getAllQuest() async {
    DataSnapshot ds = await databaseReference
        .child("ALL USERS")
        .child("${p.user}/All Quests")
        .get();
    if (ds.value != null) {
      Map<String, dynamic> data = jsonDecode(jsonEncode(ds.value));
      data.forEach((key, value) async {
        p.allQuestData[key] = Quest.fromJson(value as Map<String, dynamic>);
      });
    }
    DataBase.p = p;
  }

  static addQuestDataToAllQuestData(Quest q) async {
    p.allQuestData[q.date] = q;
    databaseReference
        .child("ALL USERS")
        .child("${p.user}/All Quests")
        .child(q.date)
        .update(q.toJson());
  }

/////////////// This function is used to add the quest data inside the user path in rdb.
  static addQuest(Quest q) async {
    databaseReference
        .child("ALL USERS")
        .child("${p.user}/Quest")
        .set(q.toJson());
  }

/////////////// This function is used to retrieve the Quest data from rdb.
  static Future<bool> getQuest() async {
    DataSnapshot db = await databaseReference
        .child("ALL USERS")
        .child("${p.user}/Quest")
        .get();
    if (db.value != null) {
      Map<String, dynamic> d =
          jsonDecode(jsonEncode(db.value)) as Map<String, dynamic>;

      final value = d;
      p.q = Quest.fromJson(value);
      return true;
    }
    return false;
  }

  static updateQuestDetails(Quest q) {
    p.allQuestData[q.date] = q;
    addQuestDataToAllQuestData(q);
  }

/////////////// This function is used to reset quest based on the frequency of the user. Functionality needs update.
  static resetQuest() {
    p.q.taskList.forEach((element) {
      element.taskCompletionStatus = false;
    });
    p.isTodaysQuestComplete = false;
    p.q.checkCompletion();
    updateProfile();
  }

/////////////// This function is used to remove the quest data from the corresponding user in rdb.
  static removeQuest() async {
    databaseReference.child("ALL USERS").child("${p.user}/Quest").remove();
  }

/////////////// This function is used to retrieve the task data of the corresponding user. Functionality needs improvement.
  static Future<List<Task>> getTasks(String s) async {
    List<Task> tl = [];
    int n = 0;
    await databaseReference
        .child("ALL TASKS")
        .child(s)
        .child("length")
        .once()
        .then((value) {
      n = value.snapshot.value as int;
    });

    List<int> rand = [];
    while (rand.length < 5) {
      int num = (Random().nextInt(n));
      if (!rand.contains(num)) rand.add(num);
    }

    Task t;

    await databaseReference
        .child("ALL TASKS")
        .child(s)
        .once()
        .then((data) async {
      Map<String, dynamic> d =
          jsonDecode(jsonEncode(data.snapshot.value)) as Map<String, dynamic>;

      rand.forEach((i) async {
        Map<String, dynamic> td =
            d["Task ${i + 1}"]; //Task name must be dynamic but accessible
        t = Task.fromJsonNew(td);
        t = getAssetImageforTask(t);

        tl.add(t);
      });
    });
    return tl;
  }

/////////////// This function is used to set the number of tasks in a particular folder.
  static setNumber() async {
    int length = 0;
    databaseReference
        .child("ALL TASKS")
        .child("Intermediate_bodyweight")
        .once()
        .then((value) {
      length = value.snapshot.children.length;
      databaseReference
          .child("ALL TASKS")
          .child("Intermediate_bodyweight")
          .child("length")
          .set(length);
    });
  }

/////////////// This function is used to add the task data from json to the rdb. Can be used if needed.
  static setTaskData() async {
    final String response =
        await rootBundle.loadString('assets/DATA/Intermediate.json');
    final data = await json.decode(response);
    Task t = Task("", false, 0);
    List<Task> tl = [];
    for (int i = 0; i < data.length; i++) {
      t = Task.fromJson(data[i]);
      t = getAssetImageforTask(t);

      tl.add(t);

      databaseReference
          .child("ALL TASKS")
          .child("Intermediate_bodyweight")
          .child("Task ${i + 1}")
          .set(t.toJson());
    }
  }

/////////////// This function is used to remove the task data from rdb. Can be used if needed.
  static removeTaskData() {
    databaseReference.child("All Tasks").remove();
  }

/////////////// This function is used to retrieve tasks from ALL TASKS from rdb randomly to generate quest based on the user activity level.
  static Future<List<Task>> getTaskData() async {
    String q = "";
    switch (DataBase.p.activity) {
      case 'Highly active':
        q = "Advanced_bodyweight";
        break;
      case 'Active':
        q = 'Advanced_bodyweight';
        break;
      case 'Lightly active':
        q = 'Intermediate_bodyweight';
        break;
      case 'Sedentary':
        q = 'Beginner_bodyweight';
        break;
    }
    List<Task> tl = [];
    tl = await getTasks(q);

    ///////////////// Need to build a logic to generate quest based on activity level of the user.
    return tl;
  }
/*
/////////////// This function is used to retrieve the imageURL of the corresponding task.
  static Future<Task> setImageURLForTask(Task t) async {
    String s = await Storage.FirebaseStorage.instance
        .ref()
        .child("Gifs")
        .child("${t.id}.gif")
        .getDownloadURL();
    t.imgURL = s;
    return t;
  }
  */

  static Task getAssetImageforTask(Task t) {
    t.image = AssetImage('assets/GIFS/${t.id}.gif');
    return t;
  }

  static AssetImage getAssetImageForFragment(String s) {
    return AssetImage('assets/UI/Fragments/$s.png');
  }
}
