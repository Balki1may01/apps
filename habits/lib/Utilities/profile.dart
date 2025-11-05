// import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/quest.dart';
import 'package:intl/intl.dart';
import '../database.dart';
import 'forge.dart';
import 'level.dart';
////import all the necessary packages to use them in the app.

//A class to save user data.
class Profile {
  late bool showStory = true; //To show the manga story.
  //late User user;//To get UID. pusihing it to next update
  late bool isProfileCreated =
      false; //To make sure that the user is new or already using our app.
  late String name = ""; //To store Name of the user
  late Quest q =
      Quest(); //To store the current Quest Details of the user.      //Shall we delete it?

  late String questdata = "";
  late bool isTodaysQuestComplete =
      false; //To store the quest completion status of the current Quest.   Functionality needs improvement.
  late bool isYesterdaysQuestComplete = true;
  late bool isQuestStatusShown = false;
  late int streak = 0;
  late int age = -1; //To store Age of the user
  late String sex = "Prefer not to say"; //To Store Sex of the user
  late DateTime dob = DateTime.now(); //To store DOB of the user
  late String height = "";
  late String weight = ""; //To store height and weight of the user.
  //late String avatar = "";//To store location of the image stored for avatar.   pusihing it to next update
  late String levelData = "";
  late Level level =
      Level(); //To store the level data of the user.   Functionality needs improvement.
  late String user = "Empty";
  late String activity = "Sedentary";
  late String pushUpCount = "0-10";
  late String plankDuration = "";
  late TimeOfDay reminder = TimeOfDay(hour: 8, minute: 00);
  late double bmi = 0;
  late String bmiCategory = "Underweight";
  late String reminderText = reminder.hour.toString().padLeft(2, '0') +
      ":" +
      reminder.minute.toString().padLeft(2, '0');
  late bool reset = false;
  late bool notification = false;
  late bool isTourShown = false;
  late bool updateQuest = false;
  late bool isStreakUpdated = false;
  List<String> l = ["Prefer not to say", "Male", "Female"];
  List<String> listForPushupCount = <String>["0-10", "10-20", "20 and above"];
  late DateTime startDate = DateTime.now();
  List<String> listForActivity = <String>[
    'Sedentary',
    'Lightly active',
    'Active',
    'Highly active'
  ];
  late bool isQuestDataSaved = false;
  late String currentDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
  late Map<String, Quest> allQuestData = Map();

  late Inventory inventory = Inventory();

  //Constructor to create default profile.
  Profile() {
    isTourShown = false;
    isProfileCreated = false;
    levelData = level.returnData();
    isTodaysQuestComplete = false;
    calculateAge();

    inventory.armorCollection.add(Armor("Common"));
    inventory.armorCollection.add(Armor("Rare"));
    inventory.armorCollection.add(Armor("Epic"));
    inventory.armorCollection.add(Armor("Legendary"));
    inventory.armorCollection.add(Armor("Premium"));
  }

  //Getters and setters of the variables of the class.

  bool getShowStory() {
    return showStory;
  }

  void setShowStory(bool s) {
    showStory = s;
  }

  bool getIsProfileCreated() {
    return isProfileCreated;
  }

  void setIsProfileCreated(bool i) {
    isProfileCreated = i;
  }

  String getName() {
    return name;
  }

  void setName(String n) {
    name = n;
  }

  void setQuest(Quest que) {
    q = que;
    isTodaysQuestComplete = q.questCompletionStatus;
  }

  bool getIsTodaysQuestComplete() {
    return isTodaysQuestComplete;
  }

  void setIsTodaysQuestComplete(bool s) {
    isTodaysQuestComplete = s;
  }

  int getAge() {
    return age;
  }

  void setAge(int a) {
    age = a;
  }

  String getSex() {
    return sex;
  }

  void setSex(String s) {
    sex = s;
  }

  String getDob() {
    String formattedDate = DateFormat('dd-MM-yyyy').format(dob);

    return formattedDate;
  }

  void setDob(DateTime d) {
    dob = d;
    calculateAge();
  }

  String getHeight() {
    return height;
  }

  void setHeight(String h) {
    height = h;
  }

  String getWeight() {
    return weight;
  }

  void setWeight(String w) {
    weight = w;
  }

  Level getLevel() {
    return level;
  }

  void setLevel(Level l) {
    level = l;
    levelData = l.returnData();
  }

  void setActivity(String act) {
    this.activity = act;
  }

  String getActivity() {
    return activity;
  }

  void setPushUpCount(String c) {
    this.pushUpCount = c;
  }

  String getPushupCount() {
    return pushUpCount;
  }

  void setPlankDuration(String d) {
    this.plankDuration = d;
  }

  String getPlankDuration() {
    return plankDuration;
  }

