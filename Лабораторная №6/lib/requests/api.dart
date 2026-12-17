import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'dart:convert';

Future<List<dynamic>> getCatData() async {
  Uri url = Uri.parse('https://api.thecatapi.com/v1/images/search?limit=10&has_breeds=1&include_breeds=1&size=med&order=RANDOM');
  final config = json.decode(
    await rootBundle.loadString('.local/cat_api.json'),
  );
  final String apiKey = config['CAT_API_KEY'];
  if (apiKey.isEmpty) {
    throw Exception('Не указан CAT_API_KEY в .local/cat_api.json');
  }
  final response = await http.get(url, headers: {'x-api-key': apiKey});

  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Error: ${response.reasonPhrase}');
  }
}
