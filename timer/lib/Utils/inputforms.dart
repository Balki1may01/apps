// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:timer/Pages/routine_page.dart';
import 'package:timer/Utils/routine.dart';
import 'package:timer/Utils/task.dart';
import 'dart:async';

class MyTextField extends StatelessWidget {
  const MyTextField(
      {super.key, required this.controller, required this.hintText});
  final String hintText;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
          hintText: hintText,
          hintStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}

class TextWidgetWithSuffix extends StatefulWidget {
  const TextWidgetWithSuffix(
      {super.key,
      required this.controller,
      required this.hintText,
      required this.suffix,
      required this.ontap,
      required this.change,
      required this.validator});
  final String hintText;
  final Widget suffix;
  final Function() ontap;
  final TextEditingController controller;
  final bool change;
  final String? Function(String?) validator;
  @override
  State<TextWidgetWithSuffix> createState() => _TextWidgetWithSuffixState();
}

class _TextWidgetWithSuffixState extends State<TextWidgetWithSuffix> {
  bool showSuffix = true;
  String value = "";
  String? err;

  @override
  void initState() {
    super.initState();
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: widget.controller,
        decoration: InputDecoration(
            suffixIcon: InkWell(
                onTap: () {
                  setState(() {
                    widget.ontap();
                  });
                },
                child: widget.suffix),
            errorText: err,
            hintText: widget.hintText,
            hintStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        onChanged: widget.change
            ? (val) {
                setState(() {
                  value = val;
                  err = widget.validator(value);
                });
              }
            : (val) {
                setState(() {
                  widget.controller.text = value;
                });
              },
        validator: widget.validator,
      ),
    );
  }
}

class DurationInput extends StatefulWidget {
  const DurationInput({super.key, required this.fun, required this.d});
  final Duration? d;
  final Function(Duration) fun;
  @override
  State<DurationInput> createState() => _DurationInputState();
}

class _DurationInputState extends State<DurationInput> {
  String text = "Choose";
  int min = 0, hour = 0;
  Duration time = const Duration();

  @override
  void initState() {
    super.initState();
    text = widget.d == null
        ? "${min.toString().padLeft(2, "0")} Minutes"
        : "Choose";
  }

  void selectTime() async {
    var d = await showDurationPicker(
        snapToMins: 0.1,
        context: context,
        initialTime: const Duration(minutes: 5, seconds: 0));

    min = d!.inMinutes.remainder(60);
    hour = d.inHours.remainder(60);
    setState(() {
      text = hour == 1
          ? "1 Hour and "
          : hour != 0
              ? "$hour Hours and "
              : "";
      text += "$min Minutes";
      widget.fun(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: selectTime, child: Text(text));
  }
}

class ColorPicker extends StatefulWidget {
  const ColorPicker({super.key, required this.fun, required this.color});
  final Color color;
  final Function(Color) fun;
  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  Color p = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.circle,
      color: p,
      child: SizedBox(
        height: 50,
        width: 50,
        child: IconButton(
          onPressed: () {
            showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('Pick a color!'),
                    content: SingleChildScrollView(
                        child: BlockPicker(
                      pickerColor: p,
                      onColorChanged: (value) {
                        setState(() {
                          widget.fun(value);
                          p = value;
                        });
                      },
                    )),
                    actions: [
                      ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Icon(Icons.check))
                    ],
                  );
                });
          },
          icon: const Icon(Icons.edit),
        ),
      ),
    );
  }
}

class RemainingTime extends StatefulWidget {
  const RemainingTime({super.key, required this.t, required this.callback});
  final Task t;
  final Function callback;
  @override
  State<RemainingTime> createState() => _RemainingTimeState();
}

class _RemainingTimeState extends State<RemainingTime> {
  Duration duration = const Duration();
  Timer? timer;
  bool pause = false;
  bool v = false;
  @override
  void initState() {
    super.initState();

    duration = widget.t.duration;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width - 20,
      height: MediaQuery.of(context).size.height / 2,
      child: Container(
          margin: const EdgeInsets.only(top: 30, bottom: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              buildTime1(),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                      onPressed: pause
                          ? () {
                              setState(() {
                                pause = !pause;
                              });
                              stopTimer1();
                            }
                          : () {
                              setState(() {
                                pause = !pause;
                              });
                              startTimer1();
                            },
                      child: pause
                          ? const Icon(Icons.pause)
                          : const Icon(Icons.play_arrow)),
                  ElevatedButton(
                      onPressed: () {
                        updateTask();
                      },
                      child: const Icon(Icons.skip_next))
                ],
              )
            ],
          )),
    );
  }

  updateTask() {
    setState(() {
      widget.callback();
      duration = widget.t.duration;
      pause = false;
      v = false;
    });
  }

  void startTimer1() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) => addTime1());
  }

  stopTimer1() {
    timer!.cancel();
  }

  void addTime1() {
    const addSeconds = 1;
    setState(() {
      final seconds = duration.inSeconds - addSeconds;
      if (seconds < 0) {
        timer?.cancel();
        updateTask();
        v = true;
      } else {
        duration = Duration(seconds: seconds);
      }
    });
    if (!timer!.isActive && v == false) {
      updateTask();
      v = true;
    }
  }

  Widget buildTime1() {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      if (duration.inHours > 1) buildTimeCard(time: hours, header: 'HOURS'),
      if (duration.inHours > 1) const SizedBox(width: 8),
      buildTimeCard(time: minutes, header: 'MINUTES'),
      const SizedBox(
        width: 8,
      ),
      buildTimeCard(time: seconds, header: 'SECONDS'),
    ]);
  }

  Widget buildTimeCard({required String time, required String header}) =>
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Text(
              time,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 50),
            ),
          ),
          const SizedBox(
            height: 24,
          ),
          Text(header, style: const TextStyle(color: Colors.black45)),
        ],
      );
}

