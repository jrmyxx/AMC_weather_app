import 'package:flutter/material.dart';
// Fix: Ensure this path matches your folder and file name exactly
import 'package:weather_app/screens/weather_screens.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Fix: If this is underlined in red, your Class name inside the file
      // is probably WeatherPage, not WeatherScreens.
      home: const WeatherScreens(),
    );
  }
}