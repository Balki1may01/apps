import 'dart:math';
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import '../database.dart';

class Armor {
  late List<String> imgurls = [];
  late int fragments = 0;
  late int requiredAmt = 50;
  late int maxStorage = 500;
  late String rank = "Common";
  late bool isReady = false;
  late int star = 0;
  late int index = 0;

  Armor(this.rank) {
    setRequiredAmt();
  }

  void checkIfArmorIsReady() {
    if (fragments >= requiredAmt && star < 5) {
      isReady = true;
    } else {
      isReady = false;
    }
  }

  void increaseStar() {
    star += 1;
    index += 1;
  }

  void createArmor() {
    fragments = fragments - requiredAmt;
  }

  Armor forgeArmor(Armor a) {
    Armor b = a;
    b.checkIfArmorIsReady();
    if (b.isReady) {
      b.increaseStar();
      b.createArmor();
    }
    return b;
  }

  void setRequiredAmt() {
    switch (rank) {
      case 'Common':
        requiredAmt = 50;
        maxStorage = requiredAmt * 5;
        break;
      case 'Rare':
        requiredAmt = 60;
        maxStorage = requiredAmt * 5;
        break;
      case 'Epic':
        requiredAmt = 70;
        maxStorage = requiredAmt * 5;
        break;
      case 'Legendary':
        requiredAmt = 80;
        maxStorage = requiredAmt * 5;
        break;
      case 'Premium':
        requiredAmt = 100;
        maxStorage = requiredAmt * 5;
        break;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'fragments': fragments,
      'requiredAmt': requiredAmt,
      'maxStorage': maxStorage,
      'rank': rank,
      'isReady': isReady,
      'star': star,
      'index': index
    };
  }

  Armor fromJson(Map<String, dynamic> data) {
    Armor a = Armor("Common");
    a.fragments = data['fragments'];
    a.index = data['index'];
    a.isReady = data['isReady'];
    a.maxStorage = data['maxStorage'];
    a.rank = data['rank'];
    a.requiredAmt = data['requiredAmt'];
    a.star = data['star'];
    return a;
  }

  @override
  String toString() {
    return '$rank $fragments $maxStorage $star';
  }
}

class Inventory {
  List<Armor> armorCollection = [];
  void checkIfForgeIsPossible() {
    for (int i = 0; i < armorCollection.length; i++) {
      if (armorCollection[i].isReady) print("Armor is ready to be forged.");
    }
  }

  void forgeArmor(Armor a) {
    Armor newArmor = a.forgeArmor(a);
    armorCollection[armorCollection.indexOf(a)] = newArmor;
  }

  Map<String, dynamic> toJson() {
    return {'armorCollection': armorCollection};
  }

  Inventory fromJson(Map<String, dynamic> data) {
    Inventory inv = Inventory();

    data.forEach((key, value) {
      inv.armorCollection.add(Armor("Common").fromJson(value));
    });
    return inv;
  }
}

class ForgePage extends StatefulWidget {
  const ForgePage({super.key, required this.a, required this.inventory});
  final Armor a;
  final Inventory inventory;
  @override
  State<ForgePage> createState() => _ForgePageState();
}

