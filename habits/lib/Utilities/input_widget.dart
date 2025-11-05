// ignore_for_file: must_be_immutable

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:intl/intl.dart';

import '../database.dart';

////////// This widget is used to return a row with the hint and a  textBox. Can be used anywhere in the app.
class TextInput extends StatefulWidget {
  TextInput({
    super.key,
    required this.change,
    required this.hint,
    required this.w,
    required this.ans,
  });
  final String hint;
  final Function(String) change;
  double w;
  final String ans;
  @override
  State<TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<TextInput> {
  late TextEditingController controller = TextEditingController();

  late String value;
  late int c = 0;
  @override
  void initState() {
    super.initState();
    controller.text = widget.ans == "" ? "" : widget.ans;
  }

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }

  String? get errMsg {
    if (controller.text.isEmpty && c != 0)
      return "Can\'t be empty";
    else
      return null;
  }

  click() {
    if (errMsg == null)
      setState(() {
        value = controller.text;
        widget.change(value);
      });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
              width: widget.w,
              child: TextField(
                cursorColor: Colors.black,
                controller: controller,
                decoration: InputDecoration(
                    errorText: errMsg,
                    isDense: true,
                    iconColor: Colors.black,
                    hintText: widget.hint,
                    contentPadding: EdgeInsets.only(
                        left: 16, right: 16, top: 10, bottom: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10))),
                textAlign: TextAlign.left,
                textAlignVertical: TextAlignVertical.bottom,
                onChanged: (v) {
                  setState(() {
                    value = v;
                    c = 1;
                    click();
                  });
                },
                onTap: () {
                  setState(() {
                    c = 1;
                  });
                },
              ))
        ]);
  }
}

////////// This widget is used to return a row with a hint and a datePicker. Can be used anywhere in the app.
class DateInput extends StatefulWidget {
  const DateInput({super.key, required this.fun, required this.ans});
  final Function(DateTime) fun;
  final DateTime ans;

  @override
  State<DateInput> createState() => _DateInputState();
}

class _DateInputState extends State<DateInput> {
  TextEditingController dateController = TextEditingController();
  late DateTime data = widget.ans;
  late int c = 0;
  String text = "Enter the date";
  @override
  void initState() {
    dateController.text = "";
    //set the initial value of text field
    super.initState();

    text = DateFormat('dd-MM-yyyy').format(data);
  }

  change() {
    widget.fun(data);
  }

  double w = 150;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: w,
      child: TextField(
        controller: dateController,
        keyboardType: TextInputType.multiline,
        decoration: InputDecoration(
          icon: Icon(Icons.calendar_today), //icon of text field
          labelText: text, //label text of field
        ),
        readOnly: true,
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
              keyboardType: TextInputType.name,
              context: context,
              initialDate: data,
              firstDate: DateTime(1900),
              lastDate: DateTime.now());
          if (pickedDate != null) {
            setState(() {
              text = "";
              dateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
              data = pickedDate;
              change();
            });
          }
        },
      ),
    );
  }
}

////////// This widget is used to return a row with the hint and a  Time input box. Can be used anywhere in the app.
class TimeInput extends StatefulWidget {
  const TimeInput({super.key, required this.fun, required this.t});
  final TimeOfDay t;
  final Function(TimeOfDay) fun;
  @override
  State<TimeInput> createState() => _TimeInputState();
}

class _TimeInputState extends State<TimeInput> {
  TimeOfDay time = TimeOfDay(hour: 8, minute: 0);

  int min = 0, hour = 0;

  String text = "";
  @override
  void initState() {
    super.initState();
    min = widget.t.minute;
    hour = widget.t.hour;

    text = time != widget.t
        ? hour.toString().padLeft(2, "0") + ":" + min.toString().padLeft(2, "0")
        : "Choose";
  }

