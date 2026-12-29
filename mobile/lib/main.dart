import 'package:flutter/material.dart';

import 'api/health_api.dart';
import 'screens/health_screen.dart';

void main() {
  runApp(MyApp(api: HealthApi.create()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.api});

  final HealthApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Child Health Tracker',
      home: HealthScreen(api: api),
    );
  }
}
