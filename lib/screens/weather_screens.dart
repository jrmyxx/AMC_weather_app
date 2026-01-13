import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'dart:ui';

class WeatherScreens extends StatefulWidget {
  const WeatherScreens({Key? key}) : super(key: key);

  @override
  State<WeatherScreens> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreens> with TickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();
  late Future<Weather> weatherFuture;

  // Animation Controllers
  late AnimationController _pulseController;
  late AnimationController _floatingController;

  @override
  void initState() {
    super.initState();
    weatherFuture = WeatherService.getWeather('Manila');

    // Pulse effect for the icon
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Floating effect for background orbs
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  void _refreshWeather() {
    setState(() {
      String currentCity = _cityController.text.isEmpty ? 'Manila' : _cityController.text;
      weatherFuture = WeatherService.getWeather(currentCity);
    });
  }

  IconData _getWeatherIcon(String mainCondition) {
    switch (mainCondition.toLowerCase()) {
      case 'clouds': return Icons.cloud_outlined;
      case 'rain': return Icons.umbrella_rounded;
      case 'snow': return Icons.ac_unit_rounded;
      case 'clear': return Icons.wb_sunny_outlined;
      case 'thunderstorm': return Icons.thunderstorm_outlined;
      default: return Icons.wb_cloudy_outlined;
    }
  }

  MaterialColor _getThemeColor(String description) {
    description = description.toLowerCase();
    if (description.contains('cloud')) return Colors.blueGrey;
    if (description.contains('rain')) return Colors.indigo;
    if (description.contains('clear')) return Colors.orange;
    if (description.contains('thunder')) return Colors.deepPurple;
    return Colors.blue;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatingController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('WEATHER FORECAST',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 8, color: Colors.white, fontSize: 14)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.menu_rounded, color: Colors.white),
        actions: [
          IconButton(
            onPressed: _refreshWeather,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          )
        ],
      ),
      body: FutureBuilder<Weather>(
        future: weatherFuture,
        builder: (context, snapshot) {
          final MaterialColor themeColor = snapshot.hasData
              ? _getThemeColor(snapshot.data!.description)
              : Colors.blue;

          return Stack(
            children: [
              // 1. DYNAMIC GRADIENT BACKGROUND
              AnimatedContainer(
                duration: const Duration(milliseconds: 1000),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [themeColor.shade400, themeColor.shade900, Colors.black],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // 2. FLOATING ANIMATED ORBS
              _buildFloatingOrb(top: 100, left: -50, size: 200, color: themeColor.shade200),
              _buildFloatingOrb(bottom: 100, right: -80, size: 250, color: Colors.white),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      _buildAdvancedSearch(),
                      Expanded(
                        child: snapshot.connectionState == ConnectionState.waiting
                            ? _buildLoadingState()
                            : snapshot.hasError
                            ? _buildErrorWidget(snapshot.error.toString())
                            : snapshot.hasData
                            ? _buildAdvancedWeatherUI(snapshot.data!)
                            : const SizedBox(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFloatingOrb({double? top, double? left, double? right, double? bottom, required double size, required Color color}) {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Positioned(
          top: top != null ? top + (mathSin(_floatingController.value) * 30) : null,
          left: left != null ? left + (mathCos(_floatingController.value) * 20) : null,
          right: right != null ? right + (mathSin(_floatingController.value) * 20) : null,
          bottom: bottom != null ? bottom + (mathCos(_floatingController.value) * 30) : null,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.05),
            ),
          ),
        );
      },
    );
  }

  // Math helpers for floating animation
  double mathSin(double val) => (val * 2 * 3.14159);
  double mathCos(double val) => (val * 2 * 3.14159);

  Widget _buildAdvancedWeatherUI(Weather weather) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // TOP SECTION: MAIN WEATHER
        _buildStaggeredEntrance(
          delay: 100,
          child: Column(
            children: [
              const SizedBox(height: 30),
              ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 1.08).animate(
                  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                ),
                child: Icon(
                  _getWeatherIcon(weather.description),
                  size: 100,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                weather.city.toUpperCase(),
                style: const TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.w300, letterSpacing: 10),
              ),
              const SizedBox(height: 5),

              // Animated Counter for Temp
              TweenAnimationBuilder(
                tween: IntTween(begin: 0, end: weather.temperature.round()),
                duration: const Duration(seconds: 2),
                builder: (context, int value, child) {
                  return Text(
                    '$value°',
                    style: const TextStyle(fontSize: 130, fontWeight: FontWeight.w100, color: Colors.white, height: 1.1),
                  );
                },
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  weather.description.toUpperCase(),
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500, letterSpacing: 3, fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        // BOTTOM SECTION: STAGGERED SPECS GRID
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: _buildStaggeredEntrance(
            delay: 400,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSpecItem(Icons.water_drop_outlined, 'HUMIDITY', '${weather.humidity}%'),
                  _buildVerticalDivider(),
                  _buildSpecItem(Icons.air_rounded, 'WIND', '${weather.windSpeed.round()} km/h'),
                  _buildVerticalDivider(),
                  _buildSpecItem(Icons.thermostat_rounded, 'FEELS', '${(weather.temperature - 2).round()}°'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 30),
      duration: const Duration(seconds: 1),
      builder: (context, double val, child) => Container(width: 1, height: val, color: Colors.white10),
    );
  }

  Widget _buildStaggeredEntrance({required int delay, required Widget child}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      // Adding delay via Future.delayed or just simple Tween timing
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 40 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildSpecItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white38, size: 20),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 8, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildAdvancedSearch() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: TextField(
            controller: _cityController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search city...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onSubmitted: (_) => _refreshWeather(),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white30),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white38, size: 40),
          const SizedBox(height: 16),
          const Text("City not found. Try 'Manila'", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}