class _ForgePageState extends State<ForgePage> {
  getW() {
    Armor x = widget.a;
    List<Widget> w = [];
    List<Widget> k = [];

    k = [];
    k = List.generate(5 - x.star, (index) => Icon(Icons.circle));
    k = List.generate(x.star, (index) => Icon(Icons.star_outline));
    w.add(Container(
      height: MediaQuery.of(context).size.height / 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Image(
              image: DataBase.getAssetImageForFragment(x.rank),
              fit: BoxFit.contain),
          Text("Rank : ${x.rank}"),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: k),
          Text("Fragments remaining : ${x.fragments}/${x.requiredAmt}"),
          Text(
              "Fragments after forge : ${x.fragments - x.requiredAmt}/${x.requiredAmt}")
        ],
      ),
    ));
    w.add(Text("Do you wish to continue?"));
    w.add(Container(height: 20));
    w.add(ElevatedButton(
        onPressed: () {
          widget.inventory.forgeArmor(x);
          Navigator.pop(context);
        },
        child: Text("Forge Armor")));

    return w;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ListView(
          shrinkWrap: true,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: getW(),
            )
          ],
        ),
      ),
    );
  }
}

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});
  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  getW() {
    List<Widget> w = [];
    List<Container> k = [];
    for (int i = 0; i < 5; i++) {
      Armor element = DataBase.p.inventory.armorCollection[i];
      element.checkIfArmorIsReady();
      w.add(OpenContainer(
        openColor: Colors.white,
        closedBuilder: (context, action) {
          k = [];
          k.addAll(List.generate(
              element.star,
              (index) =>
                  Container(color: Colors.white70, child: Icon(Icons.star))));
          k.addAll(List.generate(
              5 - element.star,
              (index) => Container(
                  color: Colors.white70, child: Icon(Icons.star_outline))));

          return Container(
              height: 150,
              width: MediaQuery.of(context).size.width - 50,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      opacity: 1,
                      image: DataBase.getAssetImageForFragment(element.rank),
                      fit: BoxFit.cover)),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      element.rank,
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          backgroundColor: Colors.white70,
                          color: Colors.black),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: k,
                    )
                  ]));
        },
        openBuilder: (context, action) {
          k = [];
          k.addAll(List.generate(
              element.star, (index) => Container(child: Icon(Icons.star))));
          k.addAll(List.generate(5 - element.star,
              (index) => Container(child: Icon(Icons.star_outline))));

          return AlertDialog(
              contentPadding: EdgeInsets.all(0),
              backgroundColor: Colors.white70,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.0)), //this right here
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
                    child: Align(
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Image(
                              image: DataBase.getAssetImageForFragment(
                                  element.rank),
                              fit: BoxFit.contain),
                          Text("${element.rank} Armor Fragment"),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: k),
                          Text(element.star < 5
                              ? "Fragments required to level up : ${element.fragments}/${element.requiredAmt}"
                              : "Maximum level Reached."),
                          Visibility(
                            visible: element.star < 5,
                            child: Text(
                                "Total Available Fragments : ${element.fragments}/${element.maxStorage}"),
                          ),
                          if (element.isReady)
                            ElevatedButton(
                                onPressed: () {
                                  showDialog(
                                      barrierDismissible: false,
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                            contentPadding: EdgeInsets.all(0),
                                            backgroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        30.0)), //this right here
                                            titlePadding: EdgeInsets.all(0),
                                            title: Container(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    DataBase.p.isProfileCreated
                                                        ? Visibility(
                                                            visible: DataBase.p
                                                                .isProfileCreated,
                                                            child: CloseButton(
                                                              color:
                                                                  Colors.black,
                                                              onPressed: () {
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                            ))
                                                        : Container(height: 50)
                                                  ]),
                                            ),
                                            content: Container(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  3 /
                                                  4,
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              margin: EdgeInsets.fromLTRB(
                                                  15, 0, 15, 20),
                                              child: Align(
                                                  alignment: Alignment.center,
                                                  child: ForgePage(
                                                      a: element,
                                                      inventory: DataBase
                                                          .p.inventory)),
                                            ));
                                      }).then((value) {
                                    setState(() {});
                                    Navigator.pop(context);
                                    DataBase.updateProfile();
                                  });
                                },
                                child: Text("Forge Armor"))
                          else
                            InkWell(
                              child: ElevatedButton(
                                  onPressed: null, child: Text("Forge Armor")),
                              onTap: () {
                                showDialog(
                                    barrierDismissible: false,
                                    context: context,
                                    builder: (BuildContext context) {
                                      return Dialog(
                                          child: Container(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                3,
                                        height:
                                            MediaQuery.of(context).size.height /
                                                3,
                                        color: Colors.white,
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: element.star == 5
                                                ? [
                                                    Text(
                                                        "Maximum Level reached."),
                                                    SizedBox(height: 20),
                                                    SizedBox(height: 20),
                                                    ElevatedButton(
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                                backgroundColor:
                                                                    Colors
                                                                        .green),
                                                        onPressed: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child:
                                                            Icon(Icons.check)),
                                                  ]
                                                : [
                                                    Text(
                                                        "Get more fragments to forge Armor."),
                                                    SizedBox(height: 20),
                                                    SizedBox(height: 20),
                                                    ElevatedButton(
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                                backgroundColor:
                                                                    Colors
                                                                        .green),
                                                        onPressed: () {
                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child:
                                                            Icon(Icons.check)),
                                                  ]),
                                      ));
                                    });
                              },
                            )
                        ],
                      ),
                    ),
                  )));
        },
      ));
      w.add(Container(height: 20));
    }

    return w;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: MediaQuery.of(context).size.height - 100,
            child: ListView(
                shrinkWrap: true,
                scrollDirection: Axis.vertical,
                children: [
                  Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: getW())
                ]),
          ),
        ),
      ),
    );
  }
}

class TreasureChest {
  List<String> generateChest() {
    List<String> f = [];

    for (int i = 0; i < 5; i++) {
      int n = Random().nextInt(100);
      if (n >= 1 && n <= 2)
        f.add("Premium");
      else if (n >= 1 && n < 10)
        f.add("Legendary");
      else if (n >= 1 && n < 20)
        f.add("Epic");
      else if (n >= 1 && n < 50)
        f.add("Rare");
      else
        f.add("Common");
    }

    return f;
  }
}

class TreasureChestPage extends StatefulWidget {
  const TreasureChestPage({super.key});

  @override
  State<TreasureChestPage> createState() => _TreasureChestPageState();
}

class _TreasureChestPageState extends State<TreasureChestPage> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        contentPadding: EdgeInsets.all(0),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0)), //this right here
        titlePadding: EdgeInsets.all(0),
        title: Container(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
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
              child: Text("Hello"),
            )));
  }
}

class TreasureChestAnimationPage extends StatefulWidget {
  const TreasureChestAnimationPage({super.key});

  @override
  State<TreasureChestAnimationPage> createState() =>
      _TreasureChestAnimationPageState();
}

class _TreasureChestAnimationPageState
    extends State<TreasureChestAnimationPage> {
  List<Widget> w = [];

  List<Widget> s = [];
  int index = 0;
  bool got = false;
  @override
  initState() {
    super.initState();
    s.add(Container());
  }

  getW() {
    return !got
        ? ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(200, 78, 79, 235),
                foregroundColor: Colors.white),
            onPressed: () {
              TreasureChest tc = TreasureChest();
              List<String> tdata = tc.generateChest();
              s.add(Text(
                  "You have recieved these armor fragments for completing the Quest.",
                  textAlign: TextAlign.center));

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
              });
              index += 1;

              setState(() {});
              got = true;
            },
            child: Text("Open"),
          )
        : Container();
/*
          tdata.forEach((a) {
            for (int i = 0; i < 5; i++) {
              Armor e = DataBase.p.inventory.armorCollection[i];
              if (e.rank == a) e.fragments += 1;
            }
          });*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: InkWell(
            onTap: index != s.length - 1
                ? () {
                    setState(() {
                      index += 1;
                    });
                  }
                : () {
                    Navigator.pop(context);
                  },
            child: Stack(children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                    padding: EdgeInsets.only(bottom: 30), child: getW()),
              ),
              Align(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: w,
                  )),
              Align(alignment: Alignment.center, child: s[index]),
            ])));
  }
}