  void setReminder(TimeOfDay rem) {
    int hour = rem.hour, min = rem.minute;
    reminder = rem;
    reminderText =
        hour.toString().padLeft(2, '0') + ":" + min.toString().padLeft(2, '0');
    DataBase.pushNotifications();
  }

  TimeOfDay getReminder() {
    return reminder;
  }

/*
  datatype funName(parameters){
    return 
  }
*/
  Map<String, dynamic> toJson() {
    Map<String, dynamic> m = Map();
    for (int i = 0; i < inventory.armorCollection.length; i++) {
      m["Armor ${i + 1}"] = inventory.armorCollection[i].toJson();
    }
    return {
      'showStory': showStory,
      'isProfileCreated': isProfileCreated,
      'isTodaysQuestComplete': isTodaysQuestComplete,
      'name': name,
      'age': age,
      'sex': sex,
      'dob': dob.toString(),
      'weight': weight,
      'height': height,
      'points': level.points,
      'currLevel': level.currLevel,
      'currLevelMaxpoints': level.currLevelMaxpoints,
      'levelCompleted': level.levelCompleted,
      'user': user,
      'plankDuration': plankDuration,
      'reminder': reminderText,
      'isYesterdaysQuestComplete': isYesterdaysQuestComplete,
      'isQuestStatusShown': isQuestStatusShown,
      'streak': streak,
      'isTourShown': isTourShown,
      'reset': reset,
      'isStreakUpdated': isStreakUpdated,
      'currentDate': currentDate,
      'BMI': bmi,
      'BMICategory': bmiCategory,
      'Inventory': m
    };
  }

  Profile fromJson(Map<String, dynamic> data) {
    Profile p = Profile();
    p.setShowStory(data['showStory']);
    p.setIsProfileCreated(data['isProfileCreated']);
    p.setIsTodaysQuestComplete(data['isTodaysQuestComplete']);
    p.setName(data['name']);
    p.setAge(data['age']);
    p.setSex(data['sex']);
    p.setDob(DateTime.parse(data['dob']));
    p.setWeight(data['weight']);
    p.setHeight(data['height']);
    p.user = data['user'];
    Level l = Level();
    l.points = data['points'];
    l.currLevel = data['currLevel'] as int;
    l.currLevelMaxpoints = data['currLevelMaxpoints'] as int;
    l.levelCompleted = data['levelCompleted'];
    p.level = l;
    p.reminder = TimeOfDay(
        hour: int.parse(data['reminder'].split(":")[0]),
        minute: int.parse(data['reminder'].split(":")[1]));

    p.plankDuration = data['plankDuration'];
    p.isYesterdaysQuestComplete = data['isYesterdaysQuestComplete'];
    p.isQuestStatusShown = data['isQuestStatusShown'];
    p.streak = data['streak'];
    p.isTourShown = data['isTourShown'];
    p.reset = data['reset'];
    p.isStreakUpdated = data['isStreakUpdated'];
    p.currentDate = data['currentDate'];
    p.bmi = data['BMI'];
    p.bmiCategory = data['BMICategory'];
    p.inventory = Inventory().fromJson(data['Inventory']);
    return p;
  }

  calculateAge() {
    DateTime currentDate = DateTime.now();
    int a = currentDate.year - dob.year;
    int month1 = currentDate.month;
    int month2 = dob.month;
    if (month2 > month1) {
      a--;
    } else if (month1 == month2) {
      int day1 = currentDate.day;
      int day2 = dob.day;
      if (day2 > day1) {
        a--;
      }
    }
    age = a;
  }

  void calculateBMI() {
    print("HI");
    num heightinmSquared = pow(int.parse(height) / 100, 2);
    print(heightinmSquared);
    double ans = int.parse(weight) / heightinmSquared;
    print(ans);
    ans = double.parse((ans).toStringAsFixed(2));
    bmi = ans;
    print(bmi);
    if (bmi < 18.5)
      bmiCategory = "Underweight";
    else if (bmi < 25 && bmi > 18.5)
      bmiCategory = "Normal";
    else if (bmi < 30 && bmi > 25)
      bmiCategory = "Overweight";
    else if (bmi < 35 && bmi > 30)
      bmiCategory = "Obese Type I";
    else if (bmi < 40 && bmi > 35)
      bmiCategory = "Obese Type II";
    else
      bmiCategory = "Obese Type III";
  }

  void updateStreak() {
    DataBase.p.q.checkCompletion();
    DataBase.p.streak = (DataBase.p.isYesterdaysQuestComplete ==
                    DataBase.p.isTodaysQuestComplete &&
                (DataBase.p.isTodaysQuestComplete == true)) ||
            (DataBase.p.isYesterdaysQuestComplete == false &&
                DataBase.p.isTodaysQuestComplete == true)
        ? DataBase.p.streak + 1
        : 0;
    DataBase.p.isStreakUpdated = true;
  }
}
