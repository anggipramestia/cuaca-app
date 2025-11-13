// lib/api/weather_api.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherApi {
  // API Key 
  static const String _apiKey = '345f6e08963ba0883100facce789a77e';

  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5'; 

  // Koordinat untuk Denpasar, Bali
  static const double _baliLatitude = -8.6705;
  static const double _baliLongitude = 115.2126;

  // --- FUNGSI UNTUK CUACA SAAT INI ---
  Future<WeatherData> fetchWeatherData() async {
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/weather?lat=$_baliLatitude&lon=$_baliLongitude&appid=$_apiKey&units=metric',
      ),
    );

    if (response.statusCode == 200) {
      return WeatherData.fromJson(json.decode(response.body));
    } else {
      throw Exception(
        'Failed to load weather data. Status code: ${response.statusCode}. Body: ${response.body}',
      );
    }
  }

  // --- FUNGSI UNTUK PRAKIRAAN 5 HARI ---
  Future<List<ForecastData>> fetchForecastData() async {

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/forecast?lat=$_baliLatitude&lon=$_baliLongitude&appid=$_apiKey&units=metric',
      ),
    );

    if (response.statusCode == 200) {
      return ForecastResponse.fromJson(json.decode(response.body)).list;
    } else {
      throw Exception(
        'Failed to load forecast data. Status code: ${response.statusCode}. Body: ${response.body}',
      );
    }
  }
}
