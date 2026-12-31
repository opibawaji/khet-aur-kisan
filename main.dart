import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'experts_screen.dart';
import 'forum_screen.dart';

void main() => runApp(const KhetAurKisanApp());

class KhetAurKisanApp extends StatelessWidget {
  const KhetAurKisanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کھیت اور کسان',
      locale: const Locale('ur'),
      supportedLocales: const [Locale('ur')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const _screens = <Widget>[
    ExpertsScreen(),
    ForumScreen(),
    Center(child: Text('لائیو سیشنز')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('کھیت اور کسان')),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'ماہرین'),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: 'فورم'),
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'لائیو'),
        ],
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
