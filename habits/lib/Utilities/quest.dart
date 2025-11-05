import 'package:habits/Utilities/task.dart';
import '../database.dart';
//import all the necessary packages to use them in the app.

//A class to store the quest details of the user. A Quest is a list of tasks upon which when completed, the user is provided with points as reward.
class Quest {
  late String date = DataBase.p.currentDate;
  late DateTime D = DateTime.now();
  late bool questCompletionStatus = false; //to store completion status.
  late List<Task> taskList =
      []; //To store the list of tasks.   Functionality needs improvement.
  late int taskCount = 0; //Flag for checking completion status.
  late List completedtaskList =
      []; //To store the list of tasks that are completed.
  //late bool isTimeOver = false;//To check with the deadline.   pusihing it to next update
  //late TimeOfDay deadline = const TimeOfDay(hour: 0, minute: 0);//To store the deadline of the quest.   pusihing it to next update
  late String id =
      ""; //To store the date of quest in order to uniquely identify the quest
  late String taskNames = "";
  late int? len = 0;
  late bool tour = false;
  //To check if the quest is complete or not.
  void checkCompletion() {
    taskCount = 0;
    taskList.forEach((element) {
      if (element.taskCompletionStatus == true) taskCount += 1;
    });
    if (taskCount == taskList.length && taskList.length != 0) {
      setQuestCompletionStatus(true);
    } else {
      setQuestCompletionStatus(false);
    }
  }

//Constructor with required parameter, which is the id.
  //To update the taskList with the completed/incomplete tasks.
  //Getters and setters of the variables of the class.

  void setId(String i) {
    id = i;
  }

  String getId() {
    return id;
  }

  bool getQuestCompletionStatus() {
    return questCompletionStatus;
  }

  void setQuestCompletionStatus(bool s) {
    questCompletionStatus = s;
  }

  List getTaskList() {
    return taskList;
  }

  void setTaskList(List<Task> tl) {
    taskList = tl;
    taskCount = tl.length;
    len = tl.length;
    checkCompletion();
  }

  void setTaskNames() {
    String a = "";
    for (Task t in taskList) {
      a += t.name;
      a += '\n';
    }
    taskNames = a;
    len = taskList.length;
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> m = Map();
    for (int i = 0; i < taskList.length; i++) {
      m["Task ${(i + 1).toString()}"] = taskList[i].toJson();
    }
    setTaskNames();
    return {
      'date': date,
      'Date': D.toString(),
      'questCompletionStatus': questCompletionStatus,
      'len': len,
      'taskNames': taskNames,
      'Tasks': m
    };
  }

  static Quest fromJson(Map<String, dynamic> data) {
    Quest q = Quest();
    q.D = DateTime.parse(data['Date'] ?? DateTime.now().toString);
    q.date = data['date'];
    q.setQuestCompletionStatus(data['questCompletionStatus']);
    q.taskNames = data['taskNames'];
    q.len = data['len'];
    List<Task> a = [];
    Map<String, dynamic> tl = data['Tasks'];

    Task t;
    if (tl.isNotEmpty)
      tl.forEach((key, value) {
        t = Task.fromJson(value);
        t = DataBase.getAssetImageforTask(t);
        a.add(t);
      });
    q.setTaskList(a);

    return q;
  }

  @override
  String toString() {
    return 'len:$len date:$date status:$questCompletionStatus';
  }
}
