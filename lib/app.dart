import 'package:fitness_tracker_app/routes/routes.dart';
import 'package:fitness_tracker_app/views/home/home_page.dart';
import 'package:fitness_tracker_app/views/profile/log_in.dart';
import 'package:fitness_tracker_app/views/profile/sign_up.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
      debugShowCheckedModeBanner: false,
      initialRoute: routes.signUpRoute,
      routes: {
        routes.signUpRoute:(context)=>SignUp(),
        routes.logInRoute:(context)=>LogIn(),
        routes.homeRoute:(context)=>MyHomePage()
      },
    );
  }
}