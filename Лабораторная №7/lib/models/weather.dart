import 'hour.dart';

class Weather {
  List<Hour>? hours;

  Weather({this.hours});

  Weather.fromJson(Map<String, dynamic> json) {
    if (json['hours'] != null) {
      hours = <Hour>[];
      json['hours'].forEach((v) {
        hours!.add(Hour.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (hours != null) {
      data['hours'] = hours!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
