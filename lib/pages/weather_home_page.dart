import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/weather_service.dart';
import '../services/cache_service.dart';
import '../models/weather_model.dart';
import '../widgets/weather_card.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _indexController = TextEditingController();
  
  double? _latitude;
  double? _longitude;
  bool _loading = false;
  String? _errorMessage;
  WeatherModel? _weatherData;
  String? _requestUrl;
  bool _showingCached = false;

  @override
  void initState() {
    super.initState();
    _loadCachedData();
  }

  Future<void> _loadCachedData() async {
    try {
      final cachedData = await CacheService.getCachedWeatherData();
      final lastIndex = await CacheService.getLastIndex();
      
      if (cachedData != null && lastIndex != null) {
        setState(() {
          _indexController.text = lastIndex;
          _updateCoordinates();
          
          final weatherJson = cachedData['weather'];
          _weatherData = WeatherModel(
            temperature: weatherJson['temperature']?.toDouble() ?? 0.0,
            windSpeed: weatherJson['windspeed']?.toDouble() ?? 0.0,
            weatherCode: weatherJson['weathercode'] ?? 0,
            lastUpdated: DateTime.parse(cachedData['savedAt']),
            isCached: true,
          );
          _requestUrl = cachedData['url'];
          _showingCached = true;
        });
      }
    } catch (e) {
      print('Error loading cached data: $e');
    }
  }

  void _updateCoordinates() {
    final index = _indexController.text.trim();
    if (index.length < 4) {
      setState(() {
        _latitude = null;
        _longitude = null;
        _errorMessage = null;
      });
      return;
    }

    try {
      final (lat, lon) = WeatherService.calculateCoordinates(index);
      setState(() {
        _latitude = lat;
        _longitude = lon;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _fetchWeather() async {
    if (_latitude == null || _longitude == null) {
      setState(() {
        _errorMessage = 'Please enter a valid index (at least 4 characters)';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = null;
      _showingCached = false;
    });

    try {
      _requestUrl = 'https://api.open-meteo.com/v1/forecast?latitude=${_latitude!.toStringAsFixed(6)}&longitude=${_longitude!.toStringAsFixed(6)}&current_weather=true';
      
      final weather = await WeatherService.fetchWeather(_latitude!, _longitude!);
      
      setState(() {
        _weatherData = weather;
      });

      await CacheService.saveWeatherData(weather, _indexController.text, _requestUrl!);
      await CacheService.saveLastIndex(_indexController.text);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to fetch weather data: $e';
      });
      
      await _loadCachedData();
    }

    setState(() {
      _loading = false;
    });
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1929),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0A1929),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                '⛅ Weather Dashboard',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0A1929),
                      Color(0xFF1A2F42),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2F42),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Enter Student Index',
                          style: TextStyle(
                            color: Color(0xFF64B5F6),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _indexController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: '194174B',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                            ),
                            filled: true,
                            fillColor: const Color(0xFF0F2537),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            prefixIcon: const Icon(
                              Icons.badge_outlined,
                              color: Color(0xFF64B5F6),
                            ),
                          ),
                          onChanged: (_) => _updateCoordinates(),
                        ),
                        
                        if (_latitude != null && _longitude != null) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F2537),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.my_location,
                                  color: Color(0xFF64B5F6),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Coordinates: ${_latitude!.toStringAsFixed(2)}°, ${_longitude!.toStringAsFixed(2)}°',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: 24),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _fetchWeather,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF64B5F6),
                              foregroundColor: const Color(0xFF0A1929),
                              disabledBackgroundColor: const Color(0xFF64B5F6).withOpacity(0.5),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A1929)),
                                    ),
                                  )
                                : const Text(
                                    'GET WEATHER DATA',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.red.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.redAccent,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  if (_requestUrl != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2F42),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.api,
                                color: Color(0xFF64B5F6),
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'API Request URL',
                                style: TextStyle(
                                  color: Color(0xFF64B5F6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SelectableText(
                            _requestUrl!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'Courier',
                              color: Colors.white60,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  if (_weatherData != null) ...[
                    const SizedBox(height: 24),
                    WeatherCard(
                      weather: _weatherData!,
                      lastUpdated: _formatDateTime(_weatherData!.lastUpdated),
                      isCached: _showingCached,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}