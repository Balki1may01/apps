//A class to store the level of the user
class Level {
  //To get, update the profile (user profile)
  late int points; //Current points of the user
  late List<String> levels =
      []; //A list to save level 1, level 2, etc. till 100.
  late List<int> levelPointsToBeReached =
      []; //A List to save the maximum points of the corresponding levels.
  late int currLevel = 0; //To save the current level of the user.
  late int currLevelMaxpoints =
      0; //To save the maximum points to be reached by the user for the current level.
  late bool levelCompleted = false; //To check if the level is cleared or not.

  Level() {
    // To initialise the levels and set all values.
    points = 0;
    int p = 5000;
    currLevelMaxpoints = p;
    for (int i = 0; i < 100; i++) {
      levels.add("Level $i"); //Add 100 levels in list.
      levelPointsToBeReached
          .add(p); //add maximum points to be reached for each level.
    }
  }

  //To check if the user has cleared the level. A popup can be added in future updates to celebrate level completion.
  void levelCleared() {
    if (points >= currLevelMaxpoints) {
      levelCompleted = true;
      points = points - currLevelMaxpoints;
      currLevel += 1;
      currLevelMaxpoints = levelPointsToBeReached[currLevel];
    }
    if (points <= 0) points = 0;
  }

  //Getters and setters of the important parameters of the object.

  Level getLevel() {
    return this;
  }

// A function to add the points earned by the user on completion of quests.
  void addPoint(int point) {
    points += point;
    levelCleared();
  }

  String returnData() {
    return '$points^$levels^$levelPointsToBeReached^$currLevel^$currLevelMaxpoints^$levelCompleted';
  }

  Level fromString(String s) {
    List<String> data = s.split("^");
    Level l = Level();
    l.points = int.parse(data[0]);

    String le = data[1].replaceAll('[', "");
    le = le.replaceAll("]", "");
    String lptr = data[2].replaceAll('[', "");
    lptr = lptr.replaceAll("]", "");
    List<String> d = le.split(",");

    List<String> dd = lptr.split(",");
    List<String> ln = [];
    d.forEach((element) {
      ln.add(element);
    });
    List<int> clmp = [];
    dd.forEach((element) {
      clmp.add(int.parse(element));
    });
    l.levels = ln;
    l.levelPointsToBeReached = clmp;
    l.currLevel = int.parse(data[3]);
    l.currLevelMaxpoints = int.parse(data[4]);
    l.levelCompleted = data[5] == "true" ? true : false;

    return l;
  }
}
