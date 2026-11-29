
import 'package:flutter/material.dart';
import 'home.dart';
import 'course.dart'; // for the app colors: navy and yellow

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jadwali',
      // navy for the whole app (radio buttons, checkboxes, text fields...)
      theme: ThemeData(
        colorSchemeSeed: navy,
        scaffoldBackgroundColor: lightBackground,
        cardTheme: const CardThemeData(color: Colors.white), // white cards
      ),
      home: const Home(), // calls the main page to display the application interface
    );
  }
}
