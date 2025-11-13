// lib/models/forecast_model.dart

class ForecastData {
  final String dateTime;
  final double temperature;
  final String mainCondition;
  final String iconCode;

  ForecastData({
    required this.dateTime,
    required this.temperature,
    required this.mainCondition,
    required this.iconCode,
  });

  // Factory untuk membuat objek dari JSON
  factory ForecastData.fromJson(Map<String, dynamic> json) {
    return ForecastData(
      // Kita hanya mengambil tanggal dan waktu
      dateTime: json['dt_txt'],
      temperature: json['main']['temp'].toDouble(),
      mainCondition: json['weather'][0]['main'],
      iconCode: json['weather'][0]['icon'],
    );
  }
}

// Model untuk menampung seluruh response dari API forecast
class ForecastResponse {
  final List<ForecastData> list;

  ForecastResponse({required this.list});

  factory ForecastResponse.fromJson(Map<String, dynamic> json) {
    var list = json['list'] as List;
    List<ForecastData> forecastList = list
        .map((i) => ForecastData.fromJson(i))
        .toList();
    return ForecastResponse(list: forecastList);
  }
}
