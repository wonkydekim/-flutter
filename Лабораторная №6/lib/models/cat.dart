import 'breed.dart';

class Cat {
  String? id;
  String? url;
  int? width;
  int? height;
  String? createdAt;
  List<Breed>? breeds;
  List<dynamic>? categories;
  List<dynamic>? colours;
  List<dynamic>? tags;

  Cat({this.id, this.url, this.width, this.height, this.createdAt,
    this.breeds, this.categories, this.colours, this.tags});

  Cat.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    url = json['url'];
    width = json['width'];
    height = json['height'];
    createdAt = json['created_at'];
    if (json['breeds'] != null) {
      breeds = <Breed>[];
      json['breeds'].forEach((v) {
        breeds!.add(new Breed.fromJson(v));
      });
    }
    categories = json['categories'];
    colours = json['colours'];
    tags = json['tags'];
  }
}