class BreakOrTaskOption extends StatefulWidget {
  const BreakOrTaskOption({super.key});

  @override
  State<BreakOrTaskOption> createState() => _BreakOrTaskOptionState();
}

class _BreakOrTaskOptionState extends State<BreakOrTaskOption> {
  List<Widget> body = [const CreateRoutinePage(), const CreateRoutinePage()];
  int index = 2;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width - 100;
    double height = MediaQuery.of(context).size.height / 2;
    body = body +
        [
          SizedBox(
            width: width,
            height: height,
            child: Row(
              children: [
                InkWell(
                  onTap: () {
                    setState(() {
                      index = 0;
                    });
                  },
                  child: Container(
                    height: height - 20,
                    width: width / 2,
                    color: Colors.red,
                  ),
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      index = 1;
                    });
                  },
                  child: Container(
                    height: height - 20,
                    width: width / 2,
                    color: Colors.blue,
                  ),
                )
              ],
            ),
          )
        ];
    return Scaffold(
      body: SizedBox(width: width, height: height, child: body[index]),
    );
  }
}

class AddTask extends StatefulWidget {
  const AddTask(
      {super.key, required this.r, required this.c, required this.isBreak});
  final Routine r;
  final Function(String) c;
  final bool isBreak;
  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  TextEditingController name = TextEditingController(),
      description = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  Task t = Task("", "", Colors.blue, const Duration(minutes: 5));

  void setTime(Duration dur) {
    t.duration = dur;
  }

  void changeC(Color v) {
    setState(() {
      t.color = v;
    });
  }

  String sname = "", sdesc = "";
  bool cname = true, cdesc = true;

  String? validateName(String? a) {
    if (a!.isEmpty) return "Empty";
    return null;
  }

  String? validateDescription(String? a) {
    if (a!.isEmpty) return "Empty";
    return null;
  }

  tapname() {
    setState(() {
      cname = !cname;
    });
  }

  tapdesc() {
    setState(() {
      cdesc = !cdesc;
    });
  }

  validate() {
    bool k = false;
    k = _formKey.currentState!.validate();
    _formKey.currentState?.reset();
    return k;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isBreak) {
      t.color = Colors.green;
      return Stack(children: [
        Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width - 100,
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Center(child: Text("Break")),
              const SizedBox(height: 50),
              Container(
                width: MediaQuery.of(context).size.width - 200,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Duration: "),
                      DurationInput(fun: setTime, d: t.duration)
                    ]),
              )
            ]),
          ),
        ),
        Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                  type: MaterialType.circle,
                  color: Colors.green,
                  child: SizedBox(
                    height: 50,
                    width: 50,
                    child: IconButton(
                        style: const ButtonStyle(
                            backgroundColor:
                                MaterialStatePropertyAll(Colors.green),
                            foregroundColor:
                                MaterialStatePropertyAll(Colors.white)),
                        onPressed: () {
                          Navigator.pop(context);
                          t.name = "Break";
                          widget.c(jsonEncode(Task.toMap(t)));
                        },
                        icon: const Icon(Icons.check)),
                  )),
            )),
      ]);
    } else {
      return Stack(children: [
        Form(
          key: _formKey,
          child: Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height / 2 + 100,
              width: MediaQuery.of(context).size.width - 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextWidgetWithSuffix(
                        validator: validateName,
                        controller: name,
                        ontap: tapname,
                        hintText: "Name of the Task",
                        suffix: cname
                            ? const Icon(Icons.check)
                            : const Icon(Icons.edit),
                        change: cname,
                      )),
                  const SizedBox(height: 20),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextWidgetWithSuffix(
                        validator: validateDescription,
                        controller: description,
                        ontap: tapdesc,
                        hintText: "Description of the Task",
                        suffix: cdesc
                            ? const Icon(Icons.check)
                            : const Icon(Icons.edit),
                        change: cdesc,
                      )),
                  const SizedBox(height: 20),
                  Container(
                    width: MediaQuery.of(context).size.width - 200,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Duration: "),
                        DurationInput(fun: setTime, d: t.duration),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Material(
                    type: MaterialType.circle,
                    color: t.color,
                    child: SizedBox(
                      height: 50,
                      width: 50,
                      child: IconButton(
                        style: const ButtonStyle(
                            foregroundColor:
                                MaterialStatePropertyAll(Colors.white)),
                        onPressed: () {
                          showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: const Text('Pick a color!'),
                                  content: StatefulBuilder(builder:
                                      (BuildContext context,
                                          StateSetter setState) {
                                    return SingleChildScrollView(
                                        child: BlockPicker(
                                      pickerColor: t.color,
                                      onColorChanged: (value) {
                                        changeC(value);
                                      },
                                    ));
                                  }),
                                  actions: [
                                    ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: const Icon(Icons.check))
                                  ],
                                );
                              });
                        },
                        icon: const Icon(Icons.edit),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                  type: MaterialType.circle,
                  color: Colors.green,
                  child: SizedBox(
                    height: 50,
                    width: 50,
                    child: IconButton(
                        style: const ButtonStyle(
                            backgroundColor:
                                MaterialStatePropertyAll(Colors.green),
                            foregroundColor:
                                MaterialStatePropertyAll(Colors.white)),
                        onPressed: () {
                          if (validate()) {
                            Navigator.pop(context);
                            t.name = name.text;
                            t.description = description.text;

                            widget.c(jsonEncode(Task.toMap(t)));
                          }
                        },
                        icon: const Icon(Icons.check)),
                  )),
            )),
      ]);
    }
  }
}
