import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:async';
import '../models/city.dart';

Future<http.Response> _getResponse(Uri url, {Map<String, String>? headers}) async {
  try {
    return await http.get(url, headers: headers)
        .timeout(const Duration(seconds: 30));
  } on TimeoutException {
    throw Exception('Сервер не ответил за 30 секунд. Попробуйте ещё раз позже.');
  } on http.ClientException {
    throw Exception('Не удалось подключиться к серверу. Проверьте интернет и повторите запрос.');
  }
}

Future<List<City>> getCities(String name) async {
  Uri url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
    'name': name.trim(), 'count': '5', 'language': 'ru', 'format': 'json',
  });
  final response = await _getResponse(url);
  if (response.statusCode == 200) {
    final data = json.decode(utf8.decode(response.bodyBytes));
    final List<dynamic> results = data['results'] ?? [];
    return results.map((v) => City.fromJson(v)).toList();
  } else {
    throw Exception('Не удалось найти город. Попробуйте позже.');
  }
}

Future<Map<String, dynamic>> getWeatherData(double lat, double lng) async {
  final now = DateTime.now().toUtc();
  final hour = DateTime.utc(now.year, now.month, now.day, now.hour);
  final start = hour.millisecondsSinceEpoch ~/ 1000;
  Uri url = Uri.parse('https://api.stormglass.io/v2/weather/point?lat=$lat&lng=$lng&params=airTemperature,pressure,windSpeed,humidity&source=sg&start=$start&end=$start');
  final config = json.decode(
    await rootBundle.loadString('.local/stormglass_api.json'),
  );
  final String apiKey = config['STORMGLASS_API_KEY'];
  if (apiKey.isEmpty) {
    throw Exception('Не указан ключ Stormglass');
  }
  final response = await _getResponse(url, headers: {'Authorization': apiKey});

  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    if (response.statusCode == 402 || response.statusCode == 429) {
      throw Exception('Исчерпан дневной лимит запросов Stormglass. Откройте сохранённую историю или попробуйте позже.');
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Stormglass отклонил API-ключ. Проверьте ключ в локальном файле.');
    }
    throw Exception('Ошибка Stormglass: ${response.statusCode}');
  }
}
