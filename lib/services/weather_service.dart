import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';

class WeatherService {
  static const String _cacheKey = 'cached_weather_data';

  Future<WeatherData> fetchWeather(double latitude, double longitude) async {
    final url = 'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true';
    
    try {
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final weatherData = WeatherData.fromJson(data);
        
        // Cache the successful result
        await _cacheWeatherData(weatherData);
        
        return weatherData;
      } else {
        throw Exception('Failed to load weather data. Status: ${response.statusCode}');
      }
    } catch (e) {
      // Try to load from cache if network request fails
      final cachedData = await getCachedWeather();
      if (cachedData != null) {
        return cachedData;
      }
      rethrow;
    }
  }

  Future<void> _cacheWeatherData(WeatherData data) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(data.toJson());
    await prefs.setString(_cacheKey, jsonString);
  }

  Future<WeatherData?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);
    
    if (jsonString != null) {
      final jsonData = json.decode(jsonString);
      return WeatherData.fromCache(jsonData);
    }
    return null;
  }

  String buildRequestUrl(double latitude, double longitude) {
    return 'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true';
  }
}