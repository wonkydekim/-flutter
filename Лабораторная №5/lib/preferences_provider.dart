import 'package:shared_preferences/shared_preferences.dart';

class PreferencesProvider {
  // Последний сохранённый расчёт: те же данные, что и в строке SQflite.
  static Future<void> saveCalculation(Map<String, dynamic> calculation) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('a', (calculation['a'] as num).toDouble());
    await prefs.setDouble('b', (calculation['b'] as num).toDouble());
    await prefs.setBool('agreement', calculation['agreement'] == 1);
    await prefs.setDouble('result', (calculation['result'] as num).toDouble());
  }

  static Future<Map<String, dynamic>?> getCalculation() async {
    final prefs = await SharedPreferences.getInstance();
    final double? a = prefs.getDouble('a');
    final double? b = prefs.getDouble('b');
    final bool? agreement = prefs.getBool('agreement');
    final double? result = prefs.getDouble('result');

    if (a == null || b == null || agreement == null || result == null) {
      return null;
    }

    return {'a': a, 'b': b, 'agreement': agreement ? 1 : 0, 'result': result};
  }

  static Future<void> deleteCalculation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('a');
    await prefs.remove('b');
    await prefs.remove('agreement');
    await prefs.remove('result');
  }
}
