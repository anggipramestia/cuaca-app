// lib/widgets/forecast_list_item.dart (versi yang lebih sederhana)

import 'package:flutter/material.dart';
import '../models/forecast_model.dart';
import 'package:intl/intl.dart';

class ForecastListItem extends StatelessWidget {
  final ForecastData forecast;

  const ForecastListItem({Key? key, required this.forecast}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(0.2),
      margin: EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: Image.network(
          'https://openweathermap.org/img/wn/${forecast.iconCode}.png',
        ),
        title: Text(
          forecast.dateTime != null
              ? DateFormat('EEEE').format(DateTime.parse(forecast.dateTime!))
              : 'N/A',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          forecast.mainCondition,
          style: TextStyle(color: Colors.white70),
        ),
        trailing: Text(
          '${forecast.temperature.round()}°C',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
