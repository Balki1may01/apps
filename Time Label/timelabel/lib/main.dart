// ignore_for_file: dead_code, prefer_typing_uninitialized_variables, unnecessary_null_comparison, avoid_print, library_prefixes, use_build_context_synchronously
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share/share.dart';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  WakelockPlus.toggle(enable: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          // <-- 1
          colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.white, brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: const MainPage());
    // home: const TestPage());
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  List<Lap> lap = [];
  List<Lap> deleted = [];
  int offset = 0;
  int index = 1;
  bool k = false, show = true;
  final Stopwatch _stopwatch = Stopwatch();
  Widget _formattedTime = const Text(
    '00:00.000',
    style: TextStyle(
      fontSize: 48,
    ),
  );

  late TutorialCoachMark tutorialCoachMark;
  List<TargetFocus> targets = [];
  GlobalKey activity = GlobalKey();
  bool? b = true;
  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(milliseconds: 30), (Timer t) {
      setState(() {
        correctTime();
      });
    });
    a();
    Future.delayed(const Duration(seconds: 2), showTutorial1);
  }

  a() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    b = sharedPreferences.getBool('CreateRoutine') ?? true;
  }

  showTutorial1() {
    if (b == true) {
      initTargets();
      _layout(context);
    }
  }

  c() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.setBool("CreateRoutine", false);
  }

  void _layout(_) {
    showTutorial();
    c();
  }

  initTargets() {
    targets.add(TargetFocus(
        shape: ShapeLightFocus.Circle,
        identify: "Stop Lap",
        keyTarget: activity,
        color: const Color.fromARGB(1, 6, 143, 255),
        contents: [
          TargetContent(
              align: ContentAlign.bottom,
              child: Padding(
                padding: const EdgeInsets.only(top: 200),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Toggle to stop timer",
                      style: TextStyle(
                        fontSize: 35,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width - 50,
                        child: const AutoSizeText(
                          "Turn this toggle ON to stop the timer after clicking LAP.\nTurn this toggle OFF to continue running the timer after clicking LAP.",
                          maxLines: 4,
                          style: TextStyle(
                            fontSize: 30,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  ],
                ),
              ))
        ]));
  }

  showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
        hideSkip: true,
        opacityShadow: 0.5,
        targets: targets,
        alignSkip: Alignment.centerRight,
        textSkip: "Skip",
        onFinish: () {
          b = false;
        },
        onClickTarget: (target) {})
      ..show(context: context);
  }

  correctTime() {
    int ms = _stopwatch.elapsedMilliseconds;
    int ds = 0;
    for (var element in deleted) {
      ds += element.ms;
    }
    deleted = [];
    offset += ds;
    _formattedTime = _formatMilliseconds(ms - offset,
        _stopwatch.isRunning ? 50 : 40, 80, 70, MainAxisAlignment.center);
  }

  addLap() {
    setState(() {
      _formattedTime = _formattedTime;
    });
    if (index == 1 && _stopwatch.elapsed != Duration.zero) {
      lap.add(Lap(_stopwatch.elapsedMilliseconds - offset, index));
      index++;
    } else {
      if ((lap[index - 2].ms - _stopwatch.elapsed.inMilliseconds - offset)
              .abs() !=
          0) {
        lap.add(Lap(_stopwatch.elapsedMilliseconds - offset, index));
        index++;
      }
    }
  }

  stopTimer() {
    _stopwatch.stop();
  }

  startTimer() {
    _stopwatch.start();
  }

  resetTimer() {
    stopTimer();
    _stopwatch.reset();
    deleted = [];
    lap = [];
    offset = 0;
  }

  ScrollController sc = ScrollController();

  getC() {
    List<Widget> w = [];
    w.add(_formattedTime);
    if (lap.isNotEmpty) {
      if ((_stopwatch.elapsedMilliseconds - lap.last.ms - offset).abs() != 0) {
        correctTime();
        w.add(Visibility(
          visible: lap.isNotEmpty,
          child: Visibility(
            visible:
                (_stopwatch.elapsedMilliseconds - lap.last.ms - offset).abs() !=
                    0,
            child: Text(
                _formatMillisecondsString(
                    _stopwatch.elapsedMilliseconds - lap.last.ms - offset),
                style: const TextStyle(fontSize: 20)),
          ),
        ));
      }
    }
    w.add(const SizedBox(height: 10));
    w.add(Visibility(
        visible: lap.isNotEmpty,
        child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: const AutoSizeText("Name",
                          style: TextStyle(fontSize: 20))),
                  const AutoSizeText("Time Elapsed",
                      style: TextStyle(fontSize: 20)),
                ]))));
    w.add(Visibility(
      visible: lap.isNotEmpty,
      child: Container(
        height: MediaQuery.of(context).size.height / 3,
        width: MediaQuery.of(context).size.width - 20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ListView.builder(
            controller: sc,
            shrinkWrap: true,
            itemCount: lap.length,
            itemBuilder: (context, int ind) {
              return Padding(
                  padding: const EdgeInsets.only(left: 8.0, bottom: 8),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (lap[ind].edit)
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width / 3,
                              child: TextFormField(
                                maxLength: 30,
                                controller: lap[ind].controller,
                                onTap: () {
                                  setState(() {
                                    _stopwatch.stop();
                                  });
                                },
                                decoration: InputDecoration(
                                    suffix: InkWell(
                                  onTap: () {
                                    setState(() {
                                      String name = lap[ind].controller.text;
                                      lap[ind].edit = false;

                                      show = true;
                                      lap[ind].name = name;
                                      lap[ind].controller.clear();
                                    });
                                  },
                                  child: const Icon(Icons.check),
                                )),
                              ),
                            ),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: MediaQuery.of(context).size.width / 3,
                                child: AutoSizeText(
                                  lap[ind].name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                  ),
                                  maxLines: 3,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        lap[ind].edit = true;
                                        show = false;
                                        lap[ind].controller.text =
                                            lap[ind].name;
                                      });
                                    },
                                    child: const SizedBox(
                                        width: 40,
                                        height: 40,
                                        child: Icon(Icons.edit)),
                                  ),
                                  if (lap[ind] == lap.last)
                                    Visibility(
                                      visible: (!k &&
                                          !((((index == 1 ? 0 : lap.last.ms) +
                                                          offset) -
                                                      _stopwatch.elapsed
                                                          .inMilliseconds)
                                                  .abs() !=
                                              0)),
                                      child: InkWell(
                                          child: const Icon(Icons.delete),
                                          onTap: () {
                                            setState(() {
                                              deleted.add(Lap(
                                                  lap[ind].ms -
                                                      (ind == 0
                                                          ? 0
                                                          : lap[ind - 1].ms),
                                                  ind));
                                              lap.removeAt(ind);
                                              index--;
                                            });
                                          }),
                                    ),
                                ],
                              )
                            ],
                          ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width / 3,
                            child: _formatMilliseconds(
                                lap[ind].ms - (ind == 0 ? 0 : lap[ind - 1].ms),
                                20,
                                null,
                                null,
                                MainAxisAlignment.end),
                          ),
                        ),
                      ]));
            }),
      ),
    ));
    return w;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 80, actions: [
        Padding(
          padding: const EdgeInsets.only(right: 25),
          child: InkWell(
            splashColor: Colors.white,
            child: Switch(
                key: activity,
                value: k,
                onChanged: (v) {
                  setState(() {
                    k = v;
                  });
                }),
          ),
        )
      ]),
      body: Stack(children: [
        Padding(
          padding: const EdgeInsets.only(top: 50),
          child: SingleChildScrollView(child: Column(children: getC())),
        ),
        Visibility(
          visible: show,
          child: Padding(
            padding: EdgeInsets.only(
                bottom: lap.isNotEmpty && !_stopwatch.isRunning ? 0 : 50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(0),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                  70,
                                ))),
                            onPressed: (((index == 1 ? 0 : lap.last.ms) +
                                                offset) -
                                            _stopwatch.elapsed.inMilliseconds)
                                        .abs() !=
                                    0
                                ? () {
                                    setState(() {
                                      if (k == true) {
                                        stopTimer();
                                      }

                                      addLap();
                                      if (lap.length > 6) {
                                        sc.jumpTo(
                                            sc.position.maxScrollExtent + 30);
                                      }
                                    });
                                  }
                                : () {},
                            child: const Center(
                                child: Icon(Icons.flag, size: 30))),
                      ),
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: _stopwatch.isRunning ? 70 : 100,
                              height: _stopwatch.isRunning ? 70 : 100,
                              child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.all(0),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                        100,
                                      ))),
                                  onPressed: () {
                                    setState(() {
                                      if (_stopwatch.isRunning) {
                                        stopTimer();
                                      } else {
                                        startTimer();
                                      }
                                    });
                                  },
                                  child: Center(
                                    child: Icon(
                                      _stopwatch.isRunning
                                          ? Icons.stop
                                          : Icons.play_arrow,
                                      size: _stopwatch.isRunning ? 30 : 50,
                                    ),
                                  )),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(0),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                  70,
                                ))),
                            onPressed: () {
                              setState(() {
                                resetTimer();

                                lap = [];
                                index = 1;
                                offset = 0;
                                deleted = [];
                                correctTime();
                              });
                            },
                            child: const Center(
                                child: Icon(Icons.refresh, size: 30))),
                      )
                    ]),
                Visibility(
                  visible: lap.isNotEmpty,
                  child: Visibility(
                    visible: !_stopwatch.isRunning,
                    child: SizedBox(
                      width: 70,
                      height: 70,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(0),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                70,
                              ))),
                          onPressed: () {
                            if ((((index == 1 ? 0 : lap.last.ms) + offset) -
                                        _stopwatch.elapsed.inMilliseconds)
                                    .abs() ==
                                0) {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (b) => FinalPage(
                                          lap: lap,
                                          t: _stopwatch.elapsedMilliseconds -
                                              offset)));
                            } else {
                              showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                        title: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text('Alert!'),
                                            CloseButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                            )
                                          ],
                                        ),
                                        content: StatefulBuilder(builder:
                                            (BuildContext context,
                                                StateSetter setState) {
                                          return const SizedBox(
                                            height: 75,
                                            child: Center(
                                              child: Text(
                                                "Please press the Lap button to Continue with the Export.",
                                                style: TextStyle(fontSize: 20),
                                              ),
                                            ),
                                          );
                                        }));
                                  });
                            }
                          },
                          child:
                              const Center(child: Icon(Icons.share, size: 30))),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _formatMilliseconds(int milliseconds, double fs, double? height,
      double? width, MainAxisAlignment al) {
    int hours = (milliseconds / (1000 * 60 * 60)).truncate();
    int minutes = ((milliseconds / (1000 * 60)) % 60).truncate();
    int seconds = ((milliseconds / 1000) % 60).truncate();
    int ms = milliseconds % 1000;

    if (hours > 0) {
      return Row(mainAxisAlignment: al, children: [
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText('${_twoDigits(hours)}:',
                  style: TextStyle(fontSize: fs)),
            )),
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText('${_twoDigits(minutes)}:',
                  style: TextStyle(fontSize: fs)),
            )),
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText('${_twoDigits(seconds)}.',
                  style: TextStyle(fontSize: fs)),
            )),
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText(_threeDigits(ms),
                  style: TextStyle(fontSize: fs)),
            ))
      ]);
    } else {
      return Row(mainAxisAlignment: al, children: [
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText('${_twoDigits(minutes)}:',
                  style: TextStyle(fontSize: fs)),
            )),
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText('${_twoDigits(seconds)}.',
                  style: TextStyle(fontSize: fs)),
            )),
        SizedBox(
            width: width,
            height: height,
            child: Center(
              child: AutoSizeText(_threeDigits(ms),
                  style: TextStyle(fontSize: fs)),
            ))
      ]);
    }
  }

  String _twoDigits(int n) {
    if (n >= 10) return "$n";
    return "0$n";
  }

  String _threeDigits(int n) {
    if (n >= 100) return "$n";
    if (n >= 10) return "0$n";
    return "00$n";
  }

  String toms(int milliseconds) {
    int hours = (milliseconds / (1000 * 60 * 60)).truncate();
    int minutes = ((milliseconds / (1000 * 60)) % 60).truncate();
    int seconds = ((milliseconds / 1000) % 60).truncate();
    int ms = milliseconds % 1000;

    return hours > 0
        ? '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}'
        : '${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}';
  }

  String _formatMillisecondsString(int milliseconds) {
    int hours = (milliseconds / (1000 * 60 * 60)).truncate();
    int minutes = ((milliseconds / (1000 * 60)) % 60).truncate();
    int seconds = ((milliseconds / 1000) % 60).truncate();
    int ms = milliseconds % 1000;
    if (hours > 0) {
      return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}';
    } else {
      return '${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}';
    }
  }
}

