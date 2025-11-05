// ignore_for_file: sdk_version_since
// import 'package:admob_flutter/admob_flutter.dart';
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:habits/Utilities/d.dart';
import 'Utilities/forge.dart';
import 'Utilities/quest.dart';
import 'database.dart';
import 'pages/quest_page.dart';
// import 'dart:io' show Platform;

////////////////////////// This class is used for testing individual functionalities of the app without affecting the main pathway.
class Test extends StatefulWidget {
  const Test({super.key});

  @override
  State<Test> createState() => _TestState();
}

class _TestState extends State<Test> {
  @override
  initState() {
    super.initState();
  }

  getW() {
    List<Widget> l = [];

    l.add(ElevatedButton(
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (c) => ShowAllQuestsPage()));
        },
        child: Text("Level Map Page")));

    l.add(ElevatedButton(
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (c) => NewMainPage()));
        },
        child: Text("Open new Main page")));
    l.add(ElevatedButton(
        onPressed: () {
          TreasureChest tc = TreasureChest();
          List<String> tdata = tc.generateChest();
          List<Widget> s = [];
          Map<String, Color> c = Map();
          c.addAll({
            "Legendary": Colors.purpleAccent,
            "Premium": Colors.yellowAccent,
            "Epic": Colors.redAccent,
            "Rare": Colors.blueAccent,
            "Common": Colors.brown
          });

          tdata.forEach((e) {
            s.add(Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: c[e],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                      width: MediaQuery.of(context).size.width / 3 - 20,
                      child: Text("$e Armor Fragment")),
                  Container(
                    width: 50,
                    height: 50,
                    child: Image(
                      color: c[e],
                      image: DataBase.getAssetImageForFragment(e),
                      colorBlendMode: BlendMode.overlay,
                    ),
                  ),
                ],
              ),
            ));
            s.add(Container(height: 10));
          });

          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                    contentPadding: EdgeInsets.all(0),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30.0)), //this right here
                    titlePadding: EdgeInsets.all(0),
                    title: Container(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            DataBase.p.isProfileCreated
                                ? Visibility(
                                    visible: DataBase.p.isProfileCreated,
                                    child: CloseButton(
                                      color: Colors.black,
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                    ))
                                : Container(height: 50)
                          ]),
                    ),
                    content: Container(
                        height: MediaQuery.of(context).size.height * 3 / 4,
                        width: MediaQuery.of(context).size.width,
                        margin: EdgeInsets.fromLTRB(15, 0, 15, 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              "You have recieved these Fragments as a reward for completing today's Quest.",
                              textAlign: TextAlign.center,
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width - 150,
                              child: Align(
                                  alignment: Alignment.center,
                                  child:
                                      ListView(shrinkWrap: true, children: s)),
                            ),
                          ],
                        )));
              });

          tdata.forEach((a) {
            DataBase.p.inventory.armorCollection.forEach((e) {
              if (e.rank == a) e.fragments += 1;
            });
          });
          setState(() {});
        },
        child: Text("Treasure chest")));

    l.add(ElevatedButton(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (b) => TreasureChestAnimationPage()));
        },
        child: Text("Treasure chest page")));

    return l;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.light),
        home: Scaffold(
            body: Container(
                child: Align(
                    alignment: Alignment.center,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: getW())))));
  }
}

const String testDevice = 'YOUR_DEVICE_ID';
const int maxFailedLoadAttempts = 3;
/*
class AdsPage extends StatefulWidget {
  const AdsPage({super.key});

  @override
  State<AdsPage> createState() => _AdsPageState();
}

class _AdsPageState extends State<AdsPage> {
  GlobalKey<ScaffoldState> scaffoldState = GlobalKey();
  AdmobBannerSize? bannerSize;
  late AdmobInterstitial interstitialAd;
  late AdmobReward rewardAd;

  String? getBannerAdUnitId() {
    if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    }
    return null;
  }

  String? getInterstitialAdUnitId() {
    if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    } else if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    }
    return null;
  }

  String? getRewardBasedVideoAdUnitId() {
    if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    } else if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    }
    return null;
  }

  void handleEvent(
      AdmobAdEvent event, Map<String, dynamic>? args, String adType) {
    switch (event) {
      case AdmobAdEvent.loaded:
        showSnackBar('New Admob $adType Ad loaded!');
        break;
      case AdmobAdEvent.opened:
        showSnackBar('Admob $adType Ad opened!');
        break;
      case AdmobAdEvent.closed:
        showSnackBar('Admob $adType Ad closed!');
        break;
      case AdmobAdEvent.failedToLoad:
        showSnackBar('Admob $adType failed to load. :(');
        break;
      case AdmobAdEvent.rewarded:
        showDialog(
          context: scaffoldState.currentContext!,
          builder: (BuildContext context) {
            return WillPopScope(
              onWillPop: () async {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                return true;
              },
              child: AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('Reward callback fired. Thanks Andrew!'),
                    Text('Type: ${args!['type']}'),
                    Text('Amount: ${args['amount']}'),
                  ],
                ),
              ),
            );
          },
        );
        break;
      default:
    }
  }

  void showSnackBar(String content) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(content),
        duration: Duration(milliseconds: 1500),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    // You should execute `Admob.requestTrackingAuthorization()` here before showing any ad.

    bannerSize = AdmobBannerSize.BANNER;

    interstitialAd = AdmobInterstitial(
      adUnitId: getInterstitialAdUnitId()!,
      listener: (AdmobAdEvent event, Map<String, dynamic>? args) {
        if (event == AdmobAdEvent.closed) interstitialAd.load();
        handleEvent(event, args, 'Interstitial');
      },
    );

    rewardAd = AdmobReward(
      adUnitId: getRewardBasedVideoAdUnitId()!,
      listener: (AdmobAdEvent event, Map<String, dynamic>? args) {
        if (event == AdmobAdEvent.closed) rewardAd.load();
        handleEvent(event, args, 'Reward');
      },
    );

    interstitialAd.load();
    rewardAd.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Align(
          alignment: Alignment.center,
          child: Text("BG Art"),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [],
        )
      ]),
    );
  }
}*/

