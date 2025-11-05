import 'package:flutter/material.dart';
import 'package:habits/Utilities/d.dart';
import 'package:habits/database.dart';

import '../Utilities/forge.dart';
//import all the necessary packages to use them in the app.

//A class that returns a page with details of the Quest status of the user.
class QuestStatus extends StatefulWidget {
  const QuestStatus({super.key, required this.status});
  final bool status;
  @override
  State<QuestStatus> createState() => _QuestStatusState();
}

class _QuestStatusState extends State<QuestStatus> {
  late int inc =
      -10; //To store the points to be added.   Functionality needs improvement.

//////////////////        This function returns the widgets to be displayed in the page/popup.
  getContents() {
    List<Widget> w = [];
    if (widget.status == true) {
      w.add(Text("You have completed the quest.",
          style: TextStyle(color: Colors.black)));
      w.add(Container(height: 30));
      w.add(Text("500XP points are added.",
          style: TextStyle(color: Colors.black)));
      w.add(PartyPage());
      w.add(Container(height: 30));

      w.add(ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(200, 78, 79, 235),
              foregroundColor: Colors.white),
          onPressed: () {
            Navigator.pop(context);
            TreasureChest tc = TreasureChest();
            List<String> tdata = tc.generateChest();
            List<Widget> s = [];
            s.add(Text(
                "You have recieved these armor fragments for completing the Quest.",
                textAlign: TextAlign.center));
            s.add(Container(height: 10));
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
                          child: Align(
                              alignment: Alignment.center,
                              child: ListView(shrinkWrap: true, children: s))));
                });

            tdata.forEach((a) {
              for (int i = 0; i < 5; i++) {
                Armor e = DataBase.p.inventory.armorCollection[i];
                if (e.rank == a) e.fragments += 1;
              }
            });
            setState(() {});
          },
          child: Text("Open Treasure Chest")));
    }

    return w;
  }

  @override
  dispose() {
    super.dispose();
    DataBase.updateProfile();
  }

///////////////// This is the build method of the class.

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Container(
          height: MediaQuery.of(context).size.height / 2,
          width: double.infinity,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: getContents())),
    );
  }
}
