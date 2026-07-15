import 'package:flutter/material.dart';

import '../screens/home/home_page.dart';
import 'app_scroll_behavior.dart';
import 'app_theme.dart';

class OrchidApp extends StatelessWidget {
  const OrchidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Орхолог',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.dark,
      home: const HomePage(),
    );
  }
}
