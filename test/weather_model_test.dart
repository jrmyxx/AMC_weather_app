import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather Model Tests', () {
    test('Weather.fromJson() should load Manila sample correctly', () {
      // 1. Arrange: Realistic Manila sample from OpenWeatherMap API
      final Map<String, dynamic> jsonSample = {
        "coord": {"lon": 120.9822, "lat": 14.6042},
        "weather": [
          {
            "id": 803,
            "main": "Clouds",
            "description": "broken clouds",
            "icon": "04d"
          }
        ],
        "main": {
          "temp": 31.06,
          "humidity": 62,
        },
        "wind": {
          "speed": 4.12,
        },
        "name": "Manila",
      };

      // 2. Act
      final result = Weather.fromJson(jsonSample);

      // 3. Assert: Using your variable names
      expect(result.city, 'Manila');
      expect(result.temperature, 31.06);
      expect(result.description, 'Clouds');
      expect(result.humidity, 62);
      expect(result.windSpeed, 4.12);
    });
  });
}