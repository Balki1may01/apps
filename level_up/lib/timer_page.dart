// ignore_for_file: prefer_conditional_assignment

import 'package:flutter/material.dart';
import 'dart:async';
// import 'package:flutter/animation.dart';

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  Timer? t;
  int s = 10, tot = 10;
  void startCountDown() {
    if (t == null) {
      t = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        setState(() {
          if (s <= 0) {
            timer.cancel();
            t = null;
          } else {
            s -= 1;
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                width: 200,
                height: 300,
                child: Stack(children: [
                  Center(
                    child: SizedBox(
                        width: 200,
                        height: 200,
                        child: CircularProgressIndicator(
                          strokeWidth: 8,
                          strokeCap: StrokeCap.butt,
                          value: (s) / tot,
                        )),
                  ),
                  Center(
                      child: s != 0
                          ? Text(
                              s.toString(),
                              style: TextStyle(fontSize: 24),
                            )
                          : Container(
                              height: 50,
                              width: 50,
                              child: const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 50,
                              )))
                ])),
            ElevatedButton(
                onPressed: () {
                  startCountDown();
                },
                child: Text("Start")),
            const SizedBox(height: 10),
            ElevatedButton(
                onPressed: () {
                  t!.cancel();
                  t = null;
                },
                child: Text("Stop")),
          ],
        ),
      ),
    );
  }
}