class ShowAllQuestsPage extends StatefulWidget {
  const ShowAllQuestsPage({super.key});

  @override
  State<ShowAllQuestsPage> createState() => _ShowAllQuestsPageState();
}

class _ShowAllQuestsPageState extends State<ShowAllQuestsPage> {
  bool? b;
  List<String> list = [];
  late Widget w;
  Map keyMap = Map();
  List<Widget> wL = [];
  Map<String, Quest> q = Map();

  createList() {
    DateTime d = DateTime.now()
        .copyWith(hour: 0, minute: 0, second: 0, microsecond: 0, millisecond: 0)
        .add(Duration(days: 1));
    int estimateTs = d.millisecondsSinceEpoch;
    w = StreamBuilder(
        stream: Stream.periodic(Duration(seconds: 1), (i) => i),
        builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
          int now = DateTime.now().millisecondsSinceEpoch;
          Duration remaining = Duration(milliseconds: estimateTs - now);
          String h = remaining.toString().split(":")[0].padLeft(2, '0');
          String m = remaining.toString().split(":")[1].padLeft(2, '0');
          String s =
              remaining.toString().split(":")[2].split(".")[0].padLeft(2, '0');

          String dateString = "$h:$m:$s";

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text("Next Quest in ........."),
              Text(dateString),
            ],
          );
        });

    keyMap.forEach((key, value) {
      wL.add(OpenContainer(
          openColor: Color.fromARGB(50, 6, 143, 255),
          closedBuilder: (context, action) {
            return Container(
                color: Color.fromARGB(150, 78, 79, 235),
                child: Align(alignment: Alignment.center, child: Text(key)));
          },
          openBuilder: (context, action) {
            return AlertDialog(
                contentPadding: EdgeInsets.all(0),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20.0)), //this right here
                titlePadding: EdgeInsets.all(0),
                title: Container(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        DataBase.p.isProfileCreated
                            ? Visibility(
                                visible: DataBase.p.isProfileCreated,
                                child: CloseButton(
                                  color: Colors.black,
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                ))
                            : Container(height: 50)
                      ]),
                ),
                content: Container(
                    height: MediaQuery.of(context).size.height * 3 / 4,
                    width: MediaQuery.of(context).size.width,
                    margin: EdgeInsets.fromLTRB(15, 0, 15, 20),
                    child: Align(
                      alignment: Alignment.center,
                      child: QuestPage(
                          q: value,
                          pastOrPresent: value.date != DataBase.p.currentDate),
                    )));
          }));
    });
  }

  Future<bool?> a() async {
    await DataBase.getAllQuest().then((value) async {
      list = DataBase.p.allQuestData.keys.toList();
      b = true;

      q = DataBase.p.allQuestData;
      keyMap = Map.fromEntries(
          q.entries.toList()..sort((e1, e2) => e2.key.compareTo(e1.key)));
      await createList();
    });
    return b;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: a(),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.hasData)
          return SafeArea(
              child: Scaffold(
                  body: Center(
            child: Container(
              height: MediaQuery.of(context).size.height - 150,
              child: Stack(children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: w,
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text("BG Art"),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 50, 10, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Scrollbar(
                      thumbVisibility: false,
                      thickness: 0,
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: DataBase.p.allQuestData.length,
                        itemBuilder: (c, i) {
                          return wL[i];
                        },
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 50,
                            childAspectRatio: 1.01),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          )));
        else
          return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [CircularProgressIndicator()]);
      });
}
