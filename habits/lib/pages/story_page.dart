// ignore_for_file: unnecessary_statements

import 'package:flutter/material.dart';
import 'package:habits/database.dart';

//import all the necessary packages to use them in the app.

//A class that returns a page with manga story.
class StoryPage extends StatefulWidget {
  const StoryPage(
      {super.key,
      required this.url,
      required this.max,
      required this.curr,
      required this.available});
  final String url;
  final int max, curr;
  final bool available;
  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  late bool showButton =
      false; //To show the button after some time.    Functionality needs improvement.

  @override
  dispose() {
    super.dispose();
    if (DataBase.p.isProfileCreated) DataBase.updateProfile();
  }

////////// This is the build method of the class.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(children: [
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: widget.available
            ? Center(
                child: Container(
                  height: MediaQuery.of(context).size.height - 50,
                  child: Image.network(
                    widget.url,
                    fit: BoxFit.fill,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return Stack(children: [
                          Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [child]),
                        ]);
                      }
                      return Center(child: CircularProgressIndicator());
                    },
                    width: MediaQuery.of(context).size.width - 10,
                    height: MediaQuery.of(context).size.height - 100,
                  ),
                ),
              )
            : Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 3 / 4,
                  child: Text(
                      "Thank you for your patience. We will upload this chapter shortly......"),
                ),
              ),
      ),
      Positioned(
          bottom: 0,
          right: 0,
          child: Visibility(
              visible: widget.curr != widget.max - 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(200, 78, 79, 235),
                        foregroundColor: Colors.white),
                    onPressed: () {
                      setState(() {
                        DataBase.p.showStory = false;
                      });
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/', (route) => false);
                    },
                    child: Text("Skip")),
              )))
    ]));
  }
}

//A class that returns a page with buttons to proceed to show the story.
class PreStory extends StatefulWidget {
  const PreStory({super.key, required this.storyName});
  final String storyName;
  @override
  State<PreStory> createState() => PreStoryState();
}

class PreStoryState extends State<PreStory> {
  late bool ss = DataBase.p
      .showStory; //To check whether to show the story or directly push it to main page.
  late String t = "Begin the journey"; //To change text based on ss.

  @override
  void initState() {
    super.initState();
    if (!DataBase.p.isProfileCreated) DataBase.p.showStory = true;
  }

  @override
  dispose() {
    super.dispose();
    if (DataBase.p.isProfileCreated) DataBase.updateProfile();
  }

////////////// This function is called onsubmit. Story page is displayed.
  pushStory() {
    Navigator.pop(context);
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => Story(storyName: widget.storyName)));
  }

/////////// This is the build method of the class.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
            body: Stack(children: [
          Container(
              child: Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                Text("BG art", style: TextStyle(color: Colors.black))
              ]))),
          Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 100.0),
              child: Align(
                  alignment: Alignment.bottomCenter,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Color.fromARGB(200, 78, 79, 235)),
                    //Button to push next pages.
                    onPressed: pushStory,
                    child: Text(ss
                        ? t
                        : "Begin ${widget.storyName}"), /////////// Begin the journey Button to proceed to story page
                  )))
        ])));
  }
}

class Story extends StatefulWidget {
  const Story({super.key, required this.storyName});
  final String storyName;
  @override
  State<Story> createState() => _StoryState();
}

class _StoryState extends State<Story> {
  int index = 0;
  static List<String>? d = [];
  static var pages = [];

  @override
  void initState() {
    super.initState();

    d = DataBase.s.eachChapterImages[widget.storyName];
    if (d == null) {
      pages = [StoryPage(curr: 0, max: 1, url: "", available: false)];
    } else {
      pages = d!
          .map((e) => StoryPage(
                url: e,
                max: d!.length,
                curr: d!.indexOf(e),
                available: true,
              ))
          .toList();
    }
  }

  Container bottomBar(BuildContext context) {
    return Container(
      height: 60,
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: (index != pages.length - 1)
              ? [
                  FloatingActionButton(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    heroTag: 0,
                    onPressed: () {
                      if (index == 0)
                        null;
                      else
                        setState(() {
                          index -= 1;
                        });
                    },
                    child: Icon(Icons.arrow_back_ios_rounded),
                  ),
                  Text("${index + 1} / ${pages.length} "),
                  FloatingActionButton(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    heroTag: 1,
                    onPressed: () {
                      if (index == pages.length - 1)
                        null;
                      else
                        setState(() {
                          index += 1;
                        });
                    },
                    child: Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ]
              : [
                  FloatingActionButton(
                    backgroundColor: Color.fromARGB(200, 78, 79, 235),
                    heroTag: 0,
                    onPressed: () {
                      if (index == 0)
                        null;
                      else
                        setState(() {
                          index -= 1;
                        });
                    },
                    child: Icon(Icons.arrow_back_ios_rounded),
                  ),
                  Text("${index + 1} / ${pages.length} "),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Color.fromARGB(200, 78, 79, 235)),
                    onPressed: () {
                      setState(() {
                        DataBase.p.showStory = false;
                      });
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/', (route) => false);
                    },
                    child: Text("Continue"),
                  ),
                ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: bottomBar(context),
    );
  }
}

class StoryLogic {
  Map<String, List<String>> eachChapterImages = Map();

  Set<String> chapters = Set();
  late int currentChapter = 0;
  StoryLogic() {
    DataBase.getAllChapters().then((value) {
      increaseCurrentChapter();
    });
  }

  void increaseCurrentChapter() {
    if (DataBase.p.level.currLevel % 10 == 0)
      currentChapter += 1;
    else if (DataBase.p.level.currLevel == 0) currentChapter = 1;
  }
}
