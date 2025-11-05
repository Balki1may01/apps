import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:habits/database.dart';
import 'package:shared_preferences/shared_preferences.dart';

////////This is a widget that returns a page for google sign-in.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  String a = "Change your life..";

  @override
  initState() {
    super.initState();
    Timer(Duration(seconds: 3), () {
      setState(() {
        a = "Change your life.. NOW.......";
      });
    });
  }

  //////////// This function is called once the sign-in button is pressed. Redirect to google sign-in.
  signin() async {
    User? user = await DataBase.signInWithGoogle(context: context);
    DataBase.p.user = user?.uid ?? "Empty";

    if (DataBase.p.user != "Empty") {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString("user", DataBase.p.user);
      DataBase.getProfile().then((value) {
        if (DataBase.p.isProfileCreated)
          Navigator.pushReplacementNamed(context, '/');
        else
          Navigator.pushReplacementNamed(context, '/PreStoryPage');
      });
    }
    setState(() {});
  }

  @override
  dispose() {
    super.dispose();
    if (DataBase.p.isProfileCreated) DataBase.updateProfile();
  }

//////////// This is the build method of the class.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Stack(children: [
            Container(
              child: Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text("BG art")],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 100.0),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Color.fromARGB(200, 78, 79, 235)),
                    onPressed: signin,
                    child: Text(a)),
              ),
            ),
          ]),
        ));
  }
}
