class City {
  late String name;
  late double lat;
  late double lng;
  String? region;
  String? country;

  City.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    lat = (json['latitude'] as num).toDouble();
    lng = (json['longitude'] as num).toDouble();
    region = json['admin1'];
    country = json['country'];
  }

  String get title {
    final parts = <String>[name];
    if (region != null && region!.isNotEmpty && region != name) parts.add(region!);
    if (country != null && country!.isNotEmpty) parts.add(country!);
    return parts.join(', ');
  }
}
