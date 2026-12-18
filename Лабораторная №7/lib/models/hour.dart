class Hour {
  String? time;
  double? airTemperature;
  double? pressure;
  double? humidity;
  double? windSpeed;

  Hour({this.time, this.airTemperature, this.pressure, this.humidity, this.windSpeed});

  Hour.fromJson(Map<String, dynamic> json) {
    time = json['time'];
    airTemperature = (json['airTemperature']?['sg'] as num?)?.toDouble();
    pressure = (json['pressure']?['sg'] as num?)?.toDouble();
    humidity = (json['humidity']?['sg'] as num?)?.toDouble();
    windSpeed = (json['windSpeed']?['sg'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['time'] = time;
    data['airTemperature'] = {'sg': airTemperature};
    data['pressure'] = {'sg': pressure};
    data['humidity'] = {'sg': humidity};
    data['windSpeed'] = {'sg': windSpeed};
    return data;
  }
}
