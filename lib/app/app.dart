import 'package:flutter/material.dart';
import 'package:ceyiz_listem/features/home/presentation/screens/home_page.dart';

class CeyizApp extends StatelessWidget {
  const CeyizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Çeyiz Listem',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pink,
        ),
        useMaterial3: true,
      ),

      home: const HomePage(),
    );
  }
}