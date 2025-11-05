// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:level_up/user.dart' as user;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Create() {
    List<Widget> w = [];
    for (int item = 0; item <= 10; item++) {
      w.add(Stack(alignment: Alignment.center, children: [
        InkWell(
          onTap: item <= user.User.lockedLevel
              ? () {
                  showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CloseButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                )
                              ],
                            ),
                            content: Container(
                                width: MediaQuery.of(context).size.width / 2,
                                height: MediaQuery.of(context).size.height / 2,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text("Level $item"),
                                    ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          setState(() {
                                            user.User.currentLevel += 1;
                                          });
                                        },
                                        child: const Text("Start Level"))
                                  ],
                                )),
                          ));
                }
              : () {
                  showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CloseButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                )
                              ],
                            ),
                            content: Container(
                                width: MediaQuery.of(context).size.width / 2,
                                height: MediaQuery.of(context).size.height / 2,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text("Level $item"),
                                    Text("Level $item is Locked.")
                                  ],
                                )),
                          ));
                },
          child: ListTile(
            title: Text("Level $item"),
            trailing:
                item < user.User.currentLevel ? const Icon(Icons.check) : null,
          ),
        ),
        if (item > user.User.lockedLevel)
          Align(alignment: Alignment.center, child: Icon(Icons.lock))
      ]));
    }
    var k =
        StatefulBuilder(builder: (BuildContext context, StateSetter setState) {
      return ListView(
        shrinkWrap: true,
        children: w,
      );
    });

    return k;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(children: [
      SingleChildScrollView(
        child: Column(children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Container(
              height: MediaQuery.of(context).size.height / 6,
              width: MediaQuery.of(context).size.width * 7 / 8,
              color: Colors.green,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "Welcome back!",
                  style: TextStyle(fontSize: 30),
                ),
              ),
            ),
          ),
          Create()
        ]),
      ),
    ]));
  }
}
