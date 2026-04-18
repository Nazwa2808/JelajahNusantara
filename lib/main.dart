import 'package:flutter/material.dart';
import 'package:jelajahnusantara/screens/articles/my_articles_screen.dart';
import 'package:jelajahnusantara/screens/splash/splash_screen.dart';

import './models/artikel_model.dart';
import 'package:jelajahnusantara/screens/articles/detail_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JELAJAH NUSANTARA',
      theme: ThemeData(
        fontFamily: 'Poppins',
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }}