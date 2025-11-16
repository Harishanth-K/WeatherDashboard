import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static Future<WeatherModel> fetchWeather(double latitude, double longitude) async {
    final url = 
        'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true';
    
    final response = await http.get(Uri.parse(url)).timeout(
      const Duration(seconds: 8),
    );

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    
    if (!data.containsKey('current_weather')) {
      throw Exception('Malformed API response');
    }

    return WeatherModel.fromJson(data['current_weather']);
  }

  static (double, double) calculateCoordinates(String index) {
    if (index.length < 4) {
      throw Exception('Index must be at least 4 characters long');
    }

    final firstTwo = int.tryParse(index.substring(0, 2)) ?? 0;
    final nextTwo = int.tryParse(index.substring(2, 4)) ?? 0;

    final lat = 5 + (firstTwo / 10.0);
    final lon = 79 + (nextTwo / 10.0);

    return (lat, lon);
  }
}