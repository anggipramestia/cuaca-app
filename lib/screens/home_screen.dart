// lib/screens/home_screen.dart

import 'dart:async'; // Diperlukan untuk Timer
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../api/weather_api.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../widgets/forecast_list_item.dart'; // Import widget item forecast
import '../widgets/animated_list_item.dart'; // Import widget animasi

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherApi _weatherApi = WeatherApi();
  late Future<WeatherData> _weatherDataFuture;
  late Future<List<ForecastData>> _forecastDataFuture;

  // Variabel untuk melacak status refresh
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _weatherDataFuture = _weatherApi.fetchWeatherData();
    _forecastDataFuture = _weatherApi.fetchForecastData();
  }

  void _refreshData() {
    setState(() {
      _isRefreshing = true; // Mulai status refresh
      _weatherDataFuture = _weatherApi.fetchWeatherData();
      _forecastDataFuture = _weatherApi.fetchForecastData();
    });

    // Hentikan indikator loading setelah jeda 1 detik
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade400, Colors.blue.shade900],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            // Tambahkan padding di sini agar ada ruang di bawah untuk FAB
            padding: EdgeInsets.only(bottom: 80),
            child: Center(
              child: FutureBuilder<WeatherData>(
                future: _weatherDataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !_isRefreshing) {
                    // Beri tinggi agar tidak error saat loading
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.8,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 60,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Gagal memuat data cuaca.',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Periksa koneksi internet Anda dan coba refresh.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  } else if (snapshot.hasData) {
                    final weather = snapshot.data!;
                    return _buildWeatherUI(weather);
                  } else {
                    return Text(
                      'Tidak ada data yang tersedia.',
                      style: TextStyle(color: Colors.white),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isRefreshing ? null : _refreshData,
        backgroundColor: _isRefreshing
            ? Colors.grey
            : Colors.white.withOpacity(0.8),
        child: _isRefreshing
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.blue.shade900,
                  strokeWidth: 3.0,
                ),
              )
            : Icon(Icons.refresh),
        tooltip: 'Refresh Cuaca',
      ),
    );
  }

  Widget _buildWeatherUI(WeatherData weather) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- UI Cuaca Hari Ini ---
          Center(
            child: Column(
              children: [
                Text(
                  weather.cityName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
                SizedBox(height: 30),
                // Animasi untuk Ikon Cuaca
                AnimatedSwitcher(
                  duration: Duration(milliseconds: 500),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                  child: Image.network(
                    'https://openweathermap.org/img/wn/${weather.iconCode}@4x.png',
                    key: ValueKey(weather.iconCode),
                  ),
                ),
                SizedBox(height: 20),
                // Animasi untuk Suhu
                AnimatedSwitcher(
                  duration: Duration(milliseconds: 500),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                  child: Text(
                    '${weather.temperature.round()}°C',
                    key: ValueKey(weather.temperature),
                    style: TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  weather.description,
                  style: TextStyle(fontSize: 24, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: 40),
          Divider(color: Colors.white70),
          SizedBox(height: 20),
          _buildDetailRow(
            'Kelembaban',
            '${weather.humidity}%',
            Icons.water_drop,
          ),
          _buildDetailRow(
            'Kecepatan Angin',
            '${weather.windSpeed.toStringAsFixed(1)} m/s',
            Icons.air,
          ),
          _buildDetailRow(
            'Matahari Terbit',
            weather.sunrise != null
                ? DateFormat.Hm().format(weather.sunrise!)
                : 'N/A',
            Icons.wb_sunny,
          ),
          _buildDetailRow(
            'Matahari Terbenam',
            weather.sunset != null
                ? DateFormat.Hm().format(weather.sunset!)
                : 'N/A',
            Icons.wb_twilight,
          ),

          SizedBox(height: 30),
          Divider(color: Colors.white70),

          // --- UI PRAKIRAAN 5 HARI ---
          Text(
            'Prakiraan 5 Hari',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 15),
          _buildForecastList(), // Panggil fungsi yang sudah diperbaiki
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70),
              SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // FUNGSI YANG SUDAH DIPERBAIKI UNTUK MENGHILANGKAN OVERFLOW
  Widget _buildForecastList() {
    return FutureBuilder<List<ForecastData>>(
      future: _forecastDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !_isRefreshing) {
          return Center(child: CircularProgressIndicator(color: Colors.white));
        } else if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat prakiraan.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        } else if (snapshot.hasData) {
          final forecast = snapshot.data!;
          // Kelompokkan data per hari
          Map<String, List<ForecastData>> dailyForecasts = {};
          for (var item in forecast) {
            final day = item.dateTime?.substring(0, 10) ?? '';
            if (!dailyForecasts.containsKey(day)) {
              dailyForecasts[day] = [];
            }
            dailyForecasts[day]!.add(item);
          }

          // PERUBAHAN KUNCI: Bungkus ListView dengan SizedBox
          return SizedBox(
            height: 300.0, // Beri tinggi tetap untuk mencegah overflow
            child: ListView.builder(
              // shrinkWrap dan physics diperlukan agar bisa digulir di dalam SizedBox
              shrinkWrap: true,
              physics: AlwaysScrollableScrollPhysics(),
              itemCount: dailyForecasts.length,
              itemBuilder: (context, index) {
                final dayKey = dailyForecasts.keys.elementAt(index);
                final dayForecasts = dailyForecasts[dayKey]!;
                final middayForecast =
                    dayForecasts[(dayForecasts.length / 2).floor()];

                return AnimatedListItem(
                  index: index,
                  child: ForecastListItem(forecast: middayForecast),
                );
              },
            ),
          );
        } else {
          return Center(
            child: Text(
              'Tidak ada data prakiraan.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }
      },
    );
  }
}