class Lap {
  int ms = 0;
  String name = "Lap";
  TextEditingController controller = TextEditingController();

  bool edit = false;
  Lap(this.ms, int x) {
    name += " ${x.toString()}";
  }

  void cname(int a) {
    name = "Lap $a";
  }
}

class FinalPage extends StatefulWidget {
  const FinalPage({super.key, required this.t, required this.lap});
  final int t;
  final List<Lap> lap;
  @override
  State<FinalPage> createState() => _FinalPageState();
}

class _FinalPageState extends State<FinalPage> {
  int t = 0;
  List<Lap> lap = [];
  bool a = true;
  @override
  void initState() {
    super.initState();
    t = widget.t;
    lap = widget.lap;
  }

  String _formatMilliseconds(int milliseconds) {
    int hours = (milliseconds / (1000 * 60 * 60)).truncate();
    int minutes = ((milliseconds / (1000 * 60)) % 60).truncate();
    int seconds = ((milliseconds / 1000) % 60).truncate();
    int ms = milliseconds % 1000;
    if (hours > 0) {
      return '${_twoDigits(hours)}:${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}';
    } else {
      return '${_twoDigits(minutes)}:${_twoDigits(seconds)}.${_threeDigits(ms)}';
    }
  }

  String _twoDigits(int n) {
    if (n >= 10) return "$n";
    return "0$n";
  }

