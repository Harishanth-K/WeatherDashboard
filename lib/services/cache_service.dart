import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class CacheService {
  static const String _cacheKey = 'weather_cache';
  static const String _indexKey = 'last_index';

  static Future<void> saveWeatherData(WeatherModel weather, String index, String requestUrl) async {
    final prefs = await SharedPreferences.getInstance();
    
    final cacheData = {
      'weather': weather.toJson(),
      'index': index,
      'url': requestUrl,
      'savedAt': DateTime.now().toIso8601String(),
    };

    await prefs.setString(_cacheKey, jsonEncode(cacheData));
  }

  static Future<Map<String, dynamic>?> getCachedWeatherData() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    
    if (cached != null) {
      return jsonDecode(cached);
    }
    return null;
  }

  static Future<void> saveLastIndex(String index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_indexKey, index);
  }

  static Future<String?> getLastIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_indexKey);
  }
}