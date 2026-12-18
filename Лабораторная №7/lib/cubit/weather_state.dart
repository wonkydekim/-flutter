import '../models/hour.dart';
import '../models/city.dart';

abstract class WeatherState {}
class WeatherInputState extends WeatherState {}
class WeatherLoadingState extends WeatherState {}

class WeatherCitiesState extends WeatherState {
  final List<City> data;
  WeatherCitiesState({required this.data});
}

class WeatherLoadedState extends WeatherState {
  final Hour data;
  final double lat;
  final double lng;
  final String city;
  final bool saved;

  WeatherLoadedState({required this.data, required this.lat, required this.lng,
    required this.city, this.saved = false});
}

class WeatherErrorState extends WeatherState {
  final String text;
  WeatherErrorState({required this.text});
}