  String _threeDigits(int n) {
    if (n >= 100) return "$n";
    if (n >= 10) return "0$n";
    return "00$n";
  }

  getc() {
    List<Widget> w = [];

    if (lap.isNotEmpty) {
      w.add(Padding(
          padding: const EdgeInsets.all(15.0),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            SizedBox(
                width: MediaQuery.of(context).size.width / 3,
                child:
                    const AutoSizeText("Name", style: TextStyle(fontSize: 20))),
            const AutoSizeText("Time Elapsed", style: TextStyle(fontSize: 20)),
          ])));
    }
    for (int i = 0; i < lap.length; i++) {
      w.add(Padding(
          padding: const EdgeInsets.all(15),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            SizedBox(
              width: MediaQuery.of(context).size.width / 3,
              child: AutoSizeText(
                lap[i].name,
                style: const TextStyle(fontSize: 24),
                maxLines: 3,
                minFontSize: 18,
              ),
            ),
            Text(
              _formatMilliseconds(lap[i].ms - (i == 0 ? 0 : lap[i - 1].ms)),
              style: const TextStyle(fontSize: 24),
            ),
          ])));
    }
    return w;
  }

  @override
  Widget build(BuildContext context) {
    ScreenshotController screenshotController = ScreenshotController();
    return Scaffold(
        body: Stack(children: [
      Screenshot(
          controller: screenshotController,
          child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(children: [
                  Visibility(
                    visible: a,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: CloseButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: SafeArea(
                        child: Center(
                            child: Column(
                      children: [
                        Column(
                          children: [
                            const Text("Total Time Elapsed",
                                style: TextStyle(fontSize: 30)),
                            Text(_formatMilliseconds(t),
                                style: const TextStyle(fontSize: 40)),
                            const SizedBox(height: 10)
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: lap.isNotEmpty ? Colors.white10 : null,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              children: getc(),
                            ),
                          ),
                        ),
                      ],
                    ))),
                  ),
                  Padding(
                      padding: const EdgeInsets.only(bottom: 50),
                      child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Visibility(
                              visible: a,
                              child: SizedBox(
                                  width: 100,
                                  height: 100,
                                  child: ElevatedButton(
                                      onPressed: () async {
                                        setState(() {
                                          a = false;
                                        });
                                        await screenshotController
                                            .capture(
                                                delay: const Duration(
                                                    milliseconds: 10))
                                            .then((image) async {
                                          if (image != null) {
                                            if (kIsWeb) {}
                                            final uint8List =
                                                await screenshotController
                                                    .capture(
                                                        delay: const Duration(
                                                            milliseconds: 10));
                                            String tempPath =
                                                (await getTemporaryDirectory())
                                                    .path;
                                            File file = File(
                                                '$tempPath/customerPhotos.png');
                                            await file.writeAsBytes(
                                                uint8List as List<int>);

                                            /// Share Plugin
                                            await Share.shareFiles([
                                              file.path
                                            ], text: "Check out what I did with MY TIME.")
                                                .then((value) {
                                              Navigator.pop(context);
                                            });

                                            file.delete();
                                          }
                                        }).catchError((onError) {
                                          print(onError.toString());
                                        });
                                      },
                                      child: const Center(
                                          child: Icon(
                                        Icons.camera,
                                        size: 50,
                                      )))))))
                ]),
              )))
    ]));
  }
}
