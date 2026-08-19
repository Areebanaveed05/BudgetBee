import 'package:flutter/material.dart';

import 'screens/splash/splash_screen.dart';

void main() {

  runApp(const BudgetBeeApp()); //starts the Flutter application means launch the app.

}

class BudgetBeeApp extends StatelessWidget {

  const BudgetBeeApp({super.key});

  @override
  Widget build(BuildContext context) { // function creates the UI. 

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'BudgetBee',

      theme: ThemeData(

        useMaterial3: true,  //Material 3 is Google's newer design system, Improved UI appearance
        fontFamily: 'Poppins',

      ),

      home: const SplashScreen(),

    );

  }

}