  void selectTime() async {
    final TimeOfDay? newTime = await showTimePicker(
          context: context,
          initialTime: time,
        ) ??
        null;
    if (newTime != null) {
      setState(() {
        time = newTime;
        min = time.minute;
        hour = time.hour;
        DataBase.p.reminder = time;
        text = hour.toString().padLeft(2, "0") +
            ":" +
            min.toString().padLeft(2, "0");
        widget.fun(time);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: selectTime, child: Text(text));
  }
}

////////// This widget is used to return a row with the hint and a  NumberInput only textbox. Can be used anywhere in the app.
class NumberInput extends StatefulWidget {
  NumberInput(
      {super.key,
      required this.change,
      required this.w,
      required this.hint,
      required this.ans,
      required this.prompt});
  final Function(String) change;
  final String hint;
  double w;
  final double ans;
  final String prompt;
  @override
  State<NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<NumberInput> {
  TextEditingController controller = TextEditingController();
  late String v = "";
  int c = 0;
  @override
  initState() {
    super.initState();
    controller.text = widget.ans == 0 ? "" : widget.ans.toString();
  }

  String? get errMsg {
    if (controller.text.isEmpty && c != 0)
      return "Can\'t be empty";
    else
      return null;
  }

  click() {
    if (errMsg == null)
      setState(() {
        widget.w = 100;
        widget.change(v);
        v = controller.text;
      });
    else {
      controller.text = "";
      v = "";
      setState(() {
        widget.change(v);
      });
      widget.w = 150;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: widget.w,
        child: TextField(
          cursorColor: Colors.black,
          controller: controller,
          decoration: InputDecoration(
              errorText: errMsg,
              isDense: true,
              iconColor: Colors.black,
              hintText: widget.hint,
              contentPadding:
                  EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 10),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
          textAlign: TextAlign.left,
          textAlignVertical: TextAlignVertical.bottom,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) {
            setState(() {
              v = value;
              c = 1;
              click();
            });
          },
          onTap: () {
            setState(() {
              c = 1;
            });
          },
        ));
  }
}

////////// This widget is used to return a row with the hint and a  Dropdown. Can be used anywhere in the app.
class DropDown extends StatefulWidget {
  DropDown(
      {super.key,
      required this.list,
      required this.change,
      required this.w,
      required this.ans});
  final List<String> list;
  final Function(String) change;
  double w;
  final String ans;
  @override
  State<DropDown> createState() => _DropDownState();
}

class _DropDownState extends State<DropDown> {
  late String v = widget.ans;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.w,
      child: DropdownButton<String>(
          isExpanded: true,
          alignment: Alignment.center,
          value: v,
          items: widget.list.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Center(
                  child: Text(
                value,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black),
              )),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              v = value!;
            });
            widget.change(value!);
          }),
    );
  }
}

////////// This widget is used to return a row with the hint and a Text(ans for the corresponding hint). Can be used anywhere in the app.
///eg: Name :                   nameOfTheUser
class ShowData extends StatefulWidget {
  const ShowData({super.key, required this.prompt, required this.value});
  final String prompt, value;

  @override
  State<ShowData> createState() => _ShowDataState();
}

class _ShowDataState extends State<ShowData> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 6 / 8,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.prompt, style: TextStyle(color: Colors.black)),
            AutoSizeText(widget.value,
                style: TextStyle(color: Colors.black), maxLines: 2)
          ],
        ),
      ),
    );
  }
}

/////////// This widget uses the above widgets like TextInput, NumberInput, DateInput. In a collection with the appropriate spacing and padding for the form.
class GetData extends StatefulWidget {
  GetData({
    super.key,
    required this.prompt,
    required this.change,
    required this.hint,
    required this.type,
    required this.ans,
    required this.w,
  });
  final String type;
  final String hint;
  final Function(String) change;
  final String prompt;
  final String ans;
  final double w;
  @override
  State<GetData> createState() => _GetDataState();
}

class _GetDataState extends State<GetData> {
  List<String> listForSex = <String>["Prefer not to say", "Male", "Female"];
  List<String> listForPushupCount = <String>["0-10", "10-20", "20 and above"];

  List<String> listForActivity = <String>[
    'Sedentary',
    'Lightly active',
    'Active',
    'Highly active'
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.type == "Text")
      return Container(
          width: MediaQuery.of(context).size.width * 6 / 8,
          child: Padding(
              padding: EdgeInsets.all(10),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(widget.prompt, style: TextStyle(color: Colors.black)),
                    TextInput(
                      w: widget.w,
                      change: widget.change,
                      hint: widget.hint,
                      ans: widget.ans,
                    )
                  ])));
    else if (widget.type == "Dropdown") {
      if (widget.prompt == "Activity")
        return Container(
            width: MediaQuery.of(context).size.width * 6 / 8 - 10,
            child: Padding(
                padding: EdgeInsets.all(10),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        child: Text(widget.prompt,
                            style: TextStyle(color: Colors.black)),
                      ),
                      DropDown(
                          w: widget.w,
                          list: listForActivity,
                          change: widget.change,
                          ans: widget.ans)
                    ])));
      else if (widget.prompt == "Sex")
        return Container(
            width: MediaQuery.of(context).size.width * 6 / 8 - 10,
            child: Padding(
                padding: EdgeInsets.all(10),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.prompt,
                          style: TextStyle(color: Colors.black)),
                      DropDown(
                          w: widget.w,
                          list: listForSex,
                          change: widget.change,
                          ans: widget.ans)
                    ])));
      else
        return Container(
            width: MediaQuery.of(context).size.width * 6 / 8 - 10,
            child: Padding(
                padding: EdgeInsets.all(5),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                          width: MediaQuery.of(context).size.width / 3,
                          child: Text(widget.prompt,
                              style: TextStyle(color: Colors.black))),
                      DropDown(
                          w: widget.w,
                          list: listForPushupCount,
                          change: widget.change,
                          ans: widget.ans)
                    ])));
    } else
      return Container(
          width: MediaQuery.of(context).size.width * 6 / 8,
          child: Padding(
              padding: EdgeInsets.all(10),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                        width: MediaQuery.of(context).size.width / 4 - 10,
                        child: Text(widget.prompt,
                            style: TextStyle(color: Colors.black))),
                    NumberInput(
                        change: widget.change,
                        prompt: widget.prompt,
                        hint: widget.hint,
                        w: widget.w,
                        ans: double.tryParse(widget.ans) ?? 0)
                  ])));
  }
}
