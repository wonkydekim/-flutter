import 'package:flutter_bloc/flutter_bloc.dart';
import '../db_provider.dart';
import '../models/hour.dart';
import '../models/weather.dart';
import '../models/city.dart';
import '../requests/api.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit() : super(WeatherInputState());

  Future<void> searchCity(String name) async {
    if (state is WeatherLoadingState) return;
    emit(WeatherLoadingState());
    try {
      final data = await getCities(name);
      if (data.isEmpty) throw Exception('Город не найден. Проверьте название.');
      if (!isClosed) emit(WeatherCitiesState(data: data));
    } catch (e) {
      if (!isClosed) emit(WeatherErrorState(text: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> loadData(City city) async {
    if (state is WeatherLoadingState) return;
    emit(WeatherLoadingState());
    try {
      Map<String, dynamic> apiData = await getWeatherData(city.lat, city.lng);
      Weather weatherData = Weather.fromJson(apiData);
      if (weatherData.hours == null || weatherData.hours!.isEmpty) {
        throw Exception('Погода по этим координатам не найдена');
      }
      final data = weatherData.hours!.first;
      if (data.pressure == null || data.time == null) {
        throw Exception('В ответе Stormglass отсутствуют данные о давлении');
      }
      await DBProvider.db.addWeather({
        'city': city.title, 'lat': city.lat, 'lng': city.lng, 'time': data.time,
        'requested_at': DateTime.now().toIso8601String(),
        'air_temperature': data.airTemperature, 'pressure': data.pressure,
        'humidity': data.humidity, 'wind_speed': data.windSpeed,
      });
      if (isClosed) return;
      emit(WeatherLoadedState(data: data, lat: city.lat, lng: city.lng, city: city.title));
    } catch (e) {
      if (isClosed) return;
      emit(WeatherErrorState(text: e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> loadLastWeather() async {
    try {
      final data = await DBProvider.db.getWeatherHistory();
      if (isClosed || data.isEmpty) return;
      showSaved(data.first);
    } catch (e) {
      if (!isClosed) emit(WeatherErrorState(text: 'Не удалось прочитать историю погоды'));
    }
  }

  void showSaved(Map<String, dynamic> weather) {
    emit(WeatherLoadedState(
      data: Hour(time: weather['time'],
        airTemperature: (weather['air_temperature'] as num?)?.toDouble(),
        pressure: (weather['pressure'] as num).toDouble(),
        humidity: (weather['humidity'] as num?)?.toDouble(),
        windSpeed: (weather['wind_speed'] as num?)?.toDouble()),
      lat: (weather['lat'] as num).toDouble(),
      lng: (weather['lng'] as num).toDouble(), saved: true,
      city: weather['city'] as String? ?? '',
    ));
  }